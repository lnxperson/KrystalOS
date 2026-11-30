// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Full-screen macOS Dashboard-style app board: one search field at the top and
// one simple grid of app icons with their names underneath.
import QtQuick
import qs.common as LM

Item {
    id: root

    property alias query: searchInput.text

    readonly property real tileWidth: 160
    readonly property real tileHeight: 150
    readonly property real gridSpacing: LM.Metrics.spaceMd
    readonly property int columns: Math.max(
        2,
        Math.min(5, Math.floor((root.width + gridSpacing) / (tileWidth + gridSpacing)))
    )

    readonly property var apps: {
        const q = root.query.trim().toLowerCase();
        return LM.LuminDockApps.dashboardApps.filter(app =>
            q.length === 0 || app.label.toLowerCase().includes(q)
        );
    }

    readonly property real gridHeight: root.apps.length === 0 ? 0
        : Math.ceil(root.apps.length / root.columns) * (root.tileHeight + root.gridSpacing)
            - root.gridSpacing

    Connections {
        target: LM.LuminDockState
        function onMenuChanged() {
            if (LM.LuminDockState.menu === "dashboard")
                Qt.callLater(() => searchInput.forceActiveFocus());
        }
    }

    Column {
        anchors {
            fill: parent
            leftMargin: LM.Metrics.spaceLg
            rightMargin: LM.Metrics.spaceLg
            topMargin: LM.Metrics.spaceLg
            bottomMargin: LM.LuminDockSettings.edge === "bottom"
                ? LM.LuminDockSettings.edgeMargin + LM.LuminDockSettings.height
                    + LM.Metrics.spaceMd
                : LM.Metrics.spaceLg
        }
        spacing: LM.Metrics.spaceMd

        Item {
            id: header
            width: parent.width
            height: 64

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
                        pixelSize: 22
                        bold: true
                    }
                }
                Text {
                    text: "All your apps, one grid"
                    color: LM.Palette.foreground
                    opacity: 0.5
                    font.pixelSize: 11
                }
            }

            Rectangle {
                anchors {
                    horizontalCenter: parent.horizontalCenter
                    verticalCenter: parent.verticalCenter
                }
                width: Math.min(460, parent.width - 320)
                height: 44
                radius: 22
                color: LM.Palette.pillTint
                border {
                    width: 1
                    color: LM.Palette.pillBorder
                }

                Text {
                    anchors {
                        left: parent.left
                        leftMargin: LM.Metrics.spaceSm
                        verticalCenter: parent.verticalCenter
                    }
                    text: "⌕"
                    color: LM.Palette.foreground
                    opacity: 0.6
                    font.pixelSize: 20
                }

                TextInput {
                    id: searchInput
                    anchors {
                        left: parent.left
                        leftMargin: LM.Metrics.spaceLg
                        right: parent.right
                        rightMargin: LM.Metrics.spaceLg
                        verticalCenter: parent.verticalCenter
                    }
                    color: LM.Palette.foreground
                    font.pixelSize: 14
                    focus: true
                    selectByMouse: true

                    Keys.onEscapePressed: LM.LuminDockState.close()
                }

                Text {
                    anchors {
                        left: searchInput.left
                        verticalCenter: searchInput.verticalCenter
                    }
                    text: "Search apps"
                    color: LM.Palette.foreground
                    opacity: searchInput.text.length === 0 ? 0.5 : 0
                    font.pixelSize: 14
                }

                Rectangle {
                    anchors {
                        right: parent.right
                        rightMargin: LM.Metrics.spaceXs
                        verticalCenter: parent.verticalCenter
                    }
                    width: 28
                    height: 28
                    radius: 14
                    color: clearMouse.containsMouse
                        ? LM.Palette.controlHover : "transparent"
                    visible: searchInput.text.length > 0

                    Text {
                        anchors.centerIn: parent
                        text: "×"
                        color: LM.Palette.foreground
                        font.pixelSize: 18
                    }

                    MouseArea {
                        id: clearMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            searchInput.text = "";
                            searchInput.forceActiveFocus();
                        }
                    }
                }
            }

            Rectangle {
                anchors {
                    right: parent.right
                    verticalCenter: parent.verticalCenter
                }
                width: 40
                height: 40
                radius: 20
                color: closeMouse.containsMouse
                    ? LM.Palette.controlHover : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: "×"
                    color: LM.Palette.foreground
                    font.pixelSize: 24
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

        Item {
            width: parent.width
            height: Math.max(root.gridHeight, 60)

            Grid {
                anchors {
                    horizontalCenter: parent.horizontalCenter
                    top: parent.top
                }
                columns: root.columns
                spacing: root.gridSpacing

                Repeater {
                    model: root.apps

                    Rectangle {
                        width: root.tileWidth
                        height: root.tileHeight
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

                        Rectangle {
                            anchors {
                                horizontalCenter: parent.horizontalCenter
                                verticalCenter: parent.verticalCenter
                                verticalCenterOffset: -12
                            }
                            width: 64
                            height: 64
                            radius: 18
                            color: LM.Environment.glass
                                ? "#1fffffff" : "#ffffff"
                            border {
                                width: 1
                                color: LM.Palette.pillBorder
                            }

                            LM.DockIcon {
                                anchors.centerIn: parent
                                kind: modelData.icon
                                size: 36
                            }
                        }

                        Text {
                            anchors {
                                horizontalCenter: parent.horizontalCenter
                                bottom: parent.bottom
                                bottomMargin: LM.Metrics.spaceSm
                            }
                            text: modelData.label
                            color: LM.Palette.foreground
                            font {
                                pixelSize: 13
                                bold: true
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

            Text {
                anchors.centerIn: parent
                visible: root.apps.length === 0
                text: "No apps found"
                color: LM.Palette.foreground
                opacity: 0.5
                font.pixelSize: 14
            }
        }
    }
}
