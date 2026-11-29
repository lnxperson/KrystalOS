// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Normal Mode FlowFiles: blur the whole explorer surface, not just its frame.
import Quickshell
import Quickshell.Wayland

FileExplorerWindow {
    id: root

    BackgroundEffect.blurRegion: Region {
        item: root.surfaceItem
        radius: root.surfaceItem.radius
    }
}
