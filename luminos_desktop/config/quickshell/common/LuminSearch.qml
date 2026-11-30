// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Windows 11-style Search view. Input state stays local to this component, so
// reopening Search starts fresh and the overlay window remains a thin shell.
import QtQuick
import qs.common as LM

Item {
    id: root

    // Owned by the launcher: only the visible page may hold keyboard focus.
    property bool active: true

    property alias query: input.text

    function takeFocus() {
        input.forceActiveFocus();
    }

    readonly property var results: {
        const q = root.query.trim().toLowerCase();
        return LM.LuminDockApps.pinnedApps.filter(app =>
            q.length === 0
            || app.label.toLowerCase().includes(q)
            || app.hint.toLowerCase().includes(q)
        );
    }

    Column {
        anchors {
            fill: parent
            margins: LM.Metrics.spaceLg
        }
        spacing: LM.Metrics.spaceMd

        Rectangle {
            width: parent.width
            height: 48
            radius: 24
            color: LM.Environment.glass ? LM.Palette.pillTint : LM.Palette.surface
            border {
                width: 1
                color: LM.Palette.pillBorder
            }

            Rectangle {
                anchors {
                    left: parent.left
                    leftMargin: LM.Metrics.spaceSm
                    verticalCenter: parent.verticalCenter
                }
                width: 32
                height: 32
                radius: 16
                color: backMouse.containsMouse
                    ? LM.Palette.controlHover : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: "‹"
                    color: LM.Palette.foreground
                    font.pixelSize: 22
                }

                MouseArea {
                    id: backMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: LM.LuminDockState.open("start")
                }
            }

            TextInput {
                id: input
                anchors {
                    left: parent.left
                    leftMargin: LM.Metrics.spaceLg * 2
                    right: parent.right
                    rightMargin: LM.Metrics.spaceLg
                    verticalCenter: parent.verticalCenter
                }
                color: LM.Palette.foreground
                font.pixelSize: 15
                focus: root.active
                selectByMouse: true
            }

            Text {
                anchors {
                    left: input.left
                    verticalCenter: input.verticalCenter
                }
                text: "Search apps, files, and settings"
                color: LM.Palette.foreground
                opacity: input.text.length === 0 ? 0.5 : 0
                font.pixelSize: 15
            }

            Rectangle {
                anchors {
                    right: parent.right
                    rightMargin: LM.Metrics.spaceSm
                    verticalCenter: parent.verticalCenter
                }
                width: 30
                height: 30
                radius: 15
                color: clearMouse.containsMouse
                    ? LM.Palette.controlHover : "transparent"
                visible: input.text.length > 0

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
                        input.text = "";
                        input.forceActiveFocus();
                    }
                }
            }
        }

        Row {
            width: parent.width
            spacing: LM.Metrics.spaceSm

            Repeater {
                model: ["Apps", "Documents", "Web", "Settings"]

                Rectangle {
                    width: 82
                    height: 30
                    radius: 15
                    color: index === 0 ? LM.Palette.accent : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: modelData
                        color: index === 0
                            ? LM.Palette.surface : LM.Palette.foreground
                        font.pixelSize: 11
                        font.bold: index === 0
                    }
                }
            }
        }

        Flickable {
            width: parent.width
            height: parent.height - 48 - 30 - LM.Metrics.spaceMd * 2
            clip: true
            contentWidth: width
            contentHeight: resultsColumn.implicitHeight

            Column {
                id: resultsColumn
                width: parent.width
                spacing: LM.Metrics.spaceSm

                Text {
                    text: root.query.length > 0 ? "Best match" : "Recent searches"
                    color: LM.Palette.foreground
                    opacity: 0.72
                    font {
                        pixelSize: 12
                        bold: true
                    }
                }

                Repeater {
                    model: root.query.length > 0
                        ? results.slice(0, 1) : LM.LuminDockApps.recentSearches

                    Rectangle {
                        width: parent.width
                        height: 48
                        radius: 10
                        color: searchMouse.containsMouse
                            ? LM.Palette.controlHover : "transparent"

                        Rectangle {
                            anchors {
                                left: parent.left
                                leftMargin: LM.Metrics.spaceSm
                                verticalCenter: parent.verticalCenter
                            }
                            width: 32
                            height: 32
                            radius: 8
                            color: LM.Palette.pillTint

                            LM.DockIcon {
                                anchors.centerIn: parent
                                kind: typeof modelData === "string"
                                    ? "search" : modelData.icon
                                size: 18
                            }
                        }

                        Text {
                            anchors {
                                left: parent.left
                                leftMargin: LM.Metrics.spaceLg * 2
                                verticalCenter: parent.verticalCenter
                            }
                            text: typeof modelData === "string"
                                ? modelData : modelData.label
                            color: LM.Palette.foreground
                            font.pixelSize: 12
                        }

                        MouseArea {
                            id: searchMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (typeof modelData === "string")
                                    input.text = modelData;
                                else
                                    LM.LuminDockState.close();
                            }
                        }
                    }
                }

                Item {
                    width: parent.width
                    height: LM.Metrics.spaceSm
                }

                Text {
                    text: root.query.length > 0 ? "Apps" : "Top apps"
                    color: LM.Palette.foreground
                    opacity: 0.72
                    font {
                        pixelSize: 12
                        bold: true
                    }
                }

                Repeater {
                    model: results

                    Rectangle {
                        width: parent.width
                        height: 44
                        radius: 10
                        color: resultMouse.containsMouse
                            ? LM.Palette.controlHover : "transparent"

                        Rectangle {
                            anchors {
                                left: parent.left
                                leftMargin: LM.Metrics.spaceSm
                                verticalCenter: parent.verticalCenter
                            }
                            width: 30
                            height: 30
                            radius: 8
                            color: LM.Palette.pillTint

                            LM.DockIcon {
                                anchors.centerIn: parent
                                kind: modelData.icon
                                size: 18
                            }
                        }

                        Column {
                            anchors {
                                left: parent.left
                                leftMargin: LM.Metrics.spaceLg * 2
                                verticalCenter: parent.verticalCenter
                            }
                            spacing: 1

                            Text {
                                text: modelData.label
                                color: LM.Palette.foreground
                                font.pixelSize: 12
                            }
                            Text {
                                text: modelData.hint
                                color: LM.Palette.foreground
                                opacity: 0.5
                                font.pixelSize: 10
                            }
                        }

                        MouseArea {
                            id: resultMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: LM.LuminDockState.close()
                        }
                    }
                }
            }
        }
    }

    onActiveChanged: {
        if (root.active) {
            Qt.callLater(() => input.forceActiveFocus());
        }
    }

    Component.onCompleted: {
        if (root.active) {
            input.forceActiveFocus();
        }
    }
}
