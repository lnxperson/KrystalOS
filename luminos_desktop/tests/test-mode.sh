#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
# Exercise the mode switcher with an isolated config directory.
set -euo pipefail

luminos_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
mode_bin="${luminos_root}/bin/luminos-mode"
tmpdir="$(mktemp -d)"
trap 'rm -rf -- "${tmpdir}"' EXIT
export XDG_CONFIG_HOME="${tmpdir}"

fail() { printf 'FAIL: %s\n' "$1" >&2; exit 1; }

[[ "$("${mode_bin}" get)" == "normal" ]] || fail "default mode is not normal"

"${mode_bin}" set light >/dev/null
[[ "$("${mode_bin}" get)" == "light" ]] || fail "set light did not persist"

"${mode_bin}" toggle >/dev/null
[[ "$("${mode_bin}" get)" == "normal" ]] || fail "toggle did not return to normal"

printf 'bogus\n' >"${tmpdir}/luminos/mode"
[[ "$("${mode_bin}" get)" == "normal" ]] || fail "invalid mode did not fall back"

if "${mode_bin}" set bogus >/dev/null 2>&1; then
    fail "invalid mode was accepted"
fi

printf 'luminos-mode: all tests passed\n'
