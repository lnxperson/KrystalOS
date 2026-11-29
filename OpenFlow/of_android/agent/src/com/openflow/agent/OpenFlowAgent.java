package com.openflow.agent;

import android.hardware.display.VirtualDisplayConfig;
import android.media.MediaCodec;
import android.media.MediaCodecInfo;
import android.media.MediaFormat;
import android.os.Binder;
import android.os.IBinder;
import android.os.SystemClock;
import android.view.InputDevice;
import android.view.InputEvent;
import android.view.KeyEvent;
import android.view.MotionEvent;
import android.view.Surface;

import java.io.BufferedOutputStream;
import java.io.DataInputStream;
import java.io.DataOutputStream;
import java.io.IOException;
import java.lang.reflect.InvocationHandler;
import java.lang.reflect.Method;
import java.lang.reflect.Proxy;
import java.net.ServerSocket;
import java.net.Socket;
import java.nio.ByteBuffer;

public class OpenFlowAgent {

    private static Object iDisplayManager;
    private static Object iInputManager;
    private static Method mCreateVirtualDisplay;
    private static Method mResizeVirtualDisplay;
    private static Method mReleaseVirtualDisplay;
    private static Method mInjectInputEventToTarget;

    private int port = 8910;
    private int width = 1280;
    private int height = 800;
    private int dpi = 180;
    private String packageName = null;

    private Object callbackProxy;
    private int displayId = -1;
    private MediaCodec encoder;
    private Surface encoderSurface;
    private volatile boolean isRunning = true;

    public static void main(String[] args) {
        System.out.println("[OpenFlow-Agent] Starting OpenFlow Native Display Agent...");
        try {
            initHiddenApis();
            OpenFlowAgent agent = new OpenFlowAgent();
            agent.parseArgs(args);
            agent.run();
        } catch (Throwable t) {
            System.err.println("[OpenFlow-Agent] Fatal Error: " + t.getMessage());
            t.printStackTrace(System.err);
            System.exit(1);
        }
    }

    private static void initHiddenApis() throws Exception {
        Class<?> sm = Class.forName("android.os.ServiceManager");

        // Display Manager
        IBinder bDisplay = (IBinder) sm.getMethod("getService", String.class).invoke(null, "display");
        Class<?> idmStub = Class.forName("android.hardware.display.IDisplayManager$Stub");
        iDisplayManager = idmStub.getMethod("asInterface", IBinder.class).invoke(null, bDisplay);

        for (Method m : iDisplayManager.getClass().getDeclaredMethods()) {
            if ("createVirtualDisplay".equals(m.getName()) && m.getParameterCount() >= 4) {
                mCreateVirtualDisplay = m;
            } else if ("resizeVirtualDisplay".equals(m.getName())) {
                mResizeVirtualDisplay = m;
            } else if ("releaseVirtualDisplay".equals(m.getName())) {
                mReleaseVirtualDisplay = m;
            }
        }

        // Input Manager
        IBinder bInput = (IBinder) sm.getMethod("getService", String.class).invoke(null, "input");
        Class<?> iimStub = Class.forName("android.hardware.input.IInputManager$Stub");
        iInputManager = iimStub.getMethod("asInterface", IBinder.class).invoke(null, bInput);

        for (Method m : iInputManager.getClass().getDeclaredMethods()) {
            if ("injectInputEventToTarget".equals(m.getName())) {
                mInjectInputEventToTarget = m;
                break;
            }
        }

        System.out.println("[OpenFlow-Agent] Hidden Android APIs bound successfully.");
    }

    private void parseArgs(String[] args) {
        for (String arg : args) {
            if (arg.startsWith("--port=")) {
                port = Integer.parseInt(arg.substring(7));
            } else if (arg.startsWith("--width=")) {
                width = Integer.parseInt(arg.substring(8));
            } else if (arg.startsWith("--height=")) {
                height = Integer.parseInt(arg.substring(9));
            } else if (arg.startsWith("--dpi=")) {
                dpi = Integer.parseInt(arg.substring(6));
            } else if (arg.startsWith("--package=")) {
                packageName = arg.substring(10);
            }
        }
    }

