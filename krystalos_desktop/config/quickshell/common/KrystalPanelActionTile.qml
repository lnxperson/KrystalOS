// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Small square action button used by the quick-actions popup footer.
import QtQuick
import qs.common as KM

Rectangle {
    id: root

    property string glyph: ""
    property string label: ""
    signal activated()

    implicitHeight: 72
    radius: 12
    color: KM.Palette.controlHover
    opacity: mouse.containsMouse ? 1 : 0.72
    border {
        width: 1
        color: mouse.containsMouse ? KM.Palette.accent : KM.Palette.pillBorder
    }

    Column {
        anchors.centerIn: parent
        spacing: 3

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.glyph
            color: KM.Palette.foreground
            font.pixelSize: 18
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.label
            color: KM.Palette.foreground
            opacity: 0.8
            font.pixelSize: 9
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.activated()
    }
}
