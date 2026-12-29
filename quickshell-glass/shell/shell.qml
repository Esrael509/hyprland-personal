import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// One Quickshell config, three glass widgets:
//   launcher  app grid          qs-glass launcher
//   power     power menu        qs-glass power
//   music     music card        qs-glass music [pin|playpause|next|previous]
ShellRoot {
    id: shell

    // Which overlay is showing: "launcher" | "power" | "music" | ""
    property string active: ""
    // Music card kept on screen without closing
    property bool musicPinned: false
    property var targetScreen: Quickshell.screens[0]

    function focusScreen() {
        const mon = Hyprland.focusedMonitor
        shell.targetScreen = Quickshell.screens.find(s => mon && s.name === mon.name) ?? Quickshell.screens[0]
    }
    function show(which) {
        // A pinned music card stays on the monitor it is already on
        if (!(which === "music" && shell.musicPinned)) shell.focusScreen()
        shell.active = which
    }
    function hide() { shell.active = "" }
    function toggle(which) {
        if (shell.active === which) shell.hide()
        else shell.show(which)
    }

    LauncherWindow {
        open: shell.active === "launcher"
        targetScreen: shell.targetScreen
        onCloseRequested: shell.hide()
    }

    PowerWindow {
        open: shell.active === "power"
        targetScreen: shell.targetScreen
        onCloseRequested: shell.hide()
    }

    MusicWindow {
        open: shell.active === "music" || shell.musicPinned
        pinned: shell.musicPinned
        targetScreen: shell.targetScreen
        onCloseRequested: if (!shell.musicPinned) shell.hide()
    }

    // qs -p <dir> ipc call <target> <function>
    IpcHandler {
        target: "launcher"

        function toggle(): void { shell.toggle("launcher") }
        function open(): void { shell.show("launcher") }
        function close(): void { if (shell.active === "launcher") shell.hide() }
    }

    IpcHandler {
        target: "power"

        function toggle(): void { shell.toggle("power") }
        function open(): void { shell.show("power") }
        function close(): void { if (shell.active === "power") shell.hide() }
    }

    IpcHandler {
        target: "music"

        function toggle(): void {
            if (shell.musicPinned) { shell.musicPinned = false; shell.hide() }
            else shell.toggle("music")
        }
        function open(): void { if (!shell.musicPinned) shell.show("music") }
        function close(): void { shell.musicPinned = false; if (shell.active === "music") shell.hide() }
        function pin(): void {
            if (shell.musicPinned) { shell.musicPinned = false }
            else { shell.focusScreen(); shell.musicPinned = true; if (shell.active === "music") shell.hide() }
        }
        function playpause(): void { if (Media.active) Media.active.togglePlaying() }
        function next(): void { if (Media.active) Media.active.next() }
        function previous(): void { if (Media.active) Media.active.previous() }
    }
}
