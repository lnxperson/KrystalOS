// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Default LuminOS artwork. One registry keeps shell icons, native app icons and
// wallpapers in one place so the future Settings app can replace them without
// touching individual views.
pragma Singleton

import Quickshell

Singleton {
    id: root

    // Settings can assign these at runtime. Values may be absolute paths, file
    // URLs, or Quickshell.shellPath() results.
    property var iconOverrides: ({})
    property var wallpaperOverrides: ({})

    readonly property var defaultIcons: ({
        start: "luminoslogo.png",
        search: "luminsearch.png",
        dashboard: "lumindashboard.png",
        terminal: "luminterminal.png",
        calculator: "lumincalculator.png",
        files: "luminfiles.png",
        viewer: "luminviewer.png",
        settings: "luminsettings.png",
        store: "luminstore.png"
    })

    readonly property var desktopIcons: ({
        "luminos.desktop": "start",
        "luminterminal.desktop": "terminal",
        "lumincalculator.desktop": "calculator",
        "luminfiles.desktop": "files",
        "luminviewer.desktop": "viewer",
        "luminsettings.desktop": "settings",
        "luminstore.desktop": "store"
    })

    function setIcon(name, source) {
        const next = {};
        for (const key in root.iconOverrides)
            next[key] = root.iconOverrides[key];
        next[name] = source;
        root.iconOverrides = next;
    }

    function setWallpaper(mode, source) {
        const next = {};
        for (const key in root.wallpaperOverrides)
            next[key] = root.wallpaperOverrides[key];
        next[mode] = source;
        root.wallpaperOverrides = next;
    }

    function path(name) {
        if (!name)
            return "";
        const override = root.iconOverrides[name];
        if (override)
            return String(override);
        const file = root.defaultIcons[name];
        return file ? Quickshell.shellPath("../icons/" + file) : "";
    }

    function appIcon(desktopId) {
        if (!desktopId)
            return "";
        return root.path(root.desktopIcons[String(desktopId).toLowerCase()] || "");
    }

    function wallpaper(mode) {
        const selected = mode || (Quickshell.env("LUMINOS_MODE") === "light" ? "light" : "normal");
        const override = root.wallpaperOverrides[selected];
        if (override)
            return String(override);
        const file = selected === "light"
            ? "luminwallpaper_light.jpg"
            : "luminwallpaper_dark.jpg";
        return Quickshell.shellPath("../wallpapers/" + file);
    }
}
