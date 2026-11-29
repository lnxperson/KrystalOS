// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Light Mode entrypoint: sway compositor, liquid glass disabled.
import Quickshell
import QtQml
import qs.common as OF

Scope {
    Component.onCompleted: {
        console.log(`[OpenFlow] shell ready — mode=${OF.Environment.mode}, glass=${OF.Environment.glass}`);
        console.log(`[OpenFlow] detected ${Quickshell.screens.length} screen(s)`);
    }

    // Same card, flat styling via OF.Palette/OF.Environment in Light Mode.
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
