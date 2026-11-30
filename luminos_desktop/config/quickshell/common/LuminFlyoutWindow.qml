// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Bottom-anchored flyout for Start and Search. Opening from closed slides up
// from the dock; closing to nothing slides back down. Switching directly
// between Start and Search slides content horizontally and animates the panel
// size, so the transition feels like moving within one launcher surface.
import QtQuick
import Quickshell
import qs.common as LM

PanelWindow {
    id: root

    property var modelData
    screen: modelData

    property bool open: false
    // start | search — used to decide horizontal switch direction.
    property string menuId: ""
    property int panelWidth: 680
    property int panelHeight: 600
    property real panelBottomMargin: LM.LuminDockSettings.edgeMargin
        + LM.LuminDockSettings.height + LM.Metrics.spaceSm

    readonly property alias panelItem: panel
    readonly property alias contentItem: slot
    default property alias contentData: slot.data

    signal closeRequested()

    property bool surfaceVisible: false
    property real hiddenY: panel.height + LM.Metrics.spaceLg
    property real panelX: 0
    property real panelY: hiddenY
    readonly property int slideDuration: LM.Metrics.animationMs * 2

    visible: root.surfaceVisible
    aboveWindows: true
    exclusionMode: ExclusionMode.Ignore
    focusable: true
    surfaceFormat.opaque: false
    color: "transparent"

    implicitWidth: screen && screen.width > 0
        ? Math.min(root.panelWidth, screen.width - LM.Metrics.spaceLg * 2)
        : root.panelWidth
    implicitHeight: screen && screen.height > 0
        ? Math.min(root.panelHeight, screen.height - root.panelBottomMargin
            - LM.Metrics.spaceLg)
        : root.panelHeight

    Behavior on implicitWidth {
        NumberAnimation {
            duration: root.slideDuration
            easing.type: Easing.OutCubic
        }
    }
    Behavior on implicitHeight {
        NumberAnimation {
            duration: root.slideDuration
            easing.type: Easing.OutCubic
        }
    }

    readonly property real leftMargin: screen && screen.width > implicitWidth
        ? (screen.width - implicitWidth) / 2 : 0

    anchors.left: true
    anchors.bottom: true
    margins.left: root.leftMargin
    margins.bottom: root.panelBottomMargin

    Behavior on margins.left {
        NumberAnimation {
            duration: root.slideDuration
            easing.type: Easing.OutCubic
        }
    }

    function menuOrder(name) {
        if (name === "start") return 0;
        if (name === "search") return 1;
        return -1;
    }

    function isFlyoutMenu(name) {
        return name === "start" || name === "search";
    }

    function horizontalSwitch() {
        return isFlyoutMenu(LM.LuminDockState.menu)
            && isFlyoutMenu(LM.LuminDockState.previousMenu)
            && LM.LuminDockState.menu !== LM.LuminDockState.previousMenu;
    }

    Behavior on panelX {
        NumberAnimation {
            duration: root.slideDuration
            easing.type: Easing.OutCubic
        }
    }
    Behavior on panelY {
        NumberAnimation {
            duration: root.slideDuration
            easing.type: Easing.OutCubic
        }
    }

    onOpenChanged: {
        if (root.open) {
            hideTimer.stop();
            const switching = root.horizontalSwitch();
            if (switching) {
                const from = root.menuOrder(LM.LuminDockState.previousMenu);
                const to = root.menuOrder(LM.LuminDockState.menu);
                const fromRight = to > from;
                panelY = 0;
                panelX = fromRight ? root.width * 0.18 : -root.width * 0.18;
                surfaceVisible = true;
                Qt.callLater(() => {
                    if (root.open) panelX = 0;
                });
            } else {
                panelX = 0;
                panelY = hiddenY;
                surfaceVisible = true;
                Qt.callLater(() => {
                    if (root.open) panelY = 0;
                });
            }
            keySink.forceActiveFocus();
        } else {
            const switching = root.horizontalSwitch();
            if (switching) {
                const from = root.menuOrder(LM.LuminDockState.previousMenu);
                const to = root.menuOrder(LM.LuminDockState.menu);
                const toRight = to > from;
                panelY = 0;
                panelX = toRight ? -root.width * 0.18 : root.width * 0.18;
            } else {
                panelX = 0;
                panelY = hiddenY;
            }
            hideTimer.start();
        }
    }

    Component.onCompleted: {
        if (root.open) {
            surfaceVisible = true;
            panelX = 0;
            panelY = 0;
            keySink.forceActiveFocus();
        }
    }

    Timer {
        id: hideTimer
        interval: root.slideDuration + 50
        onTriggered: {
            if (!root.open) {
                root.surfaceVisible = false;
                root.panelX = 0;
                root.panelY = root.hiddenY;
            }
        }
    }

    Item {
        id: keySink
        anchors.fill: parent
        focus: true
        Keys.enabled: true
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Escape) {
                event.accepted = true;
                root.closeRequested();
            }
        }
    }

    Rectangle {
        id: panel
        width: parent.width
        height: parent.height
        x: root.panelX
        y: root.panelY
        radius: 18
        color: LM.Environment.glass ? LM.Palette.glassTint : LM.Palette.surface
        border {
            width: 1
            color: LM.Palette.pillBorder
        }
        clip: true

        Item {
            id: slot
            anchors.fill: parent
        }
    }
}
