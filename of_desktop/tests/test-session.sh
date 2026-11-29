#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
# Verify that explicit and persisted modes select the right compositor.
set -euo pipefail

of_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
tmpdir="$(mktemp -d)"
trap 'rm -rf -- "${tmpdir}"' EXIT

fail() { printf 'FAIL: %s\n' "$1" >&2; exit 1; }

mkdir -p "${tmpdir}/fakebin" "${tmpdir}/runtime" "${tmpdir}/config"
chmod 700 "${tmpdir}/runtime"

cat >"${tmpdir}/fakebin/qs" <<'EOF'
#!/usr/bin/env bash
exit 0
EOF
cat >"${tmpdir}/fakebin/kwin_wayland" <<EOF
#!/usr/bin/env bash
printf 'kwin\n' >"${tmpdir}/compositor"
EOF
cat >"${tmpdir}/fakebin/sway" <<EOF
#!/usr/bin/env bash
printf 'sway\n' >"${tmpdir}/compositor"
EOF
chmod +x "${tmpdir}/fakebin/"*

# A socket file lets openflow-shell skip its wait loop immediately.
python3 -c 'import socket, sys; socket.socket(socket.AF_UNIX).bind(sys.argv[1])' \
    "${tmpdir}/runtime/wayland-test"

export PATH="${tmpdir}/fakebin:${PATH}"
export XDG_CONFIG_HOME="${tmpdir}/config"
export XDG_RUNTIME_DIR="${tmpdir}/runtime"
export DBUS_SESSION_BUS_ADDRESS="unix:path=/dev/null"
export OPENFLOW_WAYLAND_DISPLAY="wayland-test"

"${of_root}/bin/openflow-mode" set light >/dev/null

run_session() {
    rm -f -- "${tmpdir}/compositor"
    "${of_root}/bin/openflow-session" >/dev/null 2>&1 || true
    cat "${tmpdir}/compositor" 2>/dev/null || printf 'none\n'
}

[[ "$(OPENFLOW_MODE=normal run_session)" == "kwin" ]] \
    || fail "explicit normal mode did not select KWin"
[[ "$(OPENFLOW_MODE=light run_session)" == "sway" ]] \
    || fail "explicit light mode did not select sway"
[[ "$(OPENFLOW_MODE= run_session)" == "sway" ]] \
    || fail "empty explicit mode did not fall back to persisted light"

printf 'openflow-session: mode selection tests passed\n'
