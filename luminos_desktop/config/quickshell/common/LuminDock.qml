// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Shared LuminOS dock content. The window base owns the layer-shell surface and
// its placement, so this component is only the visible pill. Keeping the
// surface no larger than the pill also stops it from swallowing input meant
// for ordinary windows.
import QtQuick
import qs.common as LM

Item {
    id: root

    readonly property alias dockItem: dockFrame
    readonly property real contentWidth: row.implicitWidth + dockFrame.padding * 2
    readonly property real contentHeight: row.implicitHeight + dockFrame.padding * 2

    visible: LM.LuminDockSettings.enabled

    Rectangle {
        id: dockFrame
        readonly property real padding: LM.Metrics.spaceSm
        readonly property bool vertical: LM.LuminDockSettings.edge === "left"
            || LM.LuminDockSettings.edge === "right"

        anchors.fill: parent
        radius: width < height ? width / 2 : height / 2
        color: LM.Environment.glass ? LM.Palette.glassTint : LM.Palette.pillTint
        border {
            width: 1
            color: LM.Palette.pillBorder
        }

        Grid {
            id: row
            anchors.centerIn: parent
            columns: dockFrame.vertical ? 1 : LM.LuminDockApps.dockEntries.length
            rows: dockFrame.vertical ? LM.LuminDockApps.dockEntries.length : 1
            spacing: LM.LuminDockSettings.spacing

            Repeater {
                model: LM.LuminDockApps.dockEntries

                Item {
                    id: cell
                    width: LM.LuminDockSettings.iconSize + LM.Metrics.spaceSm
                    height: LM.LuminDockSettings.iconSize + LM.Metrics.spaceSm

                    property bool active: LM.LuminDockState.menu === modelData.menu
                    property bool hovered: buttonMouse.containsMouse

                    Rectangle {
                        id: buttonSurface
                        anchors.centerIn: parent
                        width: LM.LuminDockSettings.iconSize
                        height: width
                        radius: width / 2
                        color: cell.active || cell.hovered
                            ? LM.Palette.accent : LM.Palette.controlHover
                        opacity: cell.active || cell.hovered ? 0.9 : 0.6
                        scale: cell.hovered ? LM.LuminDockSettings.hoverScale : 1

                        Behavior on scale {
                            NumberAnimation {
                                duration: LM.Metrics.animationMs
                                easing.type: Easing.OutBack
                            }
                        }

                        LM.DockIcon {
                            anchors.centerIn: parent
                            kind: modelData.icon
                            size: parent.width * 0.52
                            iconColor: cell.active || cell.hovered
                                ? LM.Palette.surface : LM.Palette.foreground
                        }
                    }

                    Rectangle {
                        anchors {
                            horizontalCenter: parent.horizontalCenter
                            bottom: parent.bottom
                            bottomMargin: 1
                        }
                        width: 4
                        height: 4
                        radius: 2
                        color: LM.Palette.accent
                        visible: cell.active
                    }

                    LM.DockTooltip {
                        anchors {
                            horizontalCenter: parent.horizontalCenter
                            bottom: parent.top
                            bottomMargin: LM.Metrics.spaceXs
                        }
                        text: modelData.label
                        shown: LM.LuminDockSettings.showTooltips && cell.hovered
                    }

                    MouseArea {
                        id: buttonMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: LM.LuminDockState.toggle(modelData.menu)
                    }
                }
            }
        }
    }

    Component.onCompleted: {
        console.log("[LuminOS] dock created — edge=" + LM.LuminDockSettings.edge);
    }
}
