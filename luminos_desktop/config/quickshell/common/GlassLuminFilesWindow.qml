// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Normal Mode Lumin Files: a KWin-managed toplevel with native decorations and
// KWin-driven move/resize/animation. The three sidebar/list pills each get
// their own backdrop blur region.
import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.common as LM

LM.DecoratedWindow {
    id: root

    property var modelData
    screen: modelData

    title: "Lumin Files"
    minimumSize: Qt.size(560, 260)
    implicitWidth: 720
    implicitHeight: 460

    readonly property alias surfaceItem: content.surfaceItem

    BackgroundEffect.blurRegion: Region {
        // An empty parent region with combining children blurs only the pills,
        // leaving the gaps between them clear.
        Region {
            item: content.pinnedSection
            radius: LM.Metrics.radius
        }
        Region {
            item: content.drivesSection
            radius: LM.Metrics.radius
        }
        Region {
            item: content.listingPanel
            radius: LM.Metrics.radius
        }
    }

    LM.LuminFilesContent {
        id: content
        anchors.fill: parent
        window: root
    }
}
