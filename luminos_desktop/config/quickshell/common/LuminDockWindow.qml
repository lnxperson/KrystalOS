// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Layer-shell window for the LuminOS dock. The surface is exactly the size of
// the pill, so pointer events outside it still reach normal windows. Placement
// lives here; the shared LuminDock component only paints the pill.
//
// PanelWindow supports edge anchors only, so bottom/top centering is done with
// a left margin computed from the screen width.
import Quickshell
import QtQuick
import qs.common as LM

PanelWindow {
    id: root

    property var modelData
    screen: modelData

    aboveWindows: true
    exclusionMode: ExclusionMode.Ignore
    focusable: false
    surfaceFormat.opaque: false
    color: "transparent"

    readonly property string edge: LM.LuminDockSettings.edge
    readonly property bool vertical: edge === "left" || edge === "right"
    readonly property bool horizontalEdge: edge === "bottom" || edge === "top"
    readonly property alias dockItem: dock.dockItem

    implicitWidth: root.vertical
        ? LM.LuminDockSettings.height : dock.contentWidth
    implicitHeight: root.vertical
        ? dock.contentHeight : LM.LuminDockSettings.height

    readonly property real centeredLeft: screen && screen.width > implicitWidth
        ? (screen.width - implicitWidth) / 2 : 0
    readonly property real centeredTop: screen && screen.height > implicitHeight
        ? (screen.height - implicitHeight) / 2 : 0

    anchors.left: horizontalEdge || edge === "left"
    anchors.right: edge === "right"
    anchors.top: edge === "top" || vertical
    anchors.bottom: edge === "bottom"

    margins.left: horizontalEdge ? centeredLeft
        : edge === "left" ? LM.LuminDockSettings.edgeMargin : 0
    margins.right: edge === "right" ? LM.LuminDockSettings.edgeMargin : 0
    margins.top: edge === "top" ? LM.LuminDockSettings.edgeMargin
        : vertical ? centeredTop : 0
    margins.bottom: edge === "bottom" ? LM.LuminDockSettings.edgeMargin : 0

    LM.LuminDock {
        id: dock
        anchors.fill: parent
    }
}
