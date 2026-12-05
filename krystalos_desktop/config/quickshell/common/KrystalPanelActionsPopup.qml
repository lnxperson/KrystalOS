// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Placeholder quick-action popup for the panel status monitor. Bluetooth,
// Wi-Fi and the other controls are visual only until the real action backend
// and the final design land.
import QtQuick
import qs.common as KM

Item {
    id: root

    width: 320
    height: 248

    property var actions: [
        { label: "Wi-Fi", glyph: "≋", on: true },
        { label: "Bluetooth", glyph: "ᛒ", on: false },
        { label: "Night Light", glyph: "◐", on: false },
        { label: "Sound", glyph: "◖", on: true }
    ]

    Column {
        anchors.fill: parent
        spacing: KM.Metrics.spaceSm

        Item {
            width: parent.width
            height: 30

            Text {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                text: "Quick actions"
                color: KM.Palette.foreground
                font.pixelSize: 14
                font.weight: Font.DemiBold
            }

            Text {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: "placeholder"
                color: KM.Palette.foreground
                opacity: 0.45
                font.pixelSize: 10
            }
        }

        Grid {
            width: parent.width
            columns: 2
            spacing: KM.Metrics.spaceSm

            Repeater {
                model: root.actions

                Rectangle {
                    id: tile
                    required property int index
                    readonly property var entry: root.actions[index] || ({})
                    width: (parent.width - parent.spacing) / 2
                    height: 82
                    radius: 12
                    color: tile.entry.on ? KM.Palette.accent : KM.Palette.controlHover
                    opacity: tile.entry.on ? 0.85 : 0.65
                    border {
                        width: 1
                        color: tile.entry.on ? KM.Palette.accent
                            : KM.Palette.pillBorder
                    }

                    Column {
                        anchors {
                            left: parent.left
                            leftMargin: KM.Metrics.spaceMd
                            verticalCenter: parent.verticalCenter
                        }
                        spacing: 4

                        Text {
                            text: tile.entry.glyph || ""
                            color: tile.entry.on ? KM.Palette.surface
                                : KM.Palette.foreground
                            font.pixelSize: 22
                        }
                        Text {
                            text: tile.entry.label || ""
                            color: tile.entry.on ? KM.Palette.surface
                                : KM.Palette.foreground
                            font.pixelSize: 11
                            font.weight: Font.DemiBold
                        }
                        Text {
                            text: tile.entry.on ? "On" : "Off"
                            color: tile.entry.on ? KM.Palette.surface
                                : KM.Palette.foreground
                            opacity: 0.65
                            font.pixelSize: 9
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            const next = root.actions.slice();
                            next[tile.index] = {
                                label: tile.entry.label,
                                glyph: tile.entry.glyph,
                                on: !tile.entry.on
                            };
                            root.actions = next;
                        }
                    }
                }
            }
        }
    }
}
