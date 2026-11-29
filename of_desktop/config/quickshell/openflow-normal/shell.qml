// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Normal Mode entrypoint: KWin compositor, liquid glass enabled.
import Quickshell
import QtQml
import qs.common as OF

Scope {
    Component.onCompleted: {
        console.log(`[OpenFlow] shell ready — mode=${OF.Environment.mode}, glass=${OF.Environment.glass}`);
        console.log(`[OpenFlow] detected ${Quickshell.screens.length} screen(s)`);
    }

    // Background first, then the card above it. No panels, dock or launchers.
    Variants {
        model: Quickshell.screens
        OF.WallpaperWindow {}
    }

    Variants {
        model: Quickshell.screens
        OF.GlassHelloCardWindow {}
    }
}
