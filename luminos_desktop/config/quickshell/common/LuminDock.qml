// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Shared LuminOS dock content. A window base only supplies the layer-shell
// surface; all layout, state and visuals live here so Light and Normal modes
// stay identical and the future Settings app has one place to reconfigure.
import QtQuick
import qs.common as LM

Item {
    id: root

    readonly property alias dockItem: dockFrame
    readonly property bool vertical: LM.LuminDockSettings.edge === "left"
        || LM.LuminDockSettings.edge === "right"

    visible: LM.LuminDockSettings.enabled

    Rectangle {
        id: dockFrame
        readonly property real padding: LM.Metrics.spaceSm

        width: root.vertical ? LM.LuminDockSettings.height
            : row.implicitWidth + padding * 2
        height: root.vertical ? row.implicitHeight + padding * 2
            : LM.LuminDockSettings.height
        radius: width < height ? width / 2 : height / 2
        color: LM.Environment.glass ? LM.Palette.glassTint : LM.Palette.pillTint
        border {
            width: 1
            color: LM.Palette.pillBorder
        }

        states: [
            State {
                name: "bottom"
                when: LM.LuminDockSettings.edge === "bottom"
                AnchorChanges {
                    target: dockFrame
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter: undefined
                    anchors.left: undefined
                    anchors.right: undefined
                    anchors.top: undefined
                    anchors.bottom: parent.bottom
                }
                PropertyChanges {
                    target: dockFrame
                    anchors.bottomMargin: LM.LuminDockSettings.edgeMargin
                }
            },
            State {
                name: "top"
                when: LM.LuminDockSettings.edge === "top"
                AnchorChanges {
                    target: dockFrame
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter: undefined
                    anchors.left: undefined
                    anchors.right: undefined
                    anchors.top: parent.top
                    anchors.bottom: undefined
                }
                PropertyChanges {
                    target: dockFrame
                    anchors.topMargin: LM.LuminDockSettings.edgeMargin
                }
            },
            State {
                name: "left"
                when: LM.LuminDockSettings.edge === "left"
                AnchorChanges {
                    target: dockFrame
                    anchors.horizontalCenter: undefined
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.right: undefined
                    anchors.top: undefined
                    anchors.bottom: undefined
                }
                PropertyChanges {
                    target: dockFrame
                    anchors.leftMargin: LM.LuminDockSettings.edgeMargin
                }
            },
            State {
                name: "right"
                when: LM.LuminDockSettings.edge === "right"
                AnchorChanges {
                    target: dockFrame
                    anchors.horizontalCenter: undefined
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: undefined
                    anchors.right: parent.right
                    anchors.top: undefined
                    anchors.bottom: undefined
                }
                PropertyChanges {
                    target: dockFrame
                    anchors.rightMargin: LM.LuminDockSettings.edgeMargin
                }
            }
        ]

        Grid {
            id: row
            anchors.centerIn: parent
            columns: root.vertical ? 1 : LM.LuminDockApps.dockEntries.length
            rows: root.vertical ? LM.LuminDockApps.dockEntries.length : 1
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
