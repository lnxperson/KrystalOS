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
    // The bottom of the bar overlaps the window so its rounded top corners
    // are hidden and the two surfaces look like a single attached window.
    readonly property int overlap: 6

    // While dragging we follow the pointer directly. Compositor snapshots can
    // arrive a frame or two late; using them for the overlay made the bar lag
    // behind the window and move in visible steps.
    property bool followPointer: false
    property int dragBaseX: 0
    property int dragBaseY: 0
    property real dragOffsetX: 0
    property real dragOffsetY: 0
    property real pressGlobalX: 0
    property real pressGlobalY: 0
    property bool dragging: false
    property int settleTries: 0

    readonly property int effectiveX: followPointer
        ? dragBaseX + Math.round(dragOffsetX) : windowX
    readonly property int effectiveY: followPointer
        ? dragBaseY + Math.round(dragOffsetY) : windowY

    readonly property var targetScreen: {
        const screens = Quickshell.screens;
        if (!screens || screens.length === 0) return null;

        const px = effectiveX + windowWidth / 2;
        const py = effectiveY + Math.min(barHeight, windowHeight) / 2;
        for (let i = 0; i < screens.length; i++) {
            const s = screens[i];
            if (px >= s.x && px < s.x + s.width
                    && py >= s.y && py < s.y + s.height) {
                return s;
            }
        }
        return screens[0];
    }

    // A Wayland client can briefly see a 0x0 placeholder screen when the
    // compositor is reacquiring its DRM output after a VT switch. Falling back
    // to the window's own geometry keeps the bar visible instead of collapsing
    // it to zero width while the real screen comes back.
    readonly property int screenX: targetScreen ? targetScreen.x : 0
    readonly property int screenY: targetScreen ? targetScreen.y : 0
    readonly property int screenWidth: targetScreen && targetScreen.width > 0
        ? targetScreen.width : effectiveX + windowWidth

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
        top: Math.max(0, effectiveY - barHeight + overlap - screenY)
        left: effectiveX - screenX
    }

    implicitWidth: Math.max(0, Math.min(
        windowWidth,
        screenWidth - margins.left
    ))
    implicitHeight: barHeight

    visible: windowWidth > 0 && windowHeight > 0
        && !windowMinimized && !windowFullscreen

    // Exposed so the Normal Mode subclass can blur the bar itself.
    readonly property alias barItem: bar.barItem

    Component.onCompleted: {
        console.log(`[OpenFlow] titlebar created for ${windowAppId || "window"}`);
    }

    // Hand the bar back to compositor-driven positioning once the reported
    // window geometry catches up with where the pointer put it.
    Timer {
        id: settleTimer
        interval: 50
        repeat: true
        onTriggered: {
            root.settleTries++;
            const expectedX = root.dragBaseX + Math.round(root.dragOffsetX);
            const expectedY = root.dragBaseY + Math.round(root.dragOffsetY);
            if ((Math.abs(root.windowX - expectedX) <= 2
                    && Math.abs(root.windowY - expectedY) <= 2)
                    || root.settleTries > 12) {
                root.followPointer = false;
                stop();
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        cursorShape: root.dragging ? Qt.ClosedHandCursor : Qt.OpenHandCursor

        onPressed: mouse => {
            root.dragBaseX = root.windowX;
            root.dragBaseY = root.windowY;
            const global = mapToGlobal(mouse.x, mouse.y);
            root.pressGlobalX = global.x;
            root.pressGlobalY = global.y;
            root.dragOffsetX = 0;
            root.dragOffsetY = 0;
            root.dragging = false;
            root.followPointer = true;
            root.settleTries = 0;
            settleTimer.stop();
            OF.WindowModel.activate(root.windowId);
        }

        onPositionChanged: mouse => {
            if (!pressed || !root.followPointer) return;
            const global = mapToGlobal(mouse.x, mouse.y);
            root.dragOffsetX = global.x - root.pressGlobalX;
            root.dragOffsetY = global.y - root.pressGlobalY;
            if (!root.dragging
                    && (Math.abs(root.dragOffsetX) > 4
                        || Math.abs(root.dragOffsetY) > 4)) {
                root.dragging = true;
                OF.WindowModel.beginMove(root.windowId);
            }
        }

        onReleased: {
            if (root.dragging) settleTimer.restart();
        }

        onDoubleClicked: {
            if (!root.dragging) OF.WindowModel.toggleMaximize(root.windowId)
        }
        onClicked: {
            if (!root.dragging) OF.WindowModel.activate(root.windowId)
        }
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
