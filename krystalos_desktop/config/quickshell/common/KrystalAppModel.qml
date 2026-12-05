// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Installed application model. Applications come from real desktop entries in
// the XDG application directories; nothing is hard-coded or invented here.
// KrystalAppScanner owns the scan process and feeds this shared state.
pragma Singleton

import QtQml
import Quickshell

Singleton {
    id: root

    property var apps: []
    property bool ready: false
    property var collected: []

    function begin() {
        root.collected = [];
        root.apps = [];
        root.ready = false;
    }

    function addLine(line) {
        try {
            const app = JSON.parse(line);
            if (app && app.name && app.desktopFile)
                root.collected.push(app);
        } catch (e) {}
    }

    function finish() {
        // A rescan can overlap a previous one, so never publish the same
        // desktop entry twice even if the scanner emitted it more than once.
        const unique = [];
        const seen = new Set();
        for (const app of root.collected) {
            const key = app.id || app.desktopFile || app.name;
            if (seen.has(key))
                continue;
            seen.add(key);
            unique.push(app);
        }
        unique.sort((a, b) => a.name.localeCompare(b.name));
        root.collected = unique;
        root.apps = unique;
        root.ready = true;
    }

    // gio launch honours the desktop entry's Exec line, field codes,
    // DBusActivatable and Terminal flags instead of guessing at shell syntax.
    function launch(app) {
        if (!app || !app.desktopFile)
            return;
        Quickshell.execDetached({ command: ["gio", "launch", app.desktopFile] });
    }
}
