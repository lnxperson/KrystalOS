# KrystalOS

An open source alternative and clone of FlowOS, the easy-to-use Linux distribution. All FlowOS has to offer - Open source style

> ## 🚧 WORK IN PROGRESS
>
> KrystalOS is in its earliest stage. The bootable ISO currently drops into a
> root shell; the desktop environment is being built separately in
> [`krystalos_desktop/`](krystalos_desktop/) and is tested through the repo-only
> `krystalos-dev` entry point. It is **not yet wired into the ISO** with a
> display manager or installer. Expect rough edges, breaking changes, and a lot
> of TODOs. If you want to follow along or help, see [Roadmap](#roadmap) and
> [Contributing](#contributing).

## Status

| Area | State | Notes |
| --- | --- | --- |
| archiso build profile | ✅ Done | Rebranded `baseline` profile, builds successfully |
| Bootable ISO | ✅ Done | BIOS (Syslinux) + UEFI (GRUB), hybrid MBR |
| Package extension | ✅ Done | Edit `packages.x86_64`, or use optional `packages.local` |
| Live shell / tools | ✅ Done | Root shell, no password; `nano`, `less`, `arch-install-scripts` |
| Desktop environment | 🚧 In progress | Built and tested via `krystalos-dev`; shared QML modules, glass hello card, dock, Start/Search/Dashboard, native Terminal/Files/Calculator/Viewer and a real KWin decoration in [`krystalos_desktop/`](krystalos_desktop/) |
| ISO desktop integration | ⏸ Deferred | SDDM autologin, basic apps and installer come after the desktop is perfected |
| Installer | ❌ Not started | No guided "install to disk" flow yet |
| App compatibility layers | ❌ Not started | Windows/Android/macOS app support is a long-term goal |
| Branding / themes | 🚧 In progress | ISO name, label, hostname and boot menus are branded; bundled app artwork, wallpapers, titlebars and dock styling live in [`krystalos_desktop/`](krystalos_desktop/) |
| ARM / 32-bit | ❌ Not started | x86_64 only |

Last verified build: `2026-11-28` — `krystalos-2026.11.28-x86_64.iso` (891 MB).

## Roadmap

1. **Scaffolding** ✅
   Reproducible, bootable ISO with an easy-to-expand package list.
2. **Desktop environment** ← *we are here*
   Base layer (KWin/sway modes + Quickshell), shared QML modules, a live-reload
   dev launcher, the glass hello card, dock, Start/Search/Dashboard and the first
   native apps live in [`krystalos_desktop/`](krystalos_desktop/). Test it with
   `krystalos-dev` — no password, no display manager. Next: Settings, Store,
   richer glass and the panel.
3. **ISO desktop boot + installer** ⏸ Deferred
   After the desktop is good enough, put it into the ISO with basic apps, SDDM
   autologin, the installer and setup — a normal bootable live ISO.
4. **KrystalOS identity**
   Branding, themes, first-party apps and documentation.
5. **App compatibility**
   Investigate Windows/Android/macOS app support. This is the hardest and
   least certain part: no timelines or promises yet.

## Repository layout

```
.
├── build.sh                       # build wrapper (uses sudo when needed)
├── krystalos_desktop/               # desktop base: modes, shell launcher, configs
├── profiles/krystalos/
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

The result is `build/out/krystalos-<version>-x86_64.iso`. The image uses an
EROFS compressed root filesystem and boots via Syslinux (BIOS) or GRUB (UEFI).

**Source vs. binaries:** only source code is committed to this repo. The ISO is
a build artifact (891 MB, larger than GitHub's 100 MB file limit) and is meant
to be attached to a tagged **Release** instead of committed to git.

### Adding packages

Append one package name per line to the marked section at the bottom of
`profiles/krystalos/packages.x86_64`, then rebuild.

For local experiments, create `profiles/krystalos/packages.local` (one package
per line). `build.sh` merges it into a temporary profile copy so the tracked
profile stays clean. Custom repositories go in `profiles/krystalos/pacman.conf`.

### Verifying a build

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
