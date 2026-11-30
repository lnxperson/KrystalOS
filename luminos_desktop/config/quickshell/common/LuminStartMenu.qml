// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Windows 11-style Start menu built from the shared LuminOS app model. It is a
// view only: opening Search or closing is delegated to LuminDockState.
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

        Rectangle {
            width: parent.width
            height: 44
            radius: 22
            color: LM.Environment.glass
                ? LM.Palette.pillTint : LM.Palette.surface
            border {
                width: 1
                color: LM.Palette.pillBorder
            }

            LM.DockIcon {
                anchors {
                    left: parent.left
                    leftMargin: LM.Metrics.spaceMd
                    verticalCenter: parent.verticalCenter
                }
                kind: "search"
                size: 20
                iconColor: LM.Palette.foreground
            }

            Text {
                anchors {
                    left: parent.left
                    leftMargin: LM.Metrics.spaceLg * 3
                    right: parent.right
                    rightMargin: LM.Metrics.spaceMd
                    verticalCenter: parent.verticalCenter
                }
                text: "Search for apps, settings, and documents"
                color: LM.Palette.foreground
                opacity: 0.62
                elide: Text.ElideRight
                font.pixelSize: 13
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: LM.LuminDockState.open("search")
            }
        }

        Row {
            width: parent.width
            height: parent.height - 44 - LM.Metrics.spaceMd
            spacing: LM.Metrics.spaceMd

            Rectangle {
                width: 56
                height: parent.height
                radius: LM.Metrics.radius
                color: LM.Environment.glass ? "#14ffffff" : "#08000000"

                Column {
                    anchors {
                        fill: parent
                        margins: LM.Metrics.spaceSm
                    }
                    spacing: LM.Metrics.spaceSm

                    Repeater {
                        model: [
                            { icon: "user", label: "Account" },
                            { icon: "doc", label: "Documents" },
                            { icon: "picture", label: "Pictures" },
                            { icon: "settings", label: "Settings" }
                        ]

                        Rectangle {
                            width: 40
                            height: 40
                            radius: 10
                            color: railMouse.containsMouse
                                ? LM.Palette.controlHover : "transparent"

                            LM.DockIcon {
                                anchors.centerIn: parent
                                kind: modelData.icon
                                size: 22
                            }

                            MouseArea {
                                id: railMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                            }
                        }
                    }

                    Item {
                        width: 1
                        height: parent.height - 40 * 4
                            - LM.Metrics.spaceSm * 3 - 40
                    }

                    Rectangle {
                        width: 40
                        height: 40
                        radius: 10
                        color: powerMouse.containsMouse
                            ? LM.Palette.controlHover : "transparent"

                        LM.DockIcon {
                            anchors.centerIn: parent
                            kind: "power"
                            size: 22
                            iconColor: LM.Palette.dangerHover
                        }

                        MouseArea {
                            id: powerMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                        }
                    }
                }
            }

            Flickable {
                width: parent.width - 56 - LM.Metrics.spaceMd
                height: parent.height
                clip: true
                contentWidth: width
                contentHeight: mainColumn.implicitHeight

                Column {
                    id: mainColumn
                    width: parent.width
                    spacing: LM.Metrics.spaceSm

                    Item {
                        width: parent.width
                        height: 26

                        Text {
                            anchors {
                                left: parent.left
                                verticalCenter: parent.verticalCenter
                            }
                            text: "Pinned"
                            color: LM.Palette.foreground
                            font {
                                pixelSize: 13
                                bold: true
                            }
                        }

                        Rectangle {
                            anchors {
                                right: parent.right
                                verticalCenter: parent.verticalCenter
                            }
                            width: 82
                            height: 26
                            radius: 13
                            color: allMouse.containsMouse
                                ? LM.Palette.controlHover : "transparent"

                            Text {
                                anchors {
                                    left: parent.left
                                    leftMargin: LM.Metrics.spaceSm
                                    verticalCenter: parent.verticalCenter
                                }
                                text: "All apps"
                                color: LM.Palette.foreground
                                font.pixelSize: 11
                            }

                            LM.DockIcon {
                                anchors {
                                    right: parent.right
                                    rightMargin: LM.Metrics.spaceSm
                                    verticalCenter: parent.verticalCenter
                                }
                                kind: "chevron"
                                size: 14
                            }

                            MouseArea {
                                id: allMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                            }
                        }
                    }

                    Grid {
                        width: parent.width
                        columns: 4
                        rows: 2
                        spacing: LM.Metrics.spaceSm

                        Repeater {
                            model: LM.LuminDockApps.pinnedApps

                            Rectangle {
                                width: (parent.width - parent.spacing * 3) / 4
                                height: 88
                                radius: 10
                                color: tileMouse.containsMouse
                                    ? LM.Palette.controlHover : "transparent"

                                Column {
                                    anchors.centerIn: parent
                                    spacing: LM.Metrics.spaceSm

                                    Rectangle {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        width: 38
                                        height: 38
                                        radius: 10
                                        color: LM.Palette.pillTint
                                        border {
                                            width: 1
                                            color: LM.Palette.pillBorder
                                        }

                                        LM.DockIcon {
                                            anchors.centerIn: parent
                                            kind: modelData.icon
                                            size: 24
                                        }
                                    }

                                    Text {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        text: modelData.label
                                        color: LM.Palette.foreground
                                        font.pixelSize: 10
                                        elide: Text.ElideRight
                                        maximumLineCount: 1
                                        width: Math.min(96, parent.width)
                                        horizontalAlignment: Text.AlignHCenter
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

                    Item {
                        width: parent.width
                        height: LM.Metrics.spaceSm
                    }

                    Item {
                        width: parent.width
                        height: 26

                        Text {
                            anchors {
                                left: parent.left
                                verticalCenter: parent.verticalCenter
                            }
                            text: "Recommended"
                            color: LM.Palette.foreground
                            font {
                                pixelSize: 13
                                bold: true
                            }
                        }

                        Text {
                            anchors {
                                right: parent.right
                                verticalCenter: parent.verticalCenter
                            }
                            text: "More"
                            color: LM.Palette.accent
                            font.pixelSize: 11
                        }
                    }

                    Repeater {
                        model: LM.LuminDockApps.recommended

                        Rectangle {
                            width: parent.width
                            height: 52
                            radius: 10
                            color: recMouse.containsMouse
                                ? LM.Palette.controlHover : "transparent"

                            Rectangle {
                                anchors {
                                    left: parent.left
                                    leftMargin: LM.Metrics.spaceSm
                                    verticalCenter: parent.verticalCenter
                                }
                                width: 34
                                height: 34
                                radius: 8
                                color: LM.Palette.pillTint

                                LM.DockIcon {
                                    anchors.centerIn: parent
                                    kind: modelData.icon
                                    size: 20
                                }
                            }

                            Column {
                                anchors {
                                    left: parent.left
                                    leftMargin: LM.Metrics.spaceLg * 2
                                    verticalCenter: parent.verticalCenter
                                }
                                spacing: 2

                                Text {
                                    text: modelData.label
                                    color: LM.Palette.foreground
                                    font.pixelSize: 12
                                }
                                Text {
                                    text: modelData.meta
                                    color: LM.Palette.foreground
                                    opacity: 0.55
                                    font.pixelSize: 10
                                }
                            }

                            MouseArea {
                                id: recMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                            }
                        }
                    }
                }
            }
        }
    }
}
