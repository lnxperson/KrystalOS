// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Shared KrystalOS dock content. The window base owns the layer-shell surface and
// its placement, so this component is only the visible pill. Keeping the
// surface no larger than the pill also stops it from swallowing input meant
// for ordinary windows.
import QtQuick
import qs.common as KM

Item {
    id: root

    readonly property alias dockItem: dockFrame
    // Real compositor windows, one entry per application with its windows
    // grouped together. Reading KrystalDockRunning.build() also registers the
    // WindowModel revision and installed-app model as binding dependencies.
    readonly property var runningEntries: KM.KrystalDockRunning.build()
    // Shell controls first, then pins, then running apps that are not already
    // pinned. A pinned app gets a running dot without appearing twice.
    readonly property var entries: {
        const controls = KM.KrystalDockApps.dockEntries;
        const pins = KM.KrystalDockPins.entries;
        const running = root.runningEntries;

        const runningByDesktop = {};
        for (const group of running) {
            if (group.desktopId)
                runningByDesktop[group.desktopId] = group;
        }

        const pinnedDesktop = {};
        const decoratedPins = [];
        for (const pin of pins) {
            const group = pin.desktopId ? runningByDesktop[pin.desktopId] : null;
            if (pin.desktopId)
                pinnedDesktop[pin.desktopId] = true;
            decoratedPins.push({
                id: pin.id,
                label: pin.label,
                icon: pin.icon,
                desktopId: pin.desktopId,
                desktopFile: pin.desktopFile,
                nativeId: pin.nativeId,
                menu: pin.menu,
                running: !!group,
                active: group ? group.active : false,
                winIds: group ? group.winIds : [],
                pids: group ? group.pids : [],
                winCount: group ? group.winCount : 0
            });
        }

        const extras = running.filter(group =>
            !group.desktopId || !pinnedDesktop[group.desktopId]);
        return controls.concat(decoratedPins, extras);
    }
    readonly property real contentWidth: row.implicitWidth + dockFrame.padding * 2
    readonly property real contentHeight: row.implicitHeight + dockFrame.padding * 2

    visible: KM.KrystalDockSettings.enabled

    Rectangle {
        id: dockFrame
        readonly property real padding: KM.Metrics.spaceSm
        readonly property bool vertical: KM.KrystalDockSettings.edge === "left"
            || KM.KrystalDockSettings.edge === "right"

        anchors.fill: parent
        radius: width < height ? width / 2 : height / 2
        color: KM.Environment.glass ? KM.Palette.glassTint : KM.Palette.pillTint
        border {
            width: 1
            color: KM.Palette.pillBorder
        }

        Grid {
            id: row
            anchors.centerIn: parent
            columns: dockFrame.vertical ? 1 : root.entries.length
            rows: dockFrame.vertical ? root.entries.length : 1
            spacing: KM.KrystalDockSettings.spacing

            Repeater {
                model: root.entries

                Item {
                    id: cell
                    width: Math.max(KM.KrystalDockSettings.backplateSize,
                                    KM.KrystalDockSettings.iconSize) + KM.Metrics.spaceSm
                    height: width

                    property bool menuActive: !!modelData.menu
                        && KM.KrystalDockState.menu === modelData.menu
                    property bool running: modelData.running === true
                    property bool active: menuActive
                        || (running && modelData.active === true)
                    property bool bundledIcon: !!modelData.menu || !!modelData.nativeId
                    property bool hovered: buttonMouse.containsMouse

                    Rectangle {
                        id: buttonSurface
                        anchors.centerIn: parent
                        width: KM.KrystalDockSettings.backplateSize
                        height: width
                        radius: KM.KrystalDockSettings.iconRadius
                        color: cell.active || cell.hovered
                            ? KM.Palette.accent : KM.Palette.controlHover
                        opacity: cell.active || cell.hovered ? 0.9 : 0.6
                        scale: cell.hovered ? KM.KrystalDockSettings.hoverScale : 1

                        Behavior on scale {
                            NumberAnimation {
                                duration: KM.Metrics.animationMs
                                easing.type: Easing.OutBack
                            }
                        }

                        KM.KrystalIcon {
                            anchors.centerIn: parent
                            visible: cell.bundledIcon
                            name: modelData.nativeId || modelData.icon
                            size: KM.KrystalDockSettings.iconSize
                            iconColor: cell.active || cell.hovered
                                ? KM.Palette.surface : KM.Palette.foreground
                        }

                        KM.AppIcon {
                            anchors.centerIn: parent
                            visible: !cell.bundledIcon
                            icon: modelData.icon
                            desktopId: modelData.desktopId || modelData.id
                            size: KM.KrystalDockSettings.iconSize
                        }
                    }

                    Rectangle {
                        anchors {
                            horizontalCenter: parent.horizontalCenter
                            bottom: parent.bottom
                            bottomMargin: 1
                        }
                        width: 4
                        height: 4
                        radius: 2
                        color: cell.active ? KM.Palette.accent : KM.Palette.foreground
                        opacity: cell.active ? 1 : 0.65
                        visible: cell.running
                    }

                    KM.DockTooltip {
                        anchors {
                            horizontalCenter: parent.horizontalCenter
                            bottom: parent.top
                            bottomMargin: KM.Metrics.spaceXs
                        }
                        text: modelData.label
                        shown: KM.KrystalDockSettings.showTooltips && cell.hovered
                    }

                    MouseArea {
                        id: buttonMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        cursorShape: Qt.PointingHandCursor
                        onClicked: event => {
                            if (event.button === Qt.RightButton) {
                                if (modelData.running) {
                                    const point = buttonMouse.mapToItem(
                                        dockFrame, event.x, event.y);
                                    contextMenu.show(dockFrame, point, modelData);
                                }
                                return;
                            }
                            if (modelData.menu) {
                                KM.KrystalDockState.toggle(modelData.menu);
                            } else if (modelData.nativeId) {
                                KM.KrystalNativeApps.launch(modelData.nativeId);
                            } else if (modelData.running) {
                                KM.KrystalDockRunning.activate(modelData);
                            } else {
                                KM.KrystalAppModel.launch(modelData);
                            }
                        }
                    }
                }
            }
        }
    }

    KM.KrystalDockContextMenu {
        id: contextMenu
        anchorItem: dockFrame
    }

    Connections {
        target: KM.KrystalDockState
        function onMenuChanged() { contextMenu.close(); }
    }

    Component.onCompleted: {
        console.log("[KrystalOS] dock created — edge=" + KM.KrystalDockSettings.edge);
    }
}
