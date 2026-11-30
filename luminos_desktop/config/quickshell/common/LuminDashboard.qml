// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// macOS Dashboard-style app grid. It is intentionally a simple widget board:
// one page, one grid, no compositor-specific behaviour.
import QtQuick
import qs.common as LM

Item {
    id: root

    Column {
        anchors {
            fill: parent
            margins: LM.Metrics.spaceLg
        }
        spacing: LM.Metrics.spaceMd

        Item {
            width: parent.width
            height: 40

            Column {
                anchors {
                    left: parent.left
                    verticalCenter: parent.verticalCenter
                }
                spacing: 2

                Text {
                    text: "Dashboard"
                    color: LM.Palette.foreground
                    font {
                        pixelSize: 20
                        bold: true
                    }
                }
                Text {
                    text: "All your apps, one grid"
                    color: LM.Palette.foreground
                    opacity: 0.55
                    font.pixelSize: 11
                }
            }

            Rectangle {
                anchors {
                    right: parent.right
                    verticalCenter: parent.verticalCenter
                }
                width: 34
                height: 34
                radius: 17
                color: closeMouse.containsMouse
                    ? LM.Palette.controlHover : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: "×"
                    color: LM.Palette.foreground
                    font.pixelSize: 20
                }

                MouseArea {
                    id: closeMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: LM.LuminDockState.close()
                }
            }
        }

        Rectangle {
            width: parent.width
            height: 1
            color: LM.Palette.pillBorder
        }

        Grid {
            width: parent.width
            columns: 3
            rows: 3
            spacing: LM.Metrics.spaceMd

            Repeater {
                model: LM.LuminDockApps.dashboardApps

                Rectangle {
                    width: (parent.width - parent.spacing * 2) / 3
                    height: 132
                    radius: LM.Metrics.radius
                    color: tileMouse.containsMouse
                        ? LM.Palette.controlHover : LM.Palette.pillTint
                    border {
                        width: 1
                        color: LM.Palette.pillBorder
                    }
                    scale: tileMouse.containsMouse ? 1.03 : 1

                    Behavior on scale {
                        NumberAnimation { duration: LM.Metrics.animationMs }
                    }

                    Column {
                        anchors.centerIn: parent
                        spacing: LM.Metrics.spaceSm

                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 52
                            height: 52
                            radius: 16
                            color: LM.Environment.glass
                                ? "#1fffffff" : "#ffffff"
                            border {
                                width: 1
                                color: LM.Palette.pillBorder
                            }

                            LM.DockIcon {
                                anchors.centerIn: parent
                                kind: modelData.icon
                                size: 30
                            }
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: modelData.label
                            color: LM.Palette.foreground
                            font {
                                pixelSize: 12
                                bold: true
                            }
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: modelData.detail
                            color: LM.Palette.foreground
                            opacity: 0.5
                            font.pixelSize: 10
                        }
                    }

                    MouseArea {
                        id: tileMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: LM.LuminDockState.close()
                    }
                }
            }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 6

            Repeater {
                model: 3
                Rectangle {
                    width: index === 0 ? 16 : 6
                    height: 6
                    radius: 3
                    color: LM.Palette.accent
                    opacity: index === 0 ? 0.9 : 0.35
                }
            }
        }
    }
}
