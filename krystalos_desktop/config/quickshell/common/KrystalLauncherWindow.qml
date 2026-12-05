// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// One bottom-anchored launcher surface for both Start and Search. Keeping a
// single window is what makes the switch feel like one panel: the surface
// morphs between the two sizes while the views slide past each other. Two
// separate windows used to overlap during the switch and showed two panels.
//
// The layer-shell surface is deliberately kept at the largest panel size. Only
// the panel item inside it changes size during the switch, so the compositor
// never has to reallocate the surface buffer 60 times a second.
import QtQuick
import Quickshell
import qs.common as KM

PanelWindow {
    id: root

    property var modelData
    screen: modelData

    readonly property int startWidth: 680
    readonly property int startHeight: 600
    readonly property int searchWidth: 620
    readonly property int searchHeight: 520

    readonly property real bottomMargin: KM.KrystalDockSettings.edgeMargin
        + KM.KrystalDockSettings.height + KM.Metrics.spaceSm
        + (KM.KrystalPanelTheme.edge === "bottom"
            ? KM.KrystalPanelTheme.panelHeight : 0)

    // Fixed surface geometry: large enough for Start, transparent anywhere the
    // smaller Search panel does not paint.
    readonly property int surfaceWidth: screen && screen.width > 0
        ? Math.min(root.startWidth, screen.width - KM.Metrics.spaceLg * 2)
        : root.startWidth
    readonly property int surfaceHeight: screen && screen.height > 0
        ? Math.min(root.startHeight, screen.height - root.bottomMargin
            - KM.Metrics.spaceLg)
        : root.startHeight

    // The menu currently painted by this surface. It intentionally survives a
    // close so the panel keeps its last size while it slides down.
    property string shownMenu: "start"
    property bool launcherOpen: false
    property bool horizontalAnimation: false
    // 0 = Start, 1 = Search. Animating one value keeps the two pages' edges
    // touching exactly and lets the panel size follow the same curve.
    property real switchProgress: 0

    readonly property int panelWidth: Math.min(
        Math.round(startWidth + (searchWidth - startWidth) * switchProgress),
        root.surfaceWidth)
    readonly property int panelHeight: Math.min(
        Math.round(startHeight + (searchHeight - startHeight) * switchProgress),
        root.surfaceHeight)

    readonly property real startX: -startWidth * switchProgress
    readonly property real searchX: startWidth * (1 - switchProgress)

    readonly property alias panelItem: panel
    readonly property int slideDuration: KM.Metrics.animationMs * 2

    property bool surfaceVisible: false
    property real hiddenY: root.panelHeight + KM.Metrics.spaceLg
    // Vertical slide offset. 0 means the panel sits at the bottom of the
    // surface; hiddenY moves it fully below the surface.
    property real panelY: hiddenY

    visible: root.surfaceVisible
    aboveWindows: true
    exclusionMode: ExclusionMode.Ignore
    focusable: true
    surfaceFormat.opaque: false
    color: "transparent"

    implicitWidth: root.surfaceWidth
    implicitHeight: root.surfaceHeight

    readonly property real leftMargin: screen && screen.width > root.surfaceWidth
        ? (screen.width - root.surfaceWidth) / 2 : 0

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
        const menu = KM.KrystalDockState.menu;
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
            } else if (menu === "start") {
                Qt.callLater(() => startPage.forceActiveFocus());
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
        // Keep pointer input inside the painted panel even though the surface
        // is larger than Search. Transparent margins fall through to the
        // outside-click catcher underneath.
        root.mask = inputMask;

        const menu = KM.KrystalDockState.menu;
        if (isFlyout(menu)) {
            root.horizontalAnimation = false;
            root.shownMenu = menu;
            root.switchProgress = menu === "search" ? 1 : 0;
            root.surfaceVisible = true;
            root.launcherOpen = true;
            root.panelY = 0;
            if (menu === "search") {
                Qt.callLater(() => searchView.takeFocus());
            } else if (menu === "start") {
                Qt.callLater(() => startPage.forceActiveFocus());
            }
        }
    }

    Connections {
        target: KM.KrystalDockState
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
        onActivated: KM.KrystalDockState.close()
    }

    Rectangle {
        id: panel
        width: root.panelWidth
        height: root.panelHeight
        // Center the smaller Search panel inside the fixed Start surface and
        // keep both panels flush with the dock-facing edge.
        x: (root.surfaceWidth - root.panelWidth) / 2
        y: root.surfaceHeight - root.panelHeight + root.panelY
        radius: 18
        color: KM.Environment.glass ? KM.Palette.glassTint : KM.Palette.surface
        border {
            width: 1
            color: KM.Palette.pillBorder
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
                focus: root.launcherOpen && root.shownMenu === "start"

                // Start has no text field of its own. Typing moves to Search
                // immediately and carries the first character across the slide.
                Keys.enabled: true
                Keys.onPressed: event => {
                    if (!root.launcherOpen || root.shownMenu !== "start") return;
                    if (event.text.length === 0) return;
                    if (event.modifiers
                        & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)) return;
                    KM.KrystalDockState.beginSearch(event.text);
                    event.accepted = true;
                }

                KM.KrystalStartMenu {
                    anchors.fill: parent
                }
            }

            Item {
                id: searchPage
                width: root.searchWidth
                height: root.searchHeight
                x: root.searchX
                enabled: root.launcherOpen && root.shownMenu === "search"

                KM.KrystalSearch {
                    id: searchView
                    anchors.fill: parent
                    active: root.launcherOpen && root.shownMenu === "search"
                }
            }
        }
    }

    Region {
        id: inputMask
        item: panel
        radius: panel.radius
    }
}
