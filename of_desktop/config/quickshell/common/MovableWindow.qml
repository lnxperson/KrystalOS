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

        property bool dragging: false
        property bool globalDrag: false
        property int originX: 0
        property int originY: 0
        property int cursorX: 0
        property int cursorY: 0
        property int pointerX: 0
        property int pointerY: 0

        function followCursor() {
            if (!dragArea.dragging || !dragArea.globalDrag) return;
            root.moveTo(
                dragArea.originX + OF.WindowModel.cursorX - dragArea.cursorX,
                dragArea.originY + OF.WindowModel.cursorY - dragArea.cursorY
            );
        }

        onPressed: mouse => {
            if (mouse.button !== Qt.LeftButton) return;
            dragArea.originX = root.freeX;
            dragArea.originY = root.freeY;
            dragArea.globalDrag = OF.Environment.glass
                && OF.WindowModel.bridgeEnabled;
            dragArea.dragging = true;
            if (dragArea.globalDrag) {
                dragArea.cursorX = OF.WindowModel.cursorX;
                dragArea.cursorY = OF.WindowModel.cursorY;
            } else {
                dragArea.pointerX = mouse.x;
                dragArea.pointerY = mouse.y;
            }
            mouse.accepted = true;
        }

        // Ignore local motion in the bridged case: this surface is moving, so
        // its local pointer coordinates are not a stable drag reference.
        onPositionChanged: mouse => {
            if (!pressed || dragArea.globalDrag) return;

            // Fallback for compositors without a cursor bridge. mouse.x/y are
            // surface-local, so each step is added to the current position.
            root.moveTo(
                root.freeX + mouse.x - dragArea.pointerX,
                root.freeY + mouse.y - dragArea.pointerY
            );
        }

        onReleased: dragArea.dragging = false
        onCanceled: dragArea.dragging = false
    }

    // Cursor updates arrive from the compositor, not from this moving window,
    // so they cannot feed back into the position being dragged.
    Connections {
        target: OF.WindowModel
        function onCursorXChanged() { dragArea.followCursor(); }
        function onCursorYChanged() { dragArea.followCursor(); }
    }
}
