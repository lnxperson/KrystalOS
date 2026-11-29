// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Lumin Viewer's session registry and file-type router. Lumin Files asks this
// singleton whether a path is supported, then opens a new viewer window here.
// The shell instantiates the mode-specific window for every row in `sessions`.
pragma Singleton

import Quickshell
import QtQml.Models

Singleton {
    id: root

    readonly property alias sessions: sessionModel

    property int nextId: 0

    ListModel { id: sessionModel }

    function fileName(path) {
        const lower = String(path || "").toLowerCase().replace(/\\/g, "/");
        return lower.split("/").pop() || "";
    }

    function extension(path) {
        const name = root.fileName(path);
        const dot = name.lastIndexOf(".");
        return dot < 0 ? "" : name.slice(dot + 1);
    }

    function inList(value, list) {
        return list.indexOf(String(value || "")) >= 0;
    }

    // Media and text formats Quickshell can display without delegating to an
    // external application. Unknown types still go through xdg-open in Files.
    function kindFor(path) {
        const ext = root.extension(path);

        if (root.inList(ext, [
            "png", "jpg", "jpeg", "gif", "svg", "svgz", "webp", "bmp",
            "ico", "tif", "tiff", "ppm", "pgm", "pbm", "xbm"
        ])) return "image";

        if (root.inList(ext, [
            "mp4", "m4v", "mkv", "webm", "avi", "mov", "ogv", "ogg",
            "mpg", "mpeg", "3gp", "flv", "wmv"
        ])) return "video";

        // ogg can be either a video or an audio stream; QtMultimedia probes
        // the actual content, so either viewer mode works for it.
        if (root.inList(ext, [
            "mp3", "oga", "wav", "m4a", "aac", "opus", "wma", "flac"
        ])) return "audio";

        // Common extensionless text files are safe to open here; arbitrary
        // binaries without an extension are not.
        if (root.inList(root.fileName(path), [
            "makefile", "dockerfile", "justfile", "rakefile", "gemfile",
            "readme", "license", "copying", "authors", "news", "changelog",
            "meson.build", "build", "workspace"
        ])) return "text";

        if (root.inList(ext, [
            "txt", "text", "md", "markdown", "log", "conf", "config",
            "ini", "cfg", "json", "jsonl", "yaml", "yml", "toml", "csv",
            "tsv", "xml", "html", "htm", "css", "scss", "js", "mjs",
            "cjs", "ts", "tsx", "jsx", "qml", "py", "sh", "bash", "zsh",
            "fish", "rb", "pl", "php", "go", "rs", "java", "c", "h",
            "cpp", "hpp", "cc", "cxx", "cs", "swift", "kt", "kts",
            "lua", "sql", "rst", "adoc", "tex", "diff", "patch",
            "gitignore", "env", "properties", "desktop", "service",
            "srt", "vtt", "license", "readme"
        ])) return "text";

        return "";
    }

    function labelFor(kind) {
        switch (kind) {
        case "image": return "Image Viewer";
        case "video": return "Video Player";
        case "audio": return "Audio Player";
        default: return "Text Editor";
        }
    }

    function open(path, screen) {
        const kind = root.kindFor(path);
        if (!kind) return false;
        const target = String(path || "");

        // Opening the same file again reuses the existing session instead of
        // stacking duplicate windows on top of each other.
        for (let i = 0; i < sessionModel.count; i++) {
            if (sessionModel.get(i).path === target) return true;
        }

        const id = ++root.nextId;
        sessionModel.append({
            sessionId: id,
            path: target,
            kind: kind,
            screen: screen || (Quickshell.screens.length
                ? Quickshell.screens[0] : null)
        });
        console.log("[LuminOS] viewer opened " + kind + " " + target);
        return true;
    }

    function close(id) {
        for (let i = 0; i < sessionModel.count; i++) {
            if (sessionModel.get(i).sessionId === id) {
                sessionModel.remove(i);
                return;
            }
        }
    }
}
