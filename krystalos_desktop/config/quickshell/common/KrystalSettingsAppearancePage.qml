// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Appearance page: wallpaper, accent colour, transparency and corner radii.
import QtQuick
import qs.common as KM

KM.KrystalSettingsPage {
    title: "Appearance"
    description: "Wallpaper and the shared KrystalOS visual language."

    KM.KrystalSettingsSection {
        title: "Mode"

        KM.KrystalSettingsChoice {
            label: "Appearance"
            description: "Applies to KrystalOS, Qt and GTK applications."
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
            description: "Glass, blur and translucent surfaces. Off uses solid panels and icons."
            value: KM.KrystalTheme.transparency
            onToggled: value => {
                KM.KrystalTheme.transparency = value;
                KM.KrystalSettings.save();
            }
        }
    }

    KM.KrystalSettingsSection {
        title: "Wallpaper"

        KM.KrystalSettingsTextField {
            label: "Normal mode wallpaper"
            description: "Absolute path or file URL. Empty restores the default."
            value: KM.KrystalIcons.wallpaperOverrides.normal || ""
            placeholder: "Default dark wallpaper"
            onCommitted: value => {
                if (value.length > 0)
                    KM.KrystalIcons.setWallpaper("normal", value);
                else
                    KM.KrystalIcons.clearWallpaper("normal");
                KM.KrystalSettings.save();
            }
        }

        KM.KrystalSettingsTextField {
            label: "Light mode wallpaper"
            description: "Absolute path or file URL. Empty restores the default."
            value: KM.KrystalIcons.wallpaperOverrides.light || ""
            placeholder: "Default light wallpaper"
            onCommitted: value => {
                if (value.length > 0)
                    KM.KrystalIcons.setWallpaper("light", value);
                else
                    KM.KrystalIcons.clearWallpaper("light");
                KM.KrystalSettings.save();
            }
        }
    }

    KM.KrystalSettingsSection {
        title: "Accent colour"

        KM.KrystalSettingsChoice {
            label: "Preset"
            options: [
                { label: "Ocean", value: "#7cc7f5" },
                { label: "Mint", value: "#8bd5c2" },
                { label: "Lavender", value: "#c6a0e8" },
                { label: "Rose", value: "#e78a8a" },
                { label: "Amber", value: "#e6c384" }
            ]
            value: String(KM.KrystalPanelTheme.accent).toLowerCase()
            onSelected: value => {
                KM.KrystalPanelTheme.accent = value;
                KM.Palette.accent = value;
                KM.KrystalSettings.save();
            }
        }

        KM.KrystalSettingsTextField {
            label: "Custom accent"
            description: "Hex colour such as #7cc7f5."
            value: String(KM.KrystalPanelTheme.accent)
            placeholder: "#7cc7f5"
            onCommitted: value => {
                if (/^#[0-9a-fA-F]{6,8}$/.test(value)) {
                    KM.KrystalPanelTheme.accent = value;
                    KM.Palette.accent = value;
                    KM.KrystalSettings.save();
                }
            }
        }
    }

    KM.KrystalSettingsSection {
        title: "Transparency and shape"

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
}
