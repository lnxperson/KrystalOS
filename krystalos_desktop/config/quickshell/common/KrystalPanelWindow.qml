// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Top panel surface. It spans the first screen and stays above ordinary
// windows; the calendar and quick-action popups are separate windows.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.common as KM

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
    }

    implicitHeight: KM.KrystalDockSettings.panelHeight

    readonly property alias panelItem: panel

    KM.KrystalPanel {
        id: panel
        anchors.fill: parent
    }

    BackgroundEffect.blurRegion: KM.Environment.glass
        ? panelBlur : null

    Region {
        id: panelBlur
        item: panel
        radius: 0
    }
}
