// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Full-screen transparent layer-shell used by dock-owned overlays. The scrim
// catches outside clicks and Escape, while the inner panel keeps its own
// rounded blur region in Normal Mode.
import QtQuick
import Quickshell
import qs.common as LM

PanelWindow {
    id: root

    property var modelData
    screen: modelData

    property bool open: false
    property int panelWidth: 680
    property int panelHeight: 580
    property bool panelCenteredVertically: false
    property real panelBottomMargin: LM.LuminDockSettings.edgeMargin
        + LM.LuminDockSettings.height + LM.Metrics.spaceSm

    readonly property alias panelItem: panel
    readonly property alias contentItem: slot
    default property alias contentData: slot.data

    signal closeRequested()

    visible: root.open
    aboveWindows: true
    exclusionMode: ExclusionMode.Ignore
    focusable: true
    surfaceFormat.opaque: false
    color: "transparent"

    anchors {
        left: true
        right: true
        top: true
        bottom: true
    }

    onOpenChanged: {
        if (root.open) keySink.forceActiveFocus();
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
        anchors.fill: parent
        color: LM.Environment.glass ? "#990b0f14" : "#77000000"

        MouseArea {
            anchors.fill: parent
            onClicked: root.closeRequested()
        }
    }

    Rectangle {
        id: panel
        width: Math.min(root.panelWidth, parent.width - LM.Metrics.spaceLg * 2)
        height: Math.min(root.panelHeight, parent.height - LM.Metrics.spaceLg * 2)
        radius: 18
        color: LM.Environment.glass ? LM.Palette.glassTint : LM.Palette.surface
        border {
            width: 1
            color: LM.Palette.pillBorder
        }

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: root.panelCenteredVertically
            ? parent.verticalCenter : undefined
        anchors.bottom: root.panelCenteredVertically
            ? undefined : parent.bottom
        anchors.bottomMargin: root.panelCenteredVertically
            ? 0 : root.panelBottomMargin

        Item {
            id: slot
            anchors.fill: parent
        }
    }
}
