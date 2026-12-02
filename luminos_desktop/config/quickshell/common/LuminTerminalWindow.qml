// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Light Mode Lumin Terminal. The terminal itself lives in the shared content
// component; this shell only supplies the layer-shell window geometry used by
// sway, where there are no native KWin decorations.
import Quickshell
import QtQml
import QtQuick
import qs.common as LM

LM.MovableWindow {
    id: root

    // Variants assigns modelData after creating the delegate, so this must
    // not be a required property.
    property var modelData
    screen: modelData
    appId: "terminal"
    startsClosed: true

    readonly property alias terminalItem: content.terminalItem

    freeX: LM.Metrics.spaceLg * 15
    freeY: LM.Metrics.spaceLg * 5
    freeWidth: 760
    freeHeight: 460
    collapsedHeight: LM.Metrics.barHeight
    minimumWidth: 420
    minimumHeight: 220

    LM.LuminTerminalContent {
        id: content
        anchors.fill: parent
        window: root
    }
}
