// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Normal Mode Lumin Calculator: a KWin-managed toplevel with native decorations
// and KWin-driven move/resize/animation. The whole surface joins the backdrop
// blur, matching Lumin Terminal, Lumin Files and Lumin Viewer.
import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.common as LM

LM.DecoratedWindow {
    id: root

    property var modelData
    screen: modelData
    appId: "calculator"
    startsClosed: true

    title: "Lumin Calculator"
    minimumSize: Qt.size(300, 340)
    implicitWidth: 360
    implicitHeight: 460

    readonly property alias calculatorItem: content.calculatorItem

    BackgroundEffect.blurRegion: Region {
        item: root.calculatorItem
        radius: root.calculatorItem.radius
    }

    LM.LuminCalculatorContent {
        id: content
        anchors.fill: parent
        window: root
    }
}
