// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Which dock-owned overlay is open. Keeping this in one singleton lets the dock
// buttons, overlay windows and future keyboard shortcuts share one source of
// truth without referencing each other directly.
pragma Singleton

import Quickshell

Singleton {
    // none | start | search | dashboard
    property string menu: "none"
    property string previousMenu: "none"

    function setMenu(name) {
        if (menu === name) return;
        previousMenu = menu;
        menu = name;
    }

    function open(name) { setMenu(name); }

    function toggle(name) {
        setMenu(menu === name ? "none" : name);
    }

    function close() { setMenu("none"); }

    function isOpen(name) { return menu === name; }
    function isFlyout(name) { return name === "start" || name === "search"; }

    function toggleOrOpen(name) {
        // For keyboard shortcuts: open if closed/different, close if same.
        toggle(name);
    }
}
