// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Running foreign applications shown after the shell controls and pins. Windows
// are grouped by their compositor app id so Firefox with three windows still
// has one dock entry. A window is never invented here: the list comes from
// WindowModel, which tails the real compositor snapshot.
pragma Singleton

import Quickshell
import qs.common as KM

Singleton {
    id: root

    function build() {
        // Read both revision and apps so this function participates in the
        // QML dependency graph when either the window list or the installed
        // desktop entries change.
        const revision = KM.WindowModel.revision;
        const installed = KM.KrystalAppModel.apps;
        const windows = KM.WindowModel.windows;

        const groups = [];
        const byKey = {};

        for (let i = 0; i < windows.count; i++) {
            const row = windows.get(i);
            const match = KM.KrystalAppModel.matchWindow(row.winAppId);
            const classKey = KM.KrystalAppModel.normalizeWindowClass(row.winAppId)
                || KM.KrystalAppModel.normalizeWindowClass(row.winTitle);
            if (!classKey)
                continue;

            // Matching the desktop entry keeps windows with different WM
            // classes (for example a browser's private window) together.
            const key = match ? "app:" + String(match.id).toLowerCase()
                : "class:" + classKey;
            let group = byKey[key];
            if (!group) {
                group = {
                    id: "running:" + key,
                    key: key,
                    appId: classKey,
                    label: match ? match.name
                        : (row.winAppId || row.winTitle || "Application"),
                    icon: match ? String(match.icon || "")
                        : String(row.winAppId || ""),
                    desktopId: match ? String(match.id || "") : "",
                    desktopFile: match ? String(match.desktopFile || "") : "",
                    running: true,
                    menu: "",
                    winIds: [],
                    pids: [],
                    winCount: 0,
                    active: false,
                    minimized: true
                };
                byKey[key] = group;
                groups.push(group);
            }

            group.winIds.push(String(row.winId));
            if (row.winPid)
                group.pids.push(String(row.winPid));
            group.winCount = group.winIds.length;
            group.active = group.active || row.winActive === true;
            group.minimized = group.minimized && row.winMinimized === true;
        }

        return groups;
    }

    function activate(entry) {
        if (!entry || !entry.winIds || !entry.winIds.length)
            return false;
        KM.WindowModel.activateWindows(entry.winIds);
        return true;
    }

    function close(entry) {
        if (!entry || !entry.winIds || !entry.winIds.length)
            return false;
        KM.WindowModel.closeWindows(entry.winIds);
        return true;
    }

    function viewProcess(entry) {
        // Placeholder for the task manager's process tab. The real PIDs are
        // already carried by the bridge snapshot so the future view can select
        // the app without guessing from its title.
        const pids = (entry && entry.pids) ? entry.pids.join(",") : "";
        console.log("[KrystalOS] view process requested: "
            + (entry ? entry.label : "unknown") + " pids=" + pids);
    }
}
