# krystalos_desktop — KrystalOS desktop base

This folder is the foundation for the KrystalOS desktop. It decides which
compositor runs, keeps Quickshell alive in the background, defines the package
set, and provides a small shared QML module library plus a dev launcher with
live reload. The first UI element is a small movable hello card with working
window controls. In Normal Mode foreign windows get a real KWin QML decoration, so
dragging and stacking are handled by the compositor. Light Mode still uses a
Quickshell overlay titlebar. The dock, Start, Search and Dashboard are
implemented; a traditional panel is still absent.

## Current phase

This folder is the thing being built right now. The **only supported entry
point for testing** is the repo-only `krystalos-dev` launcher:

```bash
krystalos_desktop/bin/krystalos-dev session normal   # KWin + glass
krystalos_desktop/bin/krystalos-dev session light    # sway + flat
```

It starts the compositor and Quickshell directly, with no password, display
manager or login screen. Run it from the TTY you want KrystalOS to own. Do not
spoof `XDG_SESSION_ID` or `XDG_VTNR`: a raw DRM compositor must match the real
logind session, otherwise switching VTs can freeze the machine.

The KrystalOS ISO is still a console-only live image. Once the desktop is
finished, it will be loaded into the ISO together with basic applications,
SDDM autologin, the installer and setup. That integration is deliberately not
part of this phase.

## Architecture

```
krystalos-session (one entry point)
        │
        ├── reads mode (normal | light)
        ├── ensures XDG_RUNTIME_DIR + DBus session
        ├── starts krystalos-shell in the background
        │       └── waits for the newly created Wayland socket, then
        │           `qs -c <config>` (or `qs -p <path>` with the dev launcher)
        └── owns the compositor as a child
                ├── normal → kwin_wayland_wrapper --xwayland
                │       └── wraps kwin_wayland   (liquid glass ON)
                │           ├── starts rootless Xwayland and publishes
                │           │   DISPLAY / XAUTHORITY
                │           ├── uses config/kwin/decorations/krystalos/ as the
                │           │   native window decoration
                │           ├── loads the KrystalOS bottom-corner KWin effect
                │           └── loads config/kwin/krystalos-window-bridge.js
                └── light  → sway -c <krystalos config> (liquid glass OFF)
                        └── Xwayland enabled in the sway config
```

Window state comes from the compositor through two adapters:

| Mode | Source | Actions |
| --- | --- | --- |
| `normal` | KWin script prints JSON snapshots to `$XDG_RUNTIME_DIR/krystalos/kwin.log`; Quickshell tails it | `krystalos-window-action` generates and runs a short KWin script over D-Bus |
| `light` | `swaymsg -t get_tree` polled every 350 ms | `krystalos-window-action` calls `swaymsg` with a `[con_id=…]` selector |

`KRYSTALOS_DISABLE_WINDOW_BRIDGE=1` turns off both adapters; the offscreen shell
test uses it so no compositor helpers are needed.

Quickshell is always launched, in both modes. The difference is the **named
Quickshell config** it loads:

| Mode | Compositor / WM | Quickshell config | Liquid glass |
| --- | --- | --- | --- |
| `normal` | KWin (`kwin_wayland`) | `krystalos-normal` | on |
| `light` | sway | `krystalos-light` | off |

The compositor configs deliberately do **not** start Quickshell themselves —
`krystalos-session` owns that process so it behaves identically in both modes.
Sway is started with an explicit `-c` path because it ignores
`/etc/xdg/sway/config` by default; the shipped config has no swaybar.
`krystalos-shell` selects the Wayland socket created after launch instead of
assuming `wayland-0`, so switching modes after a stale socket cannot leave the
shell waiting forever.

X11 applications are supported in both modes. Normal Mode starts KWin through
`kwin_wayland_wrapper`, which creates the Xwayland sockets and Xauthority file a
bare `kwin_wayland --xwayland` does not set up reliably. Light Mode enables
Xwayland in the sway config. `krystalos-session` reads the resulting
`DISPLAY`/`XAUTHORITY` before starting `krystalos-shell`, so Quickshell's detached
processes — including `gio launch` from Start, Search and Dashboard — inherit a
working X11 environment. `xorg-xwayland` is included in the desktop package
list for ISO builds.

## UI base

Both shell entrypoints instantiate a full-screen `WallpaperWindow` and one small
`HelloCardWindow` per screen. The card is the first interactive-style UI element;
it is deliberately not a panel system or a dock. The wallpaper gives the glass
card real artwork to refract against. All shared UI foundations live in
`config/quickshell/common/` and are imported
with Quickshell's module syntax:

```qml
import qs.common as KM
```

Each config folder contains a `common` symlink to that shared directory, because
Quickshell requires module imports to resolve inside the config folder.

