#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
# Load both shell entrypoints offscreen to catch QML regressions.
# A real PanelWindow cannot be created offscreen, so that specific backend
# error is accepted while everything else must load cleanly.
set -euo pipefail

luminos_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

fail() { printf 'FAIL: %s\n' "$1" >&2; exit 1; }

command -v qs >/dev/null 2>&1 || { printf 'SKIP: qs not installed\n'; exit 0; }

# Variants assigns modelData after constructing the delegate. A required
# property fails QML's constructor check before that assignment, so no window
# is ever created. Keep this regression from coming back.
if grep -R -n 'required property var modelData' "${luminos_root}/config/quickshell"; then
    fail "Variants delegates must not declare modelData as required"
fi

# Qt Quick's TextInput in LuminOS has neither placeholderText nor
# placeholderTextColor; use a Text overlay for field placeholders instead.
if grep -R -n -E 'placeholderText(Color)?' "${luminos_root}/config/quickshell"; then
    fail "TextInput placeholder properties are unavailable in this Qt build"
fi

# Glass blur regions must follow the rounded surfaces they sit behind;
# a plain Region is square even when the item itself has rounded corners.
glass_dir="${luminos_root}/config/quickshell/common"

# Quickshell resolves `qs.common` imports from QML filenames at runtime. A typo
# such as LM.DockSettings for LuminDockSettings.qml only appears as an
# `undefined` TypeError in a real session, so check every reference statically.
while read -r module; do
    [[ -f "${glass_dir}/${module}.qml" ]] \
        || fail "QML references missing common module: LM.${module}"
done < <(
    grep -R -h -o -E 'LM\.[A-Za-z][A-Za-z0-9]*' \
        "${luminos_root}/config/quickshell" \
        | sed 's/^LM\.//' | sort -u
)

if grep -R -n -E 'anchors\.(horizontalCenter|verticalCenter)Margin' \
    "${luminos_root}/config/quickshell"; then
    fail "QML uses non-existent center anchor margin properties"
fi

grep -q 'item: root.cardItem' "${glass_dir}/GlassHelloCardWindow.qml" \
    || fail "hello card blur region is not the card surface"
grep -q 'bottomLeftRadius: LM.Metrics.radius' "${glass_dir}/GlassHelloCardWindow.qml" \
    || fail "hello card blur region does not round its bottom-left corner"
grep -q 'bottomRightRadius: LM.Metrics.radius' "${glass_dir}/GlassHelloCardWindow.qml" \
    || fail "hello card blur region does not round its bottom-right corner"
grep -q 'topLeftRadius: root.barItem.corner' "${glass_dir}/GlassForeignTitleBar.qml" \
    || fail "titlebar blur region does not round its top-left corner"
grep -q 'topRightRadius: root.barItem.corner' "${glass_dir}/GlassForeignTitleBar.qml" \
    || fail "titlebar blur region does not round its top-right corner"
grep -q 'item: root.terminalItem' "${glass_dir}/GlassLuminTerminalWindow.qml" \
    || fail "Lumin Terminal blur region is not the whole terminal surface"
grep -q 'radius: root.terminalItem.radius' "${glass_dir}/GlassLuminTerminalWindow.qml" \
    || fail "Lumin Terminal blur region does not follow the terminal rounding"

# Lumin Terminal must run a real PTY shell and expose the input path to tests.
# Its PTY and rendering live in the shared content component so both window
# bases provide exactly the same terminal.
lumin_terminal="${glass_dir}/LuminTerminalContent.qml"
grep -q 'LM.MovableWindow' "${glass_dir}/LuminTerminalWindow.qml" \
    || fail "Lumin Terminal does not use the movable window base"
grep -q 'LM.DecoratedWindow' "${glass_dir}/GlassLuminTerminalWindow.qml" \
    || fail "Normal Mode Lumin Terminal is not KWin-managed"
grep -q '"/usr/bin/script"' "${lumin_terminal}" \
    || fail "Lumin Terminal does not allocate a PTY for its shell"
grep -q -- '--default-signal=INT' "${lumin_terminal}" \
    || fail "Lumin Terminal shell inherits script's ignored SIGINT"
grep -q 'stdinEnabled: true' "${lumin_terminal}" \
    || fail "Lumin Terminal does not accept keyboard input"
grep -q 'focusable: true' "${glass_dir}/MovableWindow.qml" \
    || fail "layer-shell Lumin Terminal cannot take keyboard focus"
grep -q 'waitForEnd: false' "${lumin_terminal}" \
    || fail "Lumin Terminal collectors buffer until the shell exits"
grep -q 'function sendKey(event)' "${lumin_terminal}" \
    || fail "Lumin Terminal does not forward keys to its shell"
grep -q 'shell.write("\\r")' "${lumin_terminal}" \
    || fail "Lumin Terminal does not send Enter to its shell"
grep -q 'String.fromCharCode(event.key - Qt.Key_A + 1)' "${lumin_terminal}" \
    || fail "Lumin Terminal does not forward Ctrl+C and other control keys"
grep -q 'ch === "\\u0008"' "${lumin_terminal}" \
    || fail "Lumin Terminal does not apply shell backspace edits"
grep -q 'outputFlick.scrollToBottom' "${lumin_terminal}" \
    || fail "Lumin Terminal output does not follow new shell output"
grep -q 'LM.GlassLuminTerminalWindow' \
    "${luminos_root}/config/quickshell/luminos-normal/shell.qml" \
    || fail "Normal Mode does not start the blurred Lumin Terminal"
grep -q 'LM.LuminTerminalWindow' \
    "${luminos_root}/config/quickshell/luminos-light/shell.qml" \
    || fail "Light Mode does not start the flat Lumin Terminal"

# Lumin Files must use native LuminOS surfaces and real file services.
explorer="${glass_dir}/LuminFilesContent.qml"
grep -q 'LM.MovableWindow' "${glass_dir}/LuminFilesWindow.qml" \
    || fail "file explorer does not use the movable window base"
grep -q 'LM.DecoratedWindow' "${glass_dir}/GlassLuminFilesWindow.qml" \
    || fail "Normal Mode file explorer is not KWin-managed"
grep -q '"/usr/bin/find"' "${explorer}" \
    || fail "file explorer does not list directories natively"
grep -q '"/usr/bin/xdg-open"' "${explorer}" \
    || fail "file explorer does not launch files"
grep -q 'function parseListing(raw)' "${explorer}" \
    || fail "file explorer has no directory parser"
grep -q 'function parseDrives(raw)' "${explorer}" \
    || fail "file explorer has no drives parser"
grep -q 'heading: "Pinned"' "${explorer}" \
    || fail "file explorer has no pinned directories section"
grep -q 'heading: "Drives"' "${explorer}" \
    || fail "file explorer has no drives section"
grep -q 'LM.Palette.pillTint' "${glass_dir}/FilesSidebarSection.qml" \
    || fail "file explorer sidebar sections are not glass pills"
grep -q 'LM.FilesSideLink' "${glass_dir}/FilesSidebarSection.qml" \
    || fail "file explorer sidebar sections have no link rows"
grep -q 'implicitWidth: 168' "${glass_dir}/FilesSidebarSection.qml" \
    || fail "file explorer sidebar sections cannot stretch to the sidebar width"
grep -q 'implicitHeight: sectionColumn.implicitHeight' \
    "${glass_dir}/FilesSidebarSection.qml" \
    || fail "file explorer sidebar sections cannot stretch vertically"
grep -q 'height: (parent.height - LM.Metrics.spaceSm) / 2' "${explorer}" \
    || fail "pinned sidebar section does not fill half the left column"
grep -q 'bottom: parent.bottom' "${explorer}" \
    || fail "drives sidebar section does not fill the rest of the left column"
drives_block="$(sed -n '/id: drivesSection/,/^                }/p' "${explorer}")"
grep -q 'topMargin: LM.Metrics.spaceSm' <<<"${drives_block}" \
    || fail "Pinned/Drives gap does not use the small spacing token"
grep -q 'LM.FilesPinnedSection' "${explorer}" \
    || fail "pinned sidebar is not the scrollable section"
pinned="${glass_dir}/FilesPinnedSection.qml"
grep -q 'ListView {' "${pinned}" \
    || fail "pinned sidebar does not scroll when it overflows"
grep -q 'DelegateModel' "${pinned}" \
    || fail "pinned sidebar has no reorderable visual model"
grep -q 'items.move' "${pinned}" \
    || fail "pinned sidebar cannot change folder positions"
grep -q 'Drag.active' "${pinned}" \
    || fail "pinned sidebar rows are not draggable"
grep -q 'DropArea' "${pinned}" \
    || fail "pinned sidebar has no drop targets for reordered rows"
grep -q 'reorderable: true' "${pinned}" \
    || fail "pinned rows do not use the drag-enabled sidebar link"
grep -q 'property bool reorderable' "${glass_dir}/FilesSideLink.qml" \
    || fail "sidebar links cannot opt into drag reordering"
grep -q 'focusable: true' "${glass_dir}/MovableWindow.qml" \
    || fail "layer-shell file explorer cannot take keyboard focus"
grep -q 'ListView {' "${explorer}" \
    || fail "file explorer does not recycle its entry delegates"
[[ "$(grep -c 'visible: !window.collapsed' "${explorer}" || true)" -ge 3 ]] \
    || fail "file explorer toolbar/body/keyboard sink are hidden while restored"
! grep -q 'visible: window.collapsed$' "${explorer}" \
    || fail "file explorer hides its content when the window is restored"
glass_files="${glass_dir}/GlassLuminFilesWindow.qml"
grep -q 'item: root.surfaceItem' "${glass_files}" \
    || fail "file explorer blur region is not the whole surface"
grep -q 'radius: root.surfaceItem.radius' "${glass_files}" \
    || fail "file explorer blur region does not follow the frame radius"
grep -q 'readonly property alias listingPanel' "${explorer}" \
    || fail "right file list is not exposed as its own glass pill"
grep -q 'id: listingPanel' "${explorer}" \
    || fail "right file list is not its own glass pill"
grep -q 'LM.Palette.pillTint' "${explorer}" \
    || fail "right file list has no glass tint"
listing_block="$(sed -n '/id: listingPanel/,/clip: true/p' "${explorer}")"
grep -q 'leftMargin: LM.Metrics.spaceSm' <<<"${listing_block}" \
    || fail "right file list gap does not match the Pinned/Drives gap"
grep -q 'LM.LuminHoverBackplate' "${explorer}" \
    || fail "file rows have no shared hover backplate"
grep -q 'listingPanel.hoveredIndex' "${explorer}" \
    || fail "file rows do not track the hovered entry"
hover_backplate="${glass_dir}/LuminHoverBackplate.qml"
grep -q 'property bool hovered' "${hover_backplate}" \
    && grep -q 'opacity: backplate.active ? 0.9' "${hover_backplate}" \
    || fail "shared hover backplate has no subtle hover/active states"
