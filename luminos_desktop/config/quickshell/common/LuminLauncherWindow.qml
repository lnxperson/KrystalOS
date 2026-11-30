// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// One bottom-anchored launcher surface for both Start and Search. Keeping a
// single window is what makes the switch feel like one panel: the surface
// morphs between the two sizes while the views slide past each other. Two
// separate windows used to overlap during the switch and showed two panels.
import QtQuick
import Quickshell
import qs.common as LM

PanelWindow {
    id: root

    property var modelData
    screen: modelData

    readonly property int startWidth: 680
    readonly property int startHeight: 600
    readonly property int searchWidth: 620
    readonly property int searchHeight: 520

    // The menu currently painted by this surface. It intentionally survives a
    // close so the panel keeps its last size while it slides down.
    property string shownMenu: "start"
    property bool launcherOpen: false
    property bool horizontalAnimation: false
    // 0 = Start, 1 = Search. Animating one value keeps the two pages' edges
    // touching exactly and lets the panel size follow the same curve.
    property real switchProgress: 0

    readonly property int panelWidth: Math.round(
        startWidth + (searchWidth - startWidth) * switchProgress)
    readonly property int panelHeight: Math.round(
        startHeight + (searchHeight - startHeight) * switchProgress)

    readonly property real startX: -startWidth * switchProgress
    readonly property real searchX: startWidth * (1 - switchProgress)

    readonly property alias panelItem: panel
    readonly property int slideDuration: LM.Metrics.animationMs * 2

    property bool surfaceVisible: false
    property real hiddenY: panel.height + LM.Metrics.spaceLg
    property real panelY: hiddenY

    visible: root.surfaceVisible
    aboveWindows: true
    exclusionMode: ExclusionMode.Ignore
    focusable: true
    surfaceFormat.opaque: false
    color: "transparent"

    implicitWidth: screen && screen.width > 0
        ? Math.min(root.panelWidth, screen.width - LM.Metrics.spaceLg * 2)
        : root.panelWidth
    implicitHeight: screen && screen.height > 0
        ? Math.min(root.panelHeight, screen.height - root.bottomMargin
            - LM.Metrics.spaceLg)
        : root.panelHeight

    readonly property real bottomMargin: LM.LuminDockSettings.edgeMargin
        + LM.LuminDockSettings.height + LM.Metrics.spaceSm
    readonly property real leftMargin: screen && screen.width > implicitWidth
        ? (screen.width - implicitWidth) / 2 : 0

    anchors.left: true
    anchors.bottom: true
    margins.left: root.leftMargin
    margins.bottom: root.bottomMargin

    Behavior on switchProgress {
        enabled: root.horizontalAnimation
        NumberAnimation {
            duration: root.slideDuration
            easing.type: Easing.OutCubic
        }
    }
    Behavior on panelY {
        NumberAnimation {
            duration: root.slideDuration
            easing.type: Easing.OutCubic
        }
    }

    function isFlyout(name) {
        return name === "start" || name === "search";
    }

    function applyMenu() {
        const menu = LM.LuminDockState.menu;
        if (isFlyout(menu)) {
            hideTimer.stop();
            // Opening from nothing must not inherit a horizontal slide. A
            // switch, or reopening while the panel is still sliding down,
            // keeps the animated path.
            root.horizontalAnimation = root.surfaceVisible;
            root.shownMenu = menu;
            root.switchProgress = menu === "search" ? 1 : 0;
            root.surfaceVisible = true;
            root.launcherOpen = true;
            root.panelY = 0;
            if (menu === "search") {
                Qt.callLater(() => searchView.takeFocus());
            }
        } else {
            if (!root.launcherOpen) {
                return;
            }
            root.launcherOpen = false;
            root.panelY = root.hiddenY;
            hideTimer.start();
        }
    }

    Component.onCompleted: {
        const menu = LM.LuminDockState.menu;
        if (isFlyout(menu)) {
            root.horizontalAnimation = false;
            root.shownMenu = menu;
            root.switchProgress = menu === "search" ? 1 : 0;
            root.surfaceVisible = true;
            root.launcherOpen = true;
            root.panelY = 0;
            if (menu === "search") {
                Qt.callLater(() => searchView.takeFocus());
            }
        }
    }

    Connections {
        target: LM.LuminDockState
        function onMenuChanged() { root.applyMenu(); }
    }

    Timer {
        id: hideTimer
        interval: root.slideDuration + 50
        onTriggered: {
            if (!root.launcherOpen) {
                root.surfaceVisible = false;
                root.panelY = root.hiddenY;
            }
        }
    }

    // Esc closes the launcher without stealing focus from the search field.
    Shortcut {
        sequence: "Escape"
        context: Qt.WindowShortcut
        onActivated: LM.LuminDockState.close()
    }

    Rectangle {
        id: panel
        width: parent.width
        height: parent.height
        y: root.panelY
        radius: 18
        color: LM.Environment.glass ? LM.Palette.glassTint : LM.Palette.surface
        border {
            width: 1
            color: LM.Palette.pillBorder
        }
        clip: true

        // Start and Search live side by side in the same clipped surface. At
        // any point their outer edges meet exactly, so the switch reads as one
        // panel sliding its content instead of two panels crossing over.
        Item {
            id: stage
            anchors.fill: parent
            clip: true

            Item {
                id: startPage
                width: root.startWidth
                height: root.startHeight
                x: root.startX
                enabled: root.launcherOpen && root.shownMenu === "start"

                LM.LuminStartMenu {
                    anchors.fill: parent
                }
            }

            Item {
                id: searchPage
                width: root.searchWidth
                height: root.searchHeight
                x: root.searchX
                enabled: root.launcherOpen && root.shownMenu === "search"

                LM.LuminSearch {
                    id: searchView
                    anchors.fill: parent
                    active: root.launcherOpen && root.shownMenu === "search"
                }
            }
        }
    }
}
