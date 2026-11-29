#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
# Load both shell entrypoints offscreen to catch QML regressions.
# A real PanelWindow cannot be created offscreen, so that specific backend
# error is accepted while everything else must load cleanly.
set -euo pipefail

of_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

fail() { printf 'FAIL: %s\n' "$1" >&2; exit 1; }

command -v qs >/dev/null 2>&1 || { printf 'SKIP: qs not installed\n'; exit 0; }

# Variants assigns modelData after constructing the delegate. A required
# property fails QML's constructor check before that assignment, so no window
# is ever created. Keep this regression from coming back.
if grep -R -n 'required property var modelData' "${of_root}/config/quickshell"; then
    fail "Variants delegates must not declare modelData as required"
fi

# Glass blur regions must follow the rounded surfaces they sit behind;
# a plain Region is square even when the item itself has rounded corners.
glass_dir="${of_root}/config/quickshell/common"
grep -q 'radius: root.cardItem.radius' "${glass_dir}/GlassHelloCardWindow.qml" \
    || fail "hello card blur region is not rounded"
grep -q 'topLeftRadius: root.barItem.corner' "${glass_dir}/GlassForeignTitleBar.qml" \
    || fail "titlebar blur region does not round its top-left corner"
grep -q 'topRightRadius: root.barItem.corner' "${glass_dir}/GlassForeignTitleBar.qml" \
    || fail "titlebar blur region does not round its top-right corner"
grep -q 'item: root.terminalItem' "${glass_dir}/GlassFlowminalWindow.qml" \
    || fail "Flowminal blur region is not the whole terminal surface"
grep -q 'radius: root.terminalItem.radius' "${glass_dir}/GlassFlowminalWindow.qml" \
    || fail "Flowminal blur region does not follow the terminal rounding"

# Flowminal must run a real PTY shell and expose the input path to tests.
flowminal="${glass_dir}/FlowminalWindow.qml"
grep -q 'OF.MovableWindow' "${flowminal}" \
    || fail "Flowminal does not use the movable window base"
grep -q '"/usr/bin/script"' "${flowminal}" \
    || fail "Flowminal does not allocate a PTY for its shell"
grep -q -- '--default-signal=INT' "${flowminal}" \
    || fail "Flowminal shell inherits script's ignored SIGINT"
grep -q 'stdinEnabled: true' "${flowminal}" \
    || fail "Flowminal does not accept keyboard input"
grep -q 'waitForEnd: false' "${flowminal}" \
    || fail "Flowminal collectors buffer until the shell exits"
grep -q 'function sendKey(event)' "${flowminal}" \
    || fail "Flowminal does not forward keys to its shell"
grep -q 'shell.write("\\r")' "${flowminal}" \
    || fail "Flowminal does not send Enter to its shell"
grep -q 'String.fromCharCode(event.key - Qt.Key_A + 1)' "${flowminal}" \
    || fail "Flowminal does not forward Ctrl+C and other control keys"
grep -q 'ch === "\\u0008"' "${flowminal}" \
    || fail "Flowminal does not apply shell backspace edits"
grep -q 'outputFlick.scrollToBottom' "${flowminal}" \
    || fail "Flowminal output does not follow new shell output"
grep -q 'OF.GlassFlowminalWindow' \
    "${of_root}/config/quickshell/openflow-normal/shell.qml" \
    || fail "Normal Mode does not start the blurred Flowminal"
grep -q 'OF.FlowminalWindow' \
    "${of_root}/config/quickshell/openflow-light/shell.qml" \
    || fail "Light Mode does not start the flat Flowminal"

# FlowFiles must use native OpenFlow surfaces and real file services.
explorer="${glass_dir}/FileExplorerWindow.qml"
grep -q 'OF.MovableWindow' "${explorer}" \
    || fail "file explorer does not use the movable window base"
grep -q '"/usr/bin/find"' "${explorer}" \
    || fail "file explorer does not list directories natively"
grep -q '"/usr/bin/xdg-open"' "${explorer}" \
    || fail "file explorer does not launch files"
grep -q 'function parseListing(raw)' "${explorer}" \
    || fail "file explorer has no directory parser"
grep -q 'item: root.surfaceItem' "${glass_dir}/GlassFileExplorerWindow.qml" \
    || fail "file explorer blur region is not the whole surface"
