#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
# Load both shell entrypoints offscreen to catch QML regressions.
set -euo pipefail

of_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

fail() { printf 'FAIL: %s\n' "$1" >&2; exit 1; }

command -v qs >/dev/null 2>&1 || { printf 'SKIP: qs not installed\n'; exit 0; }

for mode in normal light; do
    output="$(
        timeout 5 env -u WAYLAND_DISPLAY QT_QPA_PLATFORM=offscreen \
            OPENFLOW_MODE="${mode}" qs -n -p \
            "${of_root}/config/quickshell/openflow-${mode}/shell.qml" 2>&1 || true
    )"
    grep -q "\[OpenFlow\] shell ready — mode=${mode}" <<<"${output}" \
        || fail "${mode} shell did not report readiness: ${output}"
    grep -q 'Configuration Loaded' <<<"${output}" \
        || fail "${mode} configuration did not load: ${output}"
done

printf 'openflow-shell: both modes loaded offscreen\n'
