// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Ten numbered workspace buttons for the top panel. A tiny helper reports the
// compositor's current desktop; clicking a number asks the same helper to
// switch. KWin and sway are handled behind it.
import QtQuick
import Quickshell
import Quickshell.Io
import qs.common as KM

Row {
    id: root

    property int current: 1
    readonly property int workspaceCount: 10
    spacing: 2

    Component.onCompleted: ensureProcess.exec(["krystalos-workspaces", "ensure",
        String(root.workspaceCount)])

    Process {
        id: ensureProcess
        stderr: SplitParser { onRead: data => {} }
    }

    Process {
        id: switchProcess
        stderr: SplitParser { onRead: data => {} }
    }

    Process {
        id: listProcess
        running: true
        command: [
            "bash", "-c",
            "while :; do krystalos-workspaces list; sleep 1; done"
        ]
        stdout: SplitParser {
            onRead: data => {
                try {
                    const value = JSON.parse(data);
                    if (value && value.current)
                        root.current = Number(value.current);
                } catch (e) {}
            }
        }
    }

    Repeater {
        model: root.workspaceCount

        Rectangle {
            id: button
            required property int index
            readonly property int workspace: index + 1
            readonly property bool selected: root.current === workspace

            width: 22
            height: 22
            radius: 6
            color: selected ? KM.Palette.accent
                : hover.containsMouse ? KM.Palette.controlHover
                : "transparent"

            Text {
                anchors.centerIn: parent
                text: button.workspace
                color: button.selected ? KM.Palette.surface
                    : KM.Palette.foreground
                font.pixelSize: 10
                font.weight: button.selected ? Font.DemiBold : Font.Normal
            }

            MouseArea {
                id: hover
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: switchProcess.exec(["krystalos-workspaces", "switch",
                    String(button.workspace)])
            }
        }
    }
}
