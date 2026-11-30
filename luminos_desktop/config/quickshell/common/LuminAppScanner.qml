// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Runs luminos-app-scan and publishes the result to LuminAppModel. This must be
// a normal Scope rather than a singleton: Quickshell does not start Process
// children that live inside a pragma Singleton.
import QtQml
import Quickshell
import Quickshell.Io
import qs.common as LM

Scope {
    id: root

    property string scanCommand: ""

    function quote(value) {
        return "'" + String(value || "").replace(/'/g, "'\\''") + "'";
    }

    function restart() {
        scanner.running = false;
        scanner.running = true;
    }

    Component.onCompleted: {
        const override = Quickshell.env("LUMINOS_APP_SCAN") || "";
        const installed = "/usr/local/bin/luminos-app-scan";
        const dev = Quickshell.shellPath("../../../bin/luminos-app-scan");
        root.scanCommand = [
            "scan=", root.quote(override || installed), "; ",
            "[ -x \"$scan\" ] || scan=", root.quote(dev), "; ",
            "exec bash \"$scan\""
        ].join("");
        LM.LuminAppModel.begin();
        root.restart();
    }

    Process {
        id: scanner
        command: ["bash", "-c", root.scanCommand]
        running: false

        stdout: SplitParser {
            onRead: line => LM.LuminAppModel.addLine(line)
        }

        onExited: {
            LM.LuminAppModel.finish();
            console.log(`[LuminOS] found ${LM.LuminAppModel.apps.length} installed applications`);
        }
    }

    // Pick up applications installed while the shell is running.
    Timer {
        interval: 60000
        repeat: true
        running: true
        onTriggered: root.restart()
    }
}
