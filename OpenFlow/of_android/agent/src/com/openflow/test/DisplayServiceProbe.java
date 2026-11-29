package com.openflow.test;

import android.os.IBinder;
import java.lang.reflect.Method;

public class DisplayServiceProbe {
    public static void main(String[] args) {
        try {
            Class<?> sm = Class.forName("android.os.ServiceManager");
            IBinder b = (IBinder) sm.getMethod("getService", String.class).invoke(null, "display");
            Class<?> stub = Class.forName("android.hardware.display.IDisplayManager$Stub");
            Object idm = stub.getMethod("asInterface", IBinder.class).invoke(null, b);
            System.out.println("IDISPLAY_MANAGER: " + idm);

            for (Method m : idm.getClass().getDeclaredMethods()) {
                if (m.getName().contains("createVirtualDisplay") || m.getName().contains("resizeVirtualDisplay")) {
                    StringBuilder sb = new StringBuilder(m.getName() + "(");
                    for (Class<?> p : m.getParameterTypes()) {
                        sb.append(p.getSimpleName()).append(", ");
                    }
                    sb.append(")");
                    System.out.println("IDM_METHOD: " + sb.toString());
                }
            }
        } catch (Throwable t) {
            t.printStackTrace();
        }
    }
}
