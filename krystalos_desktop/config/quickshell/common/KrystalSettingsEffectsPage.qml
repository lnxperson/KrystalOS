// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Compositor effects preview. The controls are present so the design is ready;
// the KWin/sway effect backend is not wired yet.
import QtQuick
import qs.common as KM

KM.KrystalSettingsPage {
    title: "Effects"
    description: "Window animations, blur and shadow behavior."

    property bool blurOn: true
    property bool shadowsOn: true
    property bool animationsOn: true
    property int animationSpeed: 150
    property int windowRadius: 12

    KM.KrystalSettingsSection {
        title: "Compositor effects  ·  preview"

        KM.KrystalSettingsToggle {
            label: "Window blur"
            description: "Backdrop blur behind glass windows."
            value: blurOn
            onToggled: value => blurOn = value
        }

        KM.KrystalSettingsToggle {
            label: "Window shadows"
            description: "Soft shadow around floating windows."
            value: shadowsOn
            onToggled: value => shadowsOn = value
        }

        KM.KrystalSettingsToggle {
            label: "Window animations"
            value: animationsOn
            onToggled: value => animationsOn = value
        }

        KM.KrystalSettingsSlider {
            label: "Animation duration"
            description: "Milliseconds for open and close transitions."
            from: 60
            to: 400
            step: 10
            suffix: " ms"
            value: animationSpeed
            onMoved: value => animationSpeed = value
        }

        KM.KrystalSettingsSlider {
            label: "Window corner radius"
            from: 0
            to: 24
            step: 1
            suffix: " px"
            value: windowRadius
            onMoved: value => windowRadius = value
        }
    }

    KM.KrystalSettingsSection {
        title: "Status"

        Text {
            width: parent.width
            text: "These controls are a preview. The KWin and sway effect backends will be connected in a later pass."
            color: KM.Palette.foreground
            opacity: 0.5
            font.pixelSize: 10
            wrapMode: Text.Wrap
        }
    }
}
