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
        top: OF.Metrics.spaceLg * 3
        left: OF.Metrics.spaceLg * 3
    }

    surfaceFormat.opaque: false
    color: "transparent"

    implicitWidth: 320
    implicitHeight: 112

    // Soft drop shadow, drawn before the card so it stays behind it.
    Rectangle {
        width: card.width
        height: card.height
        x: card.x + 2
        y: card.y + 5
        radius: OF.Metrics.radius
        // A shadow under a fully transparent glass card would darken the
        // artwork, so only the opaque flat card gets one.
        color: OF.Environment.glass ? "transparent" : "#22000000"
    }

    Rectangle {
        id: card
        anchors {
            fill: parent
            margins: OF.Metrics.spaceSm
        }
        radius: OF.Metrics.radius
        color: OF.Environment.glass ? OF.Palette.glassTint : OF.Palette.surface
        border {
            width: 1
            color: OF.Palette.border
        }

        Rectangle {
            width: OF.Metrics.spaceSm
            height: OF.Metrics.spaceSm
            radius: width / 2
            color: OF.Palette.accent
            anchors {
                left: parent.left
                top: parent.top
                margins: OF.Metrics.spaceMd
            }
        }

        Column {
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
    }
}