- `KM.Environment` — mode, `glass` flag, compositor name; reads `KRYSTALOS_MODE`
- `KM.Metrics` — spacing/radius/duration values
- `KM.Palette` — mode-aware colours (flat in Light Mode, tinted in Normal Mode)
- `KM.WallpaperWindow` — background layer below normal windows
- `KM.MovableWindow` — Light Mode base for KrystalOS-owned layer-shell windows;
  drag-to-move updates the margins and restores the last free position after
  maximize. It also owns the stored free size, eight resize grips, and
  KWin-style scale, fade and eased-geometry animations. Cursor-driven resize
  updates are coalesced into one geometry commit per frame.
- `KM.DecoratedWindow` — Normal Mode base: a KWin-managed `FloatingWindow`.
  KWin owns decorations, dragging, resizing, stacking and animations, so native
  apps do not pay for layer-shell geometry commits while moving. Custom
  draggable areas can call `beginMove()` or `beginResize(edges)`.
- `KM.ResizeHandle` — one edge/corner resize grip used by Light Mode's
  layer-shell windows; it accumulates local deltas and coalesces commits
- `KM.HelloCardContent`, `KM.KrystalTerminalContent`, `KM.KrystalCalculatorContent`,
  `KM.KrystalFilesContent`, `KM.KrystalViewerContent` — shared app state and UI used
  by both window bases
- `KM.HelloCardWindow` — flat Light Mode card with close / maximize / minimize buttons
- `KM.GlassHelloCardWindow` — Normal Mode card with real backdrop blur and a
  native KWin decoration
- `KM.WindowControlButton`, `KM.WindowControls` — the three reusable buttons
- `KM.TitleBar` — optional bundled app icon and title text on the left, controls on the right
- `KM.ForeignTitleBar`, `KM.GlassForeignTitleBar` — Light Mode overlay titlebar
  for non-KrystalOS windows (the glass variant blurs only the bar). Normal Mode
  uses the native KWin decoration instead.
- `KM.WindowModel` — compositor-neutral window list and action dispatcher, including activation of KrystalOS's own KWin-managed windows
- `KM.KrystalIcons` / `KM.KrystalIcon` — one registry for the bundled fire logos,
  native app icons and wallpapers. `setIcon()` and `setWallpaper()` let the
  future Settings app change artwork without editing views.
- `KM.KrystalNativeApps` — shared launch state for shell-owned apps. Start shows
  its shortcuts; Terminal, Files and Calculator wait closed until clicked, then
  open or raise in either mode. Viewer creates an untitled session because it is
  session-based.
- `KM.KrystalRecentModel` / `KM.KrystalRecentScanner` — real recently-used files from
  `recently-used.xbel` for Start's Recommended section. It never invents
  documents: supported paths open in Krystal Viewer and the rest use `xdg-open`.
- `KM.KrystalStartContextMenu` — right-click menu for Start's real application
  tiles and KrystalOS shortcuts. It can open an app, pin or unpin it on the dock,
  open its desktop entry, reveal its location and copy its name, command or path.
- `KM.KrystalContextMenuWindow` — shared popup surface for Start and Krystal Files
  menus. Normal Mode gives it the same compositor backdrop blur as the glass
  titlebar; Light Mode keeps the flat surface.
- `KM.KrystalDockPins` / `KM.KrystalDockPinsStore` — persisted dock pins. Installed
  and native apps chosen from Start's context menu are appended after the three
  shell controls and restored on the next launch. The file lives in the real user
  config home, not the temporary config tree used for GTK CSS isolation.

Bundled default artwork lives in `config/quickshell/icons/` and
`config/quickshell/wallpapers/`. `krystaloslogo.png` is the Start button icon;
the other logos map to Search, Dashboard, Krystal Terminal, Krystal Calculator,
Krystal Files, Krystal Viewer, Krystal Settings and Krystal Store. Those app logos also
appear in native KrystalOS titlebars: Light Mode draws them in each app's title
strip, while Normal Mode's KWin decoration resolves them by window title from
the same installed icon directory. Normal Mode uses
`krystalwallpaper_dark.jpg`, while Light Mode uses `krystalwallpaper_light.jpg`.
Normal Mode instantiates
`GlassHelloCardWindow`, which adds real backdrop blur through `BackgroundEffect`
when the compositor supports `ext-background-effect-v1`; Light Mode uses the flat
`HelloCardWindow` directly. The blur regions follow their surfaces: the
KWin-managed hello card rounds only its two lower corners because the native
decoration supplies the top, and the Light Mode overlay titlebar rounds only
its top corners.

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

The Light Mode hello card keeps its buttons inside the card itself. They close
the card, toggle a collapsed 44 px state (minimize), or fill the screen
(maximize). Clicking again restores the previous state.

Drag the card body to move it; the controls stay clickable. Movement is
disabled while maximized, and restoring returns the card to where it was
before maximizing. The shared `KM.MovableWindow` base implements this by
changing the anchored layer-shell margins. Normal Mode instead uses
`KM.DecoratedWindow`, so the same app content gets KWin's own titlebar,
controls, drag, resize and animations. In both cases a native KrystalOS app shows
its 26 px bundled icon before the title and the same three controls on the right.

