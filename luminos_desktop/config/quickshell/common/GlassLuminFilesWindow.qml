// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Normal Mode Lumin Files: a KWin-managed toplevel with native decorations and
// KWin-driven move/resize/animation. The whole browsing surface keeps its
// backdrop blur; the file list is a separate glass pill inside that surface.
import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.common as LM

LM.DecoratedWindow {
    id: root

    property var modelData
    screen: modelData
    appId: "files"
    startsClosed: true

    title: "Lumin Files"
    minimumSize: Qt.size(560, 260)
    implicitWidth: 720
    implicitHeight: 460

    readonly property alias surfaceItem: content.surfaceItem

    BackgroundEffect.blurRegion: Region {
        item: root.surfaceItem
        radius: root.surfaceItem.radius
    }

    LM.LuminFilesContent {
        id: content
        anchors.fill: parent
        window: root
    }
}
