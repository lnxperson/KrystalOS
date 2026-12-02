// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Light Mode Lumin Viewer. Sway has no backdrop-blur protocol, so this uses the
// flat movable window base while sharing all viewer behaviour and UI.
import Quickshell
import QtQuick
import qs.common as LM

LM.MovableWindow {
    id: root

    property var modelData
    property int sessionId: model.sessionId
    property string filePath: model.path
    property string viewerKind: model.kind

    screen: model.screen || (Quickshell.screens.length ? Quickshell.screens[0] : null)
    appId: "viewer"

    freeX: LM.Metrics.spaceLg * (root.viewerKind === "video" ? 9 : 7)
    freeY: LM.Metrics.spaceLg * 4
    freeWidth: root.viewerKind === "video" ? 880 : 760
    freeHeight: root.viewerKind === "text" ? 520 : 480
    collapsedHeight: LM.Metrics.barHeight
    minimumWidth: 420
    minimumHeight: 280

    readonly property alias viewerItem: content.viewerItem

    LM.LuminViewerContent {
        id: content
        anchors.fill: parent
        window: root
        filePath: root.filePath
        kind: root.viewerKind
    }

    Timer {
        id: closeTimer
        interval: LM.Metrics.animationMs
        onTriggered: LM.Viewer.close(root.sessionId)
    }

    onIsClosedChanged: {
        if (root.isClosed) closeTimer.start();
    }
}
