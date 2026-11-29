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

    // One small hello card per screen. No panels, dock or launchers yet.
    Variants {
        model: Quickshell.screens
        delegate: Component {
            OF.HelloCardWindow {
                required property var modelData
                screen: modelData
            }
        }
    }
}
