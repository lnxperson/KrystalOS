// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Panel status monitor. krystalos-status streams CPU and memory percentages;
// clicking the monitor opens the quick-action placeholder.
import QtQuick
import Quickshell
import Quickshell.Io
import qs.common as KM

Rectangle {
    id: root

    property int cpu: 0
    property int mem: 0

    implicitWidth: label.implicitWidth + KM.Metrics.spaceMd * 2
    implicitHeight: 28
    radius: 9
    color: KM.Palette.controlHover
    opacity: hover.containsMouse ? 1 : 0.72
    border {
        width: 1
        color: hover.containsMouse ? KM.Palette.accent : KM.Palette.pillBorder
    }

    Process {
        id: statusProcess
        running: true
        command: ["krystalos-status"]
        stdout: SplitParser {
            onRead: data => {
                try {
                    const value = JSON.parse(data);
                    if (value) {
                        root.cpu = Number(value.cpu) || 0;
                        root.mem = Number(value.mem) || 0;
                    }
                } catch (e) {}
            }
        }
        stderr: SplitParser { onRead: data => {} }
    }

    Text {
        id: label
        anchors.centerIn: parent
        text: "CPU " + root.cpu + "%   RAM " + root.mem + "%"
        color: KM.Palette.foreground
        font.pixelSize: 10
    }

    MouseArea {
        id: hover
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: KM.KrystalDockState.togglePanelPopup("actions")
    }
}
