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

qmllint "${of_root}"/config/quickshell/common/*.qml \
        "${of_root}"/config/quickshell/openflow-*/shell.qml \
    || fail "qmllint rejected the QML sources"

for mode in normal light; do
    output="$(
        timeout 5 env -u WAYLAND_DISPLAY QT_QPA_PLATFORM=offscreen \
            OPENFLOW_MODE="${mode}" qs -vv -n -p \
            "${of_root}/config/quickshell/openflow-${mode}/shell.qml" 2>&1 || true
    )"

    if grep -q 'Configuration Loaded' <<<"${output}"; then
        grep -q "\[OpenFlow\] shell ready — mode=${mode}" <<<"${output}" \
            || fail "${mode} shell did not report readiness: ${output}"
        continue
    fi

    if grep -q 'No PanelWindow backend loaded' <<<"${output}"; then
        grep -q 'Scanning qml file .*HelloCardWindow.qml' <<<"${output}" \
            || fail "${mode} did not discover HelloCardWindow: ${output}"
        # No other load errors are acceptable.
        unexpected="$(
            grep ' ERROR' <<<"${output}" \
                | grep -v -E 'Failed to load configuration|Type OF\.HelloCardWindow unavailable|No PanelWindow backend loaded' \
                || true
        )"
        [[ -z "${unexpected}" ]] || fail "${mode} had extra errors: ${unexpected}"
        continue
    fi

    fail "${mode} configuration did not load: ${output}"
done

printf 'openflow-shell: both modes validated offscreen\n'
