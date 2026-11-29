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
    // A literal `visible: false` binding cannot be overridden from JS in this
    // Qt build, so a writable custom property drives the binding instead.
    property bool open: false

    width: 220
    implicitHeight: actionColumn.implicitHeight + LM.Metrics.spaceXs * 2
    radius: LM.Metrics.radius
    // The file explorer's whole surface already has one KWin blur region; a
    // translucent menu tint lets that blurred backdrop show through without
    // adding a second Region to the surface.
    color: LM.Environment.glass
        ? LM.Palette.pillTint : LM.Palette.surface
    border {
        width: 1
        color: LM.Palette.pillBorder
    }
    visible: menu.open
    Keys.enabled: true

    function close() {
        menu.open = false;
    }

    function place(px, py, count) {
        // Each row is 30px tall with 2px spacing, plus 4px margins top/bottom.
        const height = count * 32 + 6;
        menu.x = Math.max(0, Math.min(px, menu.maxX - menu.width));
        menu.y = Math.max(0, Math.min(py, menu.maxY - height));
        menu.open = true;
        menu.forceActiveFocus();
    }

    function showAt(px, py, rowIndex) {
        const targetIndex = rowIndex;
        const entry = rowIndex >= 0 && menu.explorer
            ? menu.explorer.visibleEntries[rowIndex] : null;
        const targetPath = entry ? entry.path
            : (menu.explorer ? menu.explorer.currentPath : "");
        const targetIsDir = entry ? entry.isDir : true;
        const name = String(targetPath || "").split("/").pop() || targetPath;

        menu.index = targetIndex;
        menu.path = targetPath;
        menu.isDir = targetIsDir;

        const rows = [];
        if (entry) {
            rows.push({
                label: targetIsDir ? "Open Folder" : "Open",
                hint: "Enter",
                run: function() {
                    menu.explorer.activate(targetIndex);
                    menu.close();
                }
            });
            if (!targetIsDir) {
                rows.push({
                    label: LM.Viewer.kindFor(targetPath)
                        ? "Open in Lumin Viewer" : "Open With…",
                    hint: "",
                    run: function() {
                        if (LM.Viewer.kindFor(targetPath)) {
                            menu.explorer.launch(targetPath);
                        } else {
                            menu.explorer.launchExternal(targetPath);
                        }
                        menu.close();
                    }
                });
            }
            rows.push({
                label: "Compress…",
                hint: "",
                run: function() {
                    menu.explorer.compress(targetPath);
                    menu.close();
                }
            });
            rows.push({
                label: targetIsDir ? "Copy Directory" : "Copy",
                hint: "Ctrl+C",
                run: function() {
                    menu.explorer.copyItem(targetPath);
                    menu.close();
                }
            });
        }
        rows.push({
            label: "Paste",
            hint: "Ctrl+V",
            enabled: !!menu.explorer.clipboardPath,
            run: function() {
                menu.explorer.paste();
                menu.close();
            }
        });
        if (entry) {
            rows.push({
                label: "Delete",
                hint: "Del",
                run: function() {
                    menu.explorer.remove(targetPath);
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
        if (entry) {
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
                menu.explorer.openPath(
                    menu.explorer.parentPath(menu.explorer.currentPath)
                );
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
        place(px, py, rows.length);
    }

    // Sidebar folders get their own, shorter set: the pinned list can be
    // reordered, and Drives can be rescanned without leaving the sidebar.
    function showLink(px, py, targetPath, name, reorderable) {
        menu.index = -1;
        menu.path = targetPath;
        menu.isDir = true;

        const rows = [{
            label: reorderable ? "Open Folder" : "Open Drive",
            hint: "",
            run: function() {
                menu.explorer.openPath(targetPath);
                menu.close();
            }
        }, {
            label: "Copy Path",
            hint: "Ctrl+C",
            run: function() {
                Quickshell.clipboardText = targetPath;
                menu.close();
            }
        }, {
            label: "Copy Name",
            hint: "",
            run: function() {
                Quickshell.clipboardText = name;
                menu.close();
            }
        }];

        if (reorderable) {
            rows.push({
                label: "Compress…",
                hint: "",
                run: function() {
                    menu.explorer.compress(targetPath);
                    menu.close();
                }
            });
        }

        if (reorderable && menu.explorer.pinnedSection) {
            const from = menu.explorer.pinnedSection.indexOfPath(targetPath);
            if (from > 0) {
                rows.push({
                    label: "Move Up",
                    hint: "↑",
                    run: function() {
                        menu.explorer.pinnedSection.moveItem(from, from - 1);
                        menu.close();
                    }
                });
            }
            if (from >= 0
                && from < menu.explorer.pinnedSection.items.length - 1) {
                rows.push({
                    label: "Move Down",
                    hint: "↓",
                    run: function() {
                        menu.explorer.pinnedSection.moveItem(from, from + 1);
                        menu.close();
                    }
                });
            }
        } else {
            rows.push({
                label: "Refresh Drives",
                hint: "",
                run: function() {
                    menu.explorer.refresh();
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
        }

        menu.actions = rows;
        place(px, py, rows.length);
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
                enabled: modelData.enabled !== false
                onTriggered: modelData.run()
            }
        }
    }
}
