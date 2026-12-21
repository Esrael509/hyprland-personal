import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

ShellRoot {
    PanelWindow {
        id: win

        screen: Quickshell.screens.find(s => s.name === Config.monitor) ?? Quickshell.screens[0]

        anchors.bottom: true
        implicitWidth: 700
        implicitHeight: 560
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore

        WlrLayershell.namespace: "dynamic-island"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: island.page !== "" ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

        // Solo la isla (y su zona de activación) reciben el ratón; el resto es transparente
        mask: Region {
            item: island.body
            Region { item: island.trigger }
        }

        Island {
            id: island
            anchors.fill: parent
        }

        // Cierra al hacer clic fuera de la isla
        HyprlandFocusGrab {
            windows: [win]
            active: island.page !== ""
            onCleared: island.close()
        }
    }

    // Control desde atajos de Hyprland:
    //   qs -c dynamic-island ipc call island toggle volume
    IpcHandler {
        target: "island"

        function toggle(page: string): void { island.toggle(page) }
        function open(page: string): void { island.open(page) }
        function close(): void { island.close() }
        function playpause(): void { if (Media.active) Media.active.togglePlaying() }
        function next(): void { if (Media.active) Media.active.next() }
        function previous(): void { if (Media.active) Media.active.previous() }
    }
}
