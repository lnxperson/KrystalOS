// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Light Mode entrypoint: sway compositor, liquid glass disabled.
import Quickshell
import QtQml
import QtQml.Models
import qs.common as OF

Scope {
    Component.onCompleted: {
        console.log(`[OpenFlow] shell ready — mode=${OF.Environment.mode}, glass=${OF.Environment.glass}`);
        console.log(`[OpenFlow] detected ${Quickshell.screens.length} screen(s)`);
    }

    // Same card, flat styling via OF.Palette/OF.Environment in Light Mode.
    Variants {
        model: Quickshell.screens
        OF.WallpaperWindow {}
    }

    Variants {
        model: Quickshell.screens
        OF.HelloCardWindow {}
    }

    // Light Mode has no backdrop-blur protocol, so Flowminal uses its flat
    // base directly while keeping the same terminal behaviour and controls.
    Variants {
        model: Quickshell.screens
        OF.FlowminalWindow {}
    }

    // FlowFiles uses the flat base here: sway has no backdrop-blur protocol.
    Variants {
        model: Quickshell.screens
        OF.FileExplorerWindow {}
    }

    // One flat overlay titlebar per foreign window. Instantiator keeps the
    // PanelWindow instances alive while their ListModel rows update.
    Instantiator {
        model: OF.WindowModel.windows
        delegate: OF.ForeignTitleBar {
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
