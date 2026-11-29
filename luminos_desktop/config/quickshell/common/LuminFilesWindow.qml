// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Lumin Files: LuminOS's native file explorer. Like Lumin Terminal it is a
// Quickshell-owned MovableWindow, so it shares the same drag, maximize and
// minimize behaviour and can be blurred across its whole surface in Normal
// Mode. Directory entries come from find(1) and files are launched through
// xdg-open(1); no foreign file manager is involved.
import Quickshell
import Quickshell.Io
import QtQuick
import QtQml
import qs.common as LM

LM.MovableWindow {
    id: root

    // Variants assigns modelData after constructing the delegate.
    property var modelData
    screen: modelData

    // GlassLuminFilesWindow blurs this whole item, not just a title strip.
    readonly property alias surfaceItem: surface

    readonly property string homePath: String(Quickshell.env("HOME") || "/")

    // Left sidebar contents. Pinned folders are always present; drives are
    // discovered from the usual removable-media mount points below.
    readonly property var pinnedPaths: [
        { name: "Home", path: root.homePath, icon: "⌂" },
        { name: "Desktop", path: root.homePath + "/Desktop", icon: "▣" },
        { name: "Documents", path: root.homePath + "/Documents", icon: "▤" },
        { name: "Downloads", path: root.homePath + "/Downloads", icon: "↓" },
        { name: "Pictures", path: root.homePath + "/Pictures", icon: "▧" },
        { name: "Music", path: root.homePath + "/Music", icon: "♫" },
        { name: "Videos", path: root.homePath + "/Videos", icon: "▶" }
    ]
    property var drives: [
        { name: "Root", path: "/", icon: "◉" }
    ]

    property string currentPath: homePath
    property var entries: []
    property int selectedIndex: -1
    property string errorText: ""

    function normalizePath(value) {
        let path = String(value || "").trim();
        if (!path) return root.homePath;
        if (path === "~" || path.startsWith("~/")) {
            path = root.homePath + path.slice(1);
        } else if (!path.startsWith("/")) {
            path = root.homePath + "/" + path;
        }
        path = path.replace(/\/+/g, "/").replace(/\/+$/, "");
        return path || "/";
    }

    function joinPath(base, name) {
        return base === "/" ? "/" + name : base + "/" + name;
    }

    function parentPath(path) {
        if (path === "/") return "/";
        const trimmed = path.replace(/\/+$/, "");
        const parent = trimmed.replace(/\/[^/]*$/, "");
        return parent || "/";
    }

    function formatSize(bytes) {
        if (!isFinite(bytes) || bytes <= 0) return "";
        const units = ["B", "K", "M", "G", "T"];
        let value = bytes;
        let unit = 0;
        while (value >= 1024 && unit < units.length - 1) {
            value /= 1024;
            unit++;
        }
        return (unit === 0 ? String(Math.round(value)) : value.toFixed(1))
            + units[unit];
    }

    function buildDriveCommand() {
        return [
            "/usr/bin/find", "/media", "/mnt",
            "/run/media/" + String(Quickshell.env("USER") || ""),
            "-mindepth", "1", "-maxdepth", "1", "-printf", "%p\n"
        ];
    }

    function buildListingCommand(path) {
        return [
            "/usr/bin/find",
            path,
            "-mindepth", "1",
            "-maxdepth", "1",
            "-printf", "%y\t%s\t%f\n"
        ];
    }

    function parseDrives(raw) {
        const items = [{ name: "Root", path: "/", icon: "◉" }];
        const seen = { "/": true };
        for (const line of String(raw || "").split("\n")) {
            const path = line.trim();
            if (!path.startsWith("/") || seen[path]) continue;
            seen[path] = true;
            const name = path.replace(/\/+$/, "").split("/").pop();
            items.push({ name: name || path, path: path, icon: "▣" });
        }
        root.drives = items.slice(0, 12);
    }

    // Reparse the whole collector on each chunk: find's output is small for a
    // single directory and StdioCollector already keeps the complete buffer.
    function parseListing(raw) {
        const items = [];
        const lines = String(raw || "").split("\n");
        for (const line of lines) {
            if (!line) continue;
            const fields = line.split("\t");
            if (fields.length < 3) continue;
            const name = fields.slice(2).join("\t");
            if (!name) continue;
            items.push({
                name: name,
                isDir: fields[0] === "d",
                size: Number(fields[1]) || 0,
                path: joinPath(root.currentPath, name)
            });
        }

        items.sort((a, b) => {
            if (a.isDir !== b.isDir) return a.isDir ? -1 : 1;
            const left = a.name.toLowerCase();
            const right = b.name.toLowerCase();
            return left < right ? -1 : left > right ? 1 : 0;
        });

        root.entries = items.slice(0, 5000);
        if (root.selectedIndex >= root.entries.length) root.selectedIndex = -1;
    }

    function openPath(value) {
        const next = normalizePath(value);
        root.currentPath = next;
        root.selectedIndex = -1;
        root.errorText = "";
        if (pathInput) pathInput.text = next;
        listing.exec(buildListingCommand(next));
        if (keySink) keySink.forceActiveFocus();
    }

    function refresh() {
        openPath(root.currentPath);
        driveScan.exec(buildDriveCommand());
    }

    function launch(path) {
        opener.exec(["/usr/bin/xdg-open", path]);
    }

    function activate(index) {
        if (index < 0 || index >= root.entries.length) return;
        root.selectedIndex = index;
        const entry = root.entries[index];
        if (entry.isDir) root.openPath(entry.path);
        else root.launch(entry.path);
    }

    function moveSelection(delta) {
        if (!root.entries.length) {
            root.selectedIndex = -1;
            return;
        }
        const current = root.selectedIndex < 0
            ? (delta > 0 ? -1 : 0)
            : root.selectedIndex;
        root.selectedIndex = Math.max(
            0, Math.min(root.entries.length - 1, current + delta)
        );
    }

    Component.onCompleted: {
        console.log("[LuminOS] file explorer created");
        root.openPath(root.currentPath);
        driveScan.exec(buildDriveCommand());
        keySink.forceActiveFocus();
    }

    Component.onDestruction: {
        listing.running = false;
        opener.running = false;
        driveScan.running = false;
    }

    onClosedChanged: {
        if (!root.closed) return;
        listing.running = false;
        opener.running = false;
        driveScan.running = false;
        console.log("[LuminOS] file explorer closed");
    }

    Process {
        id: listing
        command: root.buildListingCommand(root.currentPath)
        environment: ({ "LC_ALL": "C" })

        stdout: StdioCollector {
            waitForEnd: false
            onDataChanged: root.parseListing(this.text)
        }
        stderr: StdioCollector {
            waitForEnd: false
            onDataChanged: {
                const message = String(this.text || "").trim();
                root.errorText = message ? message.split("\n")[0] : "";
            }
        }
    }

    Process {
        id: opener
        environment: ({ "XDG_CURRENT_DESKTOP": "LuminOS" })

        stdout: StdioCollector { waitForEnd: false }
        stderr: StdioCollector { waitForEnd: false }
        onExited: function(exitCode) {
            if (exitCode !== 0) {
                console.log("[LuminOS] file explorer failed to open an item");
            }
        }
    }

    // Removable drives show up under these standard mount roots. find(1)
    // reports missing roots on stderr, which is intentionally ignored.
    Process {
        id: driveScan
        command: root.buildDriveCommand()
        environment: ({ "LC_ALL": "C" })

        stdout: StdioCollector {
            waitForEnd: false
            onDataChanged: root.parseDrives(this.text)
        }
        stderr: StdioCollector { waitForEnd: false }
    }

    exclusionMode: ExclusionMode.Ignore
    surfaceFormat.opaque: false
    color: "transparent"
    focusable: true

    freeX: LM.Metrics.spaceLg * 3
    freeY: LM.Metrics.spaceLg * 13
    freeWidth: 720
    freeHeight: 460
    collapsedHeight: LM.Metrics.barHeight
    minimumWidth: 560
    minimumHeight: 260

    Item {
        id: surface
        anchors.fill: parent
        transformOrigin: Item.Center
        scale: root.windowScale
        opacity: root.windowOpacity

        // The glass region uses the same rounding as the visible frame.
        property int radius: root.maximized ? 0 : LM.Metrics.radius

        Rectangle {
            id: frame
            anchors.fill: parent
            radius: surface.radius
            color: LM.Environment.glass ? LM.Palette.glassTint : LM.Palette.surface
            border {
                width: 1
                color: LM.Palette.border
            }
        }

        Item {
            id: titleStrip
            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
            }
            height: LM.Metrics.barHeight
        }

        Text {
            anchors {
                left: parent.left
                leftMargin: LM.Metrics.spaceMd
                verticalCenter: titleStrip.verticalCenter
            }
            text: "Lumin Files"
            color: LM.Palette.foreground
            font {
                pixelSize: 13
                bold: true
            }
        }

        WindowControls {
            anchors {
                right: parent.right
                rightMargin: LM.Metrics.spaceSm
                verticalCenter: titleStrip.verticalCenter
            }
            maximized: root.maximized
            foreground: LM.Palette.foreground

            onCloseRequested: root.closed = true
            onMinimizeRequested: {
                root.toggleMinimize();
                if (!root.collapsed) keySink.forceActiveFocus();
            }
            onMaximizeRequested: {
                root.toggleMaximize();
                keySink.forceActiveFocus();
            }
        }

        Item {
            id: toolbar
            anchors {
                left: parent.left
                right: parent.right
                top: titleStrip.bottom
            }
            height: LM.Metrics.barHeight
            visible: !root.collapsed

            Row {
                anchors {
                    fill: parent
                    leftMargin: LM.Metrics.spaceSm
                    rightMargin: LM.Metrics.spaceSm
                    topMargin: LM.Metrics.spaceXs
                    bottomMargin: LM.Metrics.spaceXs
                }
                spacing: LM.Metrics.spaceXs

                Rectangle {
                    width: 32
                    height: 32
                    radius: 6
                    color: upMouse.containsMouse
                        ? LM.Palette.controlHover : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "↑"
                        color: LM.Palette.foreground
                        font.pixelSize: 16
                    }

                    MouseArea {
                        id: upMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: root.openPath(root.parentPath(root.currentPath))
                    }
                }

                Rectangle {
                    width: 32
                    height: 32
                    radius: 6
                    color: homeMouse.containsMouse
                        ? LM.Palette.controlHover : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "⌂"
                        color: LM.Palette.foreground
                        font.pixelSize: 16
                    }

                    MouseArea {
                        id: homeMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: root.openPath(root.homePath)
                    }
                }

                Rectangle {
                    width: 32
                    height: 32
                    radius: 6
                    color: refreshMouse.containsMouse
                        ? LM.Palette.controlHover : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "↻"
                        color: LM.Palette.foreground
                        font.pixelSize: 16
                    }

                    MouseArea {
                        id: refreshMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: root.refresh()
                    }
                }

                Rectangle {
                    width: Math.max(120, toolbar.width - 132)
                    height: 32
                    radius: 6
                    color: LM.Environment.glass ? "#14ffffff" : "#f0f1f3"
                    border {
                        width: 1
                        color: LM.Palette.border
                    }

                    TextInput {
                        id: pathInput
                        anchors {
                            fill: parent
                            leftMargin: LM.Metrics.spaceSm
                            rightMargin: LM.Metrics.spaceSm
                        }
                        verticalAlignment: TextInput.AlignVCenter
                        text: root.currentPath
                        color: LM.Palette.foreground
                        font.pixelSize: 12
                        onActiveFocusChanged: {
                            if (activeFocus) selectAll();
                        }
                        onAccepted: {
                            root.openPath(this.text);
                            keySink.forceActiveFocus();
                        }
                    }
                }
            }
        }

        Item {
            id: body
            anchors {
                fill: parent
                topMargin: LM.Metrics.barHeight * 2
                bottomMargin: LM.Metrics.spaceMd
                leftMargin: LM.Metrics.spaceMd
                rightMargin: LM.Metrics.spaceMd
            }
            visible: !root.collapsed

            Item {
                id: sidebar
                anchors {
                    top: parent.top
                    bottom: parent.bottom
                    left: parent.left
                }
                width: 168

                LM.FilesSidebarSection {
                    id: pinnedSection
                    heading: "Pinned"
                    items: root.pinnedPaths
                    explorer: root
                    anchors {
                        top: parent.top
                        left: parent.left
                        right: parent.right
                    }
                }

                LM.FilesSidebarSection {
                    heading: "Drives"
                    items: root.drives
                    explorer: root
                    anchors {
                        top: pinnedSection.bottom
                        topMargin: LM.Metrics.spaceSm
                        left: parent.left
                        right: parent.right
                    }
                }
            }

            Flickable {
                id: listingFlick
                anchors {
                    fill: parent
                    leftMargin: 180
                }
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                contentWidth: width
                contentHeight: Math.max(height, entriesColumn.implicitHeight)

                Column {
                    id: entriesColumn
                    width: listingFlick.width

                    Repeater {
                        model: root.entries

                        delegate: Item {
                            width: entriesColumn.width
                            height: 34

                            Rectangle {
                                anchors.fill: parent
                                radius: 6
                                color: index === root.selectedIndex
                                    ? LM.Palette.controlHover : "transparent"
                            }

                            Text {
                                anchors {
                                    left: parent.left
                                    leftMargin: LM.Metrics.spaceSm
                                    verticalCenter: parent.verticalCenter
                                }
                                width: 20
                                text: modelData.isDir ? "▸" : "•"
                                color: LM.Palette.foreground
                                opacity: 0.8
                                font.pixelSize: 12
                            }

                            Text {
                                anchors {
                                    left: parent.left
                                    leftMargin: LM.Metrics.spaceMd + 12
                                    verticalCenter: parent.verticalCenter
                                }
                                width: Math.max(100, parent.width - 190)
                                text: modelData.name
                                elide: Text.ElideMiddle
                                color: LM.Palette.foreground
                                font.pixelSize: 13
                            }

                            Text {
                                anchors {
                                    right: parent.right
                                    rightMargin: LM.Metrics.spaceSm
                                    verticalCenter: parent.verticalCenter
                                }
                                width: 80
                                horizontalAlignment: Text.AlignRight
                                text: modelData.isDir
                                    ? "" : root.formatSize(modelData.size)
                                color: LM.Palette.foreground
                                opacity: 0.65
                                font.pixelSize: 11
                            }

                            MouseArea {
                                anchors.fill: parent
                                acceptedButtons: Qt.LeftButton
                                onClicked: {
                                    root.selectedIndex = index;
                                    keySink.forceActiveFocus();
                                }
                                onDoubleClicked: root.activate(index)
                            }
                        }
                    }
                }
            }

            Text {
                anchors {
                    left: parent.left
                    leftMargin: LM.Metrics.spaceSm
                    bottom: parent.bottom
                }
                visible: !!root.errorText
                text: root.errorText
                color: LM.Palette.dangerHover
                font.pixelSize: 11
            }
        }

        // Keyboard navigation lives on an invisible item so mouse clicks on
        // rows still work without stealing the compositor drag area.
        Item {
            id: keySink
            anchors.fill: body
            visible: !root.collapsed
            focus: true
            Keys.enabled: true
            Keys.onPressed: event => {
                if (pathInput.activeFocus) return false;
                if (event.key === Qt.Key_Up) {
                    root.moveSelection(-1);
                    event.accepted = true;
                } else if (event.key === Qt.Key_Down) {
                    root.moveSelection(1);
                    event.accepted = true;
                } else if (event.key === Qt.Key_Return
                    || event.key === Qt.Key_Enter) {
                    root.activate(root.selectedIndex);
                    event.accepted = true;
                } else if (event.key === Qt.Key_Backspace) {
                    root.openPath(root.parentPath(root.currentPath));
                    event.accepted = true;
                } else if (event.key === Qt.Key_F5) {
                    root.refresh();
                    event.accepted = true;
                }
                return false;
            }
        }

        Text {
            anchors {
                left: parent.left
                leftMargin: LM.Metrics.spaceMd
                verticalCenter: titleStrip.verticalCenter
            }
            visible: root.collapsed
            text: "Lumin Files — " + root.currentPath
            color: LM.Palette.foreground
            opacity: 0.8
            font.pixelSize: 13
        }
    }
}