    public void run() throws Exception {
        setupEncoder(width, height);
        setupVirtualDisplay(width, height, dpi);

        if (packageName != null && !packageName.isEmpty()) {
            launchTargetApp(packageName, displayId);
        }

        ServerSocket serverSocket = new ServerSocket(port);
        System.out.println("[OpenFlow-Agent] Listening on 127.0.0.1:" + port + " (Display ID: " + displayId + ")");

        Socket socket = serverSocket.accept();
        System.out.println("[OpenFlow-Agent] Host connected from " + socket.getRemoteSocketAddress());

        DataInputStream dis = new DataInputStream(socket.getInputStream());
        DataOutputStream dos = new DataOutputStream(new BufferedOutputStream(socket.getOutputStream(), 64 * 1024));

        // Send handshake banner: Magic "OFVD", displayId, width, height, dpi
        dos.writeBytes("OFVD");
        dos.writeInt(displayId);
        dos.writeInt(width);
        dos.writeInt(height);
        dos.writeInt(dpi);
        dos.flush();

        // Start video streaming worker
        Thread videoThread = new Thread(() -> streamVideo(dos));
        videoThread.setName("OpenFlow-VideoStreamer");
        videoThread.start();

        // Handle control & input events
        try {
            while (isRunning) {
                int cmd = dis.read();
                if (cmd == -1) break;

                switch (cmd) {
                    case 0x01: { // RESIZE: width(2), height(2), dpi(2)
                        int newW = dis.readUnsignedShort();
                        int newH = dis.readUnsignedShort();
                        int newDpi = dis.readUnsignedShort();
                        handleResize(newW, newH, newDpi);
                        break;
                    }
                    case 0x02: { // TOUCH / MOUSE MOTION
                        int action = dis.readUnsignedByte();
                        float x = dis.readUnsignedShort();
                        float y = dis.readUnsignedShort();
                        int buttons = dis.readUnsignedByte();
                        injectMotionEvent(action, x, y, buttons);
                        break;
                    }
                    case 0x03: { // KEY EVENT
                        int action = dis.readUnsignedByte();
                        int keyCode = dis.readUnsignedShort();
                        int metaState = dis.readInt();
                        injectKeyEvent(action, keyCode, metaState);
                        break;
                    }
                    case 0xFF: { // QUIT
                        isRunning = false;
                        break;
                    }
                }
            }
        } catch (IOException e) {
            System.out.println("[OpenFlow-Agent] Client disconnected: " + e.getMessage());
        } finally {
            isRunning = false;
            try { socket.close(); } catch (Exception ignored) {}
            try { serverSocket.close(); } catch (Exception ignored) {}
            cleanup();
        }
    }

    private void setupEncoder(int w, int h) throws Exception {
        MediaFormat format = MediaFormat.createVideoFormat(MediaFormat.MIMETYPE_VIDEO_AVC, w, h);
        format.setInteger(MediaFormat.KEY_COLOR_FORMAT, MediaCodecInfo.CodecCapabilities.COLOR_FormatSurface);
        format.setInteger(MediaFormat.KEY_BIT_RATE, 10_000_000); // 10 Mbps for crisp desktop clarity
        format.setInteger(MediaFormat.KEY_FRAME_RATE, 60);
        format.setInteger(MediaFormat.KEY_I_FRAME_INTERVAL, 1);
        format.setInteger(MediaFormat.KEY_LATENCY, 0);

        encoder = MediaCodec.createEncoderByType(MediaFormat.MIMETYPE_VIDEO_AVC);
        encoder.configure(format, null, null, MediaCodec.CONFIGURE_FLAG_ENCODE);
        encoderSurface = encoder.createInputSurface();
        encoder.start();
        System.out.println("[OpenFlow-Agent] Hardware encoder (" + encoder.getName() + ") initialized: " + w + "x" + h);
    }

    private void setupVirtualDisplay(int w, int h, int d) throws Exception {
        Class<?> cbClass = Class.forName("android.hardware.display.IVirtualDisplayCallback");
        callbackProxy = Proxy.newProxyInstance(
            cbClass.getClassLoader(),
            new Class<?>[]{cbClass, IBinder.class},
            new InvocationHandler() {
                private final Binder localBinder = new Binder();
                @Override
                public Object invoke(Object proxy, Method method, Object[] mArgs) throws Throwable {
                    if ("asBinder".equals(method.getName())) {
                        return localBinder;
                    }
                    return null;
                }
            }
        );

        VirtualDisplayConfig.Builder builder = new VirtualDisplayConfig.Builder("OpenFlow-Window", w, h, d);
        builder.setSurface(encoderSurface);
        // Public(1) | Presentation(2) | OwnContentOnly(8) | DestroyContentOnRemoval(256)
        builder.setFlags(1 | 2 | 8 | 256);
        VirtualDisplayConfig config = builder.build();

        Object res = mCreateVirtualDisplay.invoke(iDisplayManager, config, callbackProxy, null, "com.android.shell");
        displayId = (Integer) res;
        System.out.println("[OpenFlow-Agent] VirtualDisplay created. ID=" + displayId);
    }

    private void handleResize(int newW, int newH, int newDpi) {
        if (newW <= 0 || newH <= 0 || (newW == width && newH == height && newDpi == dpi)) return;
        try {
            System.out.println("[OpenFlow-Agent] Resizing VirtualDisplay to " + newW + "x" + newH + " @" + newDpi + " DPI");
            mResizeVirtualDisplay.invoke(iDisplayManager, callbackProxy, newW, newH, newDpi);
            this.width = newW;
            this.height = newH;
            this.dpi = newDpi;
        } catch (Throwable t) {
            System.err.println("[OpenFlow-Agent] Resize failed: " + t.getMessage());
        }
    }

