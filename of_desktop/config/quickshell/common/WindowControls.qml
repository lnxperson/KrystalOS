// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// The three window buttons. Native OpenFlow windows place this directly on
// their surface; foreign windows put it inside a glass pill (pill: true).
import QtQuick
import qs.common as OF

Rectangle {
    id: root

    property bool pill: false
    property bool maximized: false
    property color foreground: OF.Palette.foreground

    signal closeRequested()
    signal minimizeRequested()
    signal maximizeRequested()

    readonly property real padding: pill ? 4 : 0

    implicitWidth: row.implicitWidth + padding * 2
    implicitHeight: row.implicitHeight + padding * 2

    radius: height / 2
    color: pill ? (OF.Environment.glass ? OF.Palette.pillTint : OF.Palette.surface)
                : "transparent"
    border.width: pill ? 1 : 0
    border.color: OF.Palette.pillBorder

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 2

        WindowControlButton {
            kind: "minimize"
            foreground: root.foreground
            onClicked: root.minimizeRequested()
        }
        WindowControlButton {
            kind: "maximize"
            maximized: root.maximized
            foreground: root.foreground
            onClicked: root.maximizeRequested()
        }
        WindowControlButton {
            kind: "close"
            foreground: root.foreground
            onClicked: root.closeRequested()
        }
    }
}
