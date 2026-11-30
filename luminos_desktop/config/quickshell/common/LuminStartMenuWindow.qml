// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Flat Start menu window base for Light Mode.
import Quickshell
import QtQuick
import qs.common as LM

LuminOverlayWindow {
    id: root

    open: LM.LuminDockState.menu === "start"
    panelWidth: 680
    panelHeight: 600

    onCloseRequested: LM.LuminDockState.close()

    LM.LuminStartMenu {
        anchors.fill: parent
    }
}
