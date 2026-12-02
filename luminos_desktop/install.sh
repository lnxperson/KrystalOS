#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
# Install the LuminOS desktop base into a rootfs (or the live system).
set -euo pipefail

luminos_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
destdir="${DESTDIR:-}"

install -Dm755 "${luminos_root}/bin/luminos-mode"           "${destdir}/usr/local/bin/luminos-mode"
install -Dm755 "${luminos_root}/bin/luminos-shell"          "${destdir}/usr/local/bin/luminos-shell"
install -Dm755 "${luminos_root}/bin/luminos-session"        "${destdir}/usr/local/bin/luminos-session"
install -Dm755 "${luminos_root}/bin/luminos-window-action"  "${destdir}/usr/local/bin/luminos-window-action"
install -Dm755 "${luminos_root}/bin/luminos-app-scan"       "${destdir}/usr/local/bin/luminos-app-scan"

install -Dm644 "${luminos_root}/config/quickshell/luminos-normal/shell.qml" \
    "${destdir}/etc/xdg/quickshell/luminos-normal/shell.qml"
install -Dm644 "${luminos_root}/config/quickshell/luminos-light/shell.qml" \
    "${destdir}/etc/xdg/quickshell/luminos-light/shell.qml"
for module in "${luminos_root}"/config/quickshell/common/*.qml; do
    install -Dm644 "${module}" \
        "${destdir}/etc/xdg/quickshell/common/$(basename -- "${module}")"
done
# Bundled LuminOS artwork. Keeping it in one directory lets the future
# Settings app replace a single file without editing any QML view.
for icon in "${luminos_root}"/config/quickshell/icons/*; do
    install -Dm644 "${icon}" \
        "${destdir}/etc/xdg/quickshell/icons/$(basename -- "${icon}")"
done
for wallpaper in "${luminos_root}"/config/quickshell/wallpapers/*; do
    install -Dm644 "${wallpaper}" \
        "${destdir}/etc/xdg/quickshell/wallpapers/$(basename -- "${wallpaper}")"
done
# Old single-wallpaper builds must not keep an unreferenced image behind.
rm -f -- "${destdir}/etc/xdg/quickshell/wallpapers/default.jpg"
install -Dm644 "${luminos_root}/config/glass.conf" \
    "${destdir}/etc/xdg/luminos/glass.conf"
install -Dm644 "${luminos_root}/config/gtk/gtk.css" \
    "${destdir}/etc/xdg/luminos/gtk/gtk.css"
install -Dm644 "${luminos_root}/config/kwin/luminos-window-bridge.js" \
    "${destdir}/etc/xdg/luminos/kwin/luminos-window-bridge.js"
# Native KWin decoration used in normal mode. It must be a real window frame
# so dragging and stacking behave like the rest of the desktop.
install -Dm644 "${luminos_root}/config/kwin/decorations/luminos/metadata.json" \
    "${destdir}/usr/share/kwin/decorations/luminos/metadata.json"
for qml in "${luminos_root}"/config/kwin/decorations/luminos/contents/ui/*.qml; do
    install -Dm644 "${qml}" \
        "${destdir}/usr/share/kwin/decorations/luminos/contents/ui/$(basename -- "${qml}")"
done
# The KWin decoration reads the shared icon directory installed above, so
# bundled app artwork still has one replaceable source.
# FrameSvg needs this nine-slice mask to hand KWin a QRegion for backdrop blur.
install -Dm644 "${luminos_root}/config/kwin/decorations/luminos/contents/ui/mask.svg" \
    "${destdir}/usr/share/kwin/decorations/luminos/contents/ui/mask.svg"
# Quickshell module imports must live inside each config folder. Symlinks let
# both modes share one canonical copy of the modules.
for mode in luminos-normal luminos-light; do
    ln -sfn ../common "${destdir}/etc/xdg/quickshell/${mode}/common"
done
install -Dm644 "${luminos_root}/config/sway/config" \
    "${destdir}/etc/xdg/sway/config"

# Bottom-corner rounding is a real KWin effect, so it has to be compiled for
# the compositor that will load it. Keep the source in the image too so it can
# be rebuilt by hand after a KWin upgrade.
effect_src="${luminos_root}/kwin/luminos-bottom-corners"
for source_file in CMakeLists.txt metadata.json plugin.cpp; do
    install -Dm644 "${effect_src}/${source_file}" \
        "${destdir}/usr/local/share/luminos/kwin/luminos-bottom-corners/${source_file}"
done
if command -v cmake >/dev/null 2>&1 && command -v ninja >/dev/null 2>&1; then
    effect_build="${luminos_root}/build/kwin-effect-install"
    cmake -S "${effect_src}" -B "${effect_build}" -G Ninja \
        -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
    cmake --build "${effect_build}"
    DESTDIR="${destdir}" cmake --install "${effect_build}"
else
    printf 'WARNING: cmake/ninja unavailable; KWin bottom-corner effect was not built\n' >&2
fi

printf 'Installed LuminOS desktop base into %s\n' "${destdir:-/}"
