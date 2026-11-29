package com.openflow.test;

import android.hardware.display.VirtualDisplayConfig;
import android.os.Binder;
import android.os.IBinder;
import android.view.Surface;
import java.lang.reflect.Constructor;
import java.lang.reflect.InvocationHandler;
import java.lang.reflect.Method;
import java.lang.reflect.Proxy;

public class CreateDisplayTest {
    public static void main(String[] args) {
        try {
            Class<?> sm = Class.forName("android.os.ServiceManager");
            IBinder b = (IBinder) sm.getMethod("getService", String.class).invoke(null, "display");
            Class<?> stub = Class.forName("android.hardware.display.IDisplayManager$Stub");
            Object idm = stub.getMethod("asInterface", IBinder.class).invoke(null, b);

            Class<?> cbClass = Class.forName("android.hardware.display.IVirtualDisplayCallback");
            Class<?> cbStub = Class.forName("android.hardware.display.IVirtualDisplayCallback$Stub");

            // Create dummy callback implementation via dynamic proxy or extending Stub
            // Since Stub is an abstract Binder, we can create an anonymous subclass or use Proxy
            Object callback = Proxy.newProxyInstance(
                cbClass.getClassLoader(),
                new Class<?>[]{cbClass, IBinder.class},
                new InvocationHandler() {
                    Binder localBinder = new Binder();
                    @Override
                    public Object invoke(Object proxy, Method method, Object[] mArgs) throws Throwable {
                        if ("asBinder".equals(method.getName())) {
                            return localBinder;
                        }
                        return null;
                    }
                }
            );

            // Create a fake surface or real surface
            android.graphics.SurfaceTexture st = new android.graphics.SurfaceTexture(10);
            st.setDefaultBufferSize(1280, 800);
            Surface surface = new Surface(st);

            VirtualDisplayConfig.Builder builder = new VirtualDisplayConfig.Builder("openflow-test", 1280, 800, 180);
            builder.setSurface(surface);
            // Flag 1 = PUBLIC, Flag 2 = PRESENTATION, Flag 8 = OWN_CONTENT_ONLY, Flag 256 = DESTROY_CONTENT_ON_REMOVAL
            // DO NOT pass Flag 4 (SECURE), which requires CAPTURE_SECURE_VIDEO_OUTPUT
            builder.setFlags(1 | 2 | 8 | 256);
            VirtualDisplayConfig config = builder.build();

            Method createVD = null;
            for (Method m : idm.getClass().getDeclaredMethods()) {
                if (m.getName().equals("createVirtualDisplay")) {
                    createVD = m;
                    break;
                }
            }

            // createVirtualDisplay(VirtualDisplayConfig, IVirtualDisplayCallback, IMediaProjection, String)
            Object res = createVD.invoke(idm, config, callback, null, "com.android.shell");
            int displayId = (Integer) res;
            System.out.println("VIRTUAL_DISPLAY_CREATED_SUCCESS: displayId=" + displayId);

            // Test resizeVirtualDisplay
            Method resizeVD = null;
            for (Method m : idm.getClass().getDeclaredMethods()) {
                if (m.getName().equals("resizeVirtualDisplay")) {
                    resizeVD = m;
                    break;
                }
            }
            resizeVD.invoke(idm, callback, 1600, 900, 200);
            System.out.println("VIRTUAL_DISPLAY_RESIZED_SUCCESS to 1600x900/200");

            // Release
            Method releaseVD = null;
            for (Method m : idm.getClass().getDeclaredMethods()) {
                if (m.getName().equals("releaseVirtualDisplay")) {
                    releaseVD = m;
                    break;
                }
            }
            if (releaseVD != null) {
                releaseVD.invoke(idm, callback);
                System.out.println("VIRTUAL_DISPLAY_RELEASED_SUCCESS");
            }
            surface.release();
            st.release();
        } catch (Throwable t) {
            t.printStackTrace();
        }
    }
}
