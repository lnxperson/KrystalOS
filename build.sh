#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
# Build the OpenFlow live ISO with mkarchiso.
set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
profile_src="${repo_dir}/profiles/openflow"
work_dir="${OPENFLOW_WORK_DIR:-${repo_dir}/build/work}"
out_dir="${OPENFLOW_OUT_DIR:-${repo_dir}/build/out}"
local_packages="${profile_src}/packages.local"

# mkarchiso needs root. Use sudo when invoked as a normal user.
sudo_cmd=()
if (( EUID != 0 )); then
    sudo_cmd=(sudo)
fi

usage() {
    cat <<EOF
Usage: $(basename "$0") [build|clean]

  build  Build the ISO into ${out_dir} (default)
  clean  Remove all generated files under ${repo_dir}/build

Optional extras:
  - of_desktop/ is staged into every ISO: its package manifest is merged and
    its installer is run by customize_airootfs.sh.
  - Add base packages to profiles/openflow/packages.x86_64, or list extra
    packages one-per-line in profiles/openflow/packages.local (useful for
    local/experimental packages).
  - Set SOURCE_DATE_EPOCH for reproducible builds.
  - Override OPENFLOW_WORK_DIR / OPENFLOW_OUT_DIR to move build artifacts.
EOF
}

case "${1:-build}" in
    build) ;;
    clean)
        "${sudo_cmd[@]}" rm -rf -- "${repo_dir}/build"
        echo "Removed ${repo_dir}/build"
        exit 0
        ;;
    -h|--help|help)
        usage
        exit 0
        ;;
    *)
        usage >&2
        exit 1
        ;;
esac

if ! command -v mkarchiso &>/dev/null; then
    echo "ERROR: mkarchiso not found. Install it with: sudo pacman -S archiso" >&2
    exit 1
fi

# Always stage a writable profile copy. The desktop is part of the OpenFlow
# distribution, so its package manifest and installer are merged into every
# build rather than being an optional local experiment.
profile="${repo_dir}/build/profile"
rm -rf -- "${profile}"
mkdir -p -- "$(dirname -- "${profile}")"
cp -a -- "${profile_src}" "${profile}"
cat -- "${repo_dir}/of_desktop/packages.x86_64" >>"${profile}/packages.x86_64"
cp -a -- "${repo_dir}/of_desktop" "${profile}/airootfs/root/openflow-desktop"
echo "==> Staging of_desktop into the ISO profile"

if [[ -s "${local_packages}" ]]; then
    cat -- "${local_packages}" >>"${profile}/packages.x86_64"
    echo "==> Merging packages.local into the profile"
fi

mkdir -p -- "${work_dir}" "${out_dir}"

echo "==> Profile: ${profile}"
echo "==> Work:    ${work_dir}"
echo "==> Output:  ${out_dir}"

"${sudo_cmd[@]}" env \
    SOURCE_DATE_EPOCH="${SOURCE_DATE_EPOCH:-$(date +%s)}" \
    mkarchiso -v -w "${work_dir}" -o "${out_dir}" "${profile}"

# mkarchiso runs as root; hand the finished ISO back to the caller.
"${sudo_cmd[@]}" chown -R -- "$(id -u):$(id -g)" "${out_dir}"

echo "==> Finished. ISOs are in ${out_dir}"
ls -lh -- "${out_dir}"/*.iso
