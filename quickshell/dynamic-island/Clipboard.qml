pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Historial del portapapeles vía cliphist.
// Requiere:  wl-paste --watch cliphist store  (ya está en el snippet de Hyprland)
Singleton {
    id: root

    property var items: []

    function refresh() {
        if (!lister.running) lister.running = true
    }
    function copy(item) {
        Quickshell.execDetached(["sh", "-c", "cliphist decode \"$1\" | wl-copy", "sh", item.id])
    }
    function remove(item) {
        Quickshell.execDetached(["sh", "-c", "printf '%s\\n' \"$1\" | cliphist delete", "sh", item.raw])
        refreshTimer.restart()
    }
    function wipe() {
        Quickshell.execDetached(["cliphist", "wipe"])
        root.items = []
    }

    Timer { id: refreshTimer; interval: 250; onTriggered: root.refresh() }

    Process {
        id: lister
        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                const out = []
                text.split("\n").forEach(l => {
                    const i = l.indexOf("\t")
                    if (i < 0) return
                    const t = l.slice(i + 1)
                    out.push({
                        id: l.slice(0, i),
                        text: t,
                        raw: l,
                        image: t.startsWith("[[ binary data")
                    })
                })
                root.items = out.slice(0, 60)
            }
        }
    }
}
