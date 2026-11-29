// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Titlebar overlay for a non-OpenFlow window. It tracks the compositor's
// window geometry and sits just above the window. The window's own decoration
// is disabled by the compositor adapter, so there is exactly one titlebar.
import Quickshell
import QtQuick
import qs.common as OF

PanelWindow {
    id: root

    property string windowId: ""
    property string windowTitle: ""
    property string windowAppId: ""
    property int windowX: 0
    property int windowY: 0
    property int windowWidth: 0
    property int windowHeight: 0
    property bool windowMaximized: false
    property bool windowMinimized: false
    property bool windowFullscreen: false
    property bool windowActive: false
    property string windowKind: "kwin"

    readonly property int barHeight: 36
    readonly property var targetScreen: {
        const screens = Quickshell.screens;
        if (!screens || screens.length === 0) return null;

        const px = windowX + windowWidth / 2;
        const py = windowY + Math.min(barHeight, windowHeight) / 2;
        for (let i = 0; i < screens.length; i++) {
            const s = screens[i];
            if (px >= s.x && px < s.x + s.width
                    && py >= s.y && py < s.y + s.height) {
                return s;
            }
        }
        return screens[0];
    }

    screen: targetScreen
    aboveWindows: true
    exclusionMode: ExclusionMode.Ignore
    surfaceFormat.opaque: false
    color: "transparent"

    anchors {
        top: true
        left: true
    }
    margins {
        top: Math.max(0, windowY - barHeight
            - (targetScreen ? targetScreen.y : 0))
        left: windowX - (targetScreen ? targetScreen.x : 0)
    }

    implicitWidth: Math.max(0, Math.min(
        windowWidth,
        (targetScreen ? targetScreen.width : windowWidth) - margins.left
    ))
    implicitHeight: barHeight

    visible: windowWidth > 0 && windowHeight > 0
        && !windowMinimized && !windowFullscreen

    // Exposed so the Normal Mode subclass can blur the bar itself.
    readonly property alias barItem: bar.barItem

    Component.onCompleted: {
        console.log(`[OpenFlow] titlebar created for ${windowAppId || "window"}`);
    }

    property real pressX: 0
    property real pressY: 0
    property bool dragging: false

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        cursorShape: Qt.OpenHandCursor

        onPressed: mouse => {
            root.pressX = mouse.x;
            root.pressY = mouse.y;
            root.dragging = false;
            OF.WindowModel.activate(root.windowId);
        }

        onPositionChanged: mouse => {
            if (!pressed) return;
            if (!root.dragging
                    && (Math.abs(mouse.x - root.pressX) > 4
                        || Math.abs(mouse.y - root.pressY) > 4)) {
                root.dragging = true;
                OF.WindowModel.beginMove(root.windowId);
            }
        }

        onDoubleClicked: OF.WindowModel.toggleMaximize(root.windowId)
        onClicked: OF.WindowModel.activate(root.windowId)
    }

    TitleBar {
        id: bar
        anchors.fill: parent
        title: root.windowTitle || root.windowAppId || "Window"
        maximized: root.windowMaximized
        controlsPill: true
        showBackground: true
        opacity: root.windowActive ? 1 : 0.82

        onCloseRequested: OF.WindowModel.closeWindow(root.windowId)
        onMinimizeRequested: OF.WindowModel.minimizeWindow(root.windowId)
        onMaximizeRequested: OF.WindowModel.toggleMaximize(root.windowId)
    }
}
