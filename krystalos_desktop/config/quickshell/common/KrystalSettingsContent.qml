// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Krystal Settings main view. Pages are separate files so new categories can be
// added without growing this shell.
import QtQuick
import qs.common as KM

Rectangle {
    id: root

    property int page: 0

    readonly property var pages: [
        { key: "appearance", label: "Appearance", glyph: "◐", source: "KrystalSettingsAppearancePage.qml" },
        { key: "panel", label: "Panel", glyph: "▤", source: "KrystalSettingsPanelPage.qml" },
        { key: "dock", label: "Dock", glyph: "▣", source: "KrystalSettingsDockPage.qml" },
        { key: "defaults", label: "Default apps", glyph: "◆", source: "KrystalSettingsDefaultAppsPage.qml" },
        { key: "calendar", label: "Calendar & clock", glyph: "▦", source: "KrystalSettingsCalendarPage.qml" },
        { key: "about", label: "About", glyph: "●", source: "KrystalSettingsAboutPage.qml" }
    ]

    radius: 16
    color: KM.Environment.glass ? "#d911141b" : KM.Palette.surface
    border {
        width: 1
        color: KM.Palette.pillBorder
    }

    Row {
        anchors.fill: parent

        Rectangle {
            width: 228
            height: parent.height
            radius: 16
            color: KM.Palette.controlHover

            Column {
                anchors {
                    fill: parent
                    margins: KM.Metrics.spaceMd
                }
                spacing: 4

                Row {
                    width: parent.width
                    spacing: 9

                    KM.KrystalIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: "settings"
                        size: 22
                    }

                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 1
                        Text {
                            text: "Krystal Settings"
                            color: KM.Palette.foreground
                            font.pixelSize: 14
                            font.weight: Font.DemiBold
                        }
                        Text {
                            text: "v" + KM.KrystalSettings.version
                            color: KM.Palette.foreground
                            opacity: 0.45
                            font.pixelSize: 9
                        }
                    }
                }

                Item { width: 1; height: 12 }

                Repeater {
                    model: root.pages

                    Rectangle {
                        id: nav
                        required property int index
                        readonly property var pageData: root.pages[index]
                        width: parent.width
                        height: 36
                        radius: 9
                        color: root.page === nav.index
                            ? KM.Palette.accent : (navMouse.containsMouse
                                ? KM.Palette.controlHover : "transparent")

                        Text {
                            anchors {
                                left: parent.left
                                leftMargin: 10
                                verticalCenter: parent.verticalCenter
                            }
                            text: nav.pageData.glyph
                            color: root.page === nav.index
                                ? KM.Palette.surface : KM.Palette.foreground
                            font.pixelSize: 12
                        }

                        Text {
                            anchors {
                                left: parent.left
                                leftMargin: 30
                                right: parent.right
                                rightMargin: 8
                                verticalCenter: parent.verticalCenter
                            }
                            text: nav.pageData.label
                            color: root.page === nav.index
                                ? KM.Palette.surface : KM.Palette.foreground
                            font.pixelSize: 11
                            elide: Text.ElideRight
                        }

                        MouseArea {
                            id: navMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.page = nav.index
                        }
                    }
                }
            }
        }

        Item {
            width: parent.width - 228
            height: parent.height

            Flickable {
                id: flick
                anchors {
                    fill: parent
                    margins: KM.Metrics.spaceLg
                }
                contentWidth: width
                contentHeight: loader.item ? loader.item.implicitHeight : 0
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Loader {
                    id: loader
                    width: flick.width
                    source: root.pages[root.page].source
                }
            }
        }
    }
}
