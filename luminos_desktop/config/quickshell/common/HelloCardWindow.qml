// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// First visible UI element: a small reusable card. It is deliberately not a
// dock or a panel system — just a modular surface for testing the base.
import Quickshell
import QtQml
import QtQuick
import qs.common as LM

LM.MovableWindow {
    id: root
    // Variants assigns modelData after creating the delegate, so this cannot
    // be a required property — QML validates required properties too early.
    property var modelData
    screen: modelData
    // Exposed so GlassHelloCardWindow can blur only the card, not the shadow.
    readonly property alias cardItem: card

    // Window logic for this first native LuminOS surface. maximized, freeX
    // and freeY come from LM.MovableWindow.
    property bool collapsed: false
    property bool closed: false

    Component.onCompleted: {
        console.log('[LuminOS] hello card created');
    }

    // Keep it out of the compositor's reserved screen space for now.
    exclusionMode: ExclusionMode.Ignore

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
        color: LM.Environment.glass ? "transparent" : "#22000000"
    }

    Rectangle {
        id: card
        anchors {
            fill: parent
            margins: root.maximized ? 0 : LM.Metrics.spaceSm
        }
        radius: root.maximized ? 0 : LM.Metrics.radius
        color: LM.Environment.glass ? LM.Palette.glassTint : LM.Palette.surface
        border {
            width: 1
            color: LM.Palette.border
        }

        Column {
            visible: !root.collapsed
            anchors.centerIn: parent
            spacing: LM.Metrics.spaceSm

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Hello, LuminOS"
                color: LM.Palette.foreground
                font {
                    pixelSize: 20
                    bold: true
                }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: `${LM.Environment.mode} · ${LM.Environment.compositor}`
                color: LM.Palette.foreground
                opacity: 0.75
                font.pixelSize: 13
            }
        }

        Text {
            visible: root.collapsed
            anchors {
                left: parent.left
                leftMargin: LM.Metrics.spaceMd
                verticalCenter: parent.verticalCenter
            }
            text: "LuminOS"
            color: LM.Palette.foreground
            font {
                pixelSize: 14
                bold: true
            }
        }

        WindowControls {
            anchors {
                top: parent.top
                right: parent.right
                margins: LM.Metrics.spaceSm
            }
            maximized: root.maximized
            foreground: LM.Palette.foreground

            onCloseRequested: {
                console.log('[LuminOS] hello card closed');
                root.closed = true;
            }
            onMinimizeRequested: {
                root.collapsed = !root.collapsed;
                console.log(`[LuminOS] hello card collapsed=${root.collapsed}`);
            }
            onMaximizeRequested: {
                root.maximized = !root.maximized;
                console.log(`[LuminOS] hello card maximized=${root.maximized}`);
            }
        }
    }
}
