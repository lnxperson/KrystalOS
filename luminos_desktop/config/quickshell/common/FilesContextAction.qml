// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// One command row in Lumin Files' right-click menu.
import QtQuick
import qs.common as LM

Item {
    id: action

    property string label: ""
    property string hint: ""
    property bool enabled: true
    signal triggered()

    width: parent ? parent.width : 200
    height: 30

    Rectangle {
        anchors.fill: parent
        radius: 6
        color: action.enabled && actionMouse.containsMouse
            ? LM.Palette.controlHover : "transparent"
    }

    Text {
        anchors {
            left: parent.left
            leftMargin: LM.Metrics.spaceSm
            verticalCenter: parent.verticalCenter
        }
        text: action.label
        color: LM.Palette.foreground
        opacity: action.enabled ? 1 : 0.4
        font.pixelSize: 12
    }

    Text {
        anchors {
            right: parent.right
            rightMargin: LM.Metrics.spaceSm
            verticalCenter: parent.verticalCenter
        }
        visible: !!action.hint
        text: action.hint
        color: LM.Palette.foreground
        opacity: action.enabled ? 0.5 : 0.2
        font.pixelSize: 10
    }

    MouseArea {
        id: actionMouse
        anchors.fill: parent
        enabled: action.enabled
        hoverEnabled: true
        onClicked: action.triggered()
    }
}
