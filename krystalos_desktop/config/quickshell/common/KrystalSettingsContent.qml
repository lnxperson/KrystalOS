// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Krystal Settings control center. The shell owns the header, search, sidebar
// highlight and page transitions; each category is a separate page file.
import QtQuick
import qs.common as KM

Rectangle {
    id: root

    property int page: 0
    property string query: ""
    property bool pageSwapping: false

    readonly property var pages: [
        { title: "Appearance", subtitle: "Wallpaper, accent, transparency and radii",
          icon: "◐", source: "KrystalSettingsAppearancePage.qml",
          keywords: "wallpaper colour color opacity radius" },
        { title: "Themes", subtitle: "Ready-made appearance presets",
          icon: "✦", source: "KrystalSettingsThemesPage.qml",
          keywords: "preset theme style" },
        { title: "Panel", subtitle: "Placement, sizes, elements and clock",
          icon: "▤", source: "KrystalSettingsPanelPage.qml",
          keywords: "bar top bottom height visibility" },
        { title: "Dock", subtitle: "Placement, icon geometry and search bar",
          icon: "▣", source: "KrystalSettingsDockPage.qml",
          keywords: "apps icons spacing hover" },
        { title: "Default apps", subtitle: "Preferred applications for common actions",
          icon: "◆", source: "KrystalSettingsDefaultAppsPage.qml",
          keywords: "browser terminal files editor" },
        { title: "Calendar & clock", subtitle: "Formats, size and popup content",
          icon: "▦", source: "KrystalSettingsCalendarPage.qml",
          keywords: "date time media notifications" },
        { title: "Effects", subtitle: "Window animations and compositor effects",
          icon: "✧", source: "KrystalSettingsEffectsPage.qml",
          keywords: "blur animations shadows" },
        { title: "Recording & screenshots", subtitle: "Capture defaults and replay buffer",
          icon: "●", source: "KrystalSettingsCapturePage.qml",
          keywords: "video screenshot replay recorder" },
        { title: "Bootloader", subtitle: "Startup entries and boot menu behavior",
          icon: "⏻", source: "KrystalSettingsBootloaderPage.qml",
          keywords: "boot grub timeout secure boot" },
        { title: "About", subtitle: "Session details, storage and reset",
          icon: "●", source: "KrystalSettingsAboutPage.qml",
          keywords: "version reset config" }
    ]

    readonly property var filteredPages: {
        const q = root.query.trim().toLowerCase();
        if (!q)
            return root.pages;
        return root.pages.filter(p =>
            (p.title + " " + p.subtitle + " " + p.keywords).toLowerCase()
                .includes(q));
    }

    readonly property var currentPage: root.pages[root.page] || root.pages[0]
    readonly property int navIndex: {
        for (let i = 0; i < root.filteredPages.length; i++) {
            if (root.filteredPages[i] === root.currentPage)
                return i;
        }
        return -1;
    }

    radius: 16
    color: KM.Palette.glass
        ? (KM.KrystalTheme.light ? "#e6f5f6f8" : "#d911141b")
        : KM.Palette.surface
    border {
        width: 1
        color: KM.Palette.pillBorder
    }

    onPageChanged: {
        root.pageSwapping = true;
        pageSwapTimer.restart();
    }

    Timer {
        id: pageSwapTimer
        interval: 90
        repeat: false
        onTriggered: root.pageSwapping = false
    }

    Column {
        anchors {
            fill: parent
            margins: 18
        }
        spacing: 12

        // Header
        Row {
            width: parent.width
            height: 42
            spacing: 10

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "⚙"
                color: KM.Palette.accent
                font.pixelSize: 22
            }

            Column {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.max(0, parent.width - search.width - 52)
                spacing: 1

                Text {
                    text: "Settings / " + root.currentPage.title
                    color: KM.Palette.foreground
                    font.pixelSize: 16
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                }

                Text {
                    text: root.currentPage.subtitle
                    color: KM.Palette.foreground
                    opacity: 0.5
                    font.pixelSize: 10
                    elide: Text.ElideRight
                }
            }

            Rectangle {
                id: search
                anchors.verticalCenter: parent.verticalCenter
                width: 250
                height: 32
                radius: 8
                color: KM.Palette.surface
                border {
                    width: 1
                    color: searchInput.activeFocus
                        ? KM.Palette.accent : KM.Palette.pillBorder
                }

                Text {
                    anchors {
                        left: parent.left
                        leftMargin: 9
                        verticalCenter: parent.verticalCenter
                    }
                    text: "⌕"
                    color: KM.Palette.foreground
                    opacity: 0.45
                    font.pixelSize: 13
                }

                TextInput {
                    id: searchInput
                    anchors {
                        left: parent.left
                        leftMargin: 28
                        right: parent.right
                        rightMargin: 9
                        verticalCenter: parent.verticalCenter
                    }
                    text: root.query
                    color: KM.Palette.foreground
                    font.pixelSize: 10
                    selectByMouse: true
                    clip: true
                    onTextEdited: root.query = text
                }

                Text {
                    anchors {
                        left: parent.left
                        leftMargin: 28
                        verticalCenter: parent.verticalCenter
                    }
                    text: "Search settings"
                    color: KM.Palette.foreground
                    opacity: 0.35
                    font.pixelSize: 10
                    visible: searchInput.text.length === 0
                }
            }
        }

        Rectangle {
            width: parent.width
            height: 1
            color: KM.Palette.pillBorder
        }

        // Body
        Row {
            width: parent.width
            height: parent.height - 108

            Item {
                id: sidebar
                width: 206
                height: parent.height

                Rectangle {
                    id: navHighlight
                    x: 0
                    y: root.navIndex >= 0 ? root.navIndex * 47 : 0
                    width: sidebar.width
                    height: 44
                    radius: 9
                    color: KM.KrystalPanelTheme.active
                    visible: root.navIndex >= 0

                    Behavior on y {
                        NumberAnimation {
                            duration: KM.Metrics.animationMs
                            easing.type: Easing.OutCubic
                        }
                    }
                }

                Flickable {
                    anchors.fill: parent
                    clip: true
                    contentHeight: navColumn.implicitHeight
                    boundsBehavior: Flickable.StopAtBounds

                    Column {
                        id: navColumn
                        width: parent.width
                        spacing: 3

                        Repeater {
                            model: root.filteredPages

                            Rectangle {
                                id: nav
                                required property int index
                                readonly property var pageData: root.filteredPages[index]
                                width: navColumn.width
                                height: 44
                                radius: 9
                                color: "transparent"

                                Text {
                                    anchors {
                                        left: parent.left
                                        leftMargin: 10
                                        verticalCenter: parent.verticalCenter
                                    }
                                    text: nav.pageData.icon
                                    color: root.currentPage === nav.pageData
                                        ? KM.Palette.accent : KM.Palette.foreground
                                    opacity: root.currentPage === nav.pageData ? 1 : 0.55
                                    font.pixelSize: 13
                                }

                                Column {
                                    anchors {
                                        left: parent.left
                                        leftMargin: 32
                                        right: parent.right
                                        rightMargin: 8
                                        verticalCenter: parent.verticalCenter
                                    }
                                    spacing: 1

                                    Text {
                                        text: nav.pageData.title
                                        color: KM.Palette.foreground
                                        font.pixelSize: 11
                                        font.weight: root.currentPage === nav.pageData
                                            ? Font.DemiBold : Font.Normal
                                        elide: Text.ElideRight
                                    }
                                    Text {
                                        text: nav.pageData.subtitle
                                        color: KM.Palette.foreground
                                        opacity: 0.4
                                        font.pixelSize: 8
                                        elide: Text.ElideRight
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        for (let i = 0; i < root.pages.length; i++) {
                                            if (root.pages[i] === nav.pageData)
                                                root.page = i;
                                        }
                                    }
                                }
                            }
                        }

                        Text {
                            width: parent.width
                            visible: root.filteredPages.length === 0
                            text: "No matching settings"
                            color: KM.Palette.foreground
                            opacity: 0.45
                            font.pixelSize: 10
                            horizontalAlignment: Text.AlignHCenter
                            topPadding: 20
                        }
                    }
                }
            }

            Rectangle {
                width: 1
                height: parent.height
                color: KM.Palette.pillBorder
            }

            Item {
                width: parent.width - sidebar.width - 1
                height: parent.height

                Flickable {
                    id: flick
                    anchors {
                        fill: parent
                        leftMargin: 16
                    }
                    contentWidth: width
                    contentHeight: loader.item ? loader.item.implicitHeight : 0
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    Loader {
                        id: loader
                        width: flick.width
                        source: root.currentPage.source
                        opacity: root.pageSwapping ? 0 : 1
                        x: 6 * (1 - opacity)

                        Behavior on opacity {
                            NumberAnimation {
                                duration: KM.Metrics.animationMs
                                easing.type: Easing.OutCubic
                            }
                        }
                    }
                }
            }
        }

        Rectangle {
            width: parent.width
            height: 1
            color: KM.Palette.pillBorder
        }

        Row {
            width: parent.width
            height: 16

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Changes save automatically"
                color: KM.Palette.foreground
                opacity: 0.4
                font.pixelSize: 9
            }

            Item {
                width: parent.width - 220
                height: 1
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Krystal Settings v" + KM.KrystalSettings.version
                color: KM.Palette.foreground
                opacity: 0.4
                font.pixelSize: 9
            }
        }
    }
}
