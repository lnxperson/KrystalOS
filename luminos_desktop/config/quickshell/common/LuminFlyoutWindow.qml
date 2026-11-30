// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Small bottom-anchored layer-shell window for menus that sit directly above
// the dock. Unlike LuminOverlayWindow it has no full-screen scrim, so it never
// dims the desktop or blocks windows outside the panel. The panel slides up
// from below the dock when opened and back down when closed.
import QtQuick
import Quickshell
import qs.common as LM

PanelWindow {
    id: root

    property var modelData
    screen: modelData

    property bool open: false
    property int panelWidth: 680
    property int panelHeight: 600
    property real panelBottomMargin: LM.LuminDockSettings.edgeMargin
        + LM.LuminDockSettings.height + LM.Metrics.spaceSm

    readonly property alias panelItem: panel
    readonly property alias contentItem: slot
    default property alias contentData: slot.data

    signal closeRequested()

    property bool surfaceVisible: false
    property real hiddenOffset: panel.height + LM.Metrics.spaceLg
    property real slideOffset: hiddenOffset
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

    readonly property real leftMargin: screen && screen.width > implicitWidth
        ? (screen.width - implicitWidth) / 2 : 0

    anchors.left: true
    anchors.bottom: true
    margins.left: root.leftMargin
    margins.bottom: root.panelBottomMargin

    Behavior on slideOffset {
        NumberAnimation {
            duration: root.slideDuration
            easing.type: Easing.OutCubic
        }
    }

    onOpenChanged: {
        if (root.open) {
            slideOffset = hiddenOffset;
            surfaceVisible = true;
            Qt.callLater(() => {
                if (root.open) slideOffset = 0;
            });
            keySink.forceActiveFocus();
        } else {
            slideOffset = hiddenOffset;
            hideTimer.start();
        }
    }

    Component.onCompleted: {
        if (root.open) {
            surfaceVisible = true;
            slideOffset = 0;
            keySink.forceActiveFocus();
        }
    }

    Timer {
        id: hideTimer
        interval: root.slideDuration + 50
        onTriggered: {
            if (!root.open) root.surfaceVisible = false;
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
        y: root.slideOffset
        radius: 18
        color: LM.Environment.glass ? LM.Palette.glassTint : LM.Palette.surface
        border {
            width: 1
            color: LM.Palette.pillBorder
        }

        Item {
            id: slot
            anchors.fill: parent
        }
    }
}
