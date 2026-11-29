# of_desktop — OpenFlow desktop base

This folder is the foundation for the OpenFlow desktop. It decides which
compositor runs, keeps Quickshell alive in the background, defines the package
set, and provides a small shared QML module library plus a dev launcher with
live reload. The first UI element is a small hello card with working window
controls. Foreign application windows get an OpenFlow-drawn titlebar. Panels,
a dock and a launcher are still intentionally absent.

## Scope

OpenFlow is a distribution, not just a theme for an existing desktop.
`of_desktop/` is the desktop-environment component of that distribution and is
meant to run **strictly alone** inside OpenFlow. It is not a supported session
on stock Arch Linux: starting its raw DRM compositor from a normal Arch login
can fight the console for `seat0` and lock up the machine. Use the OpenFlow ISO
(or a VM) for integration testing. The dev launcher is only for QML iteration.

The intended boot path is now wired at the source level:

```
firmware → archiso → SDDM (autologin) → openflow-session
                                      → of_desktop lock screen (TODO)
                                      → desktop
```

`build.sh` stages this folder into the ISO and merges `packages.x86_64`;
`customize_airootfs.sh` installs it, creates the `openflow` user and enables
SDDM autologin into `openflow.desktop`. A rebuilt ISO still needs a boot test.
The OpenFlow-owned lock screen is not implemented yet, so until then only the
individual desktop pieces are under test.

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
                │       └── loads config/kwin/openflow-window-bridge.js
                └── light  → sway -c <openflow config> (liquid glass OFF)
