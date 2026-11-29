# of_desktop — OpenFlow desktop base

This folder is the foundation for the OpenFlow desktop. It decides which
compositor runs, keeps Quickshell alive in the background, defines the package
set, and provides a small shared QML module library plus a dev launcher with
live reload. The first UI element is a small hello card; panels, a dock and a
launcher are still intentionally absent.

## Architecture

```
openflow-session (one entry point)
        │
        ├── reads mode (normal | light)
        ├── ensures XDG_RUNTIME_DIR + DBus session
        ├── starts openflow-shell in the background
        │       └── waits for the newly created Wayland socket, then
        │           `qs -c <config>` (or `qs -p <path>` with the dev launcher)
        └── owns the compositor as a child
                ├── normal → kwin_wayland   (liquid glass ON)
                └── light  → sway -c <openflow config> (liquid glass OFF)
```

Quickshell is always launched, in both modes. The difference is the **named
Quickshell config** it loads:

| Mode | Compositor / WM | Quickshell config | Liquid glass |
| --- | --- | --- | --- |
| `normal` | KWin (`kwin_wayland`) | `openflow-normal` | on |
| `light` | sway | `openflow-light` | off |

The compositor configs deliberately do **not** start Quickshell themselves —
`openflow-session` owns that process so it behaves identically in both modes.
Sway is started with an explicit `-c` path because it ignores
`/etc/xdg/sway/config` by default; the shipped config has no swaybar.
`openflow-shell` selects the Wayland socket created after launch instead of
assuming `wayland-0`, so switching modes after a stale socket cannot leave the
shell waiting forever.

## UI base

Both shell entrypoints instantiate a full-screen `WallpaperWindow` and one small
`HelloCardWindow` per screen. The card is the first interactive-style UI element;
it is deliberately not a panel system or a dock. The wallpaper gives the glass
card real artwork to refract against. All shared UI foundations live in
`config/quickshell/common/` and are imported
with Quickshell's module syntax:

```qml
import qs.common as OF
```

Each config folder contains a `common` symlink to that shared directory, because
Quickshell requires module imports to resolve inside the config folder.

- `OF.Environment` — mode, `glass` flag, compositor name; reads `OPENFLOW_MODE`
- `OF.Metrics` — spacing/radius/duration values
- `OF.Palette` — mode-aware colours (flat in Light Mode, tinted in Normal Mode)
- `OF.WallpaperWindow` — background layer below normal windows
- `OF.HelloCardWindow` — flat card with a soft shadow and accent dot
- `OF.GlassHelloCardWindow` — Normal Mode subclass that adds real backdrop blur

The default artwork is `config/quickshell/wallpapers/default.jpg`. Replace it
with a freely licensed image before shipping the ISO if you do not want to
redistribute the current test wallpaper. Normal Mode instantiates
`GlassHelloCardWindow`, which adds real backdrop blur through `BackgroundEffect`
when the compositor supports `ext-background-effect-v1`; Light Mode uses the flat
`HelloCardWindow` directly.

Blur strength is modular: `config/glass.conf` controls KWin's `BlurStrength`.
Lower is softer. The session applies it through an isolated temporary KWin
config, so your normal `kwinrc` is not modified. The card fill itself is fully
transparent; only the border, text and blur remain. New UI components
can be added to `common/` and imported the same way from either mode.

`Variants` assigns `modelData` after constructing each delegate, so the card
declares `property var modelData` rather than `required property var modelData`.
Making it required makes QML reject the object before `Variants` can assign the
screen, leaving no window at all.

## Dev loop

Run Quickshell directly against the repo config — no reinstall to `/etc/xdg`
needed, and QML edits reload automatically:

```bash
of_desktop/bin/openflow-dev shell normal
of_desktop/bin/openflow-dev shell light
of_desktop/bin/openflow-dev session light   # compositor + shell
```

With no argument, the persisted mode from `openflow-mode` is used. The launcher
uses `qs -p` with an explicit path, so a same-named config in `~/.config` cannot
shadow the checkout. Press `Ctrl+C` in the session TTY to quit:
`openflow-session` owns the compositor as a child and turns `Ctrl+C` into a
clean shutdown. `openflow-dev` is a repo-only tool; `install.sh` does not
install it.

