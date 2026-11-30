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

    function open(name) { menu = name; }

    function toggle(name) {
        menu = menu === name ? "none" : name;
    }

    function close() { menu = "none"; }

    function isOpen(name) { return menu === name; }
}
