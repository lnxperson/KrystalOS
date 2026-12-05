// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Normal Mode Krystal Settings: a KWin-managed toplevel with native
// decorations and backdrop blur behind the whole settings surface.
import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.common as KM

KM.DecoratedWindow {
    id: root

    property var modelData
    screen: modelData
    appId: "settings"
    startsClosed: true

    title: "Krystal Settings"
    minimumSize: Qt.size(760, 520)
    implicitWidth: 1000
    implicitHeight: 680

    BackgroundEffect.blurRegion: KM.Palette.glass ? blurRegion : null

    Region {
        id: blurRegion
        item: content
        radius: 16
    }

    KM.KrystalSettingsContent {
        id: content
        anchors.fill: parent
    }
}
