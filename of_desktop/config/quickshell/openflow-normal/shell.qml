// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Normal Mode entrypoint: KWin compositor, liquid glass enabled.
import Quickshell
import QtQml
import QtQml.Models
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

    // One overlay titlebar per foreign window. Instantiator keeps the
    // PanelWindow instances alive while their ListModel rows update.
    Instantiator {
        model: OF.WindowModel.windows
        delegate: OF.GlassForeignTitleBar {
            windowId: model.winId
            windowTitle: model.winTitle
            windowAppId: model.winAppId
            windowX: model.winX
            windowY: model.winY
            windowWidth: model.winWidth
            windowHeight: model.winHeight
            windowMaximized: model.winMaximized
            windowMinimized: model.winMinimized
            windowFullscreen: model.winFullscreen
            windowActive: model.winActive
            windowKind: model.winKind
        }
    }
}