Application windows that KrystalOS does not own get the KrystalOS frame in
Normal Mode through `config/kwin/decorations/krystalos/`. It is a native KWin QML
decoration theme: `krystalos-session` selects it through the
`org.kde.kdecoration2` config group with the Aurorae QML engine. The window icon
sits immediately before the title, and the right-hand glass pill holds three
primitive glyphs — underscore for minimize, a square for maximize and an X for
close. Only the bar's top corners are rounded; its lower half is square. The
window body does the opposite: its top edge is square where it meets the bar,
and a KWin effect sets KWin's native per-corner frame radius so only its two
lower 12 px corners are clipped. That keeps each surface's rounding on the right
side of the seam. A rounded nine-slice
`FrameSvg` mask exposes the bar as a KWin decoration blur region, so it gets the
same real backdrop blur as the hello card with the same 12 px top-corner radius.
Maximized windows keep the same top border, so
the title strip stays visible, and the bottom-corner effect leaves them square
at the screen edge. Because the
bar is part of the window
frame, KWin owns dragging and stacking — no overlay can float above the wrong
window and no cross-process pointer grab can vibrate. An isolated KWin window
rule forces server-side decorations so client-side decorated apps (Firefox,
Electron, ...)
use the same frame. `krystalos-session` exports `KRYSTALOS_NATIVE_TITLEBARS=1`,
which disables the Quickshell overlay path in Normal Mode.

KrystalOS's own apps take the same route there: the hello card, Krystal Terminal,
Krystal Calculator and Krystal Files are `FloatingWindow` toplevels, so KWin
supplies their frame and window management instead of Quickshell resizing
layer-shell surfaces. The
session sets KWin's Smart placement to spread them out at startup and deliberately
writes no position or size rules — KWin marks a Wayland toplevel immovable when
either rule is present. The bridge ignores both `quickshell` and `org.quickshell`
surfaces so no overlay titlebar is ever drawn over them.

GTK applications need one more adjustment in both modes: libadwaita still
paints a 15 px radius on their own surface, which would leave a rounded seam
directly under the square-bottom KrystalOS titlebar. The session creates an
isolated `XDG_CONFIG_HOME`, imports the user's existing `gtk.css`, and appends
`config/gtk/gtk.css` to set `border-radius: 0` on normal GTK client windows.
Popups, tooltips and dialogs keep their own GTK shape, and the user's real GTK
configuration is never rewritten.

Light Mode still uses the `ForeignTitleBar` overlay because sway has no QML
decoration API. The bar's bottom edge is square and overlaps the application a
few pixels so both surfaces look attached. Sway also has no window-shape effect
API, so the lower body corners stay square there; only Normal Mode gets the KWin
bottom-corner rounding.

## Krystal Terminal

`config/quickshell/common/KrystalTerminalContent.qml` is KrystalOS's native
terminal. The same content runs inside `KrystalTerminalWindow` (a Light Mode
`MovableWindow`) and `GlassKrystalTerminalWindow` (a Normal Mode KWin-managed
window). It runs `/bin/bash` through `script(1)` to get a real PTY while
Quickshell moves bytes over pipes. `env(1)` resets the signals that `script`
leaves ignored, so the PTY's `^C` really interrupts foreground commands.
Keystrokes go straight to the PTY, so the shell's own line editor handles echo,
history and shortcuts; Ctrl+C, Ctrl+D, Tab and arrow keys are forwarded as
terminal control bytes. Clicking the terminal body focuses its key sink, so
typing works on both compositors. In Normal Mode KWin owns dragging, resizing
and animation, and `BackgroundEffect` blurs the entire terminal surface; Light
Mode uses the flat base because sway has no backdrop-blur protocol.

The first version strips ANSI colour sequences before rendering text, applies
backspace and carriage-return edits, and keeps a bounded scrollback. It favours
readable shell output over full ANSI painting. Rich colours and text selection
come later.

## Krystal Calculator

`config/quickshell/common/KrystalCalculatorContent.qml` is KrystalOS's native
calculator. The same content runs in `KrystalCalculatorWindow` (Light Mode
`MovableWindow`) and `GlassKrystalCalculatorWindow` (Normal Mode KWin-managed
window), so both modes get identical arithmetic and controls. It supports
addition, subtraction, multiplication and division, decimals, sign, percent,
backspace, all-clear, chained operations and repeated `=`. Results are rounded
to avoid binary floating-point noise, and division by zero shows an error
instead of an infinity.

Click the keypad or type directly: digits and operators work from the keyboard,
Enter or `=` evaluates, Escape or `C` clears, Backspace deletes the last digit,
and Delete clears the current entry. Numpad keys are accepted too. Normal Mode
blurs the whole calculator surface and lets KWin own dragging, resizing and
animation; Light Mode uses the flat movable base because sway has no backdrop
blur.

## Krystal Files

