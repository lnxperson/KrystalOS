// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Placeholder app models shared by the dock, start menu, search and dashboard.
// The Settings/app store work can replace these arrays with real launchers
// later without changing any of the views.
pragma Singleton

import Quickshell

Singleton {
    readonly property var dockEntries: [
        { id: "start", label: "Start", icon: "start", menu: "start" },
        { id: "search", label: "Search", icon: "search", menu: "search" },
        { id: "dashboard", label: "Dashboard", icon: "dashboard", menu: "dashboard" }
    ]

    readonly property var pinnedApps: [
        { id: "terminal", label: "Lumin Terminal", icon: "terminal", hint: "Shell" },
        { id: "files", label: "Lumin Files", icon: "files", hint: "Files" },
        { id: "calculator", label: "Lumin Calculator", icon: "calculator", hint: "Math" },
        { id: "viewer", label: "Lumin Viewer", icon: "viewer", hint: "Media" },
        { id: "settings", label: "Settings", icon: "settings", hint: "System" },
        { id: "store", label: "Package Store", icon: "store", hint: "Apps" },
        { id: "photos", label: "Gallery", icon: "photos", hint: "Photos" },
        { id: "notes", label: "Notes", icon: "notes", hint: "Notes" }
    ]

    readonly property var recommended: [
        { label: "Welcome to LuminOS", meta: "Recently opened", icon: "files" },
        { label: "Release notes", meta: "Today", icon: "notes" }
    ]

    readonly property var recentSearches: [
        "Lumin Terminal", "Lumin Files", "Settings", "Wallpaper"
    ]

    readonly property var dashboardApps: [
        { label: "Lumin Terminal", icon: "terminal", detail: "Shell" },
        { label: "Lumin Files", icon: "files", detail: "Browse" },
        { label: "Lumin Calculator", icon: "calculator", detail: "Calculate" },
        { label: "Lumin Viewer", icon: "viewer", detail: "View" },
        { label: "Settings", icon: "settings", detail: "Configure" },
        { label: "Package Store", icon: "store", detail: "Install" },
        { label: "Gallery", icon: "photos", detail: "Images" },
        { label: "Notes", icon: "notes", detail: "Write" },
        { label: "Weather", icon: "weather", detail: "Forecast" }
    ]
}
