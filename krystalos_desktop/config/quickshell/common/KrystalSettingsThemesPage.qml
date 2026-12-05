// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Appearance presets. Each card previews a small panel and applies its accent,
// opacity and radii to the live theme.
import QtQuick
import qs.common as KM

KM.KrystalSettingsPage {
    id: themesPage

    title: "Themes"
    description: "Ready-made looks for the panel and the rest of the shell."

    readonly property var presets: [
        { name: "Cyan1de", description: "Cool blue glass with compact pills",
          accent: "#7cc7f5", opacity: 0.30, radius: 12, control: 8 },
        { name: "Mint glass", description: "Soft green accent and rounder pills",
          accent: "#8bd5c2", opacity: 0.28, radius: 14, control: 9 },
        { name: "Warm ember", description: "Amber highlight with a softer tint",
          accent: "#e6c384", opacity: 0.24, radius: 14, control: 9 },
        { name: "Rose quartz", description: "Rose accent with light glass",
          accent: "#e78a8a", opacity: 0.26, radius: 16, control: 10 }
    ]

    Grid {
        width: parent.width
        columns: 2
        spacing: 12

        Repeater {
            model: themesPage.presets

            Rectangle {
                id: card
                required property int index
                readonly property var preset: themesPage.presets[index]
                width: (parent.width - parent.spacing) / 2
                height: 148
                radius: 14
                color: KM.Palette.controlHover
                border {
                    width: 1
                    color: KM.Palette.pillBorder
                }

                Column {
                    anchors {
                        fill: parent
                        margins: 14
                    }
                    spacing: 8

                    Row {
                        width: parent.width

                        Text {
                            text: card.preset.name
                            color: KM.Palette.foreground
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                        }

                        Item {
                            width: parent.width - 90
                            height: 1
                        }

                        Rectangle {
                            width: 14
                            height: 14
                            radius: 7
                            anchors.verticalCenter: parent.verticalCenter
                            color: card.preset.accent
                            border {
                                width: 1
                                color: KM.Palette.pillBorder
                            }
                        }
                    }

                    Text {
                        width: parent.width
                        text: card.preset.description
                        color: KM.Palette.foreground
                        opacity: 0.5
                        font.pixelSize: 9
                        wrapMode: Text.Wrap
                    }

                    Rectangle {
                        width: parent.width
                        height: 26
                        radius: 8
                        color: KM.Palette.surface
                        border {
                            width: 1
                            color: KM.Palette.pillBorder
                        }

                        Row {
                            anchors {
                                left: parent.left
                                leftMargin: 5
                                verticalCenter: parent.verticalCenter
                            }
                            spacing: 4

                            Repeater {
                                model: [30, 22, 58]

                                Rectangle {
                                    required property int index
                                    width: [30, 22, 58][index]
                                    height: 16
                                    radius: 5
                                    color: index === 0
                                        ? card.preset.accent : KM.Palette.controlHover
                                }
                            }
                        }
                    }

                    Row {
                        width: parent.width
                        spacing: 8

                        Item {
                            width: parent.width - apply.width
                            height: 1
                        }

                        KM.KrystalSettingsButton {
                            id: apply
                            label: "Apply"
                            onClicked: {
                                KM.KrystalPanelTheme.accent = card.preset.accent;
                                KM.Palette.accent = card.preset.accent;
                                KM.KrystalPanelTheme.pillOpacity = card.preset.opacity;
                                KM.KrystalPanelTheme.pillRadius = card.preset.radius;
                                KM.KrystalPanelTheme.controlRadius = card.preset.control;
                                KM.KrystalSettings.save();
                            }
                        }
                    }
                }
            }
        }
    }

    KM.KrystalSettingsSection {
        title: "Shared look"

        Text {
            width: parent.width
            text: "Presets change the accent colour, pill opacity and corner radii used by the panel and shell popups."
            color: KM.Palette.foreground
            opacity: 0.5
            font.pixelSize: 10
            wrapMode: Text.Wrap
        }
    }
}
