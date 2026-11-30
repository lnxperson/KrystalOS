// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Normal Mode Search: same view, plus backdrop blur behind the panel.
import Quickshell
import Quickshell.Wayland

LuminSearchWindow {
    id: root

    BackgroundEffect.blurRegion: Region {
        item: root.panelItem
        radius: root.panelItem.radius
    }
}
