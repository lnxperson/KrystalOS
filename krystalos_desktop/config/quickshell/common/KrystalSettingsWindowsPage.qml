// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Window and title-bar settings. The preview uses the same TitleBar component
// as the shell, so it shows exactly how the mode and transparency switch apply
// to both native KrystalOS windows and KWin-decorated application windows.
import QtQuick
import qs.common as KM

KM.KrystalSettingsPage {
    title: "Windows"
    description: "Title bar appearance, decorations and window behaviour."

    KM.KrystalSettingsSection {
        title: "Title bar preview"
        subtitle: "Changes here also apply to every KWin-decorated window and to the shell's own title bars."

        Rectangle {
            width: parent.width
            height: 104
            radius: 10
            color: "transparent"
            border {
                width: 1
                color: KM.Palette.pillBorder
            }
            clip: true

            KM.TitleBar {
                anchors {
                    left: parent.left
                    right: parent.right
                    top: parent.top
                }
                title: "Krystal Files — Documents"
                showBackground: true
                controlsPill: true
            }

            Rectangle {
                anchors {
                    left: parent.left
                    right: parent.right
                    top: parent.top
                    topMargin: 32
                    bottom: parent.bottom
                }
                radius: 10
                color: KM.Palette.surface
                border {
                    width: 1
                    color: KM.Palette.pillBorder
                }

                Text {
                    anchors.centerIn: parent
                    text: KM.KrystalTheme.light ? "Light window content"
                        : "Dark window content"
                    color: KM.Palette.foreground
                    opacity: 0.45
                    font.pixelSize: 10
                }
            }
        }

        KM.KrystalSettingsChoice {
            label: "Appearance"
            description: "Dark or light title bars, window content and shell surfaces."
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
            description: "Blur and glass on window title bars, panels and popups."
            value: KM.KrystalTheme.transparency
            onToggled: value => {
                KM.KrystalTheme.transparency = value;
                KM.KrystalSettings.save();
            }
        }
    }

    KM.KrystalSettingsSection {
        title: "Decorations"
        subtitle: "KrystalOS uses a server-side KWin decoration so dragging, resizing and stacking stay native."

        Text {
            width: parent.width
            text: "KWin title bars read their colours from a private KrystalOS colour scheme. "
                + "Transparency is carried as the title-bar alpha, so switching it here updates "
                + "existing windows without restarting them."
            color: KM.Palette.foreground
            opacity: 0.55
            font.pixelSize: 10
            wrapMode: Text.Wrap
        }
    }
}
