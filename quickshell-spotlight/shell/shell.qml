import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

ShellRoot {
    id: shell

    property bool open: false
    property var targetScreen: Quickshell.screens[0]

    function show(text) {
        // Open on the monitor that has focus right now
        const mon = Hyprland.focusedMonitor
        shell.targetScreen = Quickshell.screens.find(s => mon && s.name === mon.name) ?? Quickshell.screens[0]
        ui.reset(text ?? "")
        shell.open = true
    }
    function hide() { shell.open = false }

    PanelWindow {
        id: win

        screen: shell.targetScreen
        visible: shell.open || ui.animating
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        WlrLayershell.namespace: "spotlight"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: shell.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        Spotlight {
            id: ui
            anchors.fill: parent
            open: shell.open
            onCloseRequested: shell.hide()
        }
    }

    Connections {
        target: Search
        function onRan() { shell.hide() }
    }

    // Control from the outside (this is what `qs-spotlight toggle` calls):
    //   qs -p <dir> ipc call spotlight toggle
    IpcHandler {
        target: "spotlight"

        function toggle(): void { if (shell.open) shell.hide(); else shell.show("") }
        function open(): void { shell.show("") }
        function close(): void { shell.hide() }
        function openWith(text: string): void { shell.show(text) }
    }
}
