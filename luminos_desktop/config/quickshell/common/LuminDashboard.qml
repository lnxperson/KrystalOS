// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Full-screen macOS Dashboard-style app board: one search field at the top and
// one scrollable grid of installed desktop applications.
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
        return LM.LuminAppModel.apps.filter(app =>
            q.length === 0
            || app.name.toLowerCase().includes(q)
            || (app.genericName || "").toLowerCase().includes(q)
            || (app.comment || "").toLowerCase().includes(q)
            || (app.categories || "").toLowerCase().includes(q)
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
                    text: "All your installed apps, one grid"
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

                LM.LuminIcon {
                    anchors {
                        left: parent.left
                        leftMargin: LM.Metrics.spaceSm
                        verticalCenter: parent.verticalCenter
                    }
                    name: "search"
                    size: 22
                    iconColor: LM.Palette.foreground
                    opacity: 0.6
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
                    text: "Search installed apps"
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

        Flickable {
            id: gridFlickable
            width: parent.width
            height: parent.height - header.height - LM.Metrics.spaceMd * 2 - 1
            clip: true
            contentWidth: width
            contentHeight: Math.max(root.gridHeight, 60)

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

                            LM.AppIcon {
                                anchors.centerIn: parent
                                icon: modelData.icon
                                desktopId: modelData.id
                                size: 36
                            }
                        }

                        Column {
                            anchors {
                                left: parent.left
                                right: parent.right
                                bottom: parent.bottom
                                bottomMargin: LM.Metrics.spaceSm
                            }
                            spacing: 2

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: parent.width - LM.Metrics.spaceMd
                                text: modelData.name
                                color: LM.Palette.foreground
                                horizontalAlignment: Text.AlignHCenter
                                elide: Text.ElideRight
                                font {
                                    pixelSize: 13
                                    bold: true
                                }
                            }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: parent.width - LM.Metrics.spaceMd
                                text: modelData.genericName || ""
                                color: LM.Palette.foreground
                                opacity: 0.5
                                horizontalAlignment: Text.AlignHCenter
                                elide: Text.ElideRight
                                font.pixelSize: 10
                                visible: text.length > 0
                            }
                        }

                        MouseArea {
                            id: tileMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                LM.LuminAppModel.launch(modelData);
                                LM.LuminDockState.close();
                            }
                        }
                    }
                }
            }

            Text {
                anchors.centerIn: parent
                visible: root.apps.length === 0
                text: LM.LuminAppModel.ready
                    ? "No installed applications found" : "Scanning installed applications…"
                color: LM.Palette.foreground
                opacity: 0.5
                font.pixelSize: 14
            }
        }
    }
}
