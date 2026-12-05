// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Card used to group settings rows.
import QtQuick
import qs.common as KM

Rectangle {
    id: root

    property string title: ""
    default property alias content: column.data

    width: parent ? parent.width : 0
    implicitHeight: column.implicitHeight + KM.Metrics.spaceMd * 2
    radius: 14
    color: KM.Palette.controlHover
    border {
        width: 1
        color: KM.Palette.pillBorder
    }

    Column {
        id: column
        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            margins: KM.Metrics.spaceMd
        }
        spacing: KM.Metrics.spaceSm

        Text {
            text: root.title
            color: KM.Palette.foreground
            font.pixelSize: 13
            font.weight: Font.DemiBold
            visible: text.length > 0
        }
    }
}
