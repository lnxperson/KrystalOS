# OpenFlow

An open source alternative and clone of FlowOS, the easy-to-use Linux distribution. All FlowOS has to offer - Open source style

## Current status

An open-source, Arch-based live ISO. This repository currently contains only
the **build scaffolding**: a minimal bootable image that is easy to grow.
The desktop environment comes later.

## Layout

```
.
├── build.sh                       # build wrapper (requires root via sudo)
├── profiles/openflow/
│   ├── profiledef.sh              # ISO name/version, boot modes, image format
│   ├── packages.x86_64            # base packages + place to add more
│   ├── packages.local             # optional, gitignored-by-convention extras
│   ├── bootstrap_packages         # packages for the bootstrap root
│   ├── pacman.conf                # repos used inside the ISO
│   ├── airootfs/                  # files copied into the live filesystem
│   ├── syslinux/                  # BIOS bootloader menu
│   └── grub/                      # UEFI/BIOS GRUB menu
└── build/                         # generated: working dir + ISO output
```

## Requirements

- Arch Linux host with `archiso` installed (`sudo pacman -S archiso`)
- Root access (the script uses `sudo` when run as a normal user)
- Network access, since packages are downloaded during the build
- A few GB of free disk space (work directory defaults to `./build/work`)
- Host tools: `mkarchiso`, `pacman`, `openssl`, `mkfs.erofs`, `xorriso`, `awk`
  (all in `archiso`/base or their dependencies)

## Build

```bash
./build.sh          # or: ./build.sh build
./build.sh clean    # remove generated build/ directory
```

The ISO lands in `build/out/openflow-<version>-x86_64.iso`.

Boot modes: **BIOS (Syslinux)** and **UEFI (GRUB)**. The image uses an EROFS
compressed root filesystem, with a root shell and no password set.

## Adding packages

The clean way is to append one package name per line to the marked section at
the bottom of `profiles/openflow/packages.x86_64`. Rebuild afterwards.

For local experiments, create `profiles/openflow/packages.local` with one
package per line; `build.sh` merges it into a temporary copy of the profile at
build time, so the tracked profile stays tidy.

Custom repos (e.g. for your own built packages) go in
`profiles/openflow/pacman.conf`.

## Verifying an ISO

```bash
xorriso -indev build/out/*.iso -report_el_torito as_mkisofs
```

Quick boot test with QEMU (install `qemu-system-x86_64` first):

```bash
qemu-system-x86_64 -m 2048 -cdrom build/out/*.iso -boot d
```

## Next steps

- Desktop environment and display manager (the hard part)
- Installer / disk layout
- Branding: wallpapers, themes, OpenFlow-specific apps
- App compatibility layers (the FlowOS-like feature set)
