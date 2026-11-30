// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Search flyout base. Slides up above the dock without a desktop scrim.
import Quickshell
import QtQuick
import qs.common as LM

LuminFlyoutWindow {
    id: root

    menuId: "search"
    open: LM.LuminDockState.menu === "search"
    panelWidth: 680
    panelHeight: 560

    onCloseRequested: LM.LuminDockState.close()

    LM.LuminSearch {
        anchors.fill: parent
    }
}
