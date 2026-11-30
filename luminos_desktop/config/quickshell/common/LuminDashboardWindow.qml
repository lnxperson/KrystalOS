// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Flat Dashboard window base for Light Mode.
import Quickshell
import QtQuick
import qs.common as LM

LuminOverlayWindow {
    id: root

    open: LM.LuminDockState.menu === "dashboard"
    panelFullscreen: true

    onCloseRequested: LM.LuminDockState.close()

    LM.LuminDashboard {
        anchors.fill: parent
    }
}
