// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Popup for a system-tray item. The top-level DBusMenu is rendered as a small
// drill-down list; submenus replace the list with a Back row. Items without a
// menu get a single Activate row.
import QtQuick
import Quickshell
import qs.common as KM

PopupWindow {
    id: root

    property var anchorItem: null
    property var trayItem: null
    property var currentMenu: null
    property var menuStack: []
    property bool synthetic: false
    property bool open: false

    width: 248
    height: Math.min(400, Math.max(48, content.implicitHeight + KM.Metrics.spaceSm * 2))
    visible: root.open
    color: "transparent"
    surfaceFormat.opaque: false
    grabFocus: true

    anchor.item: root.anchorItem
    anchor.rect.x: root.anchorItem
        ? Math.round(root.anchorItem.width / 2 - root.width / 2)
        : 0
    anchor.rect.y: root.anchorItem ? root.anchorItem.height + 6 : 0

    onOpenChanged: {
        if (root.open) {
            KM.KrystalDockState.openPanelPopup("tray");
        } else {
            root.currentMenu = null;
            root.menuStack = [];
            root.synthetic = false;
            root.trayItem = null;
            KM.KrystalDockState.closePanelPopup();
        }
    }

    Connections {
        target: KM.KrystalDockState
        function onPanelPopupChanged() {
            if (KM.KrystalDockState.panelPopup !== "tray" && root.open)
                root.close();
        }
    }

    function close() { root.open = false; }

    function show(anchor, item) {
        if (!anchor || !item)
            return;
        root.anchorItem = anchor;
        root.trayItem = item;
        root.menuStack = [];
        if (item.menu && item.menu.menu) {
            root.synthetic = false;
            root.currentMenu = item.menu.menu;
            opener.menu = root.currentMenu;
        } else {
            root.synthetic = true;
            root.currentMenu = null;
        }
        root.open = true;
        root.anchor.updateAnchor();
    }

    function openSubmenu(entry) {
        if (!entry || !entry.hasChildren)
            return;
        const next = root.menuStack.slice();
        next.push(root.currentMenu);
        root.menuStack = next;
        root.currentMenu = entry;
        opener.menu = entry;
    }

    function goBack() {
        if (root.menuStack.length === 0)
            return;
        const previous = root.menuStack[root.menuStack.length - 1];
        const next = root.menuStack.slice(0, root.menuStack.length - 1);
        root.menuStack = next;
        root.currentMenu = previous;
        opener.menu = previous;
    }

    function trigger(entry) {
        if (!entry || entry.enabled === false)
            return;
        if (entry.hasChildren) {
            root.openSubmenu(entry);
            return;
        }
        if (typeof entry.sendTriggered === "function")
            entry.sendTriggered();
        root.close();
    }

    QsMenuOpener {
        id: opener
    }

    Rectangle {
        anchors.fill: parent
        radius: KM.Metrics.radius
        color: KM.Environment.glass
            ? KM.Palette.titleBarTint : KM.Palette.surface
        border {
            width: 1
            color: KM.Environment.glass
                ? KM.Palette.titleBarBorder : KM.Palette.pillBorder
        }

        Flickable {
            id: flick
            anchors {
                fill: parent
                margins: KM.Metrics.spaceXs
            }
            contentHeight: content.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            Column {
                id: content
                width: flick.width
                spacing: 2

                Rectangle {
                    width: parent.width
                    height: 30
                    radius: 7
                    visible: root.menuStack.length > 0
                    color: backMouse.containsMouse
                        ? KM.Palette.controlHover : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "‹ Back"
                        color: KM.Palette.foreground
                        font.pixelSize: 11
                    }

                    MouseArea {
                        id: backMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: root.goBack()
                    }
                }

                Repeater {
                    model: root.synthetic ? 1 : opener.children

                    Item {
                        id: row
                        property var modelData
                        width: content.width
                        height: root.synthetic
                            ? 34 : ((modelData && modelData.isSeparator) ? 9 : 30)

                        Rectangle {
                            anchors {
                                left: parent.left
                                right: parent.right
                                verticalCenter: parent.verticalCenter
                            }
                            height: 1
                            visible: !root.synthetic && modelData
                                && modelData.isSeparator
                            color: KM.Palette.pillBorder
                        }

                        Rectangle {
                            anchors.fill: parent
                            visible: !root.synthetic && modelData
                                && !modelData.isSeparator
                            radius: 7
                            color: rowMouse.containsMouse && modelData
                                && modelData.enabled !== false
                                ? KM.Palette.controlHover : "transparent"
                        }

                        Text {
                            anchors {
                                left: parent.left
                                leftMargin: KM.Metrics.spaceSm
                                right: parent.right
                                rightMargin: KM.Metrics.spaceSm
                                verticalCenter: parent.verticalCenter
                            }
                            text: root.synthetic
                                ? ("Activate " + (root.trayItem ? root.trayItem.title : "app"))
                                : (modelData ? modelData.text : "")
                            color: KM.Palette.foreground
                            opacity: root.synthetic || !modelData
                                || modelData.enabled !== false ? 1 : 0.4
                            elide: Text.ElideRight
                            font.pixelSize: 11
                        }

                        Text {
                            anchors {
                                right: parent.right
                                rightMargin: KM.Metrics.spaceSm
                                verticalCenter: parent.verticalCenter
                            }
                            visible: !root.synthetic && modelData
                                && modelData.hasChildren
                            text: "›"
                            color: KM.Palette.foreground
                            font.pixelSize: 15
                        }

                        Text {
                            anchors {
                                left: parent.left
                                leftMargin: KM.Metrics.spaceSm
                                verticalCenter: parent.verticalCenter
                            }
                            visible: !root.synthetic && modelData
                                && modelData.checkState !== Qt.Unchecked
                            text: modelData && modelData.checkState === Qt.Checked
                                ? "✓" : "•"
                            color: KM.Palette.accent
                            font.pixelSize: 11
                        }

                        MouseArea {
                            id: rowMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (root.synthetic) {
                                    if (root.trayItem && root.trayItem.activate)
                                        root.trayItem.activate();
                                    root.close();
                                } else {
                                    root.trigger(modelData);
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
