// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Normal Mode Lumin Viewer: a KWin-managed toplevel with native decorations and
// KWin-driven move/resize/animation. Its whole surface takes part in backdrop
// blur, like Lumin Terminal and Lumin Files.
import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.common as LM

LM.DecoratedWindow {
    id: root

    property var modelData
    property int sessionId: model.sessionId
    property string filePath: model.path
    property string viewerKind: model.kind

    screen: model.screen || (Quickshell.screens.length ? Quickshell.screens[0] : null)
    appId: "viewer"

    function name() {
        const trimmed = String(root.filePath || "").replace(/\/+$/, "");
        return trimmed.split("/").pop() || trimmed || "Lumin Viewer";
    }

    title: "Lumin Viewer — " + root.name()
    minimumSize: Qt.size(420, 280)
    implicitWidth: root.viewerKind === "video" ? 880 : 760
    implicitHeight: root.viewerKind === "text" ? 520 : 480

    readonly property alias viewerItem: content.viewerItem
    readonly property alias surfaceItem: content.surfaceItem

    BackgroundEffect.blurRegion: Region {
        item: root.viewerItem
        radius: root.viewerItem.radius
    }

    LM.LuminViewerContent {
        id: content
        anchors.fill: parent
        window: root
        filePath: root.filePath
        kind: root.viewerKind
    }

    // Give KWin a moment to run its close animation before the session row is
    // removed and this toplevel is destroyed.
    Timer {
        id: closeTimer
        interval: LM.Metrics.animationMs
        onTriggered: LM.Viewer.close(root.sessionId)
    }

    onIsClosedChanged: {
        if (root.isClosed) closeTimer.start();
    }
}
