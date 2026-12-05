// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// The two KrystalOS dock pills as one centered group. The controls pill holds
// Start, Search and Dashboard; the application pill holds pins and running
// applications. They share a gap but are separate layer-shell surfaces.
import Quickshell
import QtQuick
import qs.common as KM

Scope {
    id: root

    property var modelData
    property bool glass: KM.Environment.glass

    readonly property string edge: KM.KrystalDockSettings.edge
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

    KrystalDockWindow {
        id: controlsPanel
        modelData: root.modelData
        section: "controls"
        glass: root.glass
        groupStart: root.groupStart
    }

    KrystalDockWindow {
        id: appsPanel
        modelData: root.modelData
        section: "applications"
        glass: root.glass
        groupStart: root.groupStart + controlsSpan
            + (appsSpan > 0 ? gap : 0)
    }
}
