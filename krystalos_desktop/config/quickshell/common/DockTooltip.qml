// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Tooltip used by dock buttons and start-menu tiles.
import QtQuick
import qs.common as KM

Rectangle {
    id: root

    property string text: ""
    property bool shown: false

    implicitWidth: label.implicitWidth + KM.Metrics.spaceMd
    implicitHeight: label.implicitHeight + KM.Metrics.spaceSm

    radius: 8
    color: KM.Environment.glass ? "#e61b222c" : "#f2ffffff"
    border {
        width: 1
        color: KM.Palette.pillBorder
    }
    opacity: root.shown ? 1 : 0
    visible: root.shown && root.text.length > 0

    Behavior on opacity {
        NumberAnimation { duration: KM.Metrics.animationMs }
    }

    Text {
        id: label
        anchors.centerIn: parent
        text: root.text
        color: KM.Environment.glass ? "#e6edf3" : "#1f2328"
        font.pixelSize: 11
    }
}
