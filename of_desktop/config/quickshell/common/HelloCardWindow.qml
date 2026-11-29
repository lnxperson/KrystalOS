// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// First visible UI element: a small reusable card. It is deliberately not a
// dock or a panel system — just a modular surface for testing the base.
import Quickshell
import QtQml
import QtQuick
import qs.common as OF

PanelWindow {
    id: root
    // Variants assigns modelData after creating the delegate, so this cannot
    // be a required property — QML validates required properties too early.
    property var modelData
    screen: modelData
    // Exposed so GlassHelloCardWindow can blur only the card, not the shadow.
    readonly property alias cardItem: card

    // Window logic for this first native OpenFlow surface.
    property bool maximized: false
    property bool collapsed: false
    property bool closed: false

    Component.onCompleted: {
        console.log('[OpenFlow] hello card created');
    }

    // Keep it out of the compositor's reserved screen space for now.
    exclusionMode: ExclusionMode.Ignore

    anchors {
        top: true
        left: true
    }
    margins {
        top: root.maximized ? 0 : OF.Metrics.spaceLg * 3
        left: root.maximized ? 0 : OF.Metrics.spaceLg * 3
    }

    surfaceFormat.opaque: false
    color: "transparent"
    visible: !root.closed

    implicitWidth: root.maximized ? (screen ? screen.width : 320) : 320
    implicitHeight: root.collapsed ? 44 : (root.maximized ? (screen ? screen.height : 480) : 112)

    // Soft drop shadow, drawn before the card so it stays behind it.
    Rectangle {
        visible: !root.maximized
        width: card.width
        height: card.height
        x: card.x + 2
        y: card.y + 5
        radius: card.radius
        // A shadow under a fully transparent glass card would darken the
        // artwork, so only the opaque flat card gets one.
        color: OF.Environment.glass ? "transparent" : "#22000000"
    }

    Rectangle {
        id: card
        anchors {
            fill: parent
            margins: root.maximized ? 0 : OF.Metrics.spaceSm
        }
        radius: root.maximized ? 0 : OF.Metrics.radius
        color: OF.Environment.glass ? OF.Palette.glassTint : OF.Palette.surface
        border {
            width: 1
            color: OF.Palette.border
        }

        Column {
            visible: !root.collapsed
            anchors.centerIn: parent
            spacing: OF.Metrics.spaceSm

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Hello, OpenFlow"
                color: OF.Palette.foreground
                font {
                    pixelSize: 20
                    bold: true
                }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: `${OF.Environment.mode} · ${OF.Environment.compositor}`
                color: OF.Palette.foreground
                opacity: 0.75
                font.pixelSize: 13
            }
        }

        Text {
            visible: root.collapsed
            anchors {
                left: parent.left
                leftMargin: OF.Metrics.spaceMd
                verticalCenter: parent.verticalCenter
            }
            text: "OpenFlow"
            color: OF.Palette.foreground
            font {
                pixelSize: 14
                bold: true
            }
        }

        WindowControls {
            anchors {
                top: parent.top
                right: parent.right
                margins: OF.Metrics.spaceSm
            }
            maximized: root.maximized
            foreground: OF.Palette.foreground

            onCloseRequested: {
                console.log('[OpenFlow] hello card closed');
                root.closed = true;
            }
            onMinimizeRequested: {
                root.collapsed = !root.collapsed;
                console.log(`[OpenFlow] hello card collapsed=${root.collapsed}`);
            }
            onMaximizeRequested: {
                root.maximized = !root.maximized;
                console.log(`[OpenFlow] hello card maximized=${root.maximized}`);
            }
        }
    }
}