`config/quickshell/common/KrystalFilesContent.qml` is KrystalOS's native file
explorer. It shares the Light/Normal window bases with Krystal Terminal, so
Normal Mode gets KWin decorations and compositor-driven resizing while both
modes use the same browser state and UI. `find(1)` supplies one
directory's entries at a time; directories are listed first, then files sorted
by name. Double-click (or Enter) opens a directory or a supported file in
Krystal Viewer; unsupported types still go to `xdg-open(1)`. The path field accepts
an absolute or `~`-relative path, and ↑,
⌂ and ↻ provide parent, home and refresh. A **Search** field recursively searches
the filesystem by name, skipping virtual filesystems and showing full paths for
matches; Ctrl+F focuses it and Escape clears it. Up/Down and Enter navigate and
open; Ctrl+L focuses the address bar, Ctrl+R refreshes, Ctrl+H goes home, Alt+↑
and Backspace go to the parent. Ctrl+C copies the selected file or folder (and
also places its path on the text clipboard), Ctrl+V pastes it into the current
folder, and Delete moves it to `~/.local/share/Trash`. A right-click on a result
or empty list space opens a glass context menu with the same backdrop blur as
the titlebar in Normal Mode (flat in Light Mode), offering Open, Open in Krystal
Viewer (or Open With… for unsupported types), Compress, Copy (Copy Directory for
folders), Paste, Delete, Copy Path, Copy Name, Parent Folder, Home and Refresh.
Files and folders also offer **Compress…**, which writes a `.zip` next to the
item with `bsdtar`; right-clicking an archive skips the menu and extracts it into
the same folder right away. Right-clicking a sidebar entry opens a shorter menu
instead: Pinned folders get Open Folder, Copy Path, Copy Name, Compress, Move Up
and Move Down; Drives get Open Drive, Copy Path, Copy Name, Refresh
Drives and Home. Escape or an outside click dismisses either menu. File and
folder names show Breeze icons for their type (folder, image, video, audio,
archive, PDF, script, executable or text), and sidebar entries use matching
place icons. The left side has a **Pinned** section
with the standard home folders and a **Drives** section discovered under
`/media`, `/mnt` and
`/run/media/$USER`; each section is its own rounded glass pill, matching the
titlebar controls. The right-hand file list is its own rounded glass pill too,
sitting inside the window's existing backdrop blur; its gap from the sidebar
matches the gap between Pinned and Drives. Both the sidebar rows and the file
rows use the same faint hover backplate, with a slightly stronger tint on the
active row. Pinned scrolls when the rows
overflow, and press-and-hold drag reorders the folders (for example, moving
Downloads to the top).

Krystal Files splits entries on tabs and newlines, so filenames containing either
are not handled yet.

## Krystal Viewer

`config/quickshell/common/KrystalViewerContent.qml` is KrystalOS's universal file
viewer. Opening a supported file from Krystal Files creates a Krystal Viewer session
instead of launching an external application. One surface handles three modes:

- **Text Editor** for plain text, scripts, markup and other text formats. It
  loads through Quickshell's `FileView`, edits in a monospace `TextEdit`, and
  saves atomically with the Save button or Ctrl+S.
- **Image Viewer** for common raster and SVG files, with fit-to-window zoom at
  100%, +/- buttons and mouse-wheel zoom. An edit bar adds brush, eraser, marker
  and crop tools, six colors and four sizes, plus Undo, Clear and Save. The
  brush paints solid strokes, the eraser removes pixels from the edited copy,
  and the marker paints a translucent highlight. Crop uses a drag-to-select
  frame with Apply, Reset and Cancel; crops can be repeated and keep earlier
  strokes aligned to the original source. Ctrl+Z undoes a stroke and Ctrl+S
  saves the result to a `-edited.png` beside the original; the source file is
  never overwritten.
- **Video/Audio Player** backed by QtMultimedia. Video is centered in the same
  inset viewport as images; audio shows a compact card while playback continues
  underneath. The bottom bar provides play/pause, seeking, elapsed time and
  mute. Space toggles playback and the arrow keys seek by five seconds.

Images and videos are centered in an inset viewport, so 100% scale leaves space
inside the rounded blur instead of spilling over its left and right edges.

Recognition is extension-based and covers common code, config, markup, data,
image and media formats. The ISO includes `qt6-multimedia-ffmpeg` for playback,
`qt6-imageformats` for TIFF, TGA, MNG and WBMP, and `ffmpeg` as a fallback for
images Qt cannot decode directly, such as WebP. Ambiguous `.ts` files stay in
the text editor as TypeScript; MPEG transport streams use
`.m2ts`/`.mts`/`.m2t`.

Each session gets its own native KWin window in Normal Mode, with the same
whole-surface backdrop blur as Krystal Terminal and Krystal Files. Light Mode uses
the flat movable window base because sway cannot provide backdrop blur.
Escape closes a viewer window. Unknown file types are left to `xdg-open(1)`.

## Krystal Settings

