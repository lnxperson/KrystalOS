// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Layer-shell window for the LuminOS dock. The surface covers the screen so the
// dock can move to any edge later without recreating the window; only the inner
// pill is visible.
import Quickshell
import QtQuick
import qs.common as LM

PanelWindow {
    id: root

    property var modelData
    screen: modelData

    aboveWindows: true
    exclusionMode: ExclusionMode.Ignore
    focusable: false
    surfaceFormat.opaque: false
    color: "transparent"

    anchors {
        left: true
        right: true
        top: true
        bottom: true
    }

    readonly property alias dockItem: dock.dockItem

    LM.LuminDock {
        id: dock
        anchors.fill: parent
    }
}
