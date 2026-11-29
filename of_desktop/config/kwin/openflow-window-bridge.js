// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// KWin side of the OpenFlow window bridge. Quickshell has no generic D-Bus
// service module, so the bridge prints compact JSON snapshots to stderr.
// openflow-session redirects KWin stderr to $XDG_RUNTIME_DIR/openflow/kwin.log
// and WindowModel.qml tails that file.

var ofWatched = {};
var ofDecorated = {};

function ofWindowData(w, reason) {
    var g = w.frameGeometry;
    return {
        reason: reason,
        id: String(w.internalId),
        caption: w.caption,
        resClass: w.resourceClass,
        x: g.x,
        y: g.y,
        width: g.width,
        height: g.height,
        minimized: w.minimized === true,
        active: w.active === true,
        maximizeMode: w.maximizeMode,
        fullscreen: w.fullScreen === true,
        normalWindow: w.normalWindow !== false
    };
}

function ofSend(reason) {
    var out = [];
    var windows = workspace.windowList();
    for (var i = 0; i < windows.length; i++) {
        var w = windows[i];
        // Quickshell draws the wallpaper and titlebar overlays; they must
        // never receive an overlay titlebar of their own.
        if (w.resourceClass === "quickshell") continue;
        // KWin's internal desktop/background client has neither a class nor a
        // caption. It is not an application window and must not get a bar.
        if (!w.resourceClass && !w.caption) continue;
        out.push(ofWindowData(w, reason));
    }
    print("OFWIN " + JSON.stringify(out));
}

function ofDecorate(w) {
    if (!w || w.resourceClass === "quickshell" || w.normalWindow === false) return;
    var id = String(w.internalId);
    if (ofDecorated[id]) return;
    ofDecorated[id] = true;
    try {
        // Our overlay titlebar replaces the compositor decoration. Without
        // this there would be two titlebars stacked on top of each other.
        w.noBorder = true;
    } catch (e) {
        // Some internal windows do not allow changing decorations.
    }
}

function ofWatch(w) {
    if (!w || w.resourceClass === "quickshell") return;
    var id = String(w.internalId);
    if (ofWatched[id]) return;
    ofWatched[id] = true;

    var changed = function () { ofSend("changed"); };
    var signals = ["frameGeometryChanged", "captionChanged", "minimizedChanged", "activeChanged"];
    for (var i = 0; i < signals.length; i++) {
        try {
            if (typeof w[signals[i]] === "function") w[signals[i]].connect(changed);
        } catch (e) {
            // A signal may disappear on deleted windows; harmless here.
        }
    }
}

function ofRegister(w) {
    ofDecorate(w);
    ofWatch(w);
}

// Existing windows (the shell is started before KWin, so normally there are
// none yet, but a reload or a late script load can see some).
var initial = workspace.windowList();
for (var i = 0; i < initial.length; i++) ofRegister(initial[i]);
ofSend("load");

workspace.windowAdded.connect(function (w) {
    ofRegister(w);
    ofSend("added");
});
workspace.windowRemoved.connect(function () { ofSend("removed"); });
workspace.windowActivated.connect(function () { ofSend("activated"); });
workspace.currentDesktopChanged.connect(function () { ofSend("desktop"); });
