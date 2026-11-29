// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Normal Mode variant of the hello card. Keeping the effect in a derived
// component means Light Mode never creates a Region and never asks sway for a
// background effect it cannot provide.
import Quickshell
import Quickshell.Wayland

HelloCardWindow {
    id: root

    // Real backdrop blur where the compositor supports
    // ext-background-effect-v1. The tint in HelloCardWindow supplies the glass
    // colour; this supplies the refraction/blur.
    BackgroundEffect.blurRegion: Region {
        item: root.cardItem
        // Follow the card itself: 12 px normally, 0 when it fills the screen.
        radius: root.cardItem.radius
    }
}