```

Window state comes from the compositor through two adapters:

| Mode | Source | Actions |
| --- | --- | --- |
| `normal` | KWin script prints JSON snapshots to `$XDG_RUNTIME_DIR/openflow/kwin.log`; Quickshell tails it | `openflow-window-action` generates and runs a short KWin script over D-Bus |
| `light` | `swaymsg -t get_tree` polled every 350 ms | `openflow-window-action` calls `swaymsg` with a `[con_id=…]` selector |

`OPENFLOW_DISABLE_WINDOW_BRIDGE=1` turns off both adapters; the offscreen shell
test uses it so no compositor helpers are needed.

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
- `OF.HelloCardWindow` — flat card with close / maximize / minimize buttons
- `OF.GlassHelloCardWindow` — Normal Mode subclass that adds real backdrop blur
- `OF.WindowControlButton`, `OF.WindowControls` — the three reusable buttons
- `OF.TitleBar` — title text on the left, controls on the right
- `OF.ForeignTitleBar`, `OF.GlassForeignTitleBar` — overlay titlebar for
  non-OpenFlow windows (the glass variant blurs only the bar)
- `OF.WindowModel` — compositor-neutral window list and action dispatcher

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

## Window controls

The hello card keeps its buttons inside the card itself, as native OpenFlow
surfaces will from now on. They close the card, toggle a collapsed 44 px state
(minimize), or fill the screen (maximize). Clicking again restores the previous
state.

Application windows that OpenFlow does not own cannot host our QML buttons, so
`ForeignTitleBar` draws a small overlay just above each window. The title sits
on the left; the three buttons live in their own glass pill on the right. KWin
decorations and sway borders are disabled so there is only one titlebar. The
bar's bottom edge is square and overlaps the application by a few pixels, hiding
its rounded top corners so both surfaces look attached. During a drag the bar
follows the pointer locally instead of waiting for compositor snapshots, so it
stays locked to the window.

OpenFlow clears KWin's default three-column tiling layout on startup (and
disables the tiles editor plugin). Tiling would snap windows to grid zones while
dragging and make the overlay appear to move in steps.

Known limitations:

- Applications that draw **client-side decorations** (many GTK apps, Firefox)
  still show their own titlebar underneath. Hiding those requires a per-app
  protocol the base cannot control yet.
- sway has no true minimize; the button moves the window to the scratchpad.
  Drag-to-move from the overlay only enables floating mode on sway; dragging
  itself is currently implemented for the KWin adapter.
- Maximize state is driven by the compositor. Some applications ignore a
  maximize request.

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
│   ├── openflow-window-action    # KWin/sway window action helper
│   └── openflow-dev              # dev launcher (repo config + live reload)
├── config/
│   ├── glass.conf                 # blur strength for Normal Mode
│   ├── kwin/
│   │   └── openflow-window-bridge.js # window snapshot script for KWin
│   ├── quickshell/
│   │   ├── common/               # shared QML modules
│   │   │   ├── Environment.qml   # mode / glass / compositor
│   │   │   ├── Metrics.qml       # spacing, radius, animation values
│   │   │   ├── Palette.qml       # mode-aware colours
│   │   │   ├── WallpaperWindow.qml # background layer
│   │   │   ├── HelloCardWindow.qml # flat card base with window controls
│   │   │   ├── GlassHelloCardWindow.qml # blurred Normal Mode card
│   │   │   ├── WindowControlButton.qml
│   │   │   ├── WindowControls.qml
│   │   │   ├── TitleBar.qml
│   │   │   ├── ForeignTitleBar.qml
│   │   │   ├── GlassForeignTitleBar.qml
│   │   │   └── WindowModel.qml
│   │   ├── wallpapers/
│   │   │   └── default.jpg       # shipped test wallpaper
│   │   ├── openflow-normal/
│   │   │   ├── shell.qml              # glass shell entrypoint
│   │   │   └── common -> ../common    # module symlink
│   │   └── openflow-light/
│   │       ├── shell.qml              # plain shell entrypoint
│   │       └── common -> ../common    # module symlink
│   └── sway/config               # minimal sway config (no borders / swaybar)
├── install-deps.sh               # install manifest packages with pacman
├── install.sh                    # install scripts + configs into a rootfs
└── tests/                        # mode, dev, session, window and shell tests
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

This puts the session scripts (`openflow-mode`, `openflow-shell`,
`openflow-session`, `openflow-window-action`) in `/usr/local/bin`, both shell
entrypoints, the shared `common/` modules and the default wallpaper under
`/etc/xdg/quickshell/`, the glass tuning file at `/etc/xdg/openflow/glass.conf`,
the KWin window bridge under `/etc/xdg/openflow/kwin/`, and the sway config
under `/etc/xdg/sway/`. The dev launcher stays in the repo. For the archiso
profile, run install.sh against `build/work/x86_64/airootfs` during a build.

Then start `openflow-session` from a TTY or display-manager session.

## Testing without a display

```bash
bash -n of_desktop/bin/* of_desktop/install.sh of_desktop/tests/*.sh
of_desktop/tests/test-mode.sh
of_desktop/tests/test-dev.sh
of_desktop/tests/test-session.sh
of_desktop/tests/test-window.sh
of_desktop/tests/test-shell.sh          # needs qs; runs offscreen
qmllint of_desktop/config/quickshell/common/*.qml \
        of_desktop/config/quickshell/openflow-*/shell.qml
of_desktop/bin/openflow-dev --help
```

The mode tests use a temporary `XDG_CONFIG_HOME` and do not touch your real
config. A full GUI test needs a running compositor; `openflow-dev session`
handles that on your own machine, or use QEMU with a desktop-enabled ISO.

## Troubleshooting: broken lock/login screen

KWin's KDE screen-locker greeter needs a full Plasma installation. On an
OpenFlow-only system it can crash into an emergency screen that looks like a
broken login manager. `openflow-session` runs KWin with an isolated config that
sets `Autolock=false`, `Lock=false`, `LockOnResume=false` and
`LockOnStart=false`, so the greeter is never started. If you already have a
locked logind session from an earlier attempt, unlock it with
`loginctl unlock-session <id>` before starting OpenFlow again.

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

- An OpenFlow-owned lock screen (password prompt) after SDDM autologin
- Client-side-decoration hiding, sway drag-to-move, true window snap layouts
- Richer glass (refraction highlights), panels, dock, Start menu, Control Center
- Installer changes to boot straight into a desktop session
- Runtime (no-logout) mode switching
- Sound, networking UI, portals, screen sharing

See the root [README](../README.md) for overall project status.
