// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Shared colours. Glass-specific values are only enabled in Normal Mode;
// Light Mode intentionally uses flat, opaque colours.
pragma Singleton

import Quickshell
import QtQuick

Singleton {
    readonly property bool glass: Quickshell.env("OPENFLOW_MODE") !== "light"

    readonly property color accent: "#6ea8fe"

    readonly property color background: glass ? "#10151c" : "#f7f7f8"
    readonly property color foreground: glass ? "#e6edf3" : "#1f2328"
    readonly property color surface: glass ? "#1b222c" : "#ffffff"
    readonly property color glassTint: glass ? "#08ffffff" : "#00000000"
    readonly property color border: glass ? "#40ffffff" : "#d0d7de"
}
