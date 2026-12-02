// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Windows 11-style Start menu built from real installed desktop entries and the
// real XDG recently-used file list. It is a view only: opening Search, launching
// apps and closing are delegated to shared state.
import QtQuick
import qs.common as LM

Item {
    id: root

    readonly property int searchBarHeight: 44
    readonly property int headerHeight: 26
    readonly property int recommendedHeight: 104
    readonly property int footerHeight: 48

    Column {
        anchors {
            fill: parent
            margins: LM.Metrics.spaceLg
        }
        spacing: LM.Metrics.spaceMd

        Rectangle {
            width: parent.width
            height: root.searchBarHeight
            radius: 22
            color: LM.Environment.glass
                ? LM.Palette.pillTint : LM.Palette.surface
            border {
                width: 1
                color: LM.Palette.pillBorder
            }

            LM.LuminIcon {
                anchors {
                    left: parent.left
                    leftMargin: LM.Metrics.spaceMd
                    verticalCenter: parent.verticalCenter
                }
                name: "search"
                size: 20
                iconColor: LM.Palette.foreground
            }

            Text {
                anchors {
                    left: parent.left
                    leftMargin: LM.Metrics.spaceLg * 3
                    right: parent.right
                    rightMargin: LM.Metrics.spaceMd
                    verticalCenter: parent.verticalCenter
                }
                text: "Search installed apps"
                color: LM.Palette.foreground
                opacity: 0.62
                elide: Text.ElideRight
                font.pixelSize: 13
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: LM.LuminDockState.open("search")
            }
        }

        Item {
            width: parent.width
            height: root.headerHeight

            Text {
                anchors {
                    left: parent.left
                    verticalCenter: parent.verticalCenter
                }
                text: "Pinned apps"
                color: LM.Palette.foreground
                font {
                    pixelSize: 13
                    bold: true
                }
            }

            Item {
                anchors {
                    right: parent.right
                    verticalCenter: parent.verticalCenter
                }
                width: 72
                height: parent.height

                Text {
                    anchors {
                        right: parent.right
                        verticalCenter: parent.verticalCenter
                    }
                    text: "All apps"
                    color: LM.Palette.foreground
                    opacity: allAppsMouse.containsMouse ? 1 : 0.62
                    font.pixelSize: 11
                }

                MouseArea {
                    id: allAppsMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: LM.LuminDockState.open("search")
                }
            }
        }

        Flickable {
            id: appFlickable
            width: parent.width
            height: Math.min(
                250,
                Math.max(
                    96,
                    parent.height - root.searchBarHeight - root.headerHeight * 2
                        - root.recommendedHeight - root.footerHeight
                        - LM.Metrics.spaceMd * 4
                )
            )
            clip: true
            contentWidth: width
            contentHeight: contentColumn.implicitHeight

            Column {
                id: contentColumn
                width: parent.width
                spacing: LM.Metrics.spaceSm

                Grid {
                    id: appGrid
                    width: parent.width
                    columns: 8
                    spacing: LM.Metrics.spaceSm

                    Repeater {
                        model: LM.LuminAppModel.apps

                        Item {
                            width: (appGrid.width - appGrid.spacing * 7) / 8
                            height: 78

                            // The rounded square is hover feedback only. Pinned
                            // icons sit directly on the Start surface otherwise.
                            LM.LuminHoverBackplate {
                                anchors.fill: parent
                                radius: 10
                                hovered: appMouse.containsMouse
                            }

                            Column {
                                anchors.centerIn: parent
                                spacing: LM.Metrics.spaceSm

                                LM.AppIcon {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    icon: modelData.icon
                                    desktopId: modelData.id
                                    size: 18
                                }

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    width: Math.min(104, appGrid.width / 8 - 10)
                                    text: modelData.name
                                    color: LM.Palette.foreground
                                    font.pixelSize: 10
                                    elide: Text.ElideRight
                                    maximumLineCount: 1
                                    horizontalAlignment: Text.AlignHCenter
                                }
                            }

                            MouseArea {
                                id: appMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (mouse.button === Qt.RightButton) {
                                        const point = mapToItem(root, mouse.x, mouse.y);
                                        contextMenu.show(point.x, point.y, modelData);
                                        return;
                                    }
                                    LM.LuminAppModel.launch(modelData);
                                    LM.LuminDockState.close();
                                }
                            }
                        }
                    }
                }

                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: LM.LuminAppModel.ready
                        ? "No installed applications found"
                        : "Scanning installed applications…"
                    color: LM.Palette.foreground
                    opacity: 0.55
                    font.pixelSize: 12
                    visible: LM.LuminAppModel.apps.length === 0
                }
            }
        }

        Item {
            width: parent.width
            height: root.headerHeight

            Text {
                anchors {
                    left: parent.left
                    verticalCenter: parent.verticalCenter
                }
                text: "Recommended"
                color: LM.Palette.foreground
                font {
                    pixelSize: 13
                    bold: true
                }
            }

            Item {
                anchors {
                    right: parent.right
                    verticalCenter: parent.verticalCenter
                }
                width: 80
                height: parent.height

                Text {
                    anchors {
                        right: parent.right
                        verticalCenter: parent.verticalCenter
                    }
                    text: "Open Files"
                    color: LM.Palette.foreground
                    opacity: filesMouse.containsMouse ? 1 : 0.62
                    font.pixelSize: 11
                }

                MouseArea {
                    id: filesMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        LM.LuminNativeApps.launch("files");
                        LM.LuminDockState.close();
                    }
                }
            }
        }

        Item {
            width: parent.width
            height: root.recommendedHeight

            Grid {
                id: recentGrid
                width: parent.width
                columns: 2
                spacing: LM.Metrics.spaceSm

                Repeater {
                    model: LM.LuminRecentModel.files

                    Item {
                        width: (recentGrid.width - recentGrid.spacing) / 2
                        height: 44

                        LM.LuminHoverBackplate {
                            anchors.fill: parent
                            radius: 10
                            hovered: recentMouse.containsMouse
                        }

                        Row {
                            anchors {
                                left: parent.left
                                leftMargin: LM.Metrics.spaceSm
                                verticalCenter: parent.verticalCenter
                            }
                            spacing: LM.Metrics.spaceSm

                            LM.FileIcon {
                                width: 20
                                height: 20
                                name: modelData.name
                            }

                            Text {
                                width: Math.max(
                                    0,
                                    (recentGrid.width - recentGrid.spacing) / 2
                                        - LM.Metrics.spaceSm * 3 - 20
                                )
                                text: modelData.name
                                color: LM.Palette.foreground
                                font.pixelSize: 11
                                elide: Text.ElideRight
                                maximumLineCount: 1
                            }
                        }

                        MouseArea {
                            id: recentMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                LM.LuminRecentModel.launch(modelData.path);
                                LM.LuminDockState.close();
                            }
                        }
                    }
                }
            }

            Text {
                anchors.centerIn: parent
                text: LM.LuminRecentModel.ready
                    ? "No recent files yet" : "Reading recent files…"
                color: LM.Palette.foreground
                opacity: 0.55
                font.pixelSize: 12
                visible: LM.LuminRecentModel.files.length === 0
            }
        }

        // Footer: native LuminOS apps on the left, power controls on the right.
        // Every backplate here is hover feedback only.
        Item {
            width: parent.width
            height: root.footerHeight

            Row {
                anchors {
                    left: parent.left
                    verticalCenter: parent.verticalCenter
                }
                spacing: LM.Metrics.spaceSm

                Repeater {
                    model: LM.LuminNativeApps.apps

                    Item {
                        width: 44
                        height: 44

                        LM.LuminHoverBackplate {
                            anchors.fill: parent
                            radius: 12
                            hovered: nativeMouse.containsMouse
                        }

                        LM.LuminIcon {
                            anchors.centerIn: parent
                            name: modelData.icon
                            size: 22
                            iconColor: LM.Palette.foreground
                        }

                        Text {
                            anchors {
                                bottom: parent.top
                                bottomMargin: 4
                                horizontalCenter: parent.horizontalCenter
                            }
                            text: modelData.name
                            color: LM.Palette.foreground
                            font.pixelSize: 10
                            visible: nativeMouse.containsMouse
                        }

                        MouseArea {
                            id: nativeMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (mouse.button === Qt.RightButton) {
                                    const point = mapToItem(root, mouse.x, mouse.y);
                                    contextMenu.show(point.x, point.y, modelData);
                                    return;
                                }
                                LM.LuminNativeApps.launch(modelData.id);
                                LM.LuminDockState.close();
                            }
                        }
                    }
                }
            }

            Row {
                anchors {
                    right: parent.right
                    verticalCenter: parent.verticalCenter
                }
                spacing: LM.Metrics.spaceSm

                Repeater {
                    model: [
                        { kind: "sleep", label: "Sleep" },
                        { kind: "restart", label: "Restart" },
                        { kind: "power", label: "Shut down" }
                    ]

                    Item {
                        width: 44
                        height: 44

                        LM.LuminHoverBackplate {
                            anchors.fill: parent
                            radius: 12
                            hovered: powerMouse.containsMouse
                        }

                        LM.DockIcon {
                            anchors.centerIn: parent
                            kind: modelData.kind
                            size: 20
                            iconColor: modelData.kind === "power"
                                ? LM.Palette.dangerHover : LM.Palette.foreground
                        }

                        Text {
                            anchors {
                                bottom: parent.top
                                bottomMargin: 4
                                horizontalCenter: parent.horizontalCenter
                            }
                            text: modelData.label
                            color: LM.Palette.foreground
                            font.pixelSize: 10
                            visible: powerMouse.containsMouse
                        }

                        MouseArea {
                            id: powerMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: LM.LuminDockState.close()
                        }
                    }
                }
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        z: 10
        visible: contextMenu.open
        enabled: contextMenu.open
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: contextMenu.close()
        onWheel: contextMenu.close()
    }

    LM.LuminStartContextMenu {
        id: contextMenu
        anchorItem: root
        maxX: root.width
        maxY: root.height
    }

    Connections {
        target: LM.LuminDockState
        function onMenuChanged() {
            if (LM.LuminDockState.menu !== "start")
                contextMenu.close();
        }
    }
}
