// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Calendar and quick-action popups for the top panel. The surface is full
// screen but its input mask is only the floating card, so clicks outside reach
// the shared catcher and dismiss the popup. The popup keeps its old content
// while sliding back into the panel.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.common as KM

PanelWindow {
    id: root

    property var modelData
    screen: modelData

    readonly property string requestedKind: KM.KrystalDockState.panelPopup
    property string activeKind: ""
    property bool closing: false
    property bool shown: false

    readonly property bool calendar: activeKind === "calendar"
    readonly property bool actions: activeKind === "actions"

    visible: root.requestedKind !== "" || root.closing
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

    Timer {
        id: closeTimer
        interval: 240
        repeat: false
        onTriggered: {
            root.closing = false;
            root.activeKind = "";
        }
    }

    onRequestedKindChanged: {
        if (root.requestedKind !== "") {
            closeTimer.stop();
            const reopening = root.activeKind === "" || root.closing;
            root.closing = false;
            root.activeKind = root.requestedKind;
            if (reopening) {
                root.shown = false;
                Qt.callLater(() => {
                    if (root.requestedKind !== "")
                        root.shown = true;
                });
            } else {
                root.shown = true;
            }
        } else if (root.activeKind !== "") {
            root.closing = true;
            root.shown = false;
            closeTimer.restart();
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
        x: root.actions
            ? parent.width - width - KM.Metrics.spaceSm
            : Math.round((parent.width - width) / 2)
        y: root.shown ? KM.KrystalDockSettings.panelHeight + 10 : -height - 14
        width: root.calendar ? 360 : 344
        height: root.calendar ? 380 : 272
        radius: 16
        color: KM.Environment.glass
            ? "#b31b222c" : KM.Palette.surface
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
