// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Normal Mode dock: the flat layer-shell dock plus real KWin backdrop blur
// behind the pill. No extra chrome or second surface is added.
import Quickshell
import Quickshell.Wayland

KrystalDockWindow {
    id: root

    BackgroundEffect.blurRegion: Region {
        item: root.dockItem
        radius: root.dockItem.radius
    }
}
