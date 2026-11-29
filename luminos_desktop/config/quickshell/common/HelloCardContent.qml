// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Visual content of the hello card, shared by the layer-shell (Light Mode)
// and KWin-managed (Normal Mode) windows. All window state comes from the
// `window` property so the two bases stay interchangeable.
import QtQuick
import qs.common as LM

Item {
    id: content

    property var window: null
    readonly property alias cardItem: card

    Rectangle {
        visible: !window.nativeDecorations && !window.maximized
        width: card.width
        height: card.height
        x: card.x + 2
        y: card.y + 5
        radius: card.radius
        scale: window.windowScale
        opacity: window.windowOpacity
        // A shadow under a fully transparent glass card would darken the
        // artwork, so only the opaque flat card gets one.
        color: LM.Environment.glass ? "transparent" : "#22000000"
    }

    Rectangle {
        id: card
        anchors {
            fill: parent
            margins: window.nativeDecorations ? 0 : LM.Metrics.spaceSm
        }
        transformOrigin: Item.Center
        scale: window.windowScale
        opacity: window.windowOpacity
        // KWin rounds the frame's bottom corners in Normal Mode and its own
        // decoration rounds the top, so the client surface stays square.
        radius: window.nativeDecorations ? 0
            : (window.maximized ? 0 : LM.Metrics.radius)
        color: LM.Environment.glass ? LM.Palette.glassTint : LM.Palette.surface
        border {
            width: 1
            color: LM.Palette.border
        }

        Column {
            visible: !window.collapsed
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
            visible: window.collapsed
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
            visible: !window.nativeDecorations
            anchors {
                top: parent.top
                right: parent.right
                margins: LM.Metrics.spaceSm
            }
            maximized: window.maximized
            foreground: LM.Palette.foreground

            onCloseRequested: window.requestClose()
            onMinimizeRequested: window.toggleMinimize()
            onMaximizeRequested: window.toggleMaximize()
        }
    }
}
