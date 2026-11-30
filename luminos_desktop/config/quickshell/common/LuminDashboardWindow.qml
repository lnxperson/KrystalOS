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
    panelCenteredVertically: true
    panelWidth: 760
    panelHeight: 620

    onCloseRequested: LM.LuminDockState.close()

    LM.LuminDashboard {
        anchors.fill: parent
    }
}
