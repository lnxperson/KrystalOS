// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Flat Search window base for Light Mode.
import Quickshell
import QtQuick
import qs.common as LM

LuminOverlayWindow {
    id: root

    open: LM.LuminDockState.menu === "search"
    panelWidth: 680
    panelHeight: 560

    onCloseRequested: LM.LuminDockState.close()

    LM.LuminSearch {
        anchors.fill: parent
    }
}