## Files

```
of_desktop/
├── README.md                     # this file
├── packages.x86_64               # packages needed by the desktop base
├── bin/
│   ├── openflow-mode             # get/set/toggle the persisted mode
│   ├── openflow-shell            # background Quickshell launcher
│   ├── openflow-session          # session entry point
│   └── openflow-dev              # dev launcher (repo config + live reload)
├── config/
│   ├── glass.conf                 # blur strength for Normal Mode
│   ├── quickshell/
│   │   ├── common/               # shared QML modules
│   │   │   ├── Environment.qml   # mode / glass / compositor
│   │   │   ├── Metrics.qml       # spacing, radius, animation values
│   │   │   ├── Palette.qml       # mode-aware colours
│   │   │   ├── WallpaperWindow.qml # background layer
│   │   │   ├── HelloCardWindow.qml # flat card base
│   │   │   └── GlassHelloCardWindow.qml # blurred Normal Mode card
│   │   ├── wallpapers/
│   │   │   └── default.jpg       # shipped test wallpaper
│   │   ├── openflow-normal/
│   │   │   ├── shell.qml              # glass shell entrypoint
│   │   │   └── common -> ../common    # module symlink
│   │   └── openflow-light/
│   │       ├── shell.qml              # plain shell entrypoint
│   │       └── common -> ../common    # module symlink
│   └── sway/config               # minimal sway config
├── install-deps.sh               # install manifest packages with pacman
├── install.sh                    # install scripts + configs into a rootfs
└── tests/                        # mode, dev-launcher and offscreen shell tests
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
runtime is not supported in this base. `openflow-dev session <mode>` overrides
the persisted value for that one launch, so two VTs can run different modes.

## Packages

`packages.x86_64` lists the shared runtime plus mode-specific packages. All
names were checked against Arch `extra`/`core` on 2026-11-28.

Install them on an Arch machine with:

```bash
./of_desktop/install-deps.sh
```

The script strips comments and whitespace from the manifest before calling
`pacman`, so inline comments cannot become part of a package name.

To put the desktop into an ISO build:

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

This puts only the three session scripts (`openflow-mode`, `openflow-shell`,
`openflow-session`) in `/usr/local/bin`, both shell entrypoints, the shared
`common/` modules and the default wallpaper under `/etc/xdg/quickshell/`, the
glass tuning file at `/etc/xdg/openflow/glass.conf`, and the sway config under
`/etc/xdg/sway/`. The dev launcher stays in the repo. For the archiso profile,
run install.sh against `build/work/x86_64/airootfs` during a build.

Then start `openflow-session` from a TTY or display-manager session.

## Testing without a display

```bash
bash -n of_desktop/bin/* of_desktop/install.sh of_desktop/tests/*.sh
of_desktop/tests/test-mode.sh
of_desktop/tests/test-dev.sh
of_desktop/tests/test-session.sh
of_desktop/tests/test-shell.sh          # needs qs; runs offscreen
qmllint of_desktop/config/quickshell/common/*.qml \
        of_desktop/config/quickshell/openflow-*/shell.qml
of_desktop/bin/openflow-dev --help
```

The mode tests use a temporary `XDG_CONFIG_HOME` and do not touch your real
config. A full GUI test needs a running compositor; `openflow-dev session`
handles that on your own machine, or use QEMU with a desktop-enabled ISO.

## Troubleshooting: Qt ABI warning

If Quickshell says it was built against Qt `6.12.0` while the system has
`6.12.1`, the Arch package is stale relative to Qt. Rebuild the same official
package against the installed Qt:

```bash
sudo pacman -S --needed base-devel git
git clone https://gitlab.archlinux.org/archlinux/packaging/packages/quickshell.git
cd quickshell
makepkg -si
cd .. && rm -rf quickshell
```

This keeps the official `quickshell` package name; it only refreshes the build.
Verify with `qs --version` and by starting a config — the warning should be gone.

## Deliberately not done yet

- Richer glass (refraction highlights), panels, dock, Start menu, Control Center
- Display manager / autologin
- Installer changes to boot straight into a desktop session
- Runtime (no-logout) mode switching
- Sound, networking UI, portals, screen sharing

See the root [README](../README.md) for overall project status.
