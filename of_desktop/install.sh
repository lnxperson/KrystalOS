#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
# Install the OpenFlow desktop base into a rootfs (or the live system).
set -euo pipefail

of_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
destdir="${DESTDIR:-}"

install -Dm755 "${of_root}/bin/openflow-mode"           "${destdir}/usr/local/bin/openflow-mode"
install -Dm755 "${of_root}/bin/openflow-shell"          "${destdir}/usr/local/bin/openflow-shell"
install -Dm755 "${of_root}/bin/openflow-session"        "${destdir}/usr/local/bin/openflow-session"
install -Dm755 "${of_root}/bin/openflow-window-action"  "${destdir}/usr/local/bin/openflow-window-action"

install -Dm644 "${of_root}/config/quickshell/openflow-normal/shell.qml" \
    "${destdir}/etc/xdg/quickshell/openflow-normal/shell.qml"
install -Dm644 "${of_root}/config/quickshell/openflow-light/shell.qml" \
    "${destdir}/etc/xdg/quickshell/openflow-light/shell.qml"
for module in "${of_root}"/config/quickshell/common/*.qml; do
    install -Dm644 "${module}" \
        "${destdir}/etc/xdg/quickshell/common/$(basename -- "${module}")"
done
install -Dm644 "${of_root}/config/quickshell/wallpapers/default.jpg" \
    "${destdir}/etc/xdg/quickshell/wallpapers/default.jpg"
install -Dm644 "${of_root}/config/glass.conf" \
    "${destdir}/etc/xdg/openflow/glass.conf"
install -Dm644 "${of_root}/config/gtk/gtk.css" \
    "${destdir}/etc/xdg/openflow/gtk/gtk.css"
install -Dm644 "${of_root}/config/kwin/openflow-window-bridge.js" \
    "${destdir}/etc/xdg/openflow/kwin/openflow-window-bridge.js"
# Native KWin decoration used in normal mode. It must be a real window frame
# so dragging and stacking behave like the rest of the desktop.
install -Dm644 "${of_root}/config/kwin/decorations/openflow/metadata.json" \
    "${destdir}/usr/share/kwin/decorations/openflow/metadata.json"
for qml in "${of_root}"/config/kwin/decorations/openflow/contents/ui/*.qml; do
    install -Dm644 "${qml}" \
        "${destdir}/usr/share/kwin/decorations/openflow/contents/ui/$(basename -- "${qml}")"
done
# FrameSvg needs this nine-slice mask to hand KWin a QRegion for backdrop blur.
install -Dm644 "${of_root}/config/kwin/decorations/openflow/contents/ui/mask.svg" \
    "${destdir}/usr/share/kwin/decorations/openflow/contents/ui/mask.svg"
# Quickshell module imports must live inside each config folder. Symlinks let
# both modes share one canonical copy of the modules.
for mode in openflow-normal openflow-light; do
    ln -sfn ../common "${destdir}/etc/xdg/quickshell/${mode}/common"
done
install -Dm644 "${of_root}/config/sway/config" \
    "${destdir}/etc/xdg/sway/config"

# Bottom-corner rounding is a real KWin effect, so it has to be compiled for
# the compositor that will load it. Keep the source in the image too so it can
# be rebuilt by hand after a KWin upgrade.
effect_src="${of_root}/kwin/openflow-bottom-corners"
for source_file in CMakeLists.txt metadata.json plugin.cpp; do
    install -Dm644 "${effect_src}/${source_file}" \
        "${destdir}/usr/local/share/openflow/kwin/openflow-bottom-corners/${source_file}"
done
if command -v cmake >/dev/null 2>&1 && command -v ninja >/dev/null 2>&1; then
    effect_build="${of_root}/build/kwin-effect-install"
    cmake -S "${effect_src}" -B "${effect_build}" -G Ninja \
        -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
    cmake --build "${effect_build}"
    DESTDIR="${destdir}" cmake --install "${effect_build}"
else
    printf 'WARNING: cmake/ninja unavailable; KWin bottom-corner effect was not built\n' >&2
fi

printf 'Installed OpenFlow desktop base into %s\n' "${destdir:-/}"
