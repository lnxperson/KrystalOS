// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Bootloader settings preview. The real bootloader backend will be added later.
import QtQuick
import qs.common as KM

KM.KrystalSettingsPage {
    title: "Bootloader"
    description: "Startup entries, menu timing and boot appearance."

    property int bootTimeout: 5
    property string defaultEntry: "KrystalOS"
    property bool secureBoot: false
    property bool splash: true

    KM.KrystalSettingsSection {
        title: "Boot menu  ·  preview"

        KM.KrystalSettingsSlider {
            label: "Menu timeout"
            description: "Seconds before the default entry starts."
            from: 0
            to: 30
            step: 1
            suffix: " s"
            value: bootTimeout
            onMoved: value => bootTimeout = value
        }

        KM.KrystalSettingsChoice {
            label: "Default entry"
            options: [
                { label: "KrystalOS", value: "KrystalOS" },
                { label: "Fallback", value: "KrystalOS (fallback)" },
                { label: "Windows", value: "Windows" }
            ]
            value: defaultEntry
            onSelected: value => defaultEntry = value
        }
    }

    KM.KrystalSettingsSection {
        title: "Security and appearance  ·  preview"

        KM.KrystalSettingsToggle {
            label: "Secure Boot"
            description: "Require signed boot components."
            value: secureBoot
            onToggled: value => secureBoot = value
        }

        KM.KrystalSettingsToggle {
            label: "Boot splash"
            description: "Show the KrystalOS logo while starting."
            value: splash
            onToggled: value => splash = value
        }
    }

    KM.KrystalSettingsSection {
        title: "Status"

        Text {
            width: parent.width
            text: "Preview only. Bootloader detection and writing will be added once the privileged backend is available."
            color: KM.Palette.foreground
            opacity: 0.5
            font.pixelSize: 10
            wrapMode: Text.Wrap
        }
    }
}