address_block="$(sed -n '/id: addressField/,/^                }/p' "${explorer}")"
grep -q 'radius: LM.Metrics.radius' <<<"${address_block}" \
    || fail "address bar corner rounding does not match the glass sections"
search_block="$(sed -n '/id: searchField/,/^                }/p' "${explorer}")"
grep -q 'radius: LM.Metrics.radius' <<<"${search_block}" \
    || fail "search bar corner rounding does not match the glass sections"
grep -q 'text: "Search"' <<<"${search_block}" \
    || fail "file explorer has no search field"
grep -q 'visible: searchInput.text.length === 0' <<<"${search_block}" \
    || fail "search placeholder does not clear while typing"
grep -q 'onTextChanged: content.setSearch' <<<"${search_block}" \
    || fail "search field does not start a search"
grep -q 'property string searchText' "${explorer}" \
    || fail "file explorer has no search state"
grep -q 'readonly property var visibleEntries' "${explorer}" \
    || fail "file explorer has no result model"
grep -q 'model: content.visibleEntries' "${explorer}" \
    || fail "file list does not show search results"
grep -q 'function buildSearchCommand' "${explorer}" \
    || fail "file explorer has no recursive search command"
grep -Fq '"/usr/bin/find", "/"' "${explorer}" \
    || fail "file search does not start at the filesystem root"
grep -Fq '"/usr/bin/timeout", "15"' "${explorer}" \
    || fail "recursive search has no time limit"
grep -Fq '"-iname", pattern' "${explorer}" \
    || fail "recursive search does not match names"
grep -Fq '"-prune", "-o"' "${explorer}" \
    || fail "recursive search does not skip virtual filesystems"
grep -q 'function parseSearch(raw)' "${explorer}" \
    || fail "file explorer has no recursive search parser"
grep -q 'Timer {' "${explorer}" \
    || fail "recursive search has no typing debounce"
grep -q 'content.startSearch()' "${explorer}" \
    || fail "search timer does not start the recursive search"
grep -q 'modelData.path' "${explorer}" \
    || fail "search results do not show their full paths"
grep -q 'event.key === Qt.Key_F' "${explorer}" \
    || fail "file explorer has no Ctrl+F search shortcut"
grep -q 'event.modifiers & Qt.ControlModifier' "${explorer}" \
    || fail "search shortcut does not require Ctrl"
grep -q 'id: contextMenu' "${explorer}" \
    || fail "file explorer has no right-click menu"
grep -q 'LM.FilesContextMenu' "${explorer}" \
    || fail "file explorer does not use the shared context menu"
grep -q 'Qt.RightButton' "${explorer}" \
    || fail "file list does not accept right clicks"
grep -q 'contextMenu.showAt' "${explorer}" \
    || fail "right clicks do not open the context menu"
grep -q 'function showLinkMenu' "${explorer}" \
    || fail "sidebar items have no right-click menu entry point"
grep -q 'mapToItem(surface' "${explorer}" \
    || fail "context menu does not use surface-local coordinates"
! grep -q 'mapToGlobal' "${explorer}" \
    || fail "context menu must not follow the global pointer"
! grep -q '^[[:space:]]*visible: false' "${glass_dir}/FilesContextMenu.qml" \
    || fail "context menu uses an unoverridable literal visible binding"
context_window="${glass_dir}/LuminContextMenuWindow.qml"
grep -q 'property bool open' "${context_window}" \
    || fail "context menu has no writable open state"
grep -q 'visible: root.open' "${context_window}" \
    || fail "context menu visibility does not follow its open state"
grep -q 'visible: contextMenu.open' "${explorer}" \
    || fail "context menu layer does not follow its open state"
context_menu="${glass_dir}/FilesContextMenu.qml"
grep -q 'LM.LuminContextMenuWindow' "${context_menu}" \
    || fail "file context menu does not use the shared popup surface"
grep -q 'LM.LuminContextMenuWindow' "${glass_dir}/LuminStartContextMenu.qml" \
    || fail "Start context menu does not use the shared popup surface"
grep -Fq 'LM.Environment.glass' "${context_window}" \
    || fail "context menu does not follow the glass mode"
grep -Fq 'LM.Palette.titleBarTint : LM.Palette.surface' "${context_window}" \
    || fail "context menu does not use the titlebar glass tint"
grep -q 'BackgroundEffect.blurRegion' "${context_window}" \
    && grep -q 'item: surface' "${context_window}" \
    || fail "context menu does not get titlebar-style backdrop blur"
grep -q 'anchor.item: root.anchorItem' "${context_window}" \
    && grep -q 'anchor.updateAnchor()' "${context_window}" \
    || fail "context menu popup is not anchored to its parent surface"
grep -q 'grabFocus: true' "${context_window}" \
    || fail "context menu popup cannot dismiss itself on an outside click"
grep -q 'onHovered: root.selectedIndex = index' "${context_window}" \
    || fail "context menu hover does not follow the keyboard selection"
grep -q 'LM.FilesContextAction' "${context_window}" \
    || fail "context menu has no action rows"
grep -q 'Open Folder' "${context_menu}" \
    || fail "context menu cannot open a folder"
grep -q 'Copy Path' "${context_menu}" \
    || fail "context menu cannot copy a path"
grep -q 'Quickshell.clipboardText' "${context_menu}" \
    || fail "context menu does not write to the clipboard"
grep -q 'Parent Folder' "${context_menu}" \
    || fail "context menu has no parent navigation"
grep -q 'function showLink' "${context_menu}" \
    || fail "sidebar items have no dedicated context menu"
grep -q 'Open Drive' "${context_menu}" \
    || fail "drive context menu has no fitting action"
grep -q 'Refresh Drives' "${context_menu}" \
    || fail "drive context menu cannot rescan drives"
grep -q 'Move Up' "${context_menu}" \
    || fail "pinned context menu cannot reorder upward"
grep -q 'Move Down' "${context_menu}" \
    || fail "pinned context menu cannot reorder downward"
grep -q 'function indexOfPath' "${glass_dir}/FilesPinnedSection.qml" \
    || fail "pinned section cannot locate an item for its menu"
grep -q 'function moveItem' "${glass_dir}/FilesPinnedSection.qml" \
    || fail "pinned section cannot reorder from its menu"
grep -q 'Qt.RightButton' "${glass_dir}/FilesSideLink.qml" \
    || fail "sidebar links do not accept right clicks"
grep -q 'explorer.showLinkMenu' "${glass_dir}/FilesSideLink.qml" \
    || fail "sidebar right clicks do not open their menu"
grep -q 'Keys.onPressed' "${context_window}" \
    || fail "context menu cannot be dismissed with Escape"
context_action="${glass_dir}/FilesContextAction.qml"
grep -q 'signal triggered()' "${context_action}" \
    || fail "context menu rows have no trigger signal"
grep -q 'hoverEnabled: true' "${context_action}" \
    || fail "context menu rows do not show hover feedback"
grep -q 'Qt.Key_L' "${explorer}" \
    || fail "file explorer has no address bar shortcut"
grep -q 'Qt.Key_R' "${explorer}" \
    || fail "file explorer has no refresh shortcut"
grep -q 'Qt.Key_H' "${explorer}" \
    || fail "file explorer has no home shortcut"
grep -q 'Qt.Key_C' "${explorer}" \
    || fail "file explorer has no copy shortcut"
grep -q 'Qt.Key_V' "${explorer}" \
    || fail "file explorer has no paste shortcut"
grep -q 'Qt.Key_Delete' "${explorer}" \
    || fail "file explorer has no delete shortcut"
grep -q 'Qt.AltModifier' "${explorer}" \
    || fail "file explorer has no Alt shortcuts"
grep -q 'Qt.Key_Escape && contextMenu.open' "${explorer}" \
    || fail "Escape does not dismiss the context menu"
grep -q 'Compress…' "${context_menu}" \
    || fail "context menu has no compress action"
! grep -q 'Extract Here…' "${context_menu}" \
    || fail "archive right-click must extract without opening a menu"
grep -Fq 'content.isArchive(entry.name || entry.path)' "${explorer}" \
    || fail "right clicks do not detect archives for direct extraction"
grep -Fq 'content.extract(entry.path)' "${explorer}" \
    || fail "right clicking an archive does not extract it directly"
grep -q 'function compress' "${explorer}" \
    || fail "file explorer cannot compress an item"
grep -q 'function extract' "${explorer}" \
    || fail "file explorer cannot extract an archive"
grep -q 'function isArchive' "${explorer}" \
    || fail "file explorer cannot detect archives"
grep -Fq '"/usr/bin/bsdtar", "-a", "-cf"' "${explorer}" \
    || fail "compress does not use bsdtar"
grep -Fq '"/usr/bin/bsdtar", "-xf"' "${explorer}" \
    || fail "extract does not use bsdtar"
grep -q 'id: archiveJob' "${explorer}" \
    || fail "compress and extract have no background job"
grep -Fq 'targetIsDir ? "Copy Directory" : "Copy"' "${context_menu}" \
    || fail "context menu does not name the copy action for directories"
grep -Fq '"Copy Directory"' "${context_menu}" \
    || fail "context menu has no copy directory action"
grep -Fq 'label: "Paste"' "${context_menu}" \
    || fail "context menu has no paste action"
grep -Fq 'label: "Delete"' "${context_menu}" \
    || fail "context menu has no delete action"
grep -q 'property bool enabled' "${context_action}" \
    || fail "context menu rows cannot be disabled"
grep -Fq 'enabled: modelData.enabled !== false' "${context_window}" \
    || fail "context menu does not pass row enabled state"
grep -q 'property string clipboardPath' "${explorer}" \
    || fail "file explorer cannot stage a copied file"
grep -q 'function copyItem' "${explorer}" \
    || fail "file explorer cannot copy a file"
grep -Fq 'content.copyItem(entry.path)' "${explorer}" \
    || fail "Ctrl+C does not stage the selected file"
grep -q 'function paste' "${explorer}" \
    || fail "file explorer cannot paste a file"
grep -Fq '/usr/bin/cp -a' "${explorer}" \
    || fail "paste does not preserve the copied file"
grep -q 'function remove' "${explorer}" \
    || fail "file explorer cannot delete a file"
grep -Fq 'content.remove(entry.path)' "${explorer}" \
    || fail "Delete does not remove the selected file"
grep -Fq '"$trash/files"' "${explorer}" \
    || fail "deleted files are not moved to the local trash"
grep -q 'function trashInfoPath' "${explorer}" \
    || fail "deleted files have no trash metadata"
grep -q 'id: fileJob' "${explorer}" \
    || fail "copy, paste and delete have no background job"
grep -q 'noticeText' "${explorer}" \
    || fail "file explorer has no completion notice"
