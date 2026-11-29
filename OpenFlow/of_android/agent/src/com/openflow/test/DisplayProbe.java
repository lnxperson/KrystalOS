package com.openflow.test;

import java.lang.reflect.Method;

public class DisplayProbe {
    public static void main(String[] args) {
        try {
            Class<?> dmgClass = Class.forName("android.hardware.display.DisplayManagerGlobal");
            Method getInstance = dmgClass.getMethod("getInstance");
            Object dmg = getInstance.invoke(null);
            System.out.println("DMG_INSTANCE: " + dmg);

            for (Method m : dmgClass.getDeclaredMethods()) {
                if (m.getName().contains("createVirtualDisplay") || m.getName().contains("resizeVirtualDisplay")) {
                    StringBuilder sb = new StringBuilder(m.getName() + "(");
                    for (Class<?> p : m.getParameterTypes()) {
                        sb.append(p.getSimpleName()).append(", ");
                    }
                    sb.append(")");
                    System.out.println("METHOD: " + sb.toString());
                }
            }
        } catch (Throwable t) {
            t.printStackTrace();
        }
    }
}
