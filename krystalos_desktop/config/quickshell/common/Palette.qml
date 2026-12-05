// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Shared colours. Glass-specific values are only enabled in Normal Mode;
// Light Mode intentionally uses flat, opaque colours.
pragma Singleton

import Quickshell
import QtQuick

Singleton {
    readonly property bool glass: Quickshell.env("KRYSTALOS_MODE") !== "light"

    readonly property color accent: "#6ea8fe"

    readonly property color background: glass ? "#10151c" : "#f7f7f8"
    readonly property color foreground: glass ? "#e6edf3" : "#1f2328"
    readonly property color surface: glass ? "#1b222c" : "#ffffff"
    readonly property color glassTint: glass ? "#00ffffff" : "#00000000"
    readonly property color border: glass ? "#26ffffff" : "#d0d7de"

    // Foreign-window chrome. The card itself is intentionally invisible glass,
    // but a titlebar needs a little tint so its text stays readable.
    readonly property color titleBarTint: glass ? "#14ffffff" : "#ffffff"
    readonly property color titleBarBorder: glass ? "#2bffffff" : "#d0d7de"
    readonly property color pillTint: glass ? "#1fffffff" : "#f0f1f3"
    readonly property color pillBorder: glass ? "#33ffffff" : "#d0d7de"

    readonly property color controlHover: glass ? "#29ffffff" : "#14000000"
    readonly property color controlPressed: glass ? "#3dffffff" : "#22000000"
    readonly property color dangerHover: "#d94a42"
}
