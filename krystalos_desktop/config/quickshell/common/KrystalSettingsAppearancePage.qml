// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Appearance page: mode, transparency, accent picker, wallpaper, radii. The
// Style/Wallpaper tabs mirror the cyan1de settings' appearance sections.
import QtQuick
import qs.common as KM

KM.KrystalSettingsPage {
    id: page

    title: "Appearance"
    description: "Wallpaper, accent colour, transparency and the KrystalOS look."
    property string section: "style"
    readonly property var sectionHints: ({
        style: "Mode, accent colour, glass and shape.",
        wallpaper: "Choose an image, scaling and the wallpaper library."
    })

    Row {
        width: parent.width
        spacing: 10

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "SECTION"
            color: KM.Palette.foreground
            opacity: 0.45
            font.pixelSize: 9
            font.weight: Font.DemiBold
        }

        KM.KrystalSettingsSegmented {
            anchors.verticalCenter: parent.verticalCenter
            options: [
                { label: "Style", value: "style" },
                { label: "Wallpaper", value: "wallpaper" }
            ]
            value: page.section
            onSelected: value => page.section = value
        }

        Item {
            width: Math.max(0, parent.width - 70 - 190 - 260)
            height: 1
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            width: 250
            horizontalAlignment: Text.AlignRight
            text: page.sectionHints[page.section] || ""
            color: KM.Palette.foreground
            opacity: 0.4
            font.pixelSize: 9
            elide: Text.ElideRight
        }
    }

    KM.KrystalSettingsSection {
        visible: page.section === "style"
        title: "Style"

        KM.KrystalSettingsChoice {
            label: "Appearance"
            description: "Applies to KrystalOS, the title bars, Qt and GTK applications."
            options: [
                { label: "Dark", value: "dark" },
                { label: "Light", value: "light" }
            ]
            value: KM.KrystalTheme.mode
            onSelected: value => {
                KM.KrystalTheme.mode = value;
                KM.KrystalSettings.save();
            }
        }

        KM.KrystalSettingsToggle {
            label: "Transparency"
            description: "Glass, blur and translucent surfaces, including window title bars. Off uses solid panels and icons."
            value: KM.KrystalTheme.transparency
            onToggled: value => {
                KM.KrystalTheme.transparency = value;
                KM.KrystalSettings.save();
            }
        }
    }

    KM.KrystalSettingsSection {
        visible: page.section === "style"
        title: "Accent colour"
        subtitle: "Presets, or pick any colour. The accent themes panels, controls, popups and KrystalOS applications."

        KM.KrystalColorPicker {
            width: parent.width
            value: String(KM.KrystalTheme.accent)
            onPicked: value => {
                KM.KrystalTheme.accent = value;
                KM.KrystalSettings.save();
            }
        }
    }

    KM.KrystalSettingsSection {
        visible: page.section === "style"
        title: "Glass and shape"

        KM.KrystalSettingsSlider {
            label: "Pill opacity"
            description: "How strongly panel pills tint the blurred desktop."
            from: 0.05
            to: 0.9
            step: 0.01
            decimals: 2
            value: KM.KrystalPanelTheme.pillOpacity
            onMoved: value => {
                KM.KrystalPanelTheme.pillOpacity = value;
                KM.KrystalSettings.save();
            }
        }

        KM.KrystalSettingsSlider {
            label: "Panel radius"
            from: 0
            to: 24
            step: 1
            suffix: " px"
            value: KM.KrystalPanelTheme.pillRadius
            onMoved: value => {
                KM.KrystalPanelTheme.pillRadius = value;
                KM.KrystalSettings.save();
            }
        }

        KM.KrystalSettingsSlider {
            label: "Control radius"
            from: 0
            to: 18
            step: 1
            suffix: " px"
            value: KM.KrystalPanelTheme.controlRadius
            onMoved: value => {
                KM.KrystalPanelTheme.controlRadius = value;
                KM.KrystalSettings.save();
            }
        }
    }

    KM.KrystalSettingsWallpaperPicker {
        visible: page.section === "wallpaper"
    }
}
