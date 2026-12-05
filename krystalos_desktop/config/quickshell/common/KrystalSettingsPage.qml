// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Shared page header and content column for Krystal Settings.
import QtQuick
import qs.common as KM

Column {
    id: root

    property string title: ""
    property string description: ""
    default property alias content: body.data

    width: parent ? parent.width : 0
    spacing: 12

    Text {
        text: root.title
        color: KM.Palette.foreground
        font.pixelSize: 22
        font.weight: Font.DemiBold
    }

    Text {
        width: parent.width
        text: root.description
        color: KM.Palette.foreground
        opacity: 0.55
        font.pixelSize: 11
        wrapMode: Text.Wrap
        visible: text.length > 0
    }

    Column {
        id: body
        width: parent.width
        spacing: 12
    }
}
