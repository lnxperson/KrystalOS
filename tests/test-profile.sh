#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
# Static checks for the OpenFlow ISO profile: desktop staging, SDDM autologin
# and the session entry that hands control to openflow-session.
set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
profile="${repo_dir}/profiles/openflow"
fail() { printf 'FAIL: %s\n' "$1" >&2; exit 1; }

bash -n "${repo_dir}/build.sh" \
    "${profile}/airootfs/root/customize_airootfs.sh" \
    || fail "ISO scripts have a syntax error"

grep -q 'of_desktop/packages.x86_64' "${repo_dir}/build.sh" \
    || fail "build.sh does not merge the desktop package manifest"
grep -q 'airootfs/root/openflow-desktop' "${repo_dir}/build.sh" \
    || fail "build.sh does not stage of_desktop into airootfs"

grep -qx 'sddm' "${profile}/packages.x86_64" \
    || fail "sddm is not in the ISO packages"
for package in quickshell kwin sway qt6-tools; do
    grep -qx "${package}" "${repo_dir}/of_desktop/packages.x86_64" \
        || fail "desktop manifest is missing ${package}"
done

autologin="${profile}/airootfs/etc/sddm.conf.d/10-openflow.conf"
grep -q '^User=openflow$' "${autologin}" \
    || fail "SDDM autologin user is not openflow"
grep -q '^Session=openflow.desktop$' "${autologin}" \
    || fail "SDDM autologin session is not openflow.desktop"

session="${profile}/airootfs/usr/share/wayland-sessions/openflow.desktop"
grep -q '^Type=Session$' "${session}" \
    || fail "OpenFlow session file is not a session entry"
grep -q '^Exec=/usr/local/bin/openflow-session$' "${session}" \
    || fail "OpenFlow session does not execute openflow-session"

customize="${profile}/airootfs/root/customize_airootfs.sh"
[[ -x "${customize}" ]] || fail "customize_airootfs.sh is not executable"
grep -q 'bash "${desktop_src}/install.sh"' "${customize}" \
    || fail "ISO customization does not install of_desktop"
grep -q 'systemctl set-default graphical.target' "${customize}" \
    || fail "ISO does not boot into a graphical target"
grep -q 'systemctl enable sddm.service' "${customize}" \
    || fail "SDDM service is not enabled"

printf 'openflow ISO profile: static integration tests passed\n'
