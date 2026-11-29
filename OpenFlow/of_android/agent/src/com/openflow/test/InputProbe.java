package com.openflow.test;

import java.lang.reflect.Method;

public class InputProbe {
    public static void main(String[] args) {
        try {
            Class<?> imClass = Class.forName("android.hardware.input.InputManager");
            Method getInstance = imClass.getMethod("getInstance");
            Object im = getInstance.invoke(null);
            System.out.println("IM_INSTANCE: " + im);

            for (Method m : imClass.getDeclaredMethods()) {
                if (m.getName().contains("injectInputEvent")) {
                    StringBuilder sb = new StringBuilder(m.getName() + "(");
                    for (Class<?> p : m.getParameterTypes()) {
                        sb.append(p.getSimpleName()).append(", ");
                    }
                    sb.append(")");
                    System.out.println("INPUT_METHOD: " + sb.toString());
                }
            }
        } catch (Throwable t) {
            t.printStackTrace();
        }
    }
}