**Krystal Settings** is a native KrystalOS app, reachable from Start and from the
quick-actions Settings button. It edits the live design tokens and compositor
values through the same singletons the shell uses, so changes apply immediately:

- **Appearance:** dark/light mode, global Liquid glass on/off with a glass
  intensity slider, an inline accent picker with preset swatches, an HSV
  square, hue slider and hex entry, plus pill opacity and corner radii. The
  wallpaper section follows the cyan1de layout: large preview, crop/fit/stretch
  scaling, a library of images from `~/Pictures` and the bundled KrystalOS
  artwork, and a custom path field; one wallpaper is used in both modes. The
  Animations sub-tab makes motion, timing, blur and window rounding real: the
  toggle disables every shell transition, the duration slider changes them
  live, blur controls the glass surfaces, and the radius slider changes shell
  windows, menus and popups. Mode changes are also written to GTK and KDE/Qt
  settings; `QT_QPA_PLATFORMTHEME=gtk3` lets Qt applications follow the same
  GTK palette. Turning Liquid glass off disables every blur and translucent
  surface, using solid light/dark panels and icons instead. KWin title bars
  read a small generated theme file on a timer, so dark/light, glass intensity
  and opacity changes reach already-open windows.
- **Panel:** top/bottom position, panel/pill height, side margin, font and icon
  sizes, workspace count, visible elements and the clock format.
- **Dock:** show/hide, edge, smart hide (hide while any window touches the
  dock), height, backplate/icon size, icon radius, spacing, hover scale,
  tooltips and search-bar dimensions. Left/right docks use a compact vertical
  search button, and Start/Search slide in from the dock's edge.
- **Default apps:** browser, terminal, file manager, editor and image viewer
  chosen from the installed desktop entries.
- **Calendar & clock:** header formats, calendar size, notification column and
  media-footer visibility.
- **Recording & screenshots:** preview controls for screenshot format/folder,
  frame rate, audio and the replay buffer.
- **Session & power:** logged-in user, mode and compositor, plus confirmed Lock,
  Log out, Restart and Power off actions.
- **Bootloader:** preview controls for boot timeout, default entry, Secure Boot
  and the boot splash.
- **About:** session details, config path and a reset-all action.

The shell uses the cyan1de-style header, searchable sidebar with a sliding
highlight, and a fade between pages. Capture and bootloader writing are clearly
marked previews until their privileged backends are wired; appearance,
animations, wallpaper, panel, dock and power actions are live.

Settings are written to `~/.config/krystalos/settings.json` and reapplied on
startup by `KrystalSettingsStore.qml`. The pages and controls are separate QML
components, so new categories can be added without touching the shell.

## Top panel

A full-width panel sits above the first screen and reserves the top strip, so
maximized windows stop below it. The bar itself is transparent (only a faint
blurred tint); each element sits in its own rounded pill. On
the left are a placeholder app-launcher button and ten numbered workspaces;
clicking a number switches the compositor desktop and the current one is
highlighted. The centre holds the date and time; clicking it opens the cyan1de
calendar layout: a large clock and date header, a Monday-first month grid, a
notification column and a media footer. It slides out of the panel and back into
it when dismissed. On the right are system-tray icons and a live CPU/RAM monitor.
Tray icons open their DBusMenu in a popup, and the status monitor opens the
quick-actions popup aligned under the right side of the panel. Quick actions
place a 2x2 Network/Bluetooth box on the left and stacked Dark mode and Focus
toggles on the right, followed by volume and brightness sliders and Screenshot,
Settings, Lock and Power buttons. The toggles and action buttons are placeholders
for now. The calendar and quick-actions cards use the same backdrop blur as the
titlebars and dock.

Panel geometry, colours and motion live in `KrystalPanelTheme.qml`; the calendar
is split into `KrystalPanelCalendarGrid`, `KrystalPanelNotifications` and
`KrystalPanelMedia`, and the quick actions use reusable slider and tile
components. This keeps the views independent of the tokens the Settings app will
eventually edit. Opening uses a 150 ms opacity/scale/offset reveal; closing uses
90 ms and the workspace marker slides between cells over 150 ms, matching the
cyan1de motion language.

`krystalos-workspaces` abstracts KWin virtual desktops and sway workspaces, and
`krystalos-status` streams CPU and memory percentages from `/proc`. The panel
and its popups are layer-shell surfaces; the shared outside-click catcher closes
the calendar, actions and tray menus.

## Dock and overlays

Two bottom-centered glass pills sit next to each other. The left pill hosts the
generic **Start** icon and a **Search apps** bar. The right pill holds pinned
applications and every running application, including Krystal Terminal, Files,
Calculator and Viewer. Clicking a pin launches the real desktop entry or
KrystalOS app. Clicking the focused app minimizes its windows; clicking any
other running app restores and raises it. Native KrystalOS windows are
matched by their app caption, and foreign windows are grouped by their
compositor app id, so a browser with several windows still gets one icon. Each group shows one dot per open window,
capped at five, and unpinned applications get a short marker above the icon.
Hovering shows the application name in a real popup tooltip rather than a
rectangle clipped by the dock surface. Right-clicking an application opens a
menu with **Pin to dock** or **Unpin from dock**, plus **Close app** and
**View process** when it is running; clicking anywhere else dismisses it.
View process is a placeholder that already records the real PIDs from the
window bridge until the task manager lands.

