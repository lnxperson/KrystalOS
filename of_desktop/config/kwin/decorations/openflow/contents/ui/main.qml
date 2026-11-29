// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// Native KWin decoration for foreign windows in OpenFlow's normal mode.
// Being part of the window frame means KWin handles dragging, stacking and
// geometry itself: no overlay layershell surfaces that can float above the
// wrong window or vibrate while being moved.
import QtQuick
import QtQuick.Shapes
import org.kde.kirigami 2.20 as Kirigami
import org.kde.kwin.decoration
import org.kde.ksvg

Decoration {
    id: root

    readonly property int barHeight: 36
    readonly property color tint: "#14ffffff"
    readonly property color borderTint: "#2bffffff"
    readonly property color pillTint: "#1fffffff"
    readonly property color pillBorder: "#33ffffff"
    readonly property color foreground: "#e6edf3"
    readonly property color hoverTint: "#29ffffff"
    readonly property color pressedTint: "#3dffffff"
    readonly property color dangerHover: "#a8342e"
    readonly property color dangerPressed: "#d94a42"

    // KWin only resolves a decoration blur region when the theme opts in and
    // exposes a QRegion. FrameSvg's mask() gives us one from the packaged
    // nine-slice SVG, so the glass title bar gets the same backdrop blur as
    // the hello card without a second layershell surface.
    property bool supportsMask: true
    property var decorationMask: null
    property FrameSvg blurMask: FrameSvg {
        id: blurMaskSource
        imagePath: Qt.resolvedUrl("mask.svg").toString()
        // Square top edge, rounded bottom corners.
        enabledBorders: FrameSvg.TopBorder | FrameSvg.LeftBorder | FrameSvg.RightBorder
    }

    function refreshBlurMask() {
        if (root.width <= 0) return;
        blurMaskSource.resizeFrame(Qt.size(root.width, barHeight));
        decorationMask = blurMaskSource.mask();
    }

    Connections {
        target: root
        function onWidthChanged() { root.refreshBlurMask() }
    }
    Connections {
        target: blurMaskSource
        function onStatusChanged() { root.refreshBlurMask() }
    }

    alpha: true
    Component.onCompleted: {
        // setBorders() clears the side and bottom borders while leaving the
        // title border intact. The setLeft/setRight helpers are not exposed
        // to QML, so assigning them directly would silently break the theme.
        borders.setBorders(0);
        borders.setTitle(barHeight);
        // Maximized windows use maximizedBorders instead of borders. Keeping
        // its top border at barHeight is what keeps the title strip inside the
        // frame instead of being clipped away by KWin.
        maximizedBorders.setBorders(0);
        maximizedBorders.setTitle(barHeight);
        extendedBorders.setAllBorders(0);
    }

    // Only the title strip is visible. Side/bottom borders are zero so the
    // window's own rounded corners stay intact.
    Item {
        id: titleRow
        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
        }
        height: barHeight

        // Only the bottom corners curve. The upper half is square so the bar
        // reads as part of the window, not a floating pill.
        Shape {
            id: barShape
            anchors.fill: parent
            antialiasing: true
            ShapePath {
                fillColor: root.tint
                strokeColor: root.borderTint
                strokeWidth: 1
                PathSvg {
                    path: `M 0 0 `
                        + `L ${titleRow.width} 0 `
                        + `L ${titleRow.width} ${titleRow.height - 12} `
                        + `A 12 12 0 0 1 ${titleRow.width - 12} ${titleRow.height} `
                        + `L 12 ${titleRow.height} `
                        + `A 12 12 0 0 1 0 ${titleRow.height - 12} Z`
                }
            }
        }

        // Application icon, immediately followed by the window title.
        Kirigami.Icon {
            id: appIcon
            anchors {
                left: parent.left
                leftMargin: 12
                verticalCenter: parent.verticalCenter
            }
            width: 16
            height: 16
            source: decoration.client.icon
        }

        Text {
            anchors {
                left: appIcon.right
                leftMargin: 8
                right: controls.left
                rightMargin: 8
                verticalCenter: parent.verticalCenter
            }
            text: decoration.client.caption
            color: root.foreground
            opacity: decoration.client.active ? 1 : 0.82
            elide: Text.ElideRight
            font {
                pixelSize: 13
                bold: true
            }
            renderType: Text.NativeRendering
        }

        // Three controls in their own glass pill, ordered minimize, maximize,
        // close. DecorationButton handles the KWin action itself.
        Item {
            id: controls
            anchors {
                right: parent.right
                rightMargin: 8
                verticalCenter: parent.verticalCenter
            }
            // Keep the pill size explicit. Deriving it from its own child
            // would be a binding loop and collapse the control group to zero.
            width: 84
            height: 30

            Rectangle {
                id: pill
                anchors.fill: parent
                radius: 12
                color: root.pillTint
                border.width: 1
                border.color: root.pillBorder
            }

            Row {
                anchors.centerIn: parent
                spacing: 2

                OfButton {
                    buttonType: DecorationOptions.DecorationButtonMinimize
                    glyph: "minimize"
                    foreground: root.foreground
                    hoverTint: root.hoverTint
                    pressedTint: root.pressedTint
                    dangerHover: root.dangerHover
                    dangerPressed: root.dangerPressed
                }
                OfButton {
                    buttonType: DecorationOptions.DecorationButtonMaximizeRestore
                    glyph: "maximize"
                    foreground: root.foreground
                    hoverTint: root.hoverTint
                    pressedTint: root.pressedTint
                    dangerHover: root.dangerHover
                    dangerPressed: root.dangerPressed
                }
                OfButton {
                    buttonType: DecorationOptions.DecorationButtonClose
                    glyph: "close"
                    foreground: root.foreground
                    hoverTint: root.hoverTint
                    pressedTint: root.pressedTint
                    dangerHover: root.dangerHover
                    dangerPressed: root.dangerPressed
                }
            }
        }

        Component.onCompleted: decoration.installTitleItem(titleRow)
    }
}
