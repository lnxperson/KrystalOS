// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Windows 11-style Search view. It searches installed desktop applications and
// launches them through LuminAppModel. Results are one flat list, with no
// separate top-match section that could render the same application twice.
import QtQuick
import qs.common as LM

Item {
    id: root

    // Owned by the launcher: only the visible page may hold keyboard focus.
    property bool active: true

    property alias query: input.text
    property int appliedSearchToken: -1

    function takeFocus() {
        // A character typed on Start arrives before this page is visible. Apply
        // it on the first focus handoff so the keystroke is not swallowed by
        // the horizontal slide, then place the cursor after it.
        if (root.appliedSearchToken !== LM.LuminDockState.pendingSearchToken) {
            root.query = LM.LuminDockState.pendingSearchText;
            root.appliedSearchToken = LM.LuminDockState.pendingSearchToken;
            LM.LuminDockState.consumeSearchText();
            input.cursorPosition = input.text.length;
        }
        input.forceActiveFocus();
    }

    readonly property var results: {
        const q = root.query.trim().toLowerCase();
        return LM.LuminAppModel.apps.filter(app =>
            q.length === 0
            || app.name.toLowerCase().includes(q)
            || (app.genericName || "").toLowerCase().includes(q)
            || (app.comment || "").toLowerCase().includes(q)
            || (app.categories || "").toLowerCase().includes(q)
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
                text: "Search installed apps"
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

        Flickable {
            width: parent.width
            height: parent.height - 48 - LM.Metrics.spaceMd
            clip: true
            contentWidth: width
            contentHeight: resultsColumn.implicitHeight

            Column {
                id: resultsColumn
                width: parent.width
                spacing: LM.Metrics.spaceSm

                Text {
                    width: parent.width
                    text: root.query.length > 0
                        ? `${root.results.length} apps`
                        : "Installed apps"
                    color: LM.Palette.foreground
                    opacity: 0.72
                    font {
                        pixelSize: 12
                        bold: true
                    }
                    visible: root.results.length > 0
                }

                Repeater {
                    model: root.results

                    Item {
                        width: parent.width
                        height: 48

                        LM.LuminHoverBackplate {
                            anchors.fill: parent
                            radius: 10
                            hovered: resultMouse.containsMouse
                        }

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

                            LM.AppIcon {
                                anchors.centerIn: parent
                                icon: modelData.icon
                                desktopId: modelData.id
                                size: 16
                            }
                        }

                        Column {
                            anchors {
                                left: parent.left
                                leftMargin: LM.Metrics.spaceLg * 2
                                right: parent.right
                                rightMargin: LM.Metrics.spaceMd
                                verticalCenter: parent.verticalCenter
                            }
                            spacing: 1

                            Text {
                                width: parent.width
                                text: modelData.name
                                color: LM.Palette.foreground
                                font.pixelSize: 12
                                elide: Text.ElideRight
                            }
                            Text {
                                width: parent.width
                                text: modelData.genericName || ""
                                color: LM.Palette.foreground
                                opacity: 0.5
                                font.pixelSize: 10
                                elide: Text.ElideRight
                                visible: text.length > 0
                            }
                        }

                        MouseArea {
                            id: resultMouse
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

                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: LM.LuminAppModel.ready
                        ? "No installed applications found"
                        : "Scanning installed applications…"
                    color: LM.Palette.foreground
                    opacity: 0.55
                    font.pixelSize: 12
                    visible: root.results.length === 0
                }
            }
        }
    }

    onActiveChanged: {
        if (root.active) Qt.callLater(root.takeFocus);
    }

    Component.onCompleted: {
        if (root.active) root.takeFocus();
    }
}
