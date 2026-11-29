// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Full-screen background layer. It sits below normal windows so the hello
// card can be tested against real artwork — the point of the liquid glass
// check — without adding a compositor-specific wallpaper helper.
import Quickshell
import QtQml
import QtQuick
import qs.common as OF

PanelWindow {
    id: root
    // Variants assigns modelData after construction; see HelloCardWindow.
    property var modelData
    screen: modelData

    aboveWindows: false
    exclusionMode: ExclusionMode.Ignore

    anchors {
        left: true
        right: true
        top: true
        bottom: true
    }

    color: OF.Palette.background

    Image {
        anchors.fill: parent
        source: Quickshell.shellPath("../wallpapers/default.jpg")
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
    }

    Component.onCompleted: {
        console.log('[OpenFlow] wallpaper created');
    }
}
