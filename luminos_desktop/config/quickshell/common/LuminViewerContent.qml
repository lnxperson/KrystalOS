// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Lumin Viewer's shared surface. One component covers text editing, image
// preview and audio/video playback; both window bases use it unchanged.
import Quickshell.Io
import QtQuick
import QtMultimedia
import qs.common as LM

Item {
    id: content

    property var window: null
    property string filePath: ""
    property string kind: "text"

    property bool dirty: false
    property bool loadingText: true
    property real imageZoom: 1
    property string errorText: ""
    property string noticeText: ""
    property string convertedImage: ""
    property string conversionPath: ""

    readonly property alias viewerItem: surface
    readonly property alias surfaceItem: surface
    readonly property alias editor: textEditor
    readonly property alias mediaPlayer: player

    function baseName(path) {
        const trimmed = String(path || "").replace(/\/+$/, "");
        return trimmed.split("/").pop() || trimmed || "Untitled";
    }

    function fileUrl(path) {
        const value = String(path || "");
        if (!value) return "";
        if (value.startsWith("file://")) return value;
        return Qt.resolvedUrl(value);
    }

    function directImageExt() {
        const ext = LM.Viewer.extension(content.filePath);
        return [
            "png", "jpg", "jpeg", "jfif", "gif", "svg", "svgz", "bmp",
            "ico", "cur", "pbm", "pgm", "ppm", "xbm", "xpm"
        ].indexOf(ext) >= 0;
    }

    function imageSource() {
        if (content.convertedImage) return content.convertedImage;
        return content.directImageExt() ? content.fileUrl(content.filePath) : "";
    }

    // Qt's image plugins are small on the ISO. Fall back to ffmpeg for formats
    // it cannot decode directly (WebP, AVIF, HEIC, and any missing plugin).
    function convertImage() {
        if (content.kind !== "image" || content.conversionPath) return;
        const stamp = Date.now() + "-" + Math.floor(Math.random() * 1000000);
        content.conversionPath = "/tmp/luminos-viewer-" + stamp + ".png";
        content.errorText = "";
        imageConverter.exec([
            "/usr/bin/ffmpeg", "-loglevel", "error", "-y",
            "-i", content.filePath, "-frames:v", "1", content.conversionPath
        ]);
    }

    function formatTime(ms) {
        const seconds = Math.max(0, Math.floor(Number(ms || 0) / 1000));
        const minutes = Math.floor(seconds / 60);
        const rest = seconds % 60;
        return minutes + ":" + (rest < 10 ? "0" : "") + rest;
    }

    function save() {
        if (content.kind !== "text") return;
        content.errorText = "";
        content.noticeText = "Saving…";
        textFile.setText(textEditor.text);
    }

    function zoomBy(delta) {
        if (content.kind !== "image") return;
        content.imageZoom = Math.max(0.25, Math.min(8, content.imageZoom + delta));
    }

    function togglePlayback() {
        if (content.kind !== "video" && content.kind !== "audio") return;
        if (player.playbackState === MediaPlayer.PlayingState) player.pause();
        else player.play();
    }

    function seekBy(delta) {
        if (!player.seekable || player.duration <= 0) return;
        const next = Math.max(0, Math.min(player.duration, player.position + delta));
        player.seek(next);
    }

    function seekRatio(ratio) {
        if (!player.seekable || player.duration <= 0) return;
        const value = Math.max(0, Math.min(1, ratio));
        player.seek(Math.round(player.duration * value));
    }

    FileView {
        id: textFile
        path: content.kind === "text" ? content.filePath : ""
        atomicWrites: true

        onLoaded: {
            textEditor.text = textFile.text();
            content.loadingText = false;
            content.dirty = false;
            content.errorText = "";
        }
        onLoadFailed: {
            content.loadingText = false;
            content.errorText = "Could not open this text file";
        }
        onSaved: {
            content.dirty = false;
            content.noticeText = "Saved " + content.baseName(content.filePath);
            noticeTimer.restart();
        }
        onSaveFailed: {
            content.noticeText = "";
            content.errorText = "Could not save this file";
        }
    }

    Timer {
        id: noticeTimer
        interval: 3000
        onTriggered: content.noticeText = ""
    }

    Process {
        id: imageConverter
        stdout: StdioCollector { waitForEnd: false }
        stderr: StdioCollector {
            waitForEnd: false
            onDataChanged: {
                const message = String(this.text || "").trim();
                if (message) content.errorText = message.split("\n")[0];
            }
        }
        onExited: function(exitCode) {
            if (exitCode === 0) {
                content.convertedImage = "file://" + content.conversionPath;
                return;
            }
            content.conversionPath = "";
            if (!content.errorText) {
                content.errorText = "Could not display this image";
            }
        }
    }

    Process {
        id: imageCleanup
        stdout: StdioCollector { waitForEnd: false }
        stderr: StdioCollector { waitForEnd: false }
    }

    Item {
        id: surface
        anchors.fill: parent
        transformOrigin: Item.Center
        scale: window.windowScale
        opacity: window.windowOpacity

        // The glass region uses the same rounding as the visible frame.
        property int radius: window.nativeDecorations ? 0
            : (window.maximized ? 0 : LM.Metrics.radius)

        Rectangle {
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
            visible: !window.nativeDecorations
            anchors {
                left: parent.left
                leftMargin: LM.Metrics.spaceMd
                right: windowControls.left
                rightMargin: LM.Metrics.spaceSm
                verticalCenter: titleStrip.verticalCenter
            }
            text: "Lumin Viewer — " + content.baseName(content.filePath)
            elide: Text.ElideMiddle
            color: LM.Palette.foreground
            font {
                pixelSize: 13
                bold: true
            }
        }

        WindowControls {
            id: windowControls
            visible: !window.nativeDecorations
            anchors {
                right: parent.right
                rightMargin: LM.Metrics.spaceSm
                verticalCenter: titleStrip.verticalCenter
            }
            maximized: window.maximized
            foreground: LM.Palette.foreground

            onCloseRequested: window.requestClose()
            onMinimizeRequested: {
                window.toggleMinimize();
                keySink.forceActiveFocus();
            }
            onMaximizeRequested: {
                window.toggleMaximize();
                keySink.forceActiveFocus();
            }
        }

        Item {
            id: toolbar
            anchors {
                left: parent.left
                right: parent.right
                top: window.nativeDecorations ? parent.top : titleStrip.bottom
            }
            height: LM.Metrics.barHeight
            visible: !window.collapsed

            Text {
                anchors {
                    left: parent.left
                    leftMargin: LM.Metrics.spaceMd
                    right: toolbarActions.left
                    rightMargin: LM.Metrics.spaceMd
                    verticalCenter: parent.verticalCenter
                }
                text: LM.Viewer.labelFor(content.kind) + "  ·  "
                    + content.baseName(content.filePath)
                    + (content.dirty ? "  •" : "")
                elide: Text.ElideMiddle
                color: LM.Palette.foreground
                opacity: 0.85
                font.pixelSize: 12
            }

            Row {
                id: toolbarActions
                anchors {
                    right: parent.right
                    rightMargin: LM.Metrics.spaceSm
                    verticalCenter: parent.verticalCenter
                }
                spacing: LM.Metrics.spaceXs

                Rectangle {
                    visible: content.kind === "text"
                    width: 64
                    height: 28
                    radius: 6
                    color: saveMouse.containsMouse
                        ? LM.Palette.controlHover : LM.Palette.pillTint
                    border {
                        width: 1
                        color: LM.Palette.pillBorder
                    }

                    Text {
                        anchors.centerIn: parent
                        text: "Save"
                        color: LM.Palette.foreground
                        font.pixelSize: 12
                    }

                    MouseArea {
                        id: saveMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: content.save()
                    }
                }

                Rectangle {
                    visible: content.kind === "image"
                    width: 28
                    height: 28
                    radius: 6
                    color: zoomOutMouse.containsMouse
                        ? LM.Palette.controlHover : LM.Palette.pillTint

                    Text {
                        anchors.centerIn: parent
                        text: "−"
                        color: LM.Palette.foreground
                        font.pixelSize: 15
                    }

                    MouseArea {
                        id: zoomOutMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: content.zoomBy(-0.25)
                    }
                }

                Rectangle {
                    visible: content.kind === "image"
                    width: 44
                    height: 28
                    radius: 6
                    color: fitMouse.containsMouse
                        ? LM.Palette.controlHover : LM.Palette.pillTint

                    Text {
                        anchors.centerIn: parent
                        text: Math.round(content.imageZoom * 100) + "%"
                        color: LM.Palette.foreground
                        font.pixelSize: 11
                    }

                    MouseArea {
                        id: fitMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: content.imageZoom = 1
                    }
                }

                Rectangle {
                    visible: content.kind === "image"
                    width: 28
                    height: 28
                    radius: 6
                    color: zoomInMouse.containsMouse
                        ? LM.Palette.controlHover : LM.Palette.pillTint

                    Text {
                        anchors.centerIn: parent
                        text: "+"
                        color: LM.Palette.foreground
                        font.pixelSize: 15
                    }

                    MouseArea {
                        id: zoomInMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: content.zoomBy(0.25)
                    }
                }
            }
        }

        Rectangle {
            id: body
            anchors {
                left: parent.left
                right: parent.right
                top: toolbar.bottom
                bottom: mediaBar.visible ? mediaBar.top : parent.bottom
                leftMargin: LM.Metrics.spaceMd
                rightMargin: LM.Metrics.spaceMd
                topMargin: LM.Metrics.spaceXs
                bottomMargin: mediaBar.visible
                    ? LM.Metrics.spaceXs : LM.Metrics.spaceMd
            }
            visible: !window.collapsed
            radius: LM.Metrics.radius
            color: LM.Environment.glass ? LM.Palette.pillTint : LM.Palette.surface
            border {
                width: 1
                color: LM.Palette.pillBorder
            }
            clip: true

            // Visuals stay inside this inset, centered viewport so a 100%
            // image or video cannot touch the rounded blur region behind it.
            Item {
                id: viewport
                anchors {
                    fill: parent
                    margins: LM.Metrics.spaceMd
                }
                visible: content.kind === "image" || content.kind === "video"
                clip: true
            }

            Flickable {
                id: editorFlick
                anchors {
                    fill: parent
                    margins: LM.Metrics.spaceSm
                }
                visible: content.kind === "text"

                clip: true
                flickableDirection: Flickable.VerticalFlick
                boundsBehavior: Flickable.StopAtBounds
                contentWidth: width
                contentHeight: Math.max(height, textEditor.implicitHeight)

                TextEdit {
                    id: textEditor
                    width: editorFlick.width
                    font {
                        family: "monospace"
                        pixelSize: 13
                    }
                    wrapMode: TextEdit.Wrap
                    color: LM.Palette.foreground
                    selectByMouse: true
                    selectedTextColor: LM.Palette.surface
                    selectionColor: LM.Palette.accent

                    onTextChanged: {
                        if (!content.loadingText) content.dirty = true;
                    }
                    Keys.onPressed: event => {
                        const control = event.modifiers & Qt.ControlModifier;
                        if (control && event.key === Qt.Key_S) {
                            content.save();
                            event.accepted = true;
                        }
                    }
                }
            }

            Image {
                id: preview
                anchors.centerIn: viewport
                width: viewport.width * content.imageZoom
                height: viewport.height * content.imageZoom
                visible: content.kind === "image"
                source: content.kind === "image" ? content.imageSource() : ""
                fillMode: Image.PreserveAspectFit
                smooth: true
                cache: false

                onStatusChanged: {
                    if (preview.status === Image.Error
                        && !content.convertedImage && !content.conversionPath) {
                        content.convertImage();
                    }
                }
            }

            MouseArea {
                anchors.fill: viewport
                visible: content.kind === "image"
                hoverEnabled: true
                onWheel: function(wheel) {
                    content.zoomBy(wheel.angleDelta.y > 0 ? 0.25 : -0.25);
                    wheel.accepted = true;
                }
            }

            Video {
                id: player
                anchors.fill: viewport
                visible: content.kind === "video"
                source: (content.kind === "video" || content.kind === "audio")
                    ? content.fileUrl(content.filePath) : ""
                fillMode: VideoOutput.PreserveAspectFit
                loops: 1

                onErrorOccurred: function(error, errorString) {
                    content.errorText = "Could not play: " + errorString;
                }
            }

            // Audio keeps the same player alive but replaces the empty video
            // output with a calm, readable card.
            Item {
                visible: content.kind === "audio"
                anchors.centerIn: parent
                width: Math.min(320, parent.width - LM.Metrics.spaceLg * 2)
                height: 180

                Rectangle {
                    anchors.fill: parent
                    radius: LM.Metrics.radius
                    color: LM.Environment.glass ? LM.Palette.pillTint : LM.Palette.surface
                    border {
                        width: 1
                        color: LM.Palette.pillBorder
                    }
                }

                Text {
                    anchors {
                        top: parent.top
                        topMargin: LM.Metrics.spaceMd
                        horizontalCenter: parent.horizontalCenter
                    }
                    text: "♫"
                    color: LM.Palette.accent
                    font.pixelSize: 56
                }

                Text {
                    anchors {
                        left: parent.left
                        right: parent.right
                        bottom: parent.bottom
                        bottomMargin: LM.Metrics.spaceMd
                    }
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideMiddle
                    text: content.baseName(content.filePath)
                    color: LM.Palette.foreground
                    font.pixelSize: 13
                }
            }
        }

        // Clicking anywhere in the content area activates the window in the
        // compositor. Restore QML focus to the editor or media key sink while
        // letting the click continue to the item underneath it.
        MouseArea {
            anchors.fill: body
            z: 3
            visible: !window.collapsed
            propagateComposedEvents: true
            onPressed: function(mouse) {
                if (content.kind === "text") textEditor.forceActiveFocus();
                else keySink.forceActiveFocus();
                mouse.accepted = false;
            }
        }

        Rectangle {
            id: mediaBar
            anchors {
                left: parent.left
                right: parent.right
                bottom: parent.bottom
                leftMargin: LM.Metrics.spaceMd
                rightMargin: LM.Metrics.spaceMd
                bottomMargin: LM.Metrics.spaceMd
            }
            height: 52
            visible: content.kind === "video" || content.kind === "audio"
            radius: LM.Metrics.radius
            color: LM.Environment.glass ? LM.Palette.pillTint : LM.Palette.surface
            border {
                width: 1
                color: LM.Palette.pillBorder
            }

            Row {
                anchors {
                    fill: parent
                    margins: LM.Metrics.spaceSm
                }
                spacing: LM.Metrics.spaceSm

                Rectangle {
                    width: 36
                    height: 36
                    anchors.verticalCenter: parent.verticalCenter
                    radius: 6
                    color: playMouse.containsMouse
                        ? LM.Palette.controlHover : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: player.playbackState === MediaPlayer.PlayingState
                            ? "❚❚" : "▶"
                        color: LM.Palette.foreground
                        font.pixelSize: 14
                    }

                    MouseArea {
                        id: playMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: content.togglePlayback()
                    }
                }

                Rectangle {
                    width: Math.max(80, mediaBar.width - 226)
                    height: 6
                    anchors.verticalCenter: parent.verticalCenter
                    radius: 3
                    color: LM.Palette.controlHover

                    Rectangle {
                        width: player.duration > 0
                            ? parent.width * Math.max(0, Math.min(1,
                                player.position / player.duration)) : 0
                        height: parent.height
                        radius: parent.radius
                        color: LM.Palette.accent
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: function(mouse) {
                            content.seekRatio(mouse.x / parent.width);
                        }
                    }
                }

                Text {
                    width: 92
                    anchors.verticalCenter: parent.verticalCenter
                    horizontalAlignment: Text.AlignRight
                    text: content.formatTime(player.position) + " / "
                        + content.formatTime(player.duration)
                    color: LM.Palette.foreground
                    opacity: 0.75
                    font.pixelSize: 11
                }

                Rectangle {
                    width: 32
                    height: 32
                    anchors.verticalCenter: parent.verticalCenter
                    radius: 6
                    color: muteMouse.containsMouse
                        ? LM.Palette.controlHover : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: player.muted ? "🔇" : "🔊"
                        color: LM.Palette.foreground
                        font.pixelSize: 13
                    }

                    MouseArea {
                        id: muteMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: player.muted = !player.muted
                    }
                }
            }
        }

        Text {
            anchors {
                left: parent.left
                leftMargin: LM.Metrics.spaceMd
                bottom: parent.bottom
                bottomMargin: LM.Metrics.spaceXs
            }
            visible: !!content.errorText && !window.collapsed
            text: content.errorText
            color: LM.Palette.dangerHover
            font.pixelSize: 11
        }

        Text {
            anchors {
                right: parent.right
                rightMargin: LM.Metrics.spaceMd
                bottom: parent.bottom
                bottomMargin: LM.Metrics.spaceXs
            }
            visible: !!content.noticeText && !content.errorText && !window.collapsed
            text: content.noticeText
            color: LM.Palette.foreground
            opacity: 0.7
            font.pixelSize: 11
        }

        Item {
            id: keySink
            anchors.fill: parent
            visible: !window.collapsed
            focus: true
            Keys.enabled: true
            Keys.onPressed: event => {
                const control = event.modifiers & Qt.ControlModifier;
                if (control && event.key === Qt.Key_S) {
                    content.save();
                    event.accepted = true;
                    return true;
                }
                if (event.key === Qt.Key_Space
                    && (content.kind === "video" || content.kind === "audio")) {
                    content.togglePlayback();
                    event.accepted = true;
                    return true;
                }
                if (event.key === Qt.Key_Left && player.seekable) {
                    content.seekBy(-5000);
                    event.accepted = true;
                    return true;
                }
                if (event.key === Qt.Key_Right && player.seekable) {
                    content.seekBy(5000);
                    event.accepted = true;
                    return true;
                }
                if (event.key === Qt.Key_Escape) {
                    window.requestClose();
                    event.accepted = true;
                    return true;
                }
                return false;
            }
        }
    }

    Connections {
        target: window
        function onIsClosedChanged() {
            if (!window.isClosed) return;
            player.stop();
            if (content.conversionPath) {
                imageCleanup.exec(["/usr/bin/rm", "-f", content.conversionPath]);
            }
            console.log("[LuminOS] viewer closed");
        }
    }

    Component.onCompleted: {
        if (content.kind === "image" && !content.directImageExt()) {
            content.convertImage();
        }
        if (content.kind === "text") {
            textEditor.forceActiveFocus();
        } else {
            keySink.forceActiveFocus();
            if (content.kind === "video" || content.kind === "audio") {
                player.play();
            }
        }
    }
}
