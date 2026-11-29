// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// One row in Lumin Files' left sidebar. It only displays and navigates; the
// explorer owns the current path so both sections stay in sync.
import QtQuick
import qs.common as LM

Item {
    id: link

    property var explorer: null
    property string label: ""
    property string iconText: ""
    property string targetPath: ""
    property bool active: explorer && explorer.currentPath === targetPath

    width: parent.width
    height: 28

    Rectangle {
        anchors.fill: parent
        radius: 6
        color: LM.Palette.controlHover
        opacity: link.active ? 0.9 : (rowMouse.containsMouse ? 0.45 : 0)
    }

    Text {
        id: linkIcon
        anchors {
            left: parent.left
            leftMargin: LM.Metrics.spaceSm
            verticalCenter: parent.verticalCenter
        }
        width: 18
        text: iconText
        color: LM.Palette.foreground
        opacity: 0.8
        font.pixelSize: 12
    }

    Text {
        anchors {
            left: linkIcon.right
            leftMargin: LM.Metrics.spaceXs
            right: parent.right
            rightMargin: LM.Metrics.spaceSm
            verticalCenter: parent.verticalCenter
        }
        text: label
        elide: Text.ElideRight
        color: LM.Palette.foreground
        font.pixelSize: 12
    }

    MouseArea {
        id: rowMouse
        anchors.fill: parent
        hoverEnabled: true
        onClicked: {
            if (explorer) explorer.openPath(targetPath);
        }
    }
}
