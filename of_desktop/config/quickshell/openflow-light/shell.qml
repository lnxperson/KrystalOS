// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Light Mode entrypoint: sway compositor, liquid glass disabled.
// No UI elements are instantiated yet — this is the stable shell base.
import Quickshell
import QtQml
import qs.common as OF

Scope {
    Component.onCompleted: {
        console.log(`[OpenFlow] shell ready — mode=${OF.Environment.mode}, glass=${OF.Environment.glass}`);
    }
}
