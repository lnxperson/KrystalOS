// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Normal Mode base for LuminOS apps that should behave like ordinary desktop
// windows. A FloatingWindow is an xdg-toplevel, so KWin owns decorations,
// dragging, resizing, stacking and animations. Layer-shell is still used for
// the wallpaper and Light Mode's overlay titlebars.
import Quickshell
import QtQuick
import qs.common as LM

FloatingWindow {
    id: root

    // Quickshell's QsWindow already emits a `closed` signal, so the app state
    // uses a separate name. Content components work with either base through
    // these small compatibility properties.
    property bool isClosed: false
    property bool nativeDecorations: true
    property bool collapsed: root.minimized
    property real windowScale: 1
    property real windowOpacity: 1

    visible: true
    color: "transparent"
    surfaceFormat.opaque: false

    function requestClose() {
        root.isClosed = true;
        root.visible = false;
    }

    function beginMove() {
        root.startSystemMove();
    }

    function beginResize(edges) {
        root.startSystemResize(edges);
    }

    function toggleMaximize() {
        root.maximized = !root.maximized;
    }

    function toggleMinimize() {
        root.minimized = !root.minimized;
    }

    onClosed: root.isClosed = true
}
