# OpenFlow

An open source alternative and clone of FlowOS, the easy-to-use Linux distribution. All FlowOS has to offer - Open source style

> ## 🚧 WORK IN PROGRESS
>
> OpenFlow is in its earliest stage. **There is no desktop environment yet.**
> Right now this repo produces a minimal, bootable Arch-based live ISO that
> drops you into a root shell. Expect rough edges, breaking changes, and a lot
> of TODOs. If you want to follow along or help, see [Roadmap](#roadmap) and
> [Contributing](#contributing).

## Status

| Area | State | Notes |
| --- | --- | --- |
| archiso build profile | ✅ Done | Rebranded `baseline` profile, builds successfully |
| Bootable ISO | ✅ Done | BIOS (Syslinux) + UEFI (GRUB), hybrid MBR |
| Package extension | ✅ Done | Edit `packages.x86_64`, or use optional `packages.local` |
| Live shell / tools | ✅ Done | Root shell, no password; `nano`, `less`, `arch-install-scripts` |
| Display manager | 🚧 In progress | SDDM autologin + OpenFlow session wired in source; needs an ISO rebuild/boot test |
| Installer | ❌ Not started | No guided "install to disk" flow yet |
| Desktop environment | 🚧 In progress | Base scaffolding, shared QML modules, wallpaper, glass hello card and basic window controls in [`of_desktop/`](of_desktop/). It is the desktop component of the OpenFlow distribution and is not supported as a standalone session on stock Arch. |
| App compatibility layers | ❌ Not started | Windows/Android/macOS app support is a long-term goal |
| Branding / themes | ❌ Not started | Only ISO name, label, hostname and boot menus are branded |
| ARM / 32-bit | ❌ Not started | x86_64 only |

Last verified build: `2026-11-28` — `openflow-2026.11.28-x86_64.iso` (891 MB).

## Roadmap

1. **Scaffolding** ✅
   Reproducible, bootable ISO with an easy-to-expand package list.
2. **Desktop environment** ← *we are here*
   Base layer (KWin/sway modes + Quickshell), shared QML modules, a live-reload
   dev launcher, the first glass hello card and basic window controls live in
   [`of_desktop/`](of_desktop/). The ISO now stages the desktop and boots into
   SDDM autologin, but this needs a rebuild/boot test. Next: an OpenFlow-owned
   lock screen, then richer glass, panels, settings and core apps. No dock yet.
3. **Installer**
   A guided path from the live ISO to an installed system.
4. **OpenFlow identity**
   Branding, themes, first-party apps and documentation.
5. **App compatibility**
   Investigate Windows/Android/macOS app support. This is the hardest and
   least certain part: no timelines or promises yet.

## Repository layout

```
.
├── build.sh                       # build wrapper (uses sudo when needed)
├── of_desktop/                    # desktop base: modes, shell launcher, configs
├── tests/                         # ISO profile integration checks
├── profiles/openflow/
│   ├── profiledef.sh              # ISO name/version, boot modes, image format
│   ├── packages.x86_64            # base packages + place to add more
│   ├── packages.local             # optional local extras, merged at build time
│   ├── bootstrap_packages         # packages for the bootstrap root
│   ├── pacman.conf                # repos used inside the ISO
│   ├── airootfs/                  # files copied into the live filesystem
│   ├── syslinux/                  # BIOS bootloader menu
│   └── grub/                      # UEFI/BIOS GRUB menu
└── build/                         # generated: working dir + ISO output (gitignored)
```

## Building

Requirements: Arch Linux with `archiso` (`sudo pacman -S archiso`), root access
via `sudo`, network access, and a few GB of free disk space.

```bash
./build.sh          # build the ISO into build/out/
./build.sh clean    # remove generated build/ directory
./build.sh --help   # all options
```

The result is `build/out/openflow-<version>-x86_64.iso`. The image uses an
EROFS compressed root filesystem and boots via Syslinux (BIOS) or GRUB (UEFI).

**Source vs. binaries:** only source code is committed to this repo. The ISO is
a build artifact (891 MB, larger than GitHub's 100 MB file limit) and is meant
to be attached to a tagged **Release** instead of committed to git.

### Adding packages

Append base packages one per line to the marked section at the bottom of
`profiles/openflow/packages.x86_64`, then rebuild. The desktop packages come
from `of_desktop/packages.x86_64` and are merged automatically by `build.sh`;
the same script copies `of_desktop/` into the image and runs its installer from
`customize_airootfs.sh`. SDDM then autologins into `openflow-session`.

For local experiments, create `profiles/openflow/packages.local` (one package
per line). `build.sh` merges it into a temporary profile copy so the tracked
profile stays clean. Custom repositories go in `profiles/openflow/pacman.conf`.

### Verifying a build

Source-level checks (no ISO build required):

```bash
tests/test-profile.sh
of_desktop/tests/test-mode.sh
of_desktop/tests/test-dev.sh
of_desktop/tests/test-session.sh
of_desktop/tests/test-window.sh
of_desktop/tests/test-shell.sh
```

ISO checks:

```bash
xorriso -indev build/out/*.iso -report_el_torito as_mkisofs
```

Boot test with QEMU (install `qemu-system-x86_64` first):

```bash
qemu-system-x86_64 -m 2048 -cdrom build/out/*.iso -boot d
```

## Contributing

Early contributions are welcome — package lists, build fixes, documentation,
and experiments toward the desktop environment. Please open an issue first for
larger changes so we can agree on direction. Keep commits small and buildable.

## License

GNU General Public License v2.0 — see [LICENSE](LICENSE) and
[COPYRIGHT](COPYRIGHT).
