// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Normal Mode Lumin Terminal: the whole terminal surface, not just its frame,
// participates in KWin's real backdrop blur.
import Quickshell
import Quickshell.Wayland

LuminTerminalWindow {
    id: root

    BackgroundEffect.blurRegion: Region {
        item: root.terminalItem
        radius: root.terminalItem.radius
    }
}
