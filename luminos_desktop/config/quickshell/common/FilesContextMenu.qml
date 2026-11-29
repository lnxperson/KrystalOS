// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Right-click menu for Lumin Files. Coordinates are local to the file explorer
// surface; callers must use mapToItem(surface, ...) rather than global pixels.
import Quickshell
import QtQuick
import qs.common as LM

Rectangle {
    id: menu

    property var explorer: null
    property int index: -1
    property string path: ""
    property bool isDir: false
    property real maxX: 720
    property real maxY: 460
    property var actions: []

    width: 220
    implicitHeight: actionColumn.implicitHeight + LM.Metrics.spaceXs * 2
    radius: LM.Metrics.radius
    color: LM.Palette.surface
    border {
        width: 1
        color: LM.Palette.pillBorder
    }
    visible: false
    focus: true
    Keys.enabled: true

    function close() {
        menu.visible = false;
    }

    function showAt(px, py, rowIndex) {
        const targetIndex = rowIndex;
        const targetPath = rowIndex >= 0 && menu.explorer
            ? menu.explorer.visibleEntries[rowIndex].path
            : (menu.explorer ? menu.explorer.currentPath : "");
        const targetIsDir = rowIndex >= 0 && menu.explorer
            ? menu.explorer.visibleEntries[rowIndex].isDir
            : true;
        const name = String(targetPath || "").split("/").pop() || targetPath;

        menu.index = targetIndex;
        menu.path = targetPath;
        menu.isDir = targetIsDir;

        const rows = [];
        if (targetIndex >= 0) {
            rows.push({
                label: targetIsDir ? "Open Folder" : "Open",
                hint: "Enter",
                run: function() {
                    menu.explorer.activate(targetIndex);
                    menu.close();
                }
            });
            rows.push({
                label: "Open With…",
                hint: "",
                run: function() {
                    menu.explorer.launch(targetPath);
                    menu.close();
                }
            });
        }
        rows.push({
            label: "Copy Path",
            hint: "Ctrl+C",
            run: function() {
                Quickshell.clipboardText = targetPath;
                menu.close();
            }
        });
        if (targetIndex >= 0) {
            rows.push({
                label: "Copy Name",
                hint: "",
                run: function() {
                    Quickshell.clipboardText = name;
                    menu.close();
                }
            });
        }
        rows.push({
            label: "Parent Folder",
            hint: "Alt+↑",
            run: function() {
                menu.explorer.openPath(menu.explorer.parentPath(menu.explorer.currentPath));
                menu.close();
            }
        });
        rows.push({
            label: "Home",
            hint: "Ctrl+H",
            run: function() {
                menu.explorer.openPath(menu.explorer.homePath);
                menu.close();
            }
        });
        rows.push({
            label: "Refresh",
            hint: "Ctrl+R",
            run: function() {
                menu.explorer.refresh();
                menu.close();
            }
        });

        menu.actions = rows;
        menu.x = Math.max(0, Math.min(px, menu.maxX - menu.width));
        menu.y = Math.max(0, Math.min(py, menu.maxY - menu.implicitHeight));
        menu.visible = true;
        menu.forceActiveFocus();
    }

    Keys.onPressed: event => {
        if (event.key !== Qt.Key_Escape) return false;
        menu.close();
        event.accepted = true;
        return true;
    }

    Column {
        id: actionColumn
        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            margins: LM.Metrics.spaceXs
        }
        spacing: 2

        Repeater {
            model: menu.actions

            LM.FilesContextAction {
                label: modelData.label
                hint: modelData.hint
                onTriggered: modelData.run()
            }
        }
    }
}
