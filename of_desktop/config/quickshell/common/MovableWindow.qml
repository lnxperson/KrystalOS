// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Base for OpenFlow-owned PanelWindows. Wayland layer-shell windows are placed
// by anchors and margins, so dragging updates the anchored margins instead of
// the window's x/y. Keeping this in one component gives every future OpenFlow
// app the same movement behaviour without a compositor-specific grab.
import Quickshell
import QtQuick
import qs.common as OF

PanelWindow {
    id: root

    // Last unmaximized position, relative to the screen's top-left corner.
    property int freeX: OF.Metrics.spaceLg * 3
    property int freeY: OF.Metrics.spaceLg * 3
    property bool movable: true
    property bool maximized: false

    anchors {
        top: true
        left: true
    }
    margins {
        top: root.maximized ? 0 : root.freeY
        left: root.maximized ? 0 : root.freeX
    }

    function moveTo(x, y) {
        if (!screen) return;

        const maxX = Math.max(0, screen.width - implicitWidth);
        const maxY = Math.max(0, screen.height - implicitHeight);
        root.freeX = Math.round(Math.max(0, Math.min(maxX, x)));
        root.freeY = Math.round(Math.max(0, Math.min(maxY, y)));
    }

    onScreenChanged: {
        // A different output can be smaller than the stored position.
        if (!root.maximized) root.moveTo(root.freeX, root.freeY);
    }

    // Declared before derived content so controls and text stay above it.
    MouseArea {
        id: dragArea
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        hoverEnabled: true
        enabled: root.movable && !root.maximized
        cursorShape: !enabled ? Qt.ArrowCursor
            : pressed ? Qt.ClosedHandCursor
            : Qt.OpenHandCursor

        property int pointerX: 0
        property int pointerY: 0

        onPressed: mouse => {
            if (mouse.button !== Qt.LeftButton) return;
            dragArea.pointerX = mouse.x;
            dragArea.pointerY = mouse.y;
            mouse.accepted = true;
        }

        // mouse.x/y are relative to this surface. After a margin change the
        // pointer returns to the same local position, so the fixed press
        // reference turns each new local offset into one step of movement.
        // Adding to the current position (instead of assigning from the press
        // position) is what makes a continuous drag accumulate.
        onPositionChanged: mouse => {
            if (!pressed) return;
            root.moveTo(
                root.freeX + mouse.x - dragArea.pointerX,
                root.freeY + mouse.y - dragArea.pointerY
            );
        }
    }
}