The pills use 52 px rounded backplates with 15 px corners, and the square
bundled artwork sits inside them at 38 px. The dotted rows sit in the pill's
lower padding with a small gap below the backplates.

One Meta tap opens Start and two quick Meta taps open Dashboard in both modes.
Dashboard has no dock button. Normal Mode detects the pair in the KWin input
spy; Light Mode uses the `krystalos-meta-tap` helper because sway cannot bind a
modifier-only double tap.

- **Start** mirrors the Windows 11 layout: a search box, a `Pinned apps` heading
  with an `All apps` link, an eight-column grid of installed applications with
  compact icons, a `Recommended` heading fed by the real XDG recent-file list,
  shortcuts for Krystal Terminal, Krystal Files, Krystal Calculator and Krystal Viewer on
  the bottom-left, and power controls only in the bottom-right corner. Icon
  backplates use the same faint hover tint as Krystal Files and appear only on
  hover. Right-clicking an app opens a real context
  menu with Open, Pin to dock / Unpin from dock, Open With, Open file location
  and copy actions. Typing immediately opens Search and carries the first
  character across the slide.
- **Search** mirrors the Windows 11 search flyout: a focused text field and one
  flat, live-filtered list where each installed application appears once. Results
  use the same faint hover backplate as Start and Krystal Files.
- **Dashboard** fills the screen with a top app search bar and a scrollable
  grid of installed app icons with their names underneath.

Start and Search slide up from directly above the dock and leave the rest of
the desktop untouched. A transparent catcher closes them when you click outside
the flyout or dock. Only Dashboard uses a full-screen scrim; its panel now
covers the whole screen and reserves space for the dock. Escape or the close
button closes whichever menu is open.

The dock is deliberately split into small modules:

- `KrystalDockSettings.qml` owns edge, margin, height, backplate size, icon size,
  icon corner radius, spacing and hover scale. The future Settings app can
  change these without touching any view or window base.
- `KrystalDockState.qml` owns which overlay is open, plus the pending search
  character handed over when typing on Start; each button toggles one shared
  value.
- `KrystalDockApps.qml` owns only the two shell controls: the generic Start
  icon and the Search bar. Dashboard has no dock button; it opens with a double
  Meta tap. `KrystalDockPins.qml` and `KrystalDockPinsStore.qml` append and persist
  the real apps chosen from Start's or the dock's context menu.
  `KrystalDockRunning.qml` groups both native KrystalOS windows and foreign
  `WindowModel` rows into running-app entries and performs activate, close and
  process-placeholder actions.
- `KrystalStartContextMenu.qml` keeps opening, pinning and desktop-entry actions
  out of the Start view while using the same shared app and dock state.
  `KrystalDockContextMenu.qml` is the orientation-aware menu for pinned and
  running apps, including Pin to dock, Unpin from dock, Close app and View
  process.
- `krystalos-app-scan` reads real `.desktop` files from `$XDG_DATA_HOME/applications`
  and `$XDG_DATA_DIRS/*/applications`, honouring `NoDisplay`, `Hidden`,
  `TryExec`, `OnlyShowIn` and desktop-ID overrides. `KrystalAppScanner.qml` runs
  it and publishes the result through `KrystalAppModel.qml`; tiles launch entries
  with `gio launch`, and `AppIcon.qml` resolves their desktop-entry icons.
- `KrystalDock.qml`, `KrystalStartMenu.qml`, `KrystalSearch.qml` and
  `KrystalDashboard.qml` are the shared views.
- `KrystalDockPair.qml` lays out the controls and application pills side by
  side; each `KrystalDockWindow.qml` is its own layer-shell surface sized to its
  pill, so clicks in the gap still reach normal windows.
  `GlassKrystalDockWindow.qml` is the Normal Mode pair where each pill gets its
  own backdrop blur. `KrystalLauncherWindow.qml` is one morphing Start/Search surface: the
  views slide past each other while the panel resizes. Its layer-shell surface
  stays at the larger Start size and only the panel item animates, so the
  compositor never reallocates a buffer during the switch. An input mask keeps
  clicks on the transparent margins out of the launcher. `KrystalOverlayWindow.qml`
  is the Dashboard scrim. The `Glass*` variants add backdrop blur in Normal Mode.

The panel is intentionally not part of this pass.

