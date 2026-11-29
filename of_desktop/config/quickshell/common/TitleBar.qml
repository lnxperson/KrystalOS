// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Reusable title strip. Native OpenFlow windows can place it inside their own
// surface; foreign-window overlays use it with a background and a glass pill.
import QtQuick
import qs.common as OF

Item {
    id: root

    property string title: ""
    property bool maximized: false
    property bool controlsPill: false
    property bool showBackground: false
    property color backgroundColor: OF.Palette.titleBarTint
    property color borderColor: OF.Palette.titleBarBorder
    property color titleColor: OF.Palette.foreground

    signal closeRequested()
    signal minimizeRequested()
    signal maximizeRequested()

    implicitHeight: 36

    // Exposed so the Normal Mode subclass can blur exactly the bar, not the
    // whole surface.
    readonly property alias barItem: backgroundRect

    Rectangle {
        id: backgroundRect
        anchors.fill: parent
        visible: root.showBackground
        radius: OF.Metrics.radius
        color: root.backgroundColor
        border.width: 1
        border.color: root.borderColor
    }

    Text {
        id: label
        anchors {
            left: parent.left
            leftMargin: OF.Metrics.spaceMd
            right: controls.left
            rightMargin: OF.Metrics.spaceSm
            verticalCenter: parent.verticalCenter
        }
        text: root.title
        color: root.titleColor
        elide: Text.ElideRight
        font {
            pixelSize: 13
            bold: true
        }
    }

    WindowControls {
        id: controls
        anchors {
            right: parent.right
            rightMargin: OF.Metrics.spaceSm
            verticalCenter: parent.verticalCenter
        }
        pill: root.controlsPill
        maximized: root.maximized
        foreground: root.titleColor
        onCloseRequested: root.closeRequested()
        onMinimizeRequested: root.minimizeRequested()
        onMaximizeRequested: root.maximizeRequested()
    }
}
