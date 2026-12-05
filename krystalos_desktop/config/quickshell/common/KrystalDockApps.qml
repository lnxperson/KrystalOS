// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Static shell entries only. Installed applications come from real .desktop
// files through KrystalAppModel; no fake app entries belong here.
pragma Singleton

import Quickshell

Singleton {
    readonly property var dockEntries: [
        { id: "start", label: "Start", icon: "start", menu: "start" },
        { id: "search", label: "Search", icon: "search", menu: "search" },
        { id: "dashboard", label: "Dashboard", icon: "dashboard", menu: "dashboard" }
    ]
}
