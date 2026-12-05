// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Top panel layout: launcher and workspaces on the left, clock in the middle,
// tray and status monitor on the right.
import QtQuick
import qs.common as KM

Rectangle {
    id: root

    property date now: new Date()

    color: KM.Environment.glass ? "#d9161d27" : KM.Palette.pillTint

    Rectangle {
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
        }
        height: 1
        color: KM.Palette.pillBorder
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }

    Row {
        anchors {
            left: parent.left
            leftMargin: KM.Metrics.spaceSm
            verticalCenter: parent.verticalCenter
        }
        spacing: KM.Metrics.spaceSm

        Rectangle {
            id: launcher
            width: 26
            height: 26
            radius: 7
            color: launcherMouse.containsMouse
                ? KM.Palette.controlHover : "transparent"

            KM.DockIcon {
                anchors.centerIn: parent
                kind: "start"
                size: 18
                iconColor: KM.Palette.foreground
            }

            MouseArea {
                id: launcherMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: KM.KrystalDockState.toggle("start")
            }
        }

        KM.KrystalPanelWorkspaces {}
    }

    Rectangle {
        id: calendarButton
        anchors.centerIn: parent
        width: calendarLabel.implicitWidth + KM.Metrics.spaceMd * 2
        height: 26
        radius: 8
        color: calendarMouse.containsMouse
                || KM.KrystalDockState.panelPopup === "calendar"
            ? KM.Palette.controlHover : "transparent"

        Text {
            id: calendarLabel
            anchors.centerIn: parent
            text: Qt.formatDateTime(root.now, "ddd d MMM  HH:mm")
            color: KM.Palette.foreground
            font.pixelSize: 11
            font.weight: Font.DemiBold
        }

        MouseArea {
            id: calendarMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: KM.KrystalDockState.togglePanelPopup("calendar")
        }
    }

    Row {
        anchors {
            right: parent.right
            rightMargin: KM.Metrics.spaceSm
            verticalCenter: parent.verticalCenter
        }
        spacing: KM.Metrics.spaceSm

        KM.KrystalPanelTray {}
        KM.KrystalPanelStatus {}
    }
}