grep -q 'LM.FileIcon' "${explorer}" \
    || fail "file rows have no theme icons"
grep -q 'LM.FileIcon' "${glass_dir}/FilesSideLink.qml" \
    || fail "sidebar rows have no theme icons"
grep -q 'iconName: "user-home"' "${explorer}" \
    || fail "pinned folders have no icon names"
grep -q 'function forFile' "${glass_dir}/FileIcons.qml" \
    || fail "file icon mapping is missing"
grep -q 'themeRoot' "${glass_dir}/FileIcons.qml" \
    || fail "file icons have no Breeze source root"
grep -q 'iconSet: "places"' "${explorer}" \
    || fail "sidebar icons have no icon set"
grep -q 'LM.GlassLuminFilesWindow' \
    "${luminos_root}/config/quickshell/luminos-normal/shell.qml" \
    || fail "Normal Mode does not start the blurred file explorer"
grep -q 'LM.LuminFilesWindow' \
    "${luminos_root}/config/quickshell/luminos-light/shell.qml" \
    || fail "Light Mode does not start the flat file explorer"

# Lumin Calculator is a first-class native app in both modes. Its arithmetic
# state lives in the shared content so the two window bases stay identical.
calculator="${glass_dir}/LuminCalculatorContent.qml"
grep -q 'LM.MovableWindow' "${glass_dir}/LuminCalculatorWindow.qml" \
    || fail "Lumin Calculator does not use the movable window base"
grep -q 'LM.DecoratedWindow' "${glass_dir}/GlassLuminCalculatorWindow.qml" \
    || fail "Normal Mode Lumin Calculator is not KWin-managed"
grep -q 'title: "Lumin Calculator"' "${glass_dir}/GlassLuminCalculatorWindow.qml" \
    || fail "Normal Mode calculator window has the wrong title"
grep -q 'title: "Lumin Calculator"' "${glass_dir}/LuminCalculatorWindow.qml" \
    || fail "Light Mode calculator window has the wrong title"
grep -q 'item: root.calculatorItem' "${glass_dir}/GlassLuminCalculatorWindow.qml" \
    || fail "Lumin Calculator blur region is not the whole surface"
grep -q 'radius: root.calculatorItem.radius' \
    "${glass_dir}/GlassLuminCalculatorWindow.qml" \
    || fail "Lumin Calculator blur region does not follow the frame radius"
grep -q 'property string displayValue' "${calculator}" \
    || fail "Lumin Calculator has no display state"
grep -q 'property string pendingOperator' "${calculator}" \
    || fail "Lumin Calculator has no pending operator state"
grep -q 'property bool waitingForOperand' "${calculator}" \
    || fail "Lumin Calculator cannot distinguish a new operand"
grep -q 'function digitPressed' "${calculator}" \
    || fail "Lumin Calculator cannot enter digits"
grep -q 'function decimalPressed' "${calculator}" \
    || fail "Lumin Calculator cannot enter decimals"
grep -q 'function chooseOperator' "${calculator}" \
    || fail "Lumin Calculator cannot choose an operator"
grep -q 'function equals' "${calculator}" \
    || fail "Lumin Calculator cannot evaluate an expression"
grep -q 'function clearAll' "${calculator}" \
    || fail "Lumin Calculator cannot clear its state"
grep -q 'function backspace' "${calculator}" \
    || fail "Lumin Calculator cannot correct an entry"
grep -q 'function applyOperator' "${calculator}" \
    || fail "Lumin Calculator has no arithmetic engine"
grep -q 'function handleKey' "${calculator}" \
    || fail "Lumin Calculator has no keyboard input"
grep -q 'Qt.Key_Return' "${calculator}" \
    || fail "Enter does not evaluate in Lumin Calculator"
grep -q 'Qt.Key_Escape' "${calculator}" \
    || fail "Escape does not clear Lumin Calculator"
grep -Fq '{ label: "÷", kind: "operator", value: "/"' "${calculator}" \
    || fail "Lumin Calculator has no divide button"
grep -Fq '{ label: "×", kind: "operator", value: "*"' "${calculator}" \
    || fail "Lumin Calculator has no multiply button"
grep -Fq '{ label: "−", kind: "operator", value: "-"' "${calculator}" \
    || fail "Lumin Calculator has no subtract button"
grep -Fq '{ label: "+", kind: "operator", value: "+"' "${calculator}" \
    || fail "Lumin Calculator has no add button"
grep -q 'id: keySink' "${calculator}" \
    || fail "Lumin Calculator has no keyboard focus sink"
grep -q 'LM.GlassLuminCalculatorWindow' \
    "${luminos_root}/config/quickshell/luminos-normal/shell.qml" \
    || fail "Normal Mode does not start Lumin Calculator"
grep -q 'LM.LuminCalculatorWindow' \
    "${luminos_root}/config/quickshell/luminos-light/shell.qml" \
    || fail "Light Mode does not start Lumin Calculator"

# Drive the one-shot 9 + 10 easter egg through a stub window so both the
# arithmetic and the per-window reset are checked without a compositor.
egg_dir="$(mktemp -d)"
ln -s "${glass_dir}" "${egg_dir}/common"
cat >"${egg_dir}/shell.qml" <<'QML'
import QtQuick
import QtQml
import qs.common as LM

Item {
    width: 360
    height: 460

    property Item calcWindow: Item {
        property bool nativeDecorations: false
        property bool maximized: false
        property bool collapsed: false
        property bool isClosed: false
        property real windowScale: 1
        property real windowOpacity: 1
        visible: true
        function requestClose() {}
        function toggleMinimize() {}
        function toggleMaximize() {}
    }

    LM.LuminCalculatorContent {
        id: calc
        anchors.fill: parent
        window: parent.calcWindow
    }

    function logState(label) {
        console.log("[EGG] " + label + " display=" + calc.displayValue
            + " expression=" + calc.expressionText
            + " phase=" + calc.easterEggPhase);
    }

    Component.onCompleted: {
        calc.clearAll();
        calc.digitPressed("9");
        calc.chooseOperator("+");
        calc.digitPressed("1");
        calc.digitPressed("0");
        logState("before-first-equals");
        calc.equals();
        logState("first-equals");
        calc.equals();
        logState("second-equals");
        calc.equals();
        logState("third-equals");
        calc.equals();
        logState("fourth-equals");

        calc.clearAll();
        logState("after-clear");
        calc.digitPressed("9");
        calc.chooseOperator("+");
        calc.digitPressed("1");
        calc.digitPressed("0");
        calc.equals();
        logState("retry-first-equals");

        calc.clearAll();
        calcWindow.isClosed = true;
        calcWindow.isClosed = false;
        logState("after-reopen");
        calc.digitPressed("9");
        calc.chooseOperator("+");
        calc.digitPressed("1");
        calc.digitPressed("0");
        calc.equals();
        logState("reopened-first-equals");
        Qt.quit();
    }
}
QML
egg_output="$(
    timeout 10 env NO_COLOR=1 QT_QPA_PLATFORM=offscreen \
        qs -p "${egg_dir}/shell.qml" -vv 2>&1 || true
)"
rm -rf "${egg_dir}"
for expected in \
    'before-first-equals display=10 expression=9 + phase=0' \
    'first-equals display=21 expression=9 + 10 = phase=1' \
    'second-equals display=You stupid expression=9 + 10 = phase=2' \
    'third-equals display=19 expression=9 + 10 = phase=3' \
    'fourth-equals display=19 expression=9 + 10 = phase=3' \
    'after-clear display=0 expression= phase=4' \
    'retry-first-equals display=19 expression=9 + 10 = phase=4' \
    'after-reopen display=0 expression= phase=0' \
    'reopened-first-equals display=21 expression=9 + 10 = phase=1'; do
    grep -Fq "[EGG] ${expected}" <<<"${egg_output}" \
        || fail "Lumin Calculator easter egg mismatch (${expected}): ${egg_output}"
done

# Lumin Viewer is the single app behind supported text, image and media files.
viewer="${glass_dir}/Viewer.qml"
viewer_content="${glass_dir}/LuminViewerContent.qml"
grep -q 'pragma Singleton' "${viewer}" \
    || fail "Lumin Viewer has no shared session registry"
grep -q 'function kindFor' "${viewer}" \
    || fail "Lumin Viewer cannot detect supported file types"
grep -Fq '"png"' "${viewer}" \
    || fail "Lumin Viewer does not recognise images"
grep -Fq '"mp4"' "${viewer}" \
    || fail "Lumin Viewer does not recognise video"
grep -Fq '"mp3"' "${viewer}" \
    || fail "Lumin Viewer does not recognise audio"
grep -Fq '"qml"' "${viewer}" \
    || fail "Lumin Viewer does not recognise text files"
grep -Fq '"jfif"' "${viewer}" \
    || fail "Lumin Viewer does not recognise additional image formats"
grep -Fq '"tga"' "${viewer}" \
    || fail "Lumin Viewer does not recognise plugin-provided image formats"
grep -Fq '"m2ts"' "${viewer}" \
    || fail "Lumin Viewer does not recognise additional video formats"
grep -Fq '"spx"' "${viewer}" \
    || fail "Lumin Viewer does not recognise additional audio formats"
grep -Fq '"vue"' "${viewer}" \
    || fail "Lumin Viewer does not recognise additional source formats"
grep -Fq '"tf"' "${viewer}" \
    || fail "Lumin Viewer does not recognise infrastructure files"
grep -Fq '"ipynb"' "${viewer}" \
    || fail "Lumin Viewer does not recognise notebook files"
grep -Fq 'MPEG' "${viewer}" \
    || fail "ambiguous .ts files lost their routing note"
grep -q 'function open' "${viewer}" \
    || fail "Lumin Viewer cannot create a viewer session"
grep -Fq 'LM.Viewer.open' "${explorer}" \
    || fail "Lumin Files does not hand supported files to Lumin Viewer"
grep -q 'function launchExternal' "${explorer}" \
    || fail "unsupported files have no xdg-open fallback"
grep -Fq 'Open in Lumin Viewer' "${context_menu}" \
    || fail "file context menu has no Lumin Viewer action"
grep -Fq 'menu.explorer.launch(targetPath)' "${context_menu}" \
    || fail "Lumin Viewer context action still uses xdg-open"
grep -Fq 'dockerfile' "${viewer}" \
    || fail "Lumin Viewer does not recognise extensionless text files"
grep -q 'import QtMultimedia' "${viewer_content}" \
    || fail "Lumin Viewer has no media backend"
grep -q 'FileView' "${viewer_content}" \
    || fail "Lumin Viewer has no text file reader/writer"
grep -Fq '/usr/bin/ffmpeg' "${viewer_content}" \
    || fail "Lumin Viewer has no image decode fallback"
grep -q 'id: viewport' "${viewer_content}" \
    || fail "Lumin Viewer has no inset media viewport"
