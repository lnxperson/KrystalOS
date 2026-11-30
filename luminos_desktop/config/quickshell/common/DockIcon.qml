// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Small vector placeholder icons shared by the dock, start menu, search and
// dashboard. No icon-theme or binary assets are needed yet.
import QtQuick
import qs.common as LM

Item {
    id: root

    property string kind: "start"
    property color iconColor: LM.Palette.foreground
    property real size: 24

    width: size
    height: size

    Rectangle {
        visible: root.kind === "start"
        anchors.centerIn: parent
        width: root.size * 0.86
        height: width
        color: "transparent"

        Grid {
            anchors.centerIn: parent
            columns: 2
            rows: 2
            spacing: root.size * 0.1

            Repeater {
                model: 4
                Rectangle {
                    width: root.size * 0.34
                    height: width
                    radius: width * 0.22
                    color: root.iconColor
                }
            }
        }
    }

    Item {
        visible: root.kind === "search"
        anchors.centerIn: parent
        width: root.size
        height: root.size

        Rectangle {
            anchors {
                horizontalCenter: parent.horizontalCenter
                top: parent.top
                topMargin: root.size * 0.08
            }
            width: root.size * 0.58
            height: width
            radius: width / 2
            color: "transparent"
            border {
                width: Math.max(1.5, root.size * 0.09)
                color: root.iconColor
            }
        }

        Rectangle {
            width: root.size * 0.1
            height: root.size * 0.34
            radius: width / 2
            color: root.iconColor
            transformOrigin: Item.Center
            rotation: -45
            x: root.size * 0.58
            y: root.size * 0.58
        }
    }

    Grid {
        visible: root.kind === "dashboard"
        anchors.centerIn: parent
        columns: 2
        rows: 2
        spacing: root.size * 0.12

        Repeater {
            model: 4
            Rectangle {
                width: root.size * 0.36
                height: width
                radius: width * 0.24
                color: root.iconColor
                opacity: index === 0 ? 1 : 0.72
            }
        }
    }

    Rectangle {
        visible: root.kind === "terminal" || root.kind === "calculator"
            || root.kind === "viewer" || root.kind === "store"
        anchors.centerIn: parent
        width: root.size * 0.82
        height: root.size * 0.82
        radius: root.size * 0.16
        color: root.iconColor
        opacity: 0.16
        border {
            width: 1
            color: root.iconColor
        }

        Text {
            anchors.centerIn: parent
            text: root.kind === "terminal" ? ">_"
                : root.kind === "calculator" ? "="
                : root.kind === "viewer" ? "▣" : "▰"
            color: root.iconColor
            font {
                pixelSize: root.size * 0.44
                bold: true
            }
        }
    }

    Rectangle {
        visible: root.kind === "files" || root.kind === "notes"
            || root.kind === "photos" || root.kind === "doc"
        anchors.centerIn: parent
        width: root.size * 0.82
        height: root.size * 0.68
        radius: root.size * 0.1
        color: root.iconColor
        opacity: 0.16
        border {
            width: 1
            color: root.iconColor
        }

        Text {
            anchors.centerIn: parent
            text: root.kind === "files" ? "▤"
                : root.kind === "notes" ? "≡"
                : root.kind === "photos" ? "◇" : "▤"
            color: root.iconColor
            font.pixelSize: root.size * 0.46
        }
    }

    Item {
        visible: root.kind === "settings" || root.kind === "weather"
            || root.kind === "power" || root.kind === "restart"
            || root.kind === "sleep" || root.kind === "lock"
            || root.kind === "user" || root.kind === "chevron"
        anchors.centerIn: parent
        width: root.size
        height: root.size

        Text {
            anchors.centerIn: parent
            text: root.kind === "settings" ? "⚙"
                : root.kind === "weather" ? "☀"
                : root.kind === "power" ? "⏻"
                : root.kind === "restart" ? "⟳"
                : root.kind === "sleep" ? "☾"
                : root.kind === "lock" ? "◉"
                : root.kind === "user" ? "●" : "›"
            color: root.iconColor
            font.pixelSize: root.size * 0.72
        }
    }

    Rectangle {
        visible: root.kind === "picture"
        anchors.centerIn: parent
        width: root.size * 0.86
        height: root.size * 0.7
        radius: root.size * 0.1
        color: "transparent"
        border {
            width: 1.5
            color: root.iconColor
        }

        Text {
            anchors.centerIn: parent
            text: "△"
            color: root.iconColor
            font.pixelSize: root.size * 0.5
        }
    }
}
