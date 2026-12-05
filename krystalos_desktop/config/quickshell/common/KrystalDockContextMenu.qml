// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Right-click menu for a running application in the dock. Placement is
// orientation-aware because the dock can eventually sit on any screen edge.
import QtQuick
import qs.common as KM

KM.KrystalContextMenuWindow {
    id: root

    property var entry: null

    onOpenChanged: {
        if (!root.open)
            root.entry = null;
    }

    function show(anchor, point, target) {
        if (!anchor || !target)
            return;
        root.entry = target;
        root.anchorItem = anchor;
        root.actions = [
            {
                label: "Close app",
                hint: "",
                run: function() { KM.KrystalDockRunning.close(target); }
            },
            {
                label: "View process",
                hint: "",
                run: function() { KM.KrystalDockRunning.viewProcess(target); }
            }
        ];
        root.selectedIndex = 0;

        const gap = KM.Metrics.spaceSm;
        const edge = KM.KrystalDockSettings.edge;
        if (edge === "left" || edge === "right") {
            root.menuY = Math.max(0, Math.min(
                point.y - root.menuHeight / 2,
                Math.max(0, anchor.height - root.menuHeight)
            ));
            root.menuX = edge === "left"
                ? anchor.width + gap
                : -root.menuWidth - gap;
        } else {
            root.menuX = Math.max(0, Math.min(
                point.x - root.menuWidth / 2,
                Math.max(0, anchor.width - root.menuWidth)
            ));
            root.menuY = edge === "top"
                ? anchor.height + gap
                : -root.menuHeight - gap;
        }

        root.open = true;
        root.anchor.updateAnchor();
    }
}
