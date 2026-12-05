// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Month calendar shown from the panel. It deliberately keeps its own month
// cursor so browsing does not change the clock in the panel.
import QtQuick
import qs.common as KM

Item {
    id: root

    property int viewYear: (new Date()).getFullYear()
    property int viewMonth: (new Date()).getMonth()

    readonly property var monthNames: [
        "January", "February", "March", "April", "May", "June",
        "July", "August", "September", "October", "November", "December"
    ]
    readonly property var weekdayNames: ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]

    function daysInMonth(year, month) {
        return new Date(year, month + 1, 0).getDate();
    }

    function firstWeekday(year, month) {
        return new Date(year, month, 1).getDay();
    }

    function shiftMonth(delta) {
        let month = root.viewMonth + delta;
        let year = root.viewYear;
        while (month < 0) {
            month += 12;
            year -= 1;
        }
        while (month > 11) {
            month -= 12;
            year += 1;
        }
        root.viewYear = year;
        root.viewMonth = month;
    }

    function goToday() {
        const now = new Date();
        root.viewYear = now.getFullYear();
        root.viewMonth = now.getMonth();
    }

    readonly property var cells: {
        const days = root.daysInMonth(root.viewYear, root.viewMonth);
        const lead = root.firstWeekday(root.viewYear, root.viewMonth);
        const now = new Date();
        const today = now.getFullYear() === root.viewYear
            && now.getMonth() === root.viewMonth ? now.getDate() : -1;
        const out = [];
        for (let i = 0; i < 42; i++) {
            const day = i - lead + 1;
            out.push({
                day: day >= 1 && day <= days ? day : 0,
                today: day === today
            });
        }
        return out;
    }

    width: 336
    height: 356

    Column {
        anchors.fill: parent
        spacing: KM.Metrics.spaceSm

        Item {
            width: parent.width
            height: 36

            Row {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                spacing: KM.Metrics.spaceXs

                Rectangle {
                    width: 30
                    height: 30
                    radius: 8
                    color: prevMouse.containsMouse
                        ? KM.Palette.controlHover : "transparent"
                    Text {
                        anchors.centerIn: parent
                        text: "‹"
                        color: KM.Palette.foreground
                        font.pixelSize: 20
                    }
                    MouseArea {
                        id: prevMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.shiftMonth(-1)
                    }
                }

                Rectangle {
                    width: 30
                    height: 30
                    radius: 8
                    color: nextMouse.containsMouse
                        ? KM.Palette.controlHover : "transparent"
                    Text {
                        anchors.centerIn: parent
                        text: "›"
                        color: KM.Palette.foreground
                        font.pixelSize: 20
                    }
                    MouseArea {
                        id: nextMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.shiftMonth(1)
                    }
                }
            }

            Text {
                anchors.centerIn: parent
                text: root.monthNames[root.viewMonth] + " " + root.viewYear
                color: KM.Palette.foreground
                font.pixelSize: 14
                font.weight: Font.DemiBold
            }

            Rectangle {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                width: 54
                height: 28
                radius: 8
                color: todayMouse.containsMouse
                    ? KM.Palette.controlHover : "transparent"
                border {
                    width: 1
                    color: KM.Palette.pillBorder
                }
                Text {
                    anchors.centerIn: parent
                    text: "Today"
                    color: KM.Palette.foreground
                    font.pixelSize: 10
                }
                MouseArea {
                    id: todayMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.goToday()
                }
            }
        }

        Grid {
            width: parent.width
            columns: 7
            spacing: 0

            Repeater {
                model: root.weekdayNames
                Item {
                    width: parent.width / 7
                    height: 24
                    Text {
                        anchors.centerIn: parent
                        text: modelData
                        color: KM.Palette.foreground
                        opacity: 0.55
                        font.pixelSize: 10
                        font.weight: Font.DemiBold
                    }
                }
            }

            Repeater {
                model: root.cells

                Item {
                    width: parent.width / 7
                    height: 40

                    Rectangle {
                        anchors.centerIn: parent
                        width: 32
                        height: 32
                        radius: 9
                        color: modelData.today ? KM.Palette.accent
                            : "transparent"
                        Text {
                            anchors.centerIn: parent
                            text: modelData.day > 0 ? modelData.day : ""
                            color: modelData.today ? KM.Palette.surface
                                : KM.Palette.foreground
                            opacity: modelData.day > 0 ? 1 : 0
                            font.pixelSize: 12
                            font.weight: modelData.today
                                ? Font.DemiBold : Font.Normal
                        }
                    }
                }
            }
        }
    }
}