grep -q 'anchors.centerIn: viewport' "${viewer_content}" \
    || fail "Lumin Viewer image is not centered in its viewport"
grep -q 'Image {' "${viewer_content}" \
    || fail "Lumin Viewer has no image viewer"
grep -q 'anchors.fill: viewport' "${viewer_content}" \
    || fail "Lumin Viewer video is not centered in its viewport"
grep -q 'fillMode: VideoOutput.PreserveAspectFit' "${viewer_content}" \
    || fail "Lumin Viewer video does not preserve aspect ratio"
grep -q 'Video {' "${viewer_content}" \
    || fail "Lumin Viewer has no video/audio player"
grep -Fq 'Qt.Key_S' "${viewer_content}" \
    || fail "Lumin Viewer text editor has no save shortcut"
grep -Fq 'Qt.Key_Z' "${viewer_content}" \
    || fail "Lumin Viewer image editor has no undo shortcut"
grep -q 'property string imageTool' "${viewer_content}" \
    || fail "Lumin Viewer image editor has no tool state"
grep -Fq '"brush"' "${viewer_content}" \
    || fail "Lumin Viewer image editor has no brush"
grep -Fq '"eraser"' "${viewer_content}" \
    || fail "Lumin Viewer image editor has no eraser"
grep -Fq '"marker"' "${viewer_content}" \
    || fail "Lumin Viewer image editor has no marker"
grep -Fq 'globalCompositeOperation' "${viewer_content}" \
    || fail "Lumin Viewer eraser does not remove strokes"
grep -Fq 'annotation.isImageLoaded(content.imageSource())' "${viewer_content}" \
    || fail "Lumin Viewer edits are not composited over the visible image"
grep -Fq 'annotation.loadImage' "${viewer_content}" \
    || fail "Lumin Viewer edit canvas never loads the source image"
grep -Fq 'exportCanvas.save' "${viewer_content}" \
    || fail "Lumin Viewer image edits cannot be saved"
grep -Fq 'width: content.croppedSize().width' "${viewer_content}" \
    || fail "Lumin Viewer export canvas is not sized for the cropped image"
grep -Fq 'String(content.imageSource())' "${viewer_content}" \
    || fail "Lumin Viewer does not paint the source into edited images"
grep -q '{ id: "crop", label: "Crop" }' "${viewer_content}" \
    || fail "Lumin Viewer image editor has no crop tool"
grep -q 'property var cropRect' "${viewer_content}" \
    || fail "Lumin Viewer image editor has no crop state"
grep -q 'function applyCrop' "${viewer_content}" \
    || fail "Lumin Viewer crop selection cannot be applied"
grep -q 'function resetCrop' "${viewer_content}" \
    || fail "Lumin Viewer crop cannot be reset"
grep -q 'function cancelCrop' "${viewer_content}" \
    || fail "Lumin Viewer crop selection cannot be cancelled"
grep -q 'id: cropOverlay' "${viewer_content}" \
    || fail "Lumin Viewer has no crop selection overlay"
grep -Fq 'content.updatePendingCrop' "${viewer_content}" \
    || fail "Lumin Viewer crop overlay does not track drag selection"
grep -Fq 'content.cropRect.x * content.imageWidth' "${viewer_content}" \
    || fail "Lumin Viewer does not crop from the original source"
grep -q 'LM.DecoratedWindow' "${glass_dir}/GlassLuminViewerWindow.qml" \
    || fail "Normal Mode Lumin Viewer is not KWin-managed"
grep -q 'item: root.viewerItem' "${glass_dir}/GlassLuminViewerWindow.qml" \
    || fail "Lumin Viewer blur region is not the whole surface"
grep -q 'radius: root.viewerItem.radius' \
    "${glass_dir}/GlassLuminViewerWindow.qml" \
    || fail "Lumin Viewer blur region does not follow the frame radius"
grep -q 'LM.MovableWindow' "${glass_dir}/LuminViewerWindow.qml" \
    || fail "Light Mode Lumin Viewer does not use the movable base"
grep -q 'LM.Viewer.sessions' \
    "${luminos_root}/config/quickshell/luminos-normal/shell.qml" \
    || fail "Normal Mode does not instantiate Lumin Viewer sessions"
grep -q 'LM.Viewer.sessions' \
    "${luminos_root}/config/quickshell/luminos-light/shell.qml" \
    || fail "Light Mode does not instantiate Lumin Viewer sessions"

# LuminOS-owned surfaces must move by their anchored margins, not by x/y.
movable="${glass_dir}/MovableWindow.qml"
grep -q 'property int freeX' "${movable}" \
    || fail "movable window has no stored free X position"
grep -q 'property int freeY' "${movable}" \
    || fail "movable window has no stored free Y position"
grep -q 'top: root.currentY' "${movable}" \
    || fail "movable window does not use margins for its top position"
grep -q 'left: root.currentX' "${movable}" \
    || fail "movable window does not use margins for its left position"
grep -q 'property int freeWidth' "${movable}" \
    || fail "movable window has no stored free width"
grep -q 'property int freeHeight' "${movable}" \
    || fail "movable window has no stored free height"
grep -q 'LM.ResizeHandle' "${movable}" \
    || fail "movable window has no resize grips"
grep -q 'property var targetWindow' "${glass_dir}/ResizeHandle.qml" \
    || fail "resize grips cannot reach their window"
grep -q 'queueResize(' "${movable}" \
    || fail "resize updates are not coalesced"
grep -q 'function commitResize()' "${movable}" \
    || fail "resize updates have no frame commit"
grep -q 'id: resizeTimer' "${movable}" \
    || fail "resize updates are not frame-throttled"
grep -q 'Behavior on currentWidth' "${movable}" \
    || fail "movable window does not animate geometry changes"
grep -q 'ParallelAnimation' "${movable}" \
    || fail "movable window has no open/close animation"
grep -q 'enabled: root.movable && !root.maximized' "${movable}" \
    || fail "movable window drag area is not disabled while maximized"
grep -q 'root.moveTo(' "${movable}" \
    || fail "movable window drag area does not move the window"
grep -q 'root.freeX + mouse.x - dragArea.pointerX' "${movable}" \
    || fail "drag does not accumulate pointer movement"
grep -q 'function followCursor()' "${movable}" \
    || fail "movable window has no compositor-cursor drag path"
grep -q 'function onCursorXChanged() { dragArea.followCursor(); }' "${movable}" \
    || fail "movable window does not follow the compositor cursor"
grep -q 'function queueCursor(x, y)' \
    "${glass_dir}/WindowModel.qml" \
    || fail "compositor cursor updates are not coalesced"
grep -q 'id: cursorTimer' "${glass_dir}/WindowModel.qml" \
    || fail "compositor cursor has no frame timer"
grep -q 'OFCUR ' "${luminos_root}/config/kwin/luminos-window-bridge.js" \
    || fail "KWin bridge does not emit pointer-only cursor updates"
grep -q 'workspace.cursorPosChanged.connect' \
    "${luminos_root}/config/kwin/luminos-window-bridge.js" \
    || fail "KWin bridge does not watch pointer movement"

# Normal Mode apps are ordinary KWin-managed toplevels, not layer-shell
# surfaces. KWin supplies decorations, dragging, resizing and animations.
decorated="${glass_dir}/DecoratedWindow.qml"
grep -q 'FloatingWindow' "${decorated}" \
    || fail "Normal Mode app base is not a KWin-managed toplevel"
grep -q 'root.startSystemMove()' "${decorated}" \
    || fail "Normal Mode app base cannot start a compositor move"
grep -q 'root.startSystemResize(edges)' "${decorated}" \
    || fail "Normal Mode app base cannot start a compositor resize"
grep -q 'org.quickshell' "${luminos_root}/config/kwin/luminos-window-bridge.js" \
    || fail "KWin bridge does not recognise native LuminOS toplevels"
grep -q 'print("OFNATIVE "' "${luminos_root}/config/kwin/luminos-window-bridge.js" \
    || fail "KWin bridge does not expose native window ids for activation"
grep -q 'function activateNative(title)' "${glass_dir}/WindowModel.qml" \
    || fail "shell cannot activate a native LuminOS window by title"
grep -q 'Placement=Smart' "${luminos_root}/bin/luminos-session" \
    || fail "Normal Mode does not spread native apps out with Smart placement"
! grep -q 'positionrule=' "${luminos_root}/bin/luminos-session" \
    || fail "a position rule would make native LuminOS apps immovable"
! grep -q 'sizerule=' "${luminos_root}/bin/luminos-session" \
    || fail "a size rule would make native LuminOS apps unresizable"

grep -q 'LM.MovableWindow' "${glass_dir}/HelloCardWindow.qml" \
    || fail "hello card does not use the movable window base"

# The dock is split into a settings model, a state singleton, one shared view
# per overlay and thin window bases. Settings can later move/resize the pill
# without any overlay or view knowing about it.
dock_settings="${glass_dir}/LuminDockSettings.qml"
dock_state="${glass_dir}/LuminDockState.qml"
dock_apps="${glass_dir}/LuminDockApps.qml"
dock_pins="${glass_dir}/LuminDockPins.qml"
dock_pins_store="${glass_dir}/LuminDockPinsStore.qml"
dock="${glass_dir}/LuminDock.qml"
dock_window="${glass_dir}/LuminDockWindow.qml"
flyout="${glass_dir}/LuminLauncherWindow.qml"
flyout_catcher="${glass_dir}/LuminFlyoutCatcherWindow.qml"
overlay="${glass_dir}/LuminOverlayWindow.qml"
grep -q 'property string edge' "${dock_settings}" \
    || fail "dock position is not configurable"
grep -q 'property real height' "${dock_settings}" \
    || fail "dock height is not configurable"
grep -q 'property real edgeMargin' "${dock_settings}" \
    || fail "dock edge margin is not configurable"
grep -q 'property real height: 68' "${dock_settings}" \
    && grep -q 'property real backplateSize: 52' "${dock_settings}" \
    && grep -q 'property real iconSize: 38' "${dock_settings}" \
    && grep -q 'property real iconRadius: 15' "${dock_settings}" \
    || fail "dock icon and backplate balance was not updated"
grep -q 'width: LM.LuminDockSettings.backplateSize' "${dock}" \
    && grep -q 'size: LM.LuminDockSettings.iconSize' "${dock}" \
    && ! grep -q 'size: parent.width \*' "${dock}" \
    || fail "dock artwork and backplate sizes are not independent"
grep -q 'radius: LM.LuminDockSettings.iconRadius' "${dock}" \
    && ! grep -q 'radius: width / 2' "${dock}" \
    || fail "dock icon backplates are still circles"
grep -q 'function toggle' "${dock_state}" \
    || fail "dock overlays have no shared toggle state"
grep -q 'previousMenu' "${dock_state}" \
    || fail "dock state cannot distinguish menu switches from open/close"
