// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Start menu flyout base. Slides up above the dock without a desktop scrim.
import Quickshell
import QtQuick
import qs.common as LM

LuminFlyoutWindow {
    id: root

    menuId: "start"
    open: LM.LuminDockState.menu === "start"
    panelWidth: 680
    panelHeight: 600

    onCloseRequested: LM.LuminDockState.close()

    LM.LuminStartMenu {
        anchors.fill: parent
    }
}
