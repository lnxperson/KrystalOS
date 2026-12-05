// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Panel design tokens, kept separate from the views so a future Settings app can
// replace geometry, colours and motion without touching the layout code. The
// defaults follow the cyan1de panel language.
pragma Singleton

import QtQuick
import Quickshell

Singleton {
    readonly property bool light: Quickshell.env("KRYSTALOS_MODE") === "light"

    // Geometry
    readonly property int panelHeight: 34
    readonly property int pillHeight: 26
    readonly property int sideMargin: 10
    readonly property int pillRadius: 12
    readonly property int controlRadius: 8
    readonly property int fontSize: 12
    readonly property int iconSize: 15
    readonly property int calendarWidth: 680
    readonly property int calendarHeight: 520

    // Palette. The panel bar stays transparent so the compositor blur shows the
    // desktop; pills are only a faint tint above that blur.
    readonly property color panelFill: "transparent"
    readonly property color surface: light ? "#f5f6f8" : "#11141b"
    readonly property color pill: light ? "#d9ffffff" : "#4d121722"
    readonly property color pillBorder: light ? "#d0d7de" : "#2b3547"
    readonly property color text: light ? "#1c2430" : "#cdd6e6"
    readonly property color subtext: light ? "#4b5563" : "#8b96ab"
    readonly property color dim: light ? "#6b7280" : "#5f6a80"
    readonly property color accent: light ? "#2f7bb0" : "#7cc7f5"
    readonly property color accentSoft: light ? "#6aa9d4" : "#a9dcff"
    readonly property color accentInk: light ? "#ffffff" : "#0b111b"
    readonly property color hover: light ? "#e8edf3" : "#1c2230"
    readonly property color active: light ? "#d9eaf7" : "#1b2a3a"

    // Motion language shared by every panel surface.
    readonly property int motionFast: 90
    readonly property int motionBase: 150
    readonly property int motionSlow: 220
    readonly property real motionEnterScale: 0.965
    readonly property int motionEnterOffset: 10
}
