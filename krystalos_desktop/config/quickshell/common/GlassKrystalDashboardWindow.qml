// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Normal Mode Dashboard: same grid, plus backdrop blur behind the panel.
import Quickshell
import Quickshell.Wayland

KrystalDashboardWindow {
    id: root

    BackgroundEffect.blurRegion: Region {
        item: root.panelItem
        radius: root.panelItem.radius
    }
}
