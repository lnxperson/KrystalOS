// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// LuminOS-owned icon. Defaults come from LuminIcons; the vector glyph in
// DockIcon remains only as a fallback when an icon has no bundled artwork.
import QtQuick
import qs.common as LM

Item {
    id: root

    property string name: "start"
    property string desktopId: ""
    property real size: 24
    property color iconColor: LM.Palette.foreground

    readonly property string source: {
        const fromDesktop = root.desktopId ? LM.LuminIcons.appIcon(root.desktopId) : "";
        return fromDesktop || LM.LuminIcons.path(root.name);
    }

    readonly property string fallbackKind: {
        switch (root.name) {
        case "luminos":
            return "start";
        case "settings":
        case "store":
            return "application";
        default:
            return root.name;
        }
    }

    width: size
    height: size

    Image {
        id: image
        anchors.fill: parent
        source: root.source
        asynchronous: true
        fillMode: Image.PreserveAspectCrop
        smooth: true
        visible: root.source !== "" && status !== Image.Error
    }

    LM.DockIcon {
        anchors.fill: parent
        kind: root.fallbackKind
        iconColor: root.iconColor
        visible: !image.visible
    }
}
