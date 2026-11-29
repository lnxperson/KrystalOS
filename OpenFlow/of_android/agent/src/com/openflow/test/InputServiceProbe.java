package com.openflow.test;

import android.os.IBinder;
import java.lang.reflect.Method;

public class InputServiceProbe {
    public static void main(String[] args) {
        try {
            Class<?> sm = Class.forName("android.os.ServiceManager");
            IBinder b = (IBinder) sm.getMethod("getService", String.class).invoke(null, "input");
            System.out.println("INPUT_BINDER: " + b);

            Class<?> stub = Class.forName("android.hardware.input.IInputManager$Stub");
            Object iim = stub.getMethod("asInterface", IBinder.class).invoke(null, b);
            System.out.println("IINPUT_MANAGER: " + iim);

            for (Method m : iim.getClass().getDeclaredMethods()) {
                if (m.getName().contains("injectInputEvent")) {
                    StringBuilder sb = new StringBuilder(m.getName() + "(");
                    for (Class<?> p : m.getParameterTypes()) {
                        sb.append(p.getSimpleName()).append(", ");
                    }
                    sb.append(")");
                    System.out.println("IIM_METHOD: " + sb.toString());
                }
            }
        } catch (Throwable t) {
            t.printStackTrace();
        }
    }
}
