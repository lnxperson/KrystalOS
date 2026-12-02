// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Light Mode Lumin Calculator. The calculator lives in the shared content
// component; this shell only supplies the flat layer-shell window geometry
// used by sway, where there are no native decorations or backdrop blur.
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
    appId: "calculator"
    startsClosed: true

    title: "Lumin Calculator"
    readonly property alias calculatorItem: content.calculatorItem

    freeX: LM.Metrics.spaceLg * 19
    freeY: LM.Metrics.spaceLg
    freeWidth: 360
    freeHeight: 460
    collapsedHeight: LM.Metrics.barHeight
    minimumWidth: 300
    minimumHeight: 340

    LM.LuminCalculatorContent {
        id: content
        anchors.fill: parent
        window: root
    }
}
