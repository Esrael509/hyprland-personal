import QtQuick
import Quickshell
import Quickshell.Wayland

// Power menu: five big glass tiles. Dangerous actions need a second press.
PanelWindow {
    id: win

    property bool open: false
    property var targetScreen: Quickshell.screens[0]
    property int current: 0
    property string armed: ""

    readonly property var actions: [
        { id: "lock",     label: "Lock",      glyph: "\uf023", key: "l", confirm: false,
          cmd: "command -v hyprlock >/dev/null && hyprlock || loginctl lock-session" },
        { id: "logout",   label: "Log out",   glyph: "\uf08b", key: "o", confirm: true,
          cmd: "loginctl terminate-user \"$USER\"" },
        { id: "sleep",    label: "Sleep",     glyph: "\uf186", key: "s", confirm: false,
          cmd: "systemctl suspend" },
        { id: "reboot",   label: "Restart",   glyph: "\uf021", key: "r", confirm: true,
          cmd: "systemctl reboot" },
        { id: "poweroff", label: "Shut down", glyph: "\uf011", key: "p", confirm: true,
          cmd: "systemctl poweroff" }
    ]

    signal closeRequested()

    screen: targetScreen
    visible: open || panel.animating
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    WlrLayershell.namespace: "glass-power"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: win.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    onOpenChanged: {
        if (!open) return
        win.armed = ""
        win.current = 0
        focusTimer.restart()
    }

    function activate(i) {
        const a = win.actions[i]
        if (a.confirm && win.armed !== a.id) {
            win.armed = a.id
            armTimer.restart()
            return
        }
        win.closeRequested()
        Quickshell.execDetached(["sh", "-c", a.cmd])
    }

    Timer { id: focusTimer; interval: 30; onTriggered: keys.forceActiveFocus() }
    Timer { id: armTimer; interval: 4000; onTriggered: win.armed = "" }

    // Dimmed backdrop; clicking it closes the menu
    Rectangle {
        anchors.fill: parent
        color: "transparent"
        opacity: win.open ? 1 : 0

        Behavior on opacity { NumberAnimation { duration: 220 } }

        MouseArea {
            anchors.fill: parent
            onClicked: win.closeRequested()
        }
    }

    // Keyboard handling lives on a tiny focus item
    Item {
        id: keys
        width: 1
        height: 1
        focus: true

        Keys.onPressed: event => {
            if (event.key === Qt.Key_Right || event.key === Qt.Key_Tab) {
                win.current = (win.current + 1) % win.actions.length; win.armed = ""; event.accepted = true
            } else if (event.key === Qt.Key_Left || event.key === Qt.Key_Backtab) {
                win.current = (win.current + win.actions.length - 1) % win.actions.length; win.armed = ""; event.accepted = true
            } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
                win.activate(win.current); event.accepted = true
            } else if (event.key === Qt.Key_Escape) {
                win.closeRequested(); event.accepted = true
            } else {
                const i = win.actions.findIndex(a => a.key === event.text.toLowerCase())
                if (i >= 0) { win.current = i; win.activate(i); event.accepted = true }
            }
        }
    }

    GlassPanel {
        id: panel

        anchors.centerIn: parent
        open: win.open
        contentW: 664
        contentH: 252

        Txt {
            x: 32
            y: 24
            text: "Power"
            font.pixelSize: 20
            font.bold: true
        }
        Txt {
            anchors.right: parent.right
            anchors.rightMargin: 32
            y: 26
            text: Quickshell.env("USER") || ""
            font.pixelSize: 13
            color: Theme.muted
        }

        Row {
            x: 30
            y: 72
            spacing: 16

            Repeater {
                model: win.actions

                delegate: Rectangle {
                    id: tile

                    required property var modelData
                    required property int index

                    readonly property bool current: win.current === index
                    readonly property bool armed: win.armed === modelData.id

                    width: 108
                    height: 130
                    radius: 26
                    color: armed ? Theme.danger : (current ? Theme.surfaceHi : Theme.surface)
                    border.width: current ? 1 : 0
                    border.color: armed ? Theme.danger : Theme.outline
                    scale: ma.pressed ? 0.96 : (current ? 1.04 : 1)

                    Behavior on color { ColorAnimation { duration: 140 } }
                    Behavior on scale { NumberAnimation { duration: 120 } }

                    Glyph {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 20
                        text: tile.modelData.glyph
                        font.pixelSize: 32
                        color: tile.armed ? Theme.bg : (tile.current ? Theme.primary : Theme.fg)
                    }
                    Txt {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 74
                        width: parent.width - 12
                        text: tile.armed ? "Press again" : tile.modelData.label
                        horizontalAlignment: Text.AlignHCenter
                        font.pixelSize: 13
                        font.bold: tile.current || tile.armed
                        color: tile.armed ? Theme.bg : Theme.fg
                    }
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 102
                        width: 20
                        height: 18
                        radius: 6
                        color: Qt.rgba(Theme.fg.r, Theme.fg.g, Theme.fg.b, tile.armed ? 0.0 : 0.10)

                        Txt {
                            anchors.centerIn: parent
                            text: tile.modelData.key.toUpperCase()
                            font.pixelSize: 10
                            color: tile.armed ? Theme.bg : Theme.muted
                        }
                    }

                    MouseArea {
                        id: ma
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onPositionChanged: if (win.current !== tile.index) { win.current = tile.index; win.armed = "" }
                        onClicked: { win.current = tile.index; win.activate(tile.index) }
                    }
                }
            }
        }

        Txt {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 216
            text: "← →  select      ↵  confirm      esc  close"
            font.pixelSize: 11
            color: Theme.muted
        }
    }
}
