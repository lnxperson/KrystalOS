// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Light Mode Krystal Settings window.
import Quickshell
import QtQuick
import qs.common as KM

KM.MovableWindow {
    id: root

    property var modelData
    screen: modelData
    appId: "settings"
    startsClosed: true
    title: "Krystal Settings"

    freeX: KM.Metrics.spaceLg * 10
    freeY: KM.Metrics.spaceLg * 4
    freeWidth: 1000
    freeHeight: 680
    minimumWidth: 760
    minimumHeight: 520

    KM.KrystalSettingsContent {
        anchors.fill: parent
    }
}