KrystalOS clears KWin's default three-column tiling layout on startup (and
disables the tiles editor plugin). Tiling would snap windows to grid zones while
dragging and make windows appear to move in steps. The same isolated KWin config
also clears every pointer and touch screen-edge action, including the overview
effect's top-corner trigger, so moving the cursor to a corner does not open a
menu. Launch feedback is disabled in a private `klaunchrc`, so starting an app no
longer bounces an icon beside the pointer. Neither setting changes the user's
real config.

Known limitations:

- sway has no true minimize; the button moves the window to the scratchpad.
  Drag-to-move from the Light Mode overlay only enables floating mode on sway.
- Maximize state is driven by the compositor. Some applications ignore a
  maximize request.

## Dev loop

Run Quickshell directly against the repo config — no reinstall to `/etc/xdg`
needed, and QML edits reload automatically:

```bash
krystalos_desktop/bin/krystalos-dev shell normal
krystalos_desktop/bin/krystalos-dev shell light
krystalos_desktop/bin/krystalos-dev session light   # compositor + shell
```

With no argument, the persisted mode from `krystalos-mode` is used. The launcher
uses `qs -p` with an explicit path, so a same-named config in `~/.config` cannot
shadow the checkout. Press `Ctrl+C` in the session TTY to quit:
`krystalos-session` owns the compositor as a child and turns `Ctrl+C` into a
clean shutdown. `krystalos-dev` is a repo-only tool; `install.sh` does not
install it.

The bottom-corner rounding is a compiled KWin effect, not a QML overlay or a
custom shader. It uses KWin's own frame corner-radius API, so the whole window
is clipped consistently. Build it from source; the dev session automatically
uses the repo build under `build/kwin-effect/lib/qt6/plugins` when it exists:

```bash
krystalos_desktop/build-kwin-effect.sh
krystalos_desktop/bin/krystalos-dev session normal
```

Set `KRYSTALOS_KWIN_EFFECT_DIR` to override that path.

`install.sh` builds and installs the same effect automatically when `cmake` and
`ninja` are available, so an installed session finds it in the system plugin
path without the environment override. The dev helper stays in the repo; the
source copied into the image can be rebuilt by hand after a KWin upgrade.

## Files

```
krystalos_desktop/
├── README.md                     # this file
├── packages.x86_64               # packages needed by the desktop base
├── bin/
│   ├── krystalos-mode             # get/set/toggle the persisted mode
│   ├── krystalos-shell            # background Quickshell launcher
│   ├── krystalos-session          # session entry point
│   ├── krystalos-window-action    # KWin/sway window action helper
│   ├── krystalos-app-scan         # XDG desktop-entry scanner
│   └── krystalos-dev              # dev launcher (repo config + live reload)
├── build-kwin-effect.sh          # compile the KWin bottom-corner effect
├── config/
│   ├── glass.conf                 # blur strength for Normal Mode
│   ├── kwin/
│   │   ├── krystalos-window-bridge.js # window snapshot script for KWin
│   │   └── decorations/krystalos/   # native KWin decoration theme (Normal Mode)
│   ├── quickshell/
│   │   ├── common/               # shared QML modules
│   │   │   ├── Environment.qml   # mode / glass / compositor
│   │   │   ├── Metrics.qml       # spacing, radius, animation values
│   │   │   ├── Palette.qml       # mode-aware colours
│   │   │   ├── WallpaperWindow.qml # background layer
│   │   │   ├── MovableWindow.qml # layer-shell base (Light Mode)
│   │   │   ├── DecoratedWindow.qml # KWin-managed base (Normal Mode)
│   │   │   ├── ResizeHandle.qml  # edge/corner resize grip
│   │   │   ├── HelloCardContent.qml # shared hello card UI
│   │   │   ├── HelloCardWindow.qml # flat card base (Light Mode)
│   │   │   ├── GlassHelloCardWindow.qml # blurred KWin-managed card
│   │   │   ├── WindowControlButton.qml
│   │   │   ├── WindowControls.qml
│   │   │   ├── TitleBar.qml
│   │   │   ├── ForeignTitleBar.qml
│   │   │   ├── GlassForeignTitleBar.qml
│   │   │   ├── KrystalTerminalContent.qml # shared terminal PTY/UI
│   │   │   ├── KrystalFilesContent.qml # shared browser state/UI
│   │   │   ├── FilesSideLink.qml  # sidebar row
│   │   │   ├── FilesSidebarSection.qml # rounded Drives pill
│   │   │   ├── FilesPinnedSection.qml # scrollable, reorderable Pinned pill
│   │   │   ├── FilesContextMenu.qml  # right-click command menu
│   │   │   ├── FilesContextAction.qml # one context-menu row
│   │   │   ├── KrystalHoverBackplate.qml # shared faint hover feedback
│   │   │   ├── KrystalContextMenuWindow.qml # blurred popup menu surface
│   │   │   ├── FileIcons.qml     # Breeze icon names for file types
│   │   │   ├── FileIcon.qml      # icon shown beside each name
│   │   │   ├── KrystalIcons.qml    # bundled icon/wallpaper registry
│   │   │   ├── KrystalIcon.qml     # bundled icon renderer
│   │   │   ├── KrystalNativeApps.qml # shared native app launch state
│   │   │   └── WindowModel.qml
│   │   ├── icons/                # bundled KrystalOS app artwork
│   │   ├── wallpapers/           # bundled mode-aware wallpapers
│   │   ├── krystalos-normal/
│   │   │   ├── shell.qml              # glass shell entrypoint
│   │   │   └── common -> ../common    # module symlink
│   │   └── krystalos-light/
│   │       ├── shell.qml              # plain shell entrypoint
│   │       └── common -> ../common    # module symlink
│   └── sway/config               # minimal sway config (no borders / swaybar)
├── kwin/
│   └── krystalos-bottom-corners/  # compiled KWin effect source
│       ├── CMakeLists.txt
│       ├── metadata.json
│       └── plugin.cpp            # sets KWin's lower frame corner radii
├── install-deps.sh               # install manifest packages with pacman
├── install.sh                    # install scripts + configs into a rootfs
└── tests/                        # mode, dev, session, window and shell tests
```