grep -q 'function toggleOrOpen' "${dock_state}" \
    || fail "dock state has no keyboard shortcut helper"
grep -Fq '"start"' "${dock_apps}" \
    && grep -Fq '"search"' "${dock_apps}" \
    && grep -Fq '"dashboard"' "${dock_apps}" \
    || fail "dock is missing its three placeholder entries"
grep -q 'pragma Singleton' "${dock_pins}" \
    && grep -q 'function pin(app)' "${dock_pins}" \
    && grep -q 'function unpin(app)' "${dock_pins}" \
    && grep -q 'function serialize()' "${dock_pins}" \
    && grep -q 'LUMINOS_USER_CONFIG_HOME' "${dock_pins}" \
    && grep -q 'XDG_CONFIG_HOME' "${dock_pins}" \
    || fail "dock pins have no persistent shared model"
grep -q 'FileView' "${dock_pins_store}" \
    && grep -q 'onStoreRequested' "${dock_pins_store}" \
    && grep -q 'pinsFile.setText(LM.LuminDockPins.serialize())' "${dock_pins_store}" \
    || fail "dock pins are not saved to disk"
grep -q 'LM.LuminDockPinsStore {}' \
    "${luminos_root}/config/quickshell/luminos-normal/shell.qml" \
    && grep -q 'LM.LuminDockPinsStore {}' \
    "${luminos_root}/config/quickshell/luminos-light/shell.qml" \
    || fail "shells do not load persisted dock pins"
grep -q 'LM.LuminDockApps.dockEntries' "${dock}" \
    && grep -q 'concat(LM.LuminDockPins.entries)' "${dock}" \
    && grep -q 'LM.LuminAppModel.launch(modelData)' "${dock}" \
    && grep -q 'LM.LuminNativeApps.launch(modelData.nativeId)' "${dock}" \
    || fail "dock does not place pinned apps after the three shell controls"
grep -Fq 'readonly property alias dockItem' "${dock}" \
    || fail "dock does not expose its blur surface"
! grep -q 'AnchorChanges' "${dock}" \
    || fail "dock view still positions its own surface"
grep -q 'hoverScale' "${dock}" \
    || fail "dock icons have no hover magnification"
grep -q 'LM.DockTooltip' "${dock}" \
    || fail "dock buttons have no tooltips"
grep -q 'implicitWidth' "${dock_window}" \
    || fail "dock window surface is not sized to the pill"
grep -q 'margins.left: horizontalEdge ? centeredLeft' "${dock_window}" \
    || fail "dock window does not center itself on horizontal edges"
! grep -q -E 'anchors\.(left|right|top|bottom): true$' "${dock_window}" \
    || fail "dock window anchors itself to every screen edge"
grep -q 'BackgroundEffect.blurRegion' "${glass_dir}/GlassLuminDockWindow.qml" \
    || fail "Normal Mode dock has no backdrop blur"
grep -q 'default property alias contentData' "${overlay}" \
    || fail "overlay windows cannot host shared views"
grep -q 'property alias panelItem' "${flyout}" \
    || fail "launcher does not expose its panel for blur"
grep -q 'Behavior on panelY' "${flyout}" \
    || fail "launcher does not slide vertically"
grep -q 'Behavior on switchProgress' "${flyout}" \
    || fail "launcher switch has no horizontal animation"
grep -q 'readonly property real startX' "${flyout}" \
    && grep -q 'readonly property real searchX' "${flyout}" \
    || fail "launcher pages do not slide with the switch"
grep -q 'function applyMenu' "${flyout}" \
    || fail "launcher has no menu transition state machine"
grep -q 'panelWidth: Math.min(' "${flyout}" \
    && grep -q 'Math.round(startWidth' "${flyout}" \
    || fail "launcher width does not morph with the switch"
grep -q 'implicitWidth: root.surfaceWidth' "${flyout}" \
    && grep -q 'implicitHeight: root.surfaceHeight' "${flyout}" \
    || fail "launcher resizes its layer-shell surface during animation"
grep -q 'root.mask = inputMask' "${flyout}" \
    && grep -q 'item: panel' "${flyout}" \
    || fail "launcher input mask is not limited to the painted panel"
! grep -q 'Behavior on implicitWidth' "${flyout}" \
    || fail "launcher surface width is still animated"
! grep -q 'anchors.horizontalCenter' "${flyout}" \
    || fail "flyout uses an anchor PanelWindow does not support"
! grep -q -E '#990b0f14|#77000000' "${flyout}" \
    || fail "start/search flyouts dim the desktop"
grep -q 'LM.LuminDockState.close()' "${flyout_catcher}" \
    || fail "start/search flyout has no outside-click catcher"
grep -q 'LM.LuminDockState.menu === "start"' "${flyout_catcher}" \
    && grep -q 'LM.LuminDockState.menu === "search"' "${flyout_catcher}" \
    || fail "flyout catcher is not limited to start/search"
grep -q 'color: LM.Environment.glass ? "#990b0f14" : "#77000000"' "${overlay}" \
    || fail "dashboard scrim was removed"
grep -q 'LM.LuminStartMenu' "${flyout}" \
    || fail "launcher does not host the Start menu"
start_menu="${glass_dir}/LuminStartMenu.qml"
start_context_menu="${glass_dir}/LuminStartContextMenu.qml"
app_model="${glass_dir}/LuminAppModel.qml"
grep -q 'model: LM.LuminAppModel.apps' "${start_menu}" \
    || fail "Start menu does not render installed applications"
grep -q 'LM.LuminAppModel.launch(modelData)' "${start_menu}" \
    || fail "Start menu app tiles do not launch desktop entries"
grep -q 'columns: 8' "${start_menu}" \
    && grep -q '(appGrid.width - appGrid.spacing \* 7) / 8' "${start_menu}" \
    && grep -q 'size: 18' "${start_menu}" \
    || fail "Start menu does not use eight compact apps per row"
! grep -q -E 'Gallery|Weather|Package Store|Notes|"Account"|"Documents"|"Pictures"' \
    "${start_menu}" "${glass_dir}/LuminSearch.qml" "${glass_dir}/LuminDashboard.qml" \
    || fail "a fake app name is still hard-coded in a launcher view"
grep -q 'text: "Pinned apps"' "${start_menu}" \
    && grep -q 'text: "All apps"' "${start_menu}" \
    && grep -q 'text: "Recommended"' "${start_menu}" \
    || fail "Start menu has no Windows-style Pinned and Recommended sections"
grep -q 'model: LM.LuminRecentModel.files' "${start_menu}" \
    && grep -q 'LM.LuminRecentModel.launch(modelData.path)' "${start_menu}" \
    && grep -q '"No recent files yet"' "${start_menu}" \
    || fail "Recommended section does not use real recent files"
for mouse in appMouse nativeMouse powerMouse recentMouse; do
    grep -q "hovered: ${mouse}.containsMouse" "${start_menu}" \
        || fail "Start icon backplate for ${mouse} is not hover-only"
done
grep -q 'LM.LuminHoverBackplate' "${start_menu}" \
    || fail "Start menu does not use the shared hover backplate"
! grep -q -E 'color: LM.Environment.glass \? "#24ffffff" : "#eceff3"|color: LM.Environment.glass \? "#14ffffff" : "#eceff3"' \
    "${start_menu}" \
    || fail "Start menu still draws permanent icon backplates"
grep -q 'LM.LuminStartContextMenu' "${start_menu}" \
    && grep -q 'acceptedButtons: Qt.LeftButton | Qt.RightButton' "${start_menu}" \
    && grep -q 'contextMenu.show(point.x, point.y, modelData)' "${start_menu}" \
    || fail "Start apps do not open a context menu on right-click"
grep -q 'label: "Open"' "${start_context_menu}" \
    && grep -q 'label: LM.LuminDockPins.isPinned(target) ? "Unpin from dock" : "Pin to dock"' \
        "${start_context_menu}" \
    && grep -q 'LM.LuminDockPins.toggle(target)' "${start_context_menu}" \
    && grep -q 'label: "Open With…"' "${start_context_menu}" \
    && grep -q '"Copy command"' "${start_context_menu}" \
    || fail "Start context menu lacks real app actions or pin to dock"

# Native LuminOS apps share one launch mechanism. Start shows them on the
# bottom-left; the matching window base restores its surface in either mode.
native_apps="${glass_dir}/LuminNativeApps.qml"
grep -q 'pragma Singleton' "${native_apps}" \
    && grep -q 'signal launchRequested' "${native_apps}" \
    && grep -q 'function launch(appId)' "${native_apps}" \
    || fail "native LuminOS apps have no shared launch state"
for app_id in terminal files calculator viewer; do
    grep -Fq "{ id: \"${app_id}\"" "${native_apps}" \
        || fail "native app ${app_id} is missing from the shared registry"
done
grep -q 'model: LM.LuminNativeApps.apps' "${start_menu}" \
    && grep -q 'LM.LuminNativeApps.launch(modelData.id)' "${start_menu}" \
    || fail "Start does not show Lumin app shortcuts on its bottom-left"
for window in GlassLuminTerminalWindow LuminTerminalWindow \
              GlassLuminFilesWindow LuminFilesWindow \
              GlassLuminCalculatorWindow LuminCalculatorWindow \
              GlassLuminViewerWindow LuminViewerWindow; do
    grep -q "appId: \"" "${glass_dir}/${window}.qml" \
        || fail "${window} does not join the native app launch state"
done
# Terminal, Files and Calculator used to be open from boot, so their Start
# icons looked dead. They must wait for the shortcut and then open or raise.
grep -q 'property bool startsClosed' "${glass_dir}/DecoratedWindow.qml" \
    && grep -q 'property bool startsClosed' "${glass_dir}/MovableWindow.qml" \
    || fail "window bases cannot defer their first launch to Start"
for window in GlassLuminTerminalWindow LuminTerminalWindow \
              GlassLuminFilesWindow LuminFilesWindow \
              GlassLuminCalculatorWindow LuminCalculatorWindow; do
    grep -q 'startsClosed: true' "${glass_dir}/${window}.qml" \
        || fail "${window} opens at boot instead of from its Start shortcut"
done
grep -q 'LM.WindowModel.activateNative(root.title)' "${glass_dir}/DecoratedWindow.qml" \
    && grep -q 'root.requestActivate()' "${glass_dir}/DecoratedWindow.qml" \
    && grep -q 'root.requestActivate()' "${glass_dir}/MovableWindow.qml" \
    || fail "native app shortcuts do not open or raise the matching window"
grep -q 'function openBlank' "${glass_dir}/Viewer.qml" \
    || fail "Lumin Viewer has no untitled session for its Start shortcut"
for mode in normal light; do
    mode_shell="${luminos_root}/config/quickshell/luminos-${mode}/shell.qml"
    grep -q 'function launch(app: string)' "${mode_shell}" \
        && grep -q 'LM.Viewer.openBlank()' "${mode_shell}" \
        || fail "${mode} shell does not handle native app launches"
