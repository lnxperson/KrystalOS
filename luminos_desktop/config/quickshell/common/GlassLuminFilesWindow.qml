// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Normal Mode Lumin Files: blur the whole explorer surface, not just its frame.
import Quickshell
import Quickshell.Wayland

LuminFilesWindow {
    id: root

    BackgroundEffect.blurRegion: Region {
        item: root.surfaceItem
        radius: root.surfaceItem.radius
    }
}