grep -q 'radius: root.surfaceItem.radius' \
    "${glass_dir}/GlassFileExplorerWindow.qml" \
    || fail "file explorer blur region does not follow the frame radius"
grep -q 'OF.GlassFileExplorerWindow' \
    "${of_root}/config/quickshell/openflow-normal/shell.qml" \
    || fail "Normal Mode does not start the blurred file explorer"
grep -q 'OF.FileExplorerWindow' \
    "${of_root}/config/quickshell/openflow-light/shell.qml" \
    || fail "Light Mode does not start the flat file explorer"

# OpenFlow-owned surfaces must move by their anchored margins, not by x/y.
movable="${glass_dir}/MovableWindow.qml"
grep -q 'property int freeX' "${movable}" \
    || fail "movable window has no stored free X position"
grep -q 'property int freeY' "${movable}" \
    || fail "movable window has no stored free Y position"
grep -q 'top: root.maximized ? 0 : root.freeY' "${movable}" \
    || fail "movable window does not use margins for its top position"
grep -q 'left: root.maximized ? 0 : root.freeX' "${movable}" \
    || fail "movable window does not use margins for its left position"
grep -q 'enabled: root.movable && !root.maximized' "${movable}" \
    || fail "movable window drag area is not disabled while maximized"
grep -q 'root.moveTo(' "${movable}" \
    || fail "movable window drag area does not move the window"
grep -q 'root.freeX + mouse.x - dragArea.pointerX' "${movable}" \
    || fail "drag does not accumulate pointer movement"
grep -q 'function followCursor()' "${movable}" \
    || fail "movable window has no compositor-cursor drag path"
grep -q 'function onCursorXChanged() { dragArea.followCursor(); }' "${movable}" \
    || fail "movable window does not follow the compositor cursor"
grep -q 'OFCUR ' "${of_root}/config/kwin/openflow-window-bridge.js" \
    || fail "KWin bridge does not emit pointer-only cursor updates"
grep -q 'workspace.cursorPosChanged.connect' \
    "${of_root}/config/kwin/openflow-window-bridge.js" \
    || fail "KWin bridge does not watch pointer movement"
grep -q 'OF.MovableWindow' "${glass_dir}/HelloCardWindow.qml" \
    || fail "hello card does not use the movable window base"

if command -v qmllint >/dev/null 2>&1; then
    qmllint "${of_root}"/config/quickshell/common/*.qml \
            "${of_root}"/config/quickshell/openflow-*/shell.qml \
        || fail "qmllint rejected the QML sources"
fi

for mode in normal light; do
    output="$(
        timeout 5 env -u WAYLAND_DISPLAY QT_QPA_PLATFORM=offscreen \
            OPENFLOW_MODE="${mode}" OPENFLOW_DISABLE_WINDOW_BRIDGE=1 qs -vv -n -p \
            "${of_root}/config/quickshell/openflow-${mode}/shell.qml" 2>&1 || true
    )"

    if grep -q 'Configuration Loaded' <<<"${output}"; then
        grep -q "\[OpenFlow\] shell ready — mode=${mode}" <<<"${output}" \
            || fail "${mode} shell did not report readiness: ${output}"
        continue
    fi

    if grep -q 'No PanelWindow backend loaded' <<<"${output}"; then
        for module in WallpaperWindow MovableWindow HelloCardWindow WindowModel \
                      WindowControls ForeignTitleBar FlowminalWindow \
                      GlassFlowminalWindow FileExplorerWindow \
                      GlassFileExplorerWindow; do
            grep -q "Scanning qml file .*${module}.qml" <<<"${output}" \
                || fail "${mode} did not discover ${module}: ${output}"
        done
        # No other load errors are acceptable.
        unexpected="$(
            grep -E ' ERROR|Required property modelData was not initialized' <<<"${output}" \
                | grep -v -E 'Failed to load configuration|Type OF\.[A-Za-z]+ unavailable|No PanelWindow backend loaded' \
                || true
        )"
        [[ -z "${unexpected}" ]] || fail "${mode} had extra errors: ${unexpected}"
        continue
    fi

    fail "${mode} configuration did not load: ${output}"
done

printf 'openflow-shell: both modes validated offscreen\n'