done

# Typing anywhere on Start must hand the first character to Search. The token
# in the shared state keeps that character from being lost during the slide.
grep -q 'pendingSearchToken' "${dock_state}" \
    && grep -q 'function beginSearch' "${dock_state}" \
    || fail "dock state cannot carry a typed search character"
grep -q 'Keys.onPressed' "${flyout}" \
    && grep -q 'LM.LuminDockState.beginSearch(event.text)' "${flyout}" \
    || fail "Start does not switch to Search when typing"
grep -q 'appliedSearchToken' "${glass_dir}/LuminSearch.qml" \
    && grep -q 'LM.LuminDockState.consumeSearchText()' "${glass_dir}/LuminSearch.qml" \
    && grep -q 'input.cursorPosition = input.text.length' "${glass_dir}/LuminSearch.qml" \
    || fail "Search does not apply the character typed on Start"

# Installed applications must come from real XDG desktop entries, not a
# hand-maintained model. Verify the scanner, the QML model and every view that
# presents or launches applications.
app_scan="${luminos_root}/bin/luminos-app-scan"
app_icon="${glass_dir}/AppIcon.qml"

# Bundled LuminOS artwork is the default. The registry keeps every icon and
# wallpaper replaceable from one place for the future Settings app.
icon_dir="${luminos_root}/config/quickshell/icons"
wallpaper_dir="${luminos_root}/config/quickshell/wallpapers"
for icon in luminoslogo luminsearch lumindashboard luminterminal \
            lumincalculator luminfiles luminviewer luminsettings luminstore; do
    [[ -f "${icon_dir}/${icon}.png" ]] || fail "missing bundled icon ${icon}.png"
done
for wallpaper in luminwallpaper_dark luminwallpaper_light; do
    [[ -f "${wallpaper_dir}/${wallpaper}.jpg" ]] \
        || fail "missing bundled wallpaper ${wallpaper}.jpg"
done
[[ ! -e "${wallpaper_dir}/default.jpg" ]] \
    || fail "old default wallpaper is still shipped"
icon_registry="${glass_dir}/LuminIcons.qml"
grep -q 'start: "luminoslogo.png"' "${icon_registry}" \
    || fail "luminoslogo.png is not the Start icon"
grep -q 'function setIcon(' "${icon_registry}" \
    && grep -q 'function setWallpaper(' "${icon_registry}" \
    || fail "icon registry has no settings overrides"
grep -q 'LM.LuminIcon' "${glass_dir}/LuminDock.qml" \
    || fail "dock does not use the bundled default icons"
grep -q 'LM.LuminIcons.wallpaper()' "${glass_dir}/WallpaperWindow.qml" \
    || fail "wallpaper does not use the bundled default artwork"
grep -q 'config/quickshell/icons' "${luminos_root}/install.sh" \
    && grep -q 'config/quickshell/wallpapers' "${luminos_root}/install.sh" \
    || fail "installer does not ship bundled artwork"
grep -q 'SPDX-License-Identifier: GPL-2.0-only' \
    "${luminos_root}/config/quickshell/ASSETS.md" \
    || fail "bundled artwork has no license notice"

# The bundled logos must be square canvases. A wide source canvas with padded
# transparency made every dock icon render tiny inside its backplate.
for icon_file in "${luminos_root}"/config/quickshell/icons/*.png; do
    read -r icon_width icon_height <<<"$(file -b "${icon_file}" \
        | sed -n 's/.* \([0-9][0-9]*\) x \([0-9][0-9]*\),.*/\1 \2/p')"
    [[ "${icon_width}" == "${icon_height}" ]] \
        || fail "bundled icon $(basename -- "${icon_file}") is not square: ${icon_width}x${icon_height}"
done
grep -q 'Image.PreserveAspectCrop' "${glass_dir}/LuminIcon.qml" \
    && grep -q 'Image.PreserveAspectCrop' "${glass_dir}/AppIcon.qml" \
    || fail "app icons do not crop their source canvas to the icon box"

# LuminOS app titlebars use the bundled artwork in both modes. Light Mode
# draws the icon inside its own title strip; Normal Mode uses a native KWin
# frame that resolves the icon from the app title.
decoration="${luminos_root}/config/kwin/decorations/luminos/contents/ui/main.qml"
grep -q 'luminAppIcon' "${decoration}" \
    && grep -q 'file:///etc/xdg/quickshell/icons/' "${decoration}" \
    && grep -q 'width: 26' "${decoration}" \
    && grep -q 'sourceSize: Qt.size(26, 26)' "${decoration}" \
    || fail "KWin decoration cannot resolve bundled app icons at titlebar size"
for icon in luminterminal luminfiles lumincalculator luminviewer; do
    grep -q "${icon}.png" "${decoration}" \
        || fail "KWin decoration has no mapping for ${icon}.png"
done
grep -q 'config/quickshell/icons' "${luminos_root}/install.sh" \
    || fail "installer does not ship the shared titlebar icon directory"
for pair in LuminTerminalContent:terminal LuminFilesContent:files \
            LuminCalculatorContent:calculator LuminViewerContent:viewer; do
    content="${pair%%:*}"
    icon_name="${pair##*:}"
    grep -q 'LM.LuminIcon' "${glass_dir}/${content}.qml" \
        && grep -Fq "name: \"${icon_name}\"" "${glass_dir}/${content}.qml" \
        && grep -A12 -F 'id: titleIcon' "${glass_dir}/${content}.qml" | grep -q 'size: 26' \
        || fail "${content} titlebar has no 26 px bundled icon"
done

grep -q 'XDG_DATA_DIRS' "${app_scan}" \
    || fail "app scanner ignores XDG application directories"
grep -q 'NoDisplay' "${app_scan}" \
    && grep -q 'TryExec' "${app_scan}" \
    || fail "app scanner does not honour desktop-entry visibility"
grep -q 'desktopFile' "${app_scan}" \
    || fail "app scanner does not retain the desktop entry path"
grep -q 'execDetached' "${app_model}" \
    && grep -q '"gio", "launch"' "${app_model}" \
    || fail "LuminAppModel does not launch desktop entries with gio"
grep -q 'LM.LuminAppScanner {}' \
    "${luminos_root}/config/quickshell/luminos-normal/shell.qml" \
    && grep -q 'LM.LuminAppScanner {}' \
    "${luminos_root}/config/quickshell/luminos-light/shell.qml" \
    || fail "shells do not scan installed applications"
recent_model="${glass_dir}/LuminRecentModel.qml"
recent_scanner="${glass_dir}/LuminRecentScanner.qml"
grep -q 'pragma Singleton' "${recent_model}" \
    && grep -q 'function addLine(line)' "${recent_model}" \
    && grep -q 'function finish()' "${recent_model}" \
    && grep -q 'LM.Viewer.open(path, target)' "${recent_model}" \
    && grep -q '"/usr/bin/xdg-open", path' "${recent_model}" \
    || fail "Recommended has no real-file model and xdg-open fallback"
grep -q 'recently-used.xbel' "${recent_scanner}" \
    && grep -q 'LM.LuminRecentModel.addLine' "${recent_scanner}" \
    && grep -q 'LM.LuminRecentModel.finish()' "${recent_scanner}" \
    || fail "Recommended does not read the real XDG recent-file list"
grep -q 'LM.LuminRecentScanner {}' \
    "${luminos_root}/config/quickshell/luminos-normal/shell.qml" \
    && grep -q 'LM.LuminRecentScanner {}' \
    "${luminos_root}/config/quickshell/luminos-light/shell.qml" \
    || fail "shells do not scan real recent files"
grep -q 'LM.LuminIcons.appIcon' "${app_icon}" \
    && grep -q 'LM.LuminIcons.path' "${app_icon}" \
    || fail "app icons do not prefer bundled LuminOS artwork"
grep -q 'Quickshell.iconPath' "${app_icon}" \
    || fail "installed app icons do not use the system icon theme"
grep -q 'desktopId: modelData.id' "${start_menu}" \
    && grep -q 'desktopId: modelData.id' "${glass_dir}/LuminSearch.qml" \
    && grep -q 'desktopId: modelData.id' "${glass_dir}/LuminDashboard.qml" \
    || fail "launcher views do not pass desktop IDs for native app icons"
grep -q 'LM.LuminAppModel.apps.filter' "${glass_dir}/LuminSearch.qml" \
    && grep -q 'LM.LuminAppModel.apps.filter' "${glass_dir}/LuminDashboard.qml" \
    && grep -q 'LM.LuminAppModel.launch(modelData)' "${glass_dir}/LuminSearch.qml" \
    && grep -q 'LM.LuminAppModel.launch(modelData)' "${glass_dir}/LuminDashboard.qml" \
    || fail "Search and Dashboard do not use installed applications"
! grep -R -q -E 'LuminDockApps\.(pinnedApps|dashboardApps|recentSearches)' \
    "${luminos_root}/config/quickshell" \
    || fail "placeholder app model references remain"
grep -q 'luminos-app-scan' "${luminos_root}/install.sh" \
    || fail "installer does not ship the application scanner"
grep -q '^glib2$' "${luminos_root}/../profiles/luminos/packages.x86_64" \
    || fail "ISO does not include gio for launching desktop entries"

app_scan_root="$(mktemp -d)"
mkdir -p "${app_scan_root}/user/applications" "${app_scan_root}/system/applications"
cat >"${app_scan_root}/user/applications/sample.desktop" <<'DESKTOP'
[Desktop Entry]
Type=Application
Name=Sample User App
GenericName=Sample Tool
Comment=A local desktop entry
Icon=utilities-terminal
Exec=/bin/true
DESKTOP
cat >"${app_scan_root}/user/applications/hidden.desktop" <<'DESKTOP'
[Desktop Entry]
Type=Application
Name=Hidden App
Exec=/bin/true
NoDisplay=true
DESKTOP
cat >"${app_scan_root}/system/applications/sample.desktop" <<'DESKTOP'
[Desktop Entry]
Type=Application
Name=System Copy
Exec=/bin/false
DESKTOP
cat >"${app_scan_root}/system/applications/other.desktop" <<'DESKTOP'
[Desktop Entry]
Type=Application
Name=Other App
Exec=/bin/false
DESKTOP
cat >"${app_scan_root}/system/applications/missing.desktop" <<'DESKTOP'
[Desktop Entry]
Type=Application
Name=Missing App
Exec=/bin/false
TryExec=definitely-not-installed-luminos-test
DESKTOP

app_scan_output="$(
    env LANG=C XDG_CURRENT_DESKTOP=LuminOS \
        XDG_DATA_HOME="${app_scan_root}/user" \
        XDG_DATA_DIRS="${app_scan_root}/system" \
        "${app_scan}"
)"
[[ "$(wc -l <<<"${app_scan_output}")" -eq 2 ]] \
    || fail "app scanner did not filter and deduplicate desktop entries: ${app_scan_output}"