    private void launchTargetApp(String pkg, int targetDisplay) {
        try {
            System.out.println("[OpenFlow-Agent] Launching " + pkg + " on display " + targetDisplay);
            Runtime.getRuntime().exec(new String[]{
                "monkey", "-p", pkg, "-c", "android.intent.category.LAUNCHER", "1"
            });
            // Ensure WindowManager moves the task to the virtual display
            Runtime.getRuntime().exec(new String[]{
                "am", "start", "--display", String.valueOf(targetDisplay), pkg
            });
        } catch (Throwable t) {
            System.err.println("[OpenFlow-Agent] Failed to launch app: " + t.getMessage());
        }
    }

    private void streamVideo(DataOutputStream dos) {
        MediaCodec.BufferInfo bufferInfo = new MediaCodec.BufferInfo();
        byte[] buffer = new byte[256 * 1024];

        try {
            while (isRunning) {
                int outIndex = encoder.dequeueOutputBuffer(bufferInfo, 10_000);
                if (outIndex >= 0) {
                    ByteBuffer outputBuffer = encoder.getOutputBuffer(outIndex);
                    if (outputBuffer != null && bufferInfo.size > 0) {
                        outputBuffer.position(bufferInfo.offset);
                        outputBuffer.limit(bufferInfo.offset + bufferInfo.size);

                        // Write frame length followed by frame payload
                        dos.writeInt(bufferInfo.size);
                        dos.writeLong(bufferInfo.presentationTimeUs);
                        dos.writeInt(bufferInfo.flags);

                        int toRead = bufferInfo.size;
                        while (toRead > 0) {
                            int chunk = Math.min(toRead, buffer.length);
                            outputBuffer.get(buffer, 0, chunk);
                            dos.write(buffer, 0, chunk);
                            toRead -= chunk;
                        }
                        dos.flush();
                    }
                    encoder.releaseOutputBuffer(outIndex, false);
                }
            }
        } catch (Throwable t) {
            if (isRunning) {
                System.err.println("[OpenFlow-Agent] Stream error: " + t.getMessage());
            }
        }
    }

    private void injectMotionEvent(int action, float x, float y, int buttons) {
        try {
            long now = SystemClock.uptimeMillis();
            MotionEvent.PointerProperties[] pp = new MotionEvent.PointerProperties[1];
            pp[0] = new MotionEvent.PointerProperties();
            pp[0].id = 0;
            pp[0].toolType = MotionEvent.TOOL_TYPE_MOUSE;

            MotionEvent.PointerCoords[] pc = new MotionEvent.PointerCoords[1];
            pc[0] = new MotionEvent.PointerCoords();
            pc[0].x = x;
            pc[0].y = y;
            pc[0].pressure = (action == MotionEvent.ACTION_MOVE || action == MotionEvent.ACTION_DOWN) ? 1.0f : 0.0f;

            MotionEvent ev = MotionEvent.obtain(
                now, now, action, 1, pp, pc, 0, buttons, 1.0f, 1.0f, 0, 0,
                InputDevice.SOURCE_MOUSE, 0
            );

            // injectInputEventToTarget(InputEvent event, int targetDisplayId, int mode)
            mInjectInputEventToTarget.invoke(iInputManager, ev, displayId, 0); // 0 = ASYNC
            ev.recycle();
        } catch (Throwable t) {
            // non-fatal
        }
    }

    private void injectKeyEvent(int action, int keyCode, int metaState) {
        try {
            long now = SystemClock.uptimeMillis();
            KeyEvent ev = new KeyEvent(now, now, action, keyCode, 0, metaState, 0, 0, 0, InputDevice.SOURCE_KEYBOARD);
            mInjectInputEventToTarget.invoke(iInputManager, ev, displayId, 0);
        } catch (Throwable t) {
            // non-fatal
        }
    }

    private void cleanup() {
        System.out.println("[OpenFlow-Agent] Cleaning up session...");
        try {
            if (mReleaseVirtualDisplay != null && callbackProxy != null) {
                mReleaseVirtualDisplay.invoke(iDisplayManager, callbackProxy);
            }
        } catch (Throwable ignored) {}

        try {
            if (encoder != null) {
                encoder.stop();
                encoder.release();
            }
        } catch (Throwable ignored) {}

        try {
            if (encoderSurface != null) {
                encoderSurface.release();
            }
        } catch (Throwable ignored) {}

        System.out.println("[OpenFlow-Agent] Terminated cleanly.");
    }
}
