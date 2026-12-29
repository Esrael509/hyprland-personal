import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

// Music card: album art (blurred behind the glass too), seek bar and controls.
// Opens as a popup that closes when you click elsewhere, or can be pinned to stay on screen.
PanelWindow {
    id: win

    property bool open: false
    property bool pinned: false
    property var targetScreen: Quickshell.screens[0]

    readonly property var p: Media.active

    signal closeRequested()

    function fmt(s) {
        if (!isFinite(s) || s < 0) s = 0
        const m = Math.floor(s / 60)
        const r = Math.floor(s % 60)
        return m + ":" + (r < 10 ? "0" : "") + r
    }

    screen: targetScreen
    visible: open || panel.animating
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore

    // Full-screen transparent window so the card can sit anywhere (centred, a little low)
    anchors { top: true; bottom: true; left: true; right: true }

    // Only the card receives the mouse; the padding around it is click-through
    mask: Region { item: panel }

    WlrLayershell.namespace: "glass-music"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: win.open && !win.pinned ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    // Popup mode: click anywhere else to close
    HyprlandFocusGrab {
        windows: [win]
        active: win.open && !win.pinned
        onCleared: win.closeRequested()
    }

    Item {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: win.closeRequested()
    }

    // Mpris does not report the position by itself: poll it while playing
    Timer {
        running: win.open && Media.playing
        interval: 1000
        repeat: true
        onTriggered: if (win.p) win.p.positionChanged()
    }

    GlassPanel {
        id: panel

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: Config.musicYOffset
        open: win.open
        contentW: 480
        contentH: 200

        // Blurred album art tinting the glass from behind
        Image {
            id: bgArt
            anchors.fill: parent
            source: Media.art
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            visible: false
            sourceSize: Qt.size(160, 160)
        }
        Item {
            id: bgMask
            anchors.fill: parent
            layer.enabled: true
            visible: false
            Rectangle {
                anchors.fill: parent
                radius: Config.radius
            }
        }
        MultiEffect {
            anchors.fill: parent
            source: bgArt
            blurEnabled: true
            blurMax: 48
            blur: 1.0
            saturation: 0.35
            maskEnabled: true
            maskSource: bgMask
            opacity: 0.42
            visible: bgArt.status === Image.Ready
        }

        // ── Nothing playing ──
        Column {
            anchors.centerIn: parent
            visible: win.p === null
            spacing: 8

            Glyph {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "\uf001"
                font.pixelSize: 30
                color: Theme.muted
            }
            Txt {
                text: "Nothing playing"
                color: Theme.muted
            }
        }

        // ── Player ──
        RoundedImage {
            visible: win.p !== null
            x: 22
            y: 25
            width: 150
            height: 150
            radius: 26
            source: Media.art

            Glyph {
                anchors.centerIn: parent
                visible: Media.art === ""
                text: "\uf001"
                font.pixelSize: 36
                color: Theme.muted
            }
        }

        Item {
            visible: win.p !== null
            x: 194
            y: 22
            width: parent.width - 194 - 22
            height: parent.height - 44

            Txt {
                id: titleText
                width: parent.width
                text: Media.title !== "" ? Media.title : "Unknown title"
                font.pixelSize: 17
                font.bold: true
            }
            Txt {
                y: 26
                width: parent.width
                text: Media.artist
                font.pixelSize: 13
                color: Theme.muted
            }
            Txt {
                y: 48
                width: parent.width
                text: Media.identity
                font.pixelSize: 10
                color: Theme.primary
            }

            SliderBar {
                id: seek
                y: 86
                width: parent.width
                implicitHeight: 8
                height: 8
                value: win.p && win.p.length > 0 ? win.p.position / win.p.length : 0
                onMoved: v => {
                    if (win.p && win.p.canSeek && win.p.length > 0) win.p.position = v * win.p.length
                }
            }
            Txt {
                y: 98
                text: win.p ? win.fmt(win.p.position) : "0:00"
                font.pixelSize: 10
                color: Theme.muted
            }
            Txt {
                y: 98
                anchors.right: parent.right
                text: win.p ? win.fmt(win.p.length) : "0:00"
                font.pixelSize: 10
                color: Theme.muted
            }

            Row {
                y: 120
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 14

                IconButton {
                    icon: "\uf049"
                    onClicked: if (win.p) win.p.previous()
                }
                IconButton {
                    size: 48
                    iconSize: 18
                    active: true
                    icon: Media.playing ? "\uf04c" : "\uf04b"
                    onClicked: if (win.p) win.p.togglePlaying()
                }
                IconButton {
                    icon: "\uf050"
                    onClicked: if (win.p) win.p.next()
                }
                IconButton {
                    visible: Media.count > 1
                    icon: "\uf0ec"
                    onClicked: Media.cycle()
                }
            }
        }
    }
}
