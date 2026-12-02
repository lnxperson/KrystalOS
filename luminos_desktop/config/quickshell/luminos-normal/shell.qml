// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Normal Mode entrypoint: KWin compositor, liquid glass enabled.
import Quickshell
import Quickshell.Io
import QtQuick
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
        function launch(app: string): void { LM.LuminNativeApps.launch(app); }
    }

    // Persistent native windows restore themselves through LuminNativeApps.
    // Viewer is session-based, so the shell creates an untitled session here.
    Connections {
        target: LM.LuminNativeApps
        function onLaunchRequested(appId) {
            if (appId === "viewer") LM.Viewer.openBlank();
        }
    }

    // Real installed applications are discovered from XDG desktop entries.
    LM.LuminAppScanner {}

    // Start's Recommended section uses the real XDG recently-used list.
    LM.LuminRecentScanner {}

    // Apps pinned from Start's context menu persist beside the three shell
    // controls in the dock.
    LM.LuminDockPinsStore {}

    // Global KWin shortcuts (Meta, Meta+S, Meta+D) arrive as OFKEY lines in the
    // bridge log. Keep this outside WindowModel so Normal Mode still reacts
    // when KWin draws every titlebar itself.
    LM.LuminShortcutWatcher {}

    // Background first, then the card above it. No panels, dock or launchers.
    Variants {
        model: Quickshell.screens
        LM.WallpaperWindow {}
    }

    Variants {
        model: Quickshell.screens
        LM.GlassHelloCardWindow {}
    }

    // Lumin Terminal is a native LuminOS app: its whole surface is blurred by KWin,
    // not just a glass strip on top of a foreign window.
    Variants {
        model: Quickshell.screens
        LM.GlassLuminTerminalWindow {}
    }

    // Lumin Files is the native file explorer. Its blur region covers the whole
    // browsing surface, matching Lumin Terminal's glass treatment.
    Variants {
        model: Quickshell.screens
        LM.GlassLuminFilesWindow {}
    }

    // Lumin Calculator is another native LuminOS app, so it gets the same
    // KWin-managed toplevel and whole-surface backdrop blur.
    Variants {
        model: Quickshell.screens
        LM.GlassLuminCalculatorWindow {}
    }

    // Lumin Viewer opens in KWin-managed windows on demand. Lumin Files adds a
    // session here for supported text, image and media files.
    Instantiator {
        model: LM.Viewer.sessions
        delegate: LM.GlassLuminViewerWindow {}
    }

    // Overlays first, dock last: the dock stays above the scrim so switching
    // menus works, while each panel still sits above ordinary windows. The
    // transparent catcher sits below the flyouts and dock so outside clicks
    // close Start/Search without dimming the desktop.
    Variants {
        model: Quickshell.screens
        LM.LuminFlyoutCatcherWindow {}
    }

    Variants {
        model: Quickshell.screens
        LM.GlassLuminLauncherWindow {}
    }

    Variants {
        model: Quickshell.screens
        LM.GlassLuminDashboardWindow {}
    }

    Variants {
        model: Quickshell.screens
        LM.GlassLuminDockWindow {}
    }

    // KWin's native decoration draws the titlebar in normal mode. Keep this
    // overlay path only as a fallback for configurations without it.
    Loader {
        active: !LM.Environment.nativeTitlebars
        sourceComponent: Component {
            Instantiator {
                model: LM.WindowModel.windows
                delegate: LM.GlassForeignTitleBar {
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
    }
}
