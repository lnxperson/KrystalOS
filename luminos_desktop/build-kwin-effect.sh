#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
# Build the LuminOS KWin effect from source into a Qt plugin directory.
set -euo pipefail

luminos_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
effect_src="${luminos_root}/kwin/luminos-bottom-corners"
output_root="${LUMINOS_KWIN_EFFECT_PREFIX:-${luminos_root}/build/kwin-effect}"
build_dir="${LUMINOS_KWIN_EFFECT_BUILD_DIR:-${luminos_root}/build/kwin-effect-build}"

if [[ ! -f "${effect_src}/CMakeLists.txt" ]]; then
    printf 'ERROR: KWin effect source not found: %s\n' "${effect_src}" >&2
    exit 1
fi

cmake -S "${effect_src}" -B "${build_dir}" -G Ninja \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX="${output_root}"
cmake --build "${build_dir}"
cmake --install "${build_dir}"

plugin="${output_root}/lib/qt6/plugins/kwin/effects/plugins/libluminosbottomcorners.so"
[[ -f "${plugin}" ]] || {
    printf 'ERROR: effect plugin was not installed: %s\n' "${plugin}" >&2
    exit 1
}

printf 'Built LuminOS KWin effect: %s\n' "${plugin}"
printf 'Set LUMINOS_KWIN_EFFECT_DIR=%s before starting a session.\n' \
    "${output_root}/lib/qt6/plugins"
