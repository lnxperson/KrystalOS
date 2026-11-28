# of_desktop — OpenFlow desktop base

This folder is the foundation for the OpenFlow desktop. **No UI elements exist
yet**: this is the stable layer that decides which compositor runs, keeps
Quickshell alive in the background, and defines the package set.

## Architecture

```
openflow-session (one entry point)
        │
        ├── reads mode (normal | light)
        ├── ensures XDG_RUNTIME_DIR + DBus session
        ├── starts openflow-shell in the background
        │       └── waits for a Wayland socket, then `qs -c <config>`
        └── execs the compositor
                ├── normal → kwin_wayland   (liquid glass ON)
                └── light  → sway           (liquid glass OFF)
```

Quickshell is always launched, in both modes. The difference is the **named
Quickshell config** it loads:

| Mode | Compositor / WM | Quickshell config | Liquid glass |
| --- | --- | --- | --- |
| `normal` | KWin (`kwin_wayland`) | `openflow-normal` | on |
| `light` | sway | `openflow-light` | off |

The compositor configs deliberately do **not** start Quickshell themselves —
`openflow-session` owns that process so it behaves identically in both modes.

## Files

```
of_desktop/
├── README.md                     # this file
├── packages.x86_64               # packages needed by the desktop base
├── bin/
│   ├── openflow-mode             # get/set/toggle the persisted mode
│   ├── openflow-shell            # background Quickshell launcher
│   └── openflow-session          # session entry point
├── config/
│   ├── quickshell/
│   │   ├── openflow-normal/shell.qml   # glass shell stub (UI later)
│   │   └── openflow-light/shell.qml    # plain shell stub (UI later)
│   └── sway/config               # minimal sway config
├── install.sh                    # install scripts + configs into a rootfs
└── tests/test-mode.sh            # mode-switcher tests (no GUI needed)
```

## Mode switching

The mode is stored in `$XDG_CONFIG_HOME/openflow/mode` (usually
`~/.config/openflow/mode`). Default is `normal`.

```bash
openflow-mode get          # print current mode
openflow-mode set light    # switch
openflow-mode toggle       # flip normal <-> light
```

The change takes effect on the **next login** — switching compositors at
runtime is not supported in this base.

## Packages

`packages.x86_64` lists the shared runtime plus mode-specific packages. All
names were checked against Arch `extra`/`core` on 2026-11-28. To put the
desktop into an ISO build:

```bash
cat of_desktop/packages.x86_64 >> profiles/openflow/packages.local
./build.sh
```

`packages.local` is merged by `build.sh` into a temporary profile copy, so the
base ISO profile stays untouched.

## Installing into a rootfs / ISO

```
DESTDIR=/path/to/rootfs ./of_desktop/install.sh
```

This puts the three scripts in `/usr/local/bin`, the Quickshell configs under
`/etc/xdg/quickshell/`, and the sway config under `/etc/xdg/sway/`. For the
archiso profile, add the same commands to `airootfs` (or run install.sh
against `build/work/x86_64/airootfs` during a build).

Then start `openflow-session` from a TTY or display-manager session.

## Testing without a display

```bash
bash -n of_desktop/bin/*.sh of_desktop/install.sh of_desktop/tests/*.sh
of_desktop/tests/test-mode.sh
```

The mode tests use a temporary `XDG_CONFIG_HOME` and do not touch your real
config. A full GUI test needs a running compositor (QEMU with the built ISO is
the simplest route).

## Deliberately not done yet

- Quickshell UI: panels, dock, glass effect, Start menu, Control Center
- Display manager / autologin
- Installer changes to boot straight into a desktop session
- Runtime (no-logout) mode switching
- Sound, networking UI, portals, screen sharing

See the root [README](../README.md) for overall project status.
