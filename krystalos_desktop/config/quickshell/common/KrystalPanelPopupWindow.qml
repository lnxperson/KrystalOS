// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Calendar and quick-action popups for the top panel. The surface is full
// screen but its input mask is only the floating card, so clicks outside reach
// the shared catcher and dismiss the popup.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.common as KM

PanelWindow {
    id: root

    property var modelData
    screen: modelData

    readonly property string kind: KM.KrystalDockState.panelPopup
    readonly property bool calendar: kind === "calendar"
    readonly property bool actions: kind === "actions"
    readonly property bool open: calendar || actions
    property bool shown: false

    visible: root.open
    aboveWindows: true
    exclusionMode: ExclusionMode.Ignore
    focusable: false
    surfaceFormat.opaque: false
    color: "transparent"

    anchors {
        left: true
        right: true
        top: true
        bottom: true
    }

    mask: popupMask

    onVisibleChanged: {
        if (root.visible) {
            root.shown = false;
            Qt.callLater(() => root.shown = true);
        } else {
            root.shown = false;
        }
    }

    BackgroundEffect.blurRegion: KM.Environment.glass ? popupBlur : null

    Region {
        id: popupMask
        item: popupPanel
    }

    Region {
        id: popupBlur
        item: popupPanel
        radius: popupPanel.radius
    }

    Rectangle {
        id: popupPanel
        x: Math.round((parent.width - width) / 2)
        y: root.shown ? KM.KrystalDockSettings.panelHeight + 10 : -height - 14
        width: root.calendar ? 360 : 344
        height: root.calendar ? 380 : 272
        radius: 16
        color: KM.Environment.glass
            ? "#f01b222c" : KM.Palette.surface
        border {
            width: 1
            color: KM.Palette.pillBorder
        }

        Behavior on y {
            NumberAnimation {
                duration: 220
                easing.type: Easing.OutCubic
            }
        }

        KM.KrystalCalendarPopup {
            anchors.centerIn: parent
            visible: root.calendar
        }

        KM.KrystalPanelActionsPopup {
            anchors.centerIn: parent
            visible: root.actions
        }
    }
}