## Mode switching

The mode is stored in `$XDG_CONFIG_HOME/krystalos/mode` (usually
`~/.config/krystalos/mode`). Default is `normal`.

```bash
krystalos-mode get          # print current mode
krystalos-mode set light    # switch
krystalos-mode toggle       # flip normal <-> light
```

The change takes effect on the **next login** — switching compositors at
runtime is not supported in this base. `krystalos-dev session <mode>` overrides
the persisted value for that one launch, so two VTs can run different modes.

## Packages

`packages.x86_64` lists the shared runtime plus mode-specific packages. All
names were checked against Arch `extra`/`core` on 2026-11-28.

Install them on an Arch machine with:

```bash
./krystalos_desktop/install-deps.sh
```

The script strips comments and whitespace from the manifest before calling
`pacman`, so inline comments cannot become part of a package name.

To put the desktop into an ISO build:

```bash
cat krystalos_desktop/packages.x86_64 >> profiles/krystalos/packages.local
./build.sh
```

`packages.local` is merged by `build.sh` into a temporary profile copy, so the
base ISO profile stays untouched.

## Installing into a rootfs / ISO

```
DESTDIR=/path/to/rootfs ./krystalos_desktop/install.sh
```

This puts the session scripts (`krystalos-mode`, `krystalos-shell`,
`krystalos-session`, `krystalos-window-action`) in `/usr/local/bin`, both shell
entrypoints, the shared `common/` modules and the default wallpaper under
`/etc/xdg/quickshell/`, the glass tuning file at `/etc/xdg/krystalos/glass.conf`,
the KWin window bridge under `/etc/xdg/krystalos/kwin/`, the native KWin
decoration under `/usr/share/kwin/decorations/krystalos/`, and the sway config
under `/etc/xdg/sway/`. It also compiles `kwin/krystalos-bottom-corners/` into
`/usr/lib/qt6/plugins/kwin/effects/plugins/` when the build tools are available.
The dev launcher stays in the repo. For the archiso profile, run install.sh
against `build/work/x86_64/airootfs` during a build.

Then start `krystalos-session` from a TTY or display-manager session.

## Testing without a display

```bash
bash -n krystalos_desktop/bin/* krystalos_desktop/build-kwin-effect.sh krystalos_desktop/install.sh krystalos_desktop/tests/*.sh
krystalos_desktop/tests/test-mode.sh
krystalos_desktop/tests/test-dev.sh
krystalos_desktop/tests/test-session.sh
krystalos_desktop/tests/test-window.sh
krystalos_desktop/tests/test-shell.sh          # needs qs; runs offscreen
qmllint krystalos_desktop/config/quickshell/common/*.qml \
        krystalos_desktop/config/quickshell/krystalos-*/shell.qml
krystalos_desktop/bin/krystalos-dev --help
```

The mode tests use a temporary `XDG_CONFIG_HOME` and do not touch your real
config. A full GUI test needs a running compositor; `krystalos-dev session`
handles that on your own machine, or use QEMU with a desktop-enabled ISO.

## Troubleshooting: broken lock/login screen

KWin's KDE screen-locker greeter needs a full Plasma installation. On an
KrystalOS-only system it can crash into an emergency screen that looks like a
broken login manager. `krystalos-session` runs KWin with an isolated config that
sets `Autolock=false`, `Lock=false`, `LockOnResume=false` and
`LockOnStart=false`, so the greeter is never started. If you already have a
locked logind session from an earlier attempt, unlock it with
`loginctl unlock-session <id>` before starting KrystalOS again.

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

- sway drag-to-move, true window snap layouts, richer decoration blur
- Richer glass (refraction highlights), panels, Control Center
- Settings and Store apps
- Display manager / autologin
- Installer changes to boot straight into a desktop session
- Runtime (no-logout) mode switching
- Sound, networking UI, portals, screen sharing

See the root [README](../README.md) for overall project status.
