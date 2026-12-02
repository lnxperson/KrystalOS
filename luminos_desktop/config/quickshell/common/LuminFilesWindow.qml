// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Light Mode Lumin Files. The browser lives in the shared content component;
// this shell only supplies sway's layer-shell geometry titlebar.
import Quickshell
import QtQml
import QtQuick
import qs.common as LM

LM.MovableWindow {
    id: root

    // Variants assigns modelData after creating the delegate.
    property var modelData
    screen: modelData
    appId: "files"
    startsClosed: true

    readonly property alias surfaceItem: content.surfaceItem

    freeX: LM.Metrics.spaceLg * 3
    freeY: LM.Metrics.spaceLg * 13
    freeWidth: 720
    freeHeight: 460
    collapsedHeight: LM.Metrics.barHeight
    minimumWidth: 560
    minimumHeight: 260

    LM.LuminFilesContent {
        id: content
        anchors.fill: parent
        window: root
    }
}
