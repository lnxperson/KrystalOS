// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Lumin Terminal: LuminOS's native terminal surface. It is a Quickshell-owned
// PanelWindow, so it can be blurred by the compositor and moved with the same
// margin-based drag path as the hello card. A PTY-backed shell runs behind the
// text surface; script(1) supplies the PTY while Quickshell's Process forwards
// keystrokes and output over pipes.
import Quickshell
import Quickshell.Io
import QtQuick
import QtQml
import qs.common as LM

LM.MovableWindow {
    id: root

    // Variants assigns modelData after constructing the delegate, so this must
    // not be a required property.
    property var modelData
    screen: modelData

    // GlassLuminTerminalWindow blurs this whole item, not just a title strip.
    readonly property alias terminalItem: surface

    property bool announcedOutput: false

    // script(1) allocates a real PTY, so interactive shells and readline keep
    // working even though Quickshell's Process only exposes pipes. env(1)
    // resets the signals script leaves ignored; without it, ^C is echoed by
    // the PTY but its SIGINT is inherited as ignored by the shell's children.
    readonly property var terminalCommand: [
        "/usr/bin/script",
        "-qec",
        "exec env --default-signal=INT --default-signal=QUIT "
        + "--default-signal=TERM /bin/bash --noprofile --norc",
        "/dev/null"
    ]

    // Turn PTY bytes into something a plain QML Text can draw. Escape sequences
    // are removed, backspace edits are applied, carriage returns truncate the
    // current line, and tabs become spaces. The result is capped so a long
    // session cannot grow an unlimited Text node.
    function cleanOutput(value) {
        let raw = String(value || "");
        raw = raw.replace(/\u001b\][^\u0007\u001b]*(?:\u0007|\u001b\\)/g, "");
        raw = raw.replace(/\u001b\[[0-?]*[ -/]*[@-~]/g, "");
        raw = raw.replace(/\u001b[@-Z\\-_]/g, "");
        raw = raw.replace(/\u000d(?=\n)/g, "");

        let out = "";
        for (const ch of raw) {
            if (ch === "\u0008") {
                out = out.slice(0, -1);
            } else if (ch === "\u000d") {
                out = out.slice(0, out.lastIndexOf("\n") + 1);
            } else if (ch === "\t") {
                out += "    ";
            } else if (ch === "\n" || ch >= " ") {
                out += ch;
            }
        }
        return out.slice(-40000);
    }

    // Forward keys straight to the PTY and let the shell's own line editor do
    // echo and editing. The visible output is the PTY stream plus a block caret.
    function sendKey(event) {
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            shell.write("\r");
        } else if (event.key === Qt.Key_Backspace) {
            shell.write("\u007f");
        } else if (event.key === Qt.Key_Tab) {
            shell.write("\t");
        } else if (event.key === Qt.Key_Up) {
            shell.write("\u001b[A");
        } else if (event.key === Qt.Key_Down) {
            shell.write("\u001b[B");
        } else if (event.key === Qt.Key_Right) {
            shell.write("\u001b[C");
        } else if (event.key === Qt.Key_Left) {
            shell.write("\u001b[D");
        } else if (event.key === Qt.Key_Home) {
            shell.write("\u001b[H");
        } else if (event.key === Qt.Key_End) {
            shell.write("\u001b[F");
        } else if (event.key === Qt.Key_Delete) {
            shell.write("\u001b[3~");
        } else if (event.key === Qt.Key_PageUp) {
            shell.write("\u001b[5~");
        } else if (event.key === Qt.Key_PageDown) {
            shell.write("\u001b[6~");
        } else if ((event.modifiers & Qt.ControlModifier)
            && event.key >= Qt.Key_A && event.key <= Qt.Key_Z) {
            // Ctrl+A .. Ctrl+Z map to control bytes 0x01 .. 0x1a, which covers
            // Ctrl+C, Ctrl+D, Ctrl+L, Ctrl+R and Ctrl+Z without special cases.
            shell.write(String.fromCharCode(event.key - Qt.Key_A + 1));
        } else {
            const text = String(event.text || "");
            if (!text || (event.modifiers & (Qt.AltModifier | Qt.MetaModifier))) return false;
            shell.write(text);
        }
        return true;
    }

    Component.onCompleted: {
        console.log("[LuminOS] Lumin Terminal created");
        shell.running = true;
        keySink.forceActiveFocus();
    }

    Component.onDestruction: shell.running = false

    onClosedChanged: {
        if (!root.closed) return;
        shell.running = false;
        console.log("[LuminOS] Lumin Terminal closed");
    }

    Process {
        id: shell
        command: root.terminalCommand
        workingDirectory: String(Quickshell.env("HOME") || "/")
        environment: {
            "TERM": "xterm-256color",
            "COLORTERM": "truecolor"
        }
        stdinEnabled: true

        stdout: StdioCollector {
            id: outputCollector
            // StdioCollector buffers until stream end by default, which would
            // hide a long-lived shell's output entirely.
            waitForEnd: false

            // Confirm the PTY is really producing bytes without dumping shell
            // output into the session log.
            onDataChanged: {
                if (!text) return;
                if (!root.announcedOutput) {
                    root.announcedOutput = true;
                    console.log("[LuminOS] Lumin Terminal shell output ready");
                }
                Qt.callLater(function() { outputFlick.scrollToBottom(); });
            }
        }
        stderr: StdioCollector {
            id: errorCollector
            waitForEnd: false
        }
    }

    exclusionMode: ExclusionMode.Ignore
    surfaceFormat.opaque: false
    color: "transparent"
    focusable: true

    freeX: LM.Metrics.spaceLg * 15
    freeY: LM.Metrics.spaceLg * 5
    freeWidth: 760
    freeHeight: 460
    collapsedHeight: LM.Metrics.barHeight
    minimumWidth: 420
    minimumHeight: 220

    Item {
        id: surface
        anchors.fill: parent
        transformOrigin: Item.Center
        scale: root.windowScale
        opacity: root.windowOpacity

        // Exposed so the Normal Mode blur region follows the same rounding as
        // the visible frame: 12 px normally, square when maximized.
        property int radius: root.maximized ? 0 : LM.Metrics.radius

        Rectangle {
            id: frame
            anchors.fill: parent
            radius: surface.radius
            color: LM.Environment.glass ? LM.Palette.glassTint : LM.Palette.surface
            border {
                width: 1
                color: LM.Palette.border
            }
        }

        Text {
            id: title
            anchors {
                left: parent.left
                leftMargin: LM.Metrics.spaceMd
                verticalCenter: titleStrip.verticalCenter
            }
            text: "Lumin Terminal"
            color: LM.Palette.foreground
            font {
                pixelSize: 13
                bold: true
            }
        }

        Item {
            id: titleStrip
            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
            }
            height: LM.Metrics.barHeight
        }

        WindowControls {
            anchors {
                right: parent.right
                rightMargin: LM.Metrics.spaceSm
                verticalCenter: titleStrip.verticalCenter
            }
            maximized: root.maximized
            foreground: LM.Palette.foreground

            onCloseRequested: root.closed = true
            onMinimizeRequested: {
                root.toggleMinimize();
                if (!root.collapsed) keySink.forceActiveFocus();
            }
            onMaximizeRequested: {
                root.toggleMaximize();
                keySink.forceActiveFocus();
            }
        }

        // PTY output, including the shell's own echo, scrolls as one text
        // surface. A transparent MouseArea over it focuses the window on
        // click without stealing keys from the focus sink below.
        Item {
            id: body
            anchors {
                fill: parent
                topMargin: LM.Metrics.barHeight
                bottomMargin: LM.Metrics.spaceMd
                leftMargin: LM.Metrics.spaceMd
                rightMargin: LM.Metrics.spaceMd
            }
            visible: !root.collapsed

            Flickable {
                id: outputFlick
                anchors.fill: parent
                clip: true
                interactive: true
                boundsBehavior: Flickable.StopAtBounds
                contentWidth: width
                contentHeight: Math.max(height, outputText.implicitHeight)

                function scrollToBottom() {
                    outputFlick.contentY = Math.max(
                        0, outputFlick.contentHeight - outputFlick.height
                    );
                }

                Text {
                    id: outputText
                    width: outputFlick.width
                    text: root.cleanOutput(outputCollector.text
                        + errorCollector.text) + "█"
                    color: LM.Palette.foreground
                    opacity: 0.92
                    font {
                        family: "monospace"
                        pixelSize: 13
                    }
                    wrapMode: Text.WrapAnywhere
                    renderType: Text.NativeRendering
                }
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton
                z: 1
                // Focus on press without swallowing the drag underneath.
                onPressed: mouse => {
                    keySink.forceActiveFocus();
                    mouse.accepted = false;
                }
            }
        }

        // An invisible focus item owns the keyboard.
        Item {
            id: keySink
            anchors.fill: body
            visible: !root.collapsed
            focus: true
            Keys.enabled: true
            onActiveFocusChanged: console.log(
                "[LuminOS] Lumin Terminal input focus=" + activeFocus
            )
            Keys.onPressed: event => {
                if (root.sendKey(event)) event.accepted = true;
            }
        }

        Text {
            anchors {
                left: parent.left
                leftMargin: LM.Metrics.spaceMd
                verticalCenter: titleStrip.verticalCenter
            }
            visible: root.collapsed
            text: "Lumin Terminal — running"
            color: LM.Palette.foreground
            opacity: 0.8
            font.pixelSize: 13
        }
    }
}
