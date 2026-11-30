// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Light Mode entrypoint: sway compositor, liquid glass disabled.
import Quickshell
import Quickshell.Io
import QtQml
import QtQml.Models
import qs.common as LM

Scope {
    Component.onCompleted: {
        console.log(`[LuminOS] shell ready — mode=${LM.Environment.mode}, glass=${LM.Environment.glass}`);
        console.log(`[LuminOS] detected ${Quickshell.screens.length} screen(s)`);
    }

    IpcHandler {
        target: "dock"

        function open(menu: string): void { LM.LuminDockState.open(menu); }
        function toggle(menu: string): void { LM.LuminDockState.toggle(menu); }
        function close(): void { LM.LuminDockState.close(); }
    }

    // Real installed applications are discovered from XDG desktop entries.
    LM.LuminAppScanner {}

    // Same card, flat styling via LM.Palette/LM.Environment in Light Mode.
    Variants {
        model: Quickshell.screens
        LM.WallpaperWindow {}
    }

    Variants {
        model: Quickshell.screens
        LM.HelloCardWindow {}
    }

    // Light Mode has no backdrop-blur protocol, so Lumin Terminal uses its flat
    // base directly while keeping the same terminal behaviour and controls.
    Variants {
        model: Quickshell.screens
        LM.LuminTerminalWindow {}
    }

    // Lumin Files uses the flat base here: sway has no backdrop-blur protocol.
    Variants {
        model: Quickshell.screens
        LM.LuminFilesWindow {}
    }

    // Lumin Calculator uses the flat movable base in Light Mode, like the
    // other native LuminOS apps.
    Variants {
        model: Quickshell.screens
        LM.LuminCalculatorWindow {}
    }

    // Lumin Viewer sessions are created on demand, using the flat base because
    // sway cannot provide backdrop blur or native decorations.
    Instantiator {
        model: LM.Viewer.sessions
        delegate: LM.LuminViewerWindow {}
    }

    // Overlays first, dock last so the flat dock stays above the scrim and
    // can switch menus. The transparent catcher closes Start/Search on outside
    // clicks; the flyouts and dock stay above it.
    Variants {
        model: Quickshell.screens
        LM.LuminFlyoutCatcherWindow {}
    }

    Variants {
        model: Quickshell.screens
        LM.LuminLauncherWindow {}
    }

    Variants {
        model: Quickshell.screens
        LM.LuminDashboardWindow {}
    }

    Variants {
        model: Quickshell.screens
        LM.LuminDockWindow {}
    }

    // One flat overlay titlebar per foreign window. Instantiator keeps the
    // PanelWindow instances alive while their ListModel rows update.
    Instantiator {
        model: LM.WindowModel.windows
        delegate: LM.ForeignTitleBar {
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
