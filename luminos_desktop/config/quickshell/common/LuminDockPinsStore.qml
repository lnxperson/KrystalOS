// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// File-backed storage for LuminDockPins. This is a Scope, not a singleton:
// Quickshell does not start FileView children that live inside a pragma Singleton.
import QtQml
import Quickshell
import Quickshell.Io
import qs.common as LM

Scope {
    id: root

    readonly property string filePath: LM.LuminDockPins.filePath
    property bool pendingWrite: false

    function writePins() {
        if (!root.filePath) return;
        // A click can arrive before the initial FileView load completes. Hold
        // that write until the load finishes so it cannot overwrite the pin.
        if (!pinsFile.loaded) {
            root.pendingWrite = true;
            return;
        }
        pinsFile.setText(LM.LuminDockPins.serialize());
    }

    function loadPins() {
        LM.LuminDockPins.begin();
        const text = pinsFile.loaded ? pinsFile.text() : "";
        const lines = String(text).split(/\r?\n/);
        for (const line of lines) {
            if (line.trim())
                LM.LuminDockPins.addLine(line);
        }
        LM.LuminDockPins.finish();
    }

    FileView {
        id: pinsFile
        path: root.filePath
        atomicWrites: true

        onLoaded: {
            root.loadPins();
            if (root.pendingWrite) {
                root.pendingWrite = false;
                pinsFile.setText(LM.LuminDockPins.serialize());
            }
        }
        onLoadFailed: {
            root.loadPins();
            if (root.pendingWrite) {
                root.pendingWrite = false;
                pinsFile.setText(LM.LuminDockPins.serialize());
            }
        }
        onSaveFailed: console.log("[LuminOS] could not save dock pins")
    }

    Connections {
        target: LM.LuminDockPins
        function onStoreRequested() { root.writePins(); }
    }
}