grep -Fq '"name":"Sample User App"' <<<"${app_scan_output}" \
    && grep -Fq "${app_scan_root}/user/applications/sample.desktop" <<<"${app_scan_output}" \
    || fail "user desktop entry did not override the system entry"
grep -Fq '"name":"Other App"' <<<"${app_scan_output}" \
    || fail "visible system application was not discovered"
! grep -q -E 'Hidden App|System Copy|Missing App' <<<"${app_scan_output}" \
    || fail "app scanner returned a hidden, duplicate or unavailable application"

# Emit every desktop entry twice so the shared model must deduplicate it before
# any view can render the same app multiple times.
cat >"${app_scan_root}/duplicate-scan.sh" <<SCAN
#!/usr/bin/env bash
output="\$("${app_scan}")"
printf '%s\n%s\n' "\${output}" "\${output}"
SCAN
chmod +x "${app_scan_root}/duplicate-scan.sh"

app_state_dir="$(mktemp -d)"
ln -s "${glass_dir}" "${app_state_dir}/common"
cat >"${app_state_dir}/shell.qml" <<'QML'
import QtQuick
import qs.common as LM

Item {
    LM.LuminAppScanner {}

    Timer {
        interval: 1500
        running: true
        onTriggered: {
            const first = LM.LuminAppModel.apps.length
                ? LM.LuminAppModel.apps[0].name : "none";
            console.log("[APPS] ready=" + LM.LuminAppModel.ready
                + " count=" + LM.LuminAppModel.apps.length
                + " first=" + first);
            Qt.quit();
        }
    }
}
QML
app_state_output="$(
    timeout 10 env NO_COLOR=1 QT_QPA_PLATFORM=offscreen \
        LANG=C XDG_CURRENT_DESKTOP=LuminOS \
        XDG_DATA_HOME="${app_scan_root}/user" \
        XDG_DATA_DIRS="${app_scan_root}/system" \
        LUMINOS_APP_SCAN="${app_scan_root}/duplicate-scan.sh" \
        qs -p "${app_state_dir}/shell.qml" -vv 2>&1 || true
)"
rm -rf "${app_state_dir}" "${app_scan_root}"
grep -Fq '[APPS] ready=true count=2 first=Other App' <<<"${app_state_output}" \
    || fail "QML application model did not load real desktop entries: ${app_state_output}"

# Recommended must parse the real XDG bookmark format, not a hard-coded list.
recent_root="$(mktemp -d)"
mkdir -p "${recent_root}/user"
cat >"${recent_root}/user/recently-used.xbel" <<'XBEL'
<?xml version="1.0" encoding="UTF-8"?>
<xbel version="1.0">
  <bookmark href="file:///tmp/opencode/first%20note.txt" visited="2026-11-20T10:00:00Z"><info/></bookmark>
  <bookmark href="file:///tmp/opencode/second.jpg" visited="2026-11-21T10:00:00Z"><info/></bookmark>
</xbel>
XBEL
recent_state_dir="$(mktemp -d)"
ln -s "${glass_dir}" "${recent_state_dir}/common"
cat >"${recent_state_dir}/shell.qml" <<'QML'
import QtQuick
import QtQml
import qs.common as LM

Item {
    LM.LuminRecentScanner {}

    Timer {
        interval: 1000
        running: true
        onTriggered: {
            const first = LM.LuminRecentModel.files.length
                ? LM.LuminRecentModel.files[0]
                : { name: "none", path: "none" };
            console.log("[RECENT] ready=" + LM.LuminRecentModel.ready
                + " count=" + LM.LuminRecentModel.files.length
                + " first=" + first.name + " path=" + first.path);
            Qt.quit();
        }
    }
}
QML
recent_state_output="$(
    timeout 10 env NO_COLOR=1 QT_QPA_PLATFORM=offscreen \
        XDG_DATA_HOME="${recent_root}/user" \
        HOME="${recent_root}" \
        qs -p "${recent_state_dir}/shell.qml" -vv 2>&1 || true
)"
rm -rf "${recent_state_dir}" "${recent_root}"
grep -Fq '[RECENT] ready=true count=2 first=second.jpg path=/tmp/opencode/second.jpg' \
    <<<"${recent_state_output}" \
    || fail "QML recent model did not parse real bookmarks: ${recent_state_output}"

# Start's Pin to dock action must append both installed and native apps, then
# remove them again without disturbing the shared dock state.
pins_root="$(mktemp -d)"
pins_state_dir="$(mktemp -d)"
ln -s "${glass_dir}" "${pins_state_dir}/common"
cat >"${pins_state_dir}/shell.qml" <<'QML'
import QtQuick
import qs.common as LM

Item {
    LM.LuminDockPinsStore {}

    Timer {
        interval: 800
        running: true
        onTriggered: {
            const app = {
                id: "sample.desktop",
                name: "Sample App",
                icon: "utilities-terminal",
                desktopFile: "/tmp/opencode/sample.desktop",
                exec: "sample %U"
            };
            const nativeApp = { id: "terminal", name: "Lumin Terminal", icon: "terminal" };
            LM.LuminDockPins.pin(app);
            LM.LuminDockPins.pin(nativeApp);
            const stored = LM.LuminDockPins.serialize().indexOf("native:terminal") >= 0;
            console.log("[PINS] count=" + LM.LuminDockPins.entries.length
                + " first=" + LM.LuminDockPins.entries[0].id
                + " second=" + LM.LuminDockPins.entries[1].id
                + " stored=" + stored);
            LM.LuminDockPins.unpin(app);
            LM.LuminDockPins.unpin(nativeApp);
            console.log("[PINS] removed=" + LM.LuminDockPins.entries.length);
            Qt.quit();
        }
    }
}
QML
pins_state_output="$(
    timeout 10 env NO_COLOR=1 QT_QPA_PLATFORM=offscreen \
        XDG_CONFIG_HOME="${pins_root}/config" \
        HOME="${pins_root}" \
        qs -p "${pins_state_dir}/shell.qml" -vv 2>&1 || true
)"
rm -rf "${pins_state_dir}" "${pins_root}"
grep -Fq '[PINS] count=2 first=sample.desktop second=native:terminal stored=true' \
    <<<"${pins_state_output}" \
    || fail "QML dock pins did not append real apps: ${pins_state_output}"
grep -Fq '[PINS] removed=0' <<<"${pins_state_output}" \
    || fail "QML dock pins did not unpin real apps: ${pins_state_output}"

grep -q 'kind: "power"' "${start_menu}" \
    && grep -q 'right: parent.right' "${start_menu}" \
    || fail "Start menu power controls are not in the bottom-right corner"
grep -q 'LM.LuminSearch' "${flyout}" \
    || fail "launcher does not host Search"
grep -q 'active: root.launcherOpen && root.shownMenu === "search"' "${flyout}" \
    || fail "launcher does not hand focus to the active page"
grep -q 'property bool active' "${glass_dir}/LuminSearch.qml" \
    && grep -q 'focus: root.active' "${glass_dir}/LuminSearch.qml" \
    || fail "Search can steal focus while inactive"
[[ "$(grep -c 'Repeater {' "${glass_dir}/LuminSearch.qml")" -eq 1 ]] \
    && grep -q 'model: root.results' "${glass_dir}/LuminSearch.qml" \
    || fail "Search renders installed apps through more than one result list"
! grep -q 'Best match' "${glass_dir}/LuminSearch.qml" \
    || fail "Search still has a duplicate top-match section"
grep -q 'size: 16' "${glass_dir}/LuminSearch.qml" \
    || fail "Search result icons were not made smaller"
grep -q 'LM.LuminHoverBackplate' "${glass_dir}/LuminSearch.qml" \
    || fail "Search results have no shared hover backplate"
grep -q 'sequence: "Escape"' "${flyout}" \
    || fail "launcher cannot be closed with Escape"
grep -q 'BackgroundEffect.blurRegion' \
    "${glass_dir}/GlassLuminLauncherWindow.qml" \
    || fail "Normal Mode launcher has no backdrop blur"
grep -q 'LM.GlassLuminLauncherWindow' \
    "${luminos_root}/config/quickshell/luminos-normal/shell.qml" \
    || fail "Normal Mode does not start the glass launcher"
grep -q 'LM.LuminLauncherWindow' \
    "${luminos_root}/config/quickshell/luminos-light/shell.qml" \
    || fail "Light Mode does not start the flat launcher"
for old in LuminFlyoutWindow LuminStartMenuWindow LuminSearchWindow \
           GlassLuminStartMenuWindow GlassLuminSearchWindow; do
    [[ ! -e "${glass_dir}/${old}.qml" ]] \
        || fail "obsolete launcher window ${old} still exists"
done
grep -q 'startWidth: 680' "${flyout}" \
    || fail "Start menu width was unexpectedly changed"
grep -q 'startHeight: 600' "${flyout}" \
    || fail "Start menu height was unexpectedly changed"
grep -q 'searchWidth: 620' "${flyout}" \
    || fail "Search menu should be smaller than Start menu"
grep -q 'searchHeight: 520' "${flyout}" \
    || fail "Search menu should be shorter than Start menu"
grep -q 'LM.LuminDashboard' "${glass_dir}/LuminDashboardWindow.qml" \
    || fail "Lumin Dashboard has no shared view"
grep -q 'BackgroundEffect.blurRegion' \
    "${glass_dir}/GlassLuminDashboardWindow.qml" \
    || fail "Normal Mode Dashboard has no backdrop blur"
grep -q 'LM.GlassLuminDashboardWindow' \
    "${luminos_root}/config/quickshell/luminos-normal/shell.qml" \
    || fail "Normal Mode does not start Lumin Dashboard"
grep -q 'LM.LuminDashboardWindow' \
    "${luminos_root}/config/quickshell/luminos-light/shell.qml" \
    || fail "Light Mode does not start Lumin Dashboard"
grep -q 'LuminOverlayWindow' "${glass_dir}/LuminDashboardWindow.qml" \
    || fail "Lumin Dashboard must keep its scrim"
grep -q 'panelFullscreen: true' "${glass_dir}/LuminDashboardWindow.qml" \
    || fail "Lumin Dashboard is no longer full-screen"
grep -q 'property bool panelFullscreen' "${overlay}" \
    || fail "overlay windows cannot go full-screen"
grep -q 'x: root.panelFullscreen ? 0' "${overlay}" \
    || fail "full-screen dashboard panel is not pinned to the screen origin"
grep -q 'LM.GlassLuminDockWindow' \
    "${luminos_root}/config/quickshell/luminos-normal/shell.qml" \
    || fail "Normal Mode does not start the glass dock"
