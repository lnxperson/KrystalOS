#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
# Verify that the sandbox launcher redirects XDG roots and D-Bus.
set -euo pipefail

of_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
sandbox_bin="${of_root}/bin/openflow-sandbox"
tmpdir="$(mktemp -d)"
trap 'rm -rf -- "${tmpdir}"' EXIT

fail() { printf 'FAIL: %s\n' "$1" >&2; exit 1; }

mkdir -p "${tmpdir}/fakebin" "${tmpdir}/config/quickshell/openflow-light"
touch "${tmpdir}/config/quickshell/openflow-light/shell.qml"
cat >"${tmpdir}/fakebin/qs" <<EOF
#!/usr/bin/env bash
printf '%s\n' "\${XDG_CONFIG_HOME:-}" >"${tmpdir}/xdg_config"
printf '%s\n' "\${XDG_RUNTIME_DIR:-}" >"${tmpdir}/xdg_runtime"
printf '%s\n' "\${DBUS_SESSION_BUS_ADDRESS:-unset}" >"${tmpdir}/dbus"
printf '%s\n' "\$@" >"${tmpdir}/args"
EOF
chmod +x "${tmpdir}/fakebin/qs"

export PATH="${tmpdir}/fakebin:${PATH}"
export OPENFLOW_CONFIG_DIR="${tmpdir}/config"
export OPENFLOW_SANDBOX_ROOT="${tmpdir}/openflow/sandbox"

"${sandbox_bin}" init >/dev/null
for dir in config data cache state runtime; do
    [[ -d "${tmpdir}/openflow/sandbox/${dir}" ]] || fail "missing sandbox/${dir}"
done
[[ "$(stat -c '%a' "${tmpdir}/openflow/sandbox/runtime")" == "700" ]] \
    || fail "sandbox runtime is not private"

"${sandbox_bin}" shell light >/dev/null

[[ "$(cat "${tmpdir}/xdg_config")" == "${tmpdir}/openflow/sandbox/config" ]] \
    || fail "XDG_CONFIG_HOME was not redirected"
[[ "$(cat "${tmpdir}/xdg_runtime")" == "${tmpdir}/openflow/sandbox/runtime" ]] \
    || fail "XDG_RUNTIME_DIR was not redirected"
[[ "$(cat "${tmpdir}/dbus")" == "unset" ]] \
    || fail "D-Bus session was not detached"
[[ "$(sed -n '1p' "${tmpdir}/args")" == "-n" ]] || fail "missing -n flag"
[[ "$(sed -n '2p' "${tmpdir}/args")" == "-p" ]] || fail "expected --path"
[[ "$(sed -n '3p' "${tmpdir}/args")" == \
    "${tmpdir}/config/quickshell/openflow-light/shell.qml" ]] || fail "wrong QML path"

"${sandbox_bin}" clean >/dev/null
[[ ! -e "${tmpdir}/openflow/sandbox" ]] || fail "clean did not remove the sandbox"

printf 'openflow-sandbox: isolation tests passed\n'
