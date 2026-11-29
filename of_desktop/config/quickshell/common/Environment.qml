// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Mode-derived values for UI modules. Values come from the environment
// exported by openflow-session / openflow-dev, so modules never need to
// parse config files themselves.
pragma Singleton

import Quickshell

Singleton {
    readonly property string mode: {
        const value = Quickshell.env("OPENFLOW_MODE");
        return value === "light" ? "light" : "normal";
    }

    readonly property bool glass: mode === "normal"
    readonly property string compositor: glass ? "kwin" : "sway"
    readonly property string shellConfig: glass ? "openflow-normal" : "openflow-light"
}
