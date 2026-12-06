// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// User-facing dark/light appearance mode and the global transparency switch.
// Compositor Glass is separate: transparency effects only exist when the
// compositor supports them *and* the user has transparency enabled.
pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    property string mode: "dark"          // dark | light
    property bool transparency: true
    property color accent: "#7cc7f5"

    readonly property bool light: root.mode === "light"
    // A single user accent, adjusted for contrast when the surface is light.
    readonly property color accentActive: root.light
        ? Qt.darker(root.accent, 1.55) : root.accent
    readonly property bool compositorGlass:
        Quickshell.env("KRYSTALOS_MODE") !== "light"
    readonly property bool glass: root.compositorGlass && root.transparency

    // Opaque theme palette. Glass variants below layer translucency on top.
    readonly property color background: root.light ? "#f5f6f8" : "#10151c"
    readonly property color foreground: root.light ? "#1f2328" : "#e6edf3"
    readonly property color surface: root.light ? "#ffffff" : "#1b222c"
    readonly property color border: root.glass
        ? (root.light ? "#33000000" : "#26ffffff")
        : (root.light ? "#d0d7de" : "#3a4554")

    readonly property color glassTint: root.glass
        ? (root.light ? "#80ffffff" : "#00ffffff")
        : root.surface
    readonly property color titleBarTint: root.glass
        ? (root.light ? "#ccffffff" : "#14ffffff")
        : root.surface
    readonly property color titleBarBorder: root.glass
        ? (root.light ? "#33000000" : "#2bffffff")
        : root.border
    readonly property color pillTint: root.glass
        ? (root.light ? "#ccffffff" : "#1fffffff")
        : (root.light ? "#eceff3" : "#181f29")
    readonly property color pillBorder: root.glass
        ? (root.light ? "#33000000" : "#33ffffff")
        : root.border
    readonly property color controlHover: root.glass
        ? (root.light ? "#14000000" : "#29ffffff")
        : (root.light ? "#e7ebf0" : "#252d39")
    readonly property color controlPressed: root.glass
        ? (root.light ? "#22000000" : "#3dffffff")
        : (root.light ? "#d9dee5" : "#303947")
    readonly property color tooltipBackground: root.glass
        ? (root.light ? "#e6ffffff" : "#e61b222c")
        : (root.light ? "#ffffff" : "#1b222c")
    readonly property color tooltipText: root.light ? "#1f2328" : "#e6edf3"
}
