// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// The two KrystalOS dock pills as one centered group. The controls pill holds
// Start, Search and Dashboard; the application pill holds pins and running
// applications. They share a gap but are separate layer-shell surfaces.
import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.common as KM

Scope {
    id: root

    property var modelData
    property bool glass: KM.Palette.glass
    property bool revealed: !KM.KrystalDockSettings.smartHide

    readonly property string edge: KM.KrystalDockSettings.edge
    readonly property bool smartHide: KM.KrystalDockSettings.smartHide
    readonly property bool edgePointer: {
        if (!root.modelData)
            return false;
        const lx = KM.WindowModel.cursorX - root.modelData.x;
        const ly = KM.WindowModel.cursorY - root.modelData.y;
        const inside = lx >= 0 && lx <= root.modelData.width
            && ly >= 0 && ly <= root.modelData.height;
        if (!inside)
            return false;
        if (root.edge === "bottom")
            return ly >= root.modelData.height - 8;
        if (root.edge === "top")
            return ly <= 8;
        if (root.edge === "left")
            return lx <= 8;
        return lx >= root.modelData.width - 8;
    }
    readonly property bool pointerInside: controlsPanel.hovered
        || appsPanel.hovered || triggerHover.containsMouse || root.edgePointer
    readonly property bool vertical: edge === "left" || edge === "right"
    readonly property real gap: KM.Metrics.spaceMd
    readonly property real controlsSpan: root.vertical
        ? controlsPanel.implicitHeight : controlsPanel.implicitWidth
    readonly property real appsSpan: root.vertical
        ? appsPanel.implicitHeight : appsPanel.implicitWidth
    readonly property real totalSpan: controlsSpan
        + (appsSpan > 0 ? gap + appsSpan : 0)
    readonly property real screenSpan: root.vertical
        ? (root.modelData ? root.modelData.height : 0)
        : (root.modelData ? root.modelData.width : 0)
    readonly property real groupStart: screenSpan > totalSpan
        ? Math.round((screenSpan - totalSpan) / 2) : 0

    onPointerInsideChanged: {
        if (root.pointerInside) {
            root.revealed = true;
            hideTimer.stop();
        } else if (root.smartHide) {
            hideTimer.restart();
        }
    }
    onSmartHideChanged: {
        root.revealed = !root.smartHide;
        if (root.smartHide)
            hideTimer.stop();
    }
    Component.onCompleted: root.revealed = !root.smartHide

    Timer {
        id: hideTimer
        interval: 350
        repeat: false
        onTriggered: {
            if (!root.pointerInside)
                root.revealed = false;
        }
    }

    // A thin edge strip brings the dock back. It only exists while smart hide
    // is enabled; the dock itself is moved completely off-screen when hidden.
    PanelWindow {
        id: trigger
        screen: root.modelData
        visible: root.smartHide && KM.KrystalDockSettings.enabled
        color: "transparent"
        aboveWindows: true
        exclusionMode: ExclusionMode.Ignore
        focusable: false

        anchors.left: root.edge === "bottom" || root.edge === "top"
            || root.edge === "left"
        anchors.right: root.edge === "right"
        anchors.top: root.edge === "top" || root.edge === "left"
            || root.edge === "right"
        anchors.bottom: root.edge === "bottom"

        implicitWidth: root.vertical ? 10 : (root.modelData ? root.modelData.width : 0)
        implicitHeight: root.vertical ? (root.modelData ? root.modelData.height : 0) : 10

        MouseArea {
            id: triggerHover
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.NoButton
        }
    }

    KrystalDockWindow {
        id: controlsPanel
        modelData: root.modelData
        section: "controls"
        glass: root.glass
        groupStart: root.groupStart
        revealed: root.revealed
    }

    KrystalDockWindow {
        id: appsPanel
        modelData: root.modelData
        section: "applications"
        glass: root.glass
        groupStart: root.groupStart + controlsSpan
            + (appsSpan > 0 ? gap : 0)
        revealed: root.revealed
    }
}