grep -q 'LM.LuminDockWindow' \
    "${luminos_root}/config/quickshell/luminos-light/shell.qml" \
    || fail "Light Mode does not start the flat dock"
# The overlay scrim is full-screen, so the dock must be created last to stay
# above it. Otherwise switching from one overlay to another closes the menu.
for mode in normal light; do
    if [[ "${mode}" == "normal" ]]; then
        dock_type="GlassLuminDockWindow"
    else
        dock_type="LuminDockWindow"
    fi
    shell_file="${luminos_root}/config/quickshell/luminos-${mode}/shell.qml"
    dock_line="$(grep -n -F "LM.${dock_type} {}" "${shell_file}" | tail -1 | cut -d: -f1)"
    start_line="$(grep -n -F "LM.$( [[ "${mode}" == "normal" ]] && printf Glass )LuminLauncherWindow {}" "${shell_file}" | tail -1 | cut -d: -f1)"
    catcher_line="$(grep -n -F "LM.LuminFlyoutCatcherWindow {}" "${shell_file}" | tail -1 | cut -d: -f1)"
    [[ -n "${dock_line}" && -n "${start_line}" && "${dock_line}" -gt "${start_line}" ]] \
        || fail "${mode} dock is below the overlay scrim"
    [[ -n "${catcher_line}" && -n "${start_line}" && "${catcher_line}" -lt "${start_line}" ]] \
        || fail "${mode} start menu is not above the outside-click catcher"
done
grep -q 'TextInput' "${glass_dir}/LuminSearch.qml" \
    || fail "Lumin Search has no text input"
grep -q 'Grid' "${glass_dir}/LuminDashboard.qml" \
    || fail "Lumin Dashboard is not a grid"
grep -q 'TextInput' "${glass_dir}/LuminDashboard.qml" \
    || fail "Lumin Dashboard has no app search bar"
grep -q 'text: modelData.name' "${glass_dir}/LuminDashboard.qml" \
    || fail "Lumin Dashboard tiles have no installed app names"
! grep -q 'modelData.detail' "${glass_dir}/LuminDashboard.qml" \
    || fail "Lumin Dashboard tiles still show secondary details"
grep -q 'bottomMargin: LM.LuminDockSettings.edge === "bottom"' \
    "${glass_dir}/LuminDashboard.qml" \
    || fail "full-screen dashboard does not reserve space for the dock"
grep -q 'IpcHandler' "${luminos_root}/config/quickshell/luminos-normal/shell.qml" \
    || fail "Normal Mode has no IPC handler for dock shortcuts"
grep -q 'IpcHandler' "${luminos_root}/config/quickshell/luminos-light/shell.qml" \
    || fail "Light Mode has no IPC handler for dock shortcuts"
grep -q 'target: "dock"' "${luminos_root}/config/quickshell/luminos-normal/shell.qml" \
    || fail "Normal Mode dock IPC target missing"
grep -q 'class MetaTapSpy' "${luminos_root}/kwin/luminos-bottom-corners/plugin.cpp" \
    || fail "KWin plugin has no Meta-only input spy"
grep -q 'emitShortcut("start")' "${luminos_root}/kwin/luminos-bottom-corners/plugin.cpp" \
    || fail "KWin Meta tap does not report the start menu"
grep -q 'Qt::Key_S' "${luminos_root}/kwin/luminos-bottom-corners/plugin.cpp" \
    || fail "KWin Meta spy does not handle Super+S"
grep -q 'emitShortcut("search")' "${luminos_root}/kwin/luminos-bottom-corners/plugin.cpp" \
    || fail "KWin Super+S does not report search"
grep -q 'Qt::Key_D' "${luminos_root}/kwin/luminos-bottom-corners/plugin.cpp" \
    || fail "KWin Meta spy does not handle Super+D"
grep -q 'emitShortcut("dashboard")' "${luminos_root}/kwin/luminos-bottom-corners/plugin.cpp" \
    || fail "KWin Super+D does not report the dashboard"
grep -q 'installInputEventSpy' "${luminos_root}/kwin/luminos-bottom-corners/plugin.cpp" \
    || fail "KWin Meta tap spy is not installed"
! grep -q 'registerShortcut' "${luminos_root}/config/kwin/luminos-window-bridge.js" \
    || fail "KWin bridge must not duplicate the native shortcut handling"
grep -q 'OFKEY ' "${glass_dir}/LuminShortcutWatcher.qml" \
    || fail "shortcut watcher does not handle KWin shortcut events"
grep -q 'LuminShortcutWatcher {}' "${luminos_root}/config/quickshell/luminos-normal/shell.qml" \
    || fail "Normal Mode does not run the shortcut watcher"
grep -q 'bindsym --release Super_L' "${luminos_root}/config/sway/config" \
    || fail "sway config missing Super start shortcut"
grep -q 'bindsym $mod+s' "${luminos_root}/config/sway/config" \
    || fail "sway config missing Super+S search shortcut"
grep -q 'bindsym $mod+d' "${luminos_root}/config/sway/config" \
    || fail "sway config missing Super+D dashboard shortcut"
! grep -R -i -q 'openflow\|of_android\|qs.common as OF' \
    "${luminos_root}/config/quickshell" \
    || fail "old OpenFlow naming leaked into the LuminOS shell"

dock_state_dir="$(mktemp -d)"
ln -s "${glass_dir}" "${dock_state_dir}/common"
cat >"${dock_state_dir}/shell.qml" <<'QML'
import QtQuick
import qs.common as LM

Item {
    LM.LuminSearch {
        id: searchView
        width: 300
        height: 300
        active: false
    }

    Component.onCompleted: {
        console.log("[DOCK] initial=" + LM.LuminDockState.menu);
        LM.LuminDockState.toggle("start");
        console.log("[DOCK] toggle-start=" + LM.LuminDockState.menu);
        LM.LuminDockState.toggle("start");
        console.log("[DOCK] toggle-start-again=" + LM.LuminDockState.menu);
        LM.LuminDockState.open("search");
        console.log("[DOCK] open-search=" + LM.LuminDockState.menu);
        LM.LuminDockState.close();
        console.log("[DOCK] close=" + LM.LuminDockState.menu);
        console.log("[DOCK] edge=" + LM.LuminDockSettings.edge
            + " height=" + LM.LuminDockSettings.height);

        console.log("[NATIVE] launched=" + LM.LuminNativeApps.launch("terminal")
            + " last=" + LM.LuminNativeApps.lastLaunch
            + " count=" + LM.LuminNativeApps.launchCount);
        console.log("[NATIVE] rejected=" + LM.LuminNativeApps.launch("fake-app"));

        LM.LuminDockState.beginSearch("term");
        console.log("[SEARCH] pending=" + LM.LuminDockState.pendingSearchText
            + " menu=" + LM.LuminDockState.menu);
        searchView.active = true;
        searchView.takeFocus();
        console.log("[SEARCH] query=" + searchView.query
            + " pending-after=" + LM.LuminDockState.pendingSearchText);
        Qt.quit();
    }
}
QML
dock_state_output="$(
    timeout 10 env NO_COLOR=1 QT_QPA_PLATFORM=offscreen \
        qs -p "${dock_state_dir}/shell.qml" -vv 2>&1 || true
)"
rm -rf "${dock_state_dir}"
for expected in \
    '[DOCK] initial=none' \
    '[DOCK] toggle-start=start' \
    '[DOCK] toggle-start-again=none' \
    '[DOCK] open-search=search' \
    '[DOCK] close=none' \
    '[DOCK] edge=bottom height=68' \
    '[NATIVE] launched=true last=terminal count=1' \
    '[NATIVE] rejected=false' \
    '[SEARCH] pending=term menu=search' \
    '[SEARCH] query=term pending-after='; do
    grep -Fq "${expected}" <<<"${dock_state_output}" \
        || fail "shared state mismatch (${expected}): ${dock_state_output}"
done

if command -v qmllint >/dev/null 2>&1; then
    qmllint "${luminos_root}"/config/quickshell/common/*.qml \
            "${luminos_root}"/config/quickshell/luminos-*/shell.qml \
        || fail "qmllint rejected the QML sources"
fi

for mode in normal light; do
    output="$(
        timeout 5 env -u WAYLAND_DISPLAY QT_QPA_PLATFORM=offscreen \
            LUMINOS_MODE="${mode}" LUMINOS_DISABLE_WINDOW_BRIDGE=1 qs -vv -n -p \
            "${luminos_root}/config/quickshell/luminos-${mode}/shell.qml" 2>&1 || true
    )"

    if grep -q 'Configuration Loaded' <<<"${output}"; then
        grep -q "\[LuminOS\] shell ready — mode=${mode}" <<<"${output}" \
            || fail "${mode} shell did not report readiness: ${output}"
        continue
    fi

    if grep -q 'No PanelWindow backend loaded' <<<"${output}"; then
        for module in WallpaperWindow MovableWindow DecoratedWindow ResizeHandle \
                      HelloCardWindow GlassHelloCardWindow HelloCardContent \
                      WindowModel WindowControls ForeignTitleBar \
                      LuminTerminalWindow LuminTerminalContent \
                      GlassLuminTerminalWindow \
                      LuminCalculatorWindow LuminCalculatorContent \
                      GlassLuminCalculatorWindow \
                      LuminFilesWindow LuminFilesContent \
                      GlassLuminFilesWindow FilesSideLink FilesSidebarSection \
                      FilesPinnedSection FilesContextMenu FilesContextAction \
                      LuminHoverBackplate \
                      LuminContextMenuWindow \
                      FileIcons FileIcon LuminDockSettings LuminDockState \
                      LuminDockApps LuminDockPins LuminDockPinsStore \
                      LuminNativeApps LuminAppModel LuminAppScanner \
                      LuminRecentModel LuminRecentScanner \
                       LuminIcons LuminIcon \
                      AppIcon DockIcon DockTooltip LuminDock \
                      LuminDockWindow GlassLuminDockWindow LuminLauncherWindow \
                      GlassLuminLauncherWindow \
                      LuminFlyoutCatcherWindow LuminOverlayWindow \
                      LuminStartMenu LuminStartContextMenu LuminSearch LuminDashboard \
                      LuminDashboardWindow GlassLuminDashboardWindow; do
            grep -q "Scanning qml file .*${module}.qml" <<<"${output}" \
                || fail "${mode} did not discover ${module}: ${output}"
        done
        # No other load errors are acceptable.
        unexpected="$(
            grep -E ' ERROR|Required property modelData was not initialized' <<<"${output}" \
                | grep -v -E 'Failed to load configuration|Type LM\.[A-Za-z]+ unavailable|No PanelWindow backend loaded' \
                || true
        )"
        [[ -z "${unexpected}" ]] || fail "${mode} had extra errors: ${unexpected}"
        continue
    fi

    fail "${mode} configuration did not load: ${output}"
done

printf 'luminos-shell: both modes validated offscreen\n'
