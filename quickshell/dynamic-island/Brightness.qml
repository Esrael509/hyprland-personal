pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Brillo vía brightnessctl. Se consulta cada segundo para detectar cambios
// hechos desde fuera (teclas de brillo) y mostrar el OSD.
Singleton {
    id: root

    property real value: 0.5
    property bool available: false
    property real _pending: -1
    property bool _init: false

    signal changedExternally()

    function set(v) {
        root.value = Math.max(0.01, Math.min(1, v))
        root._pending = root.value
        if (!flush.running) flush.start()
    }

    Timer {
        id: flush
        interval: 60
        onTriggered: {
            if (root._pending >= 0) {
                Quickshell.execDetached(["brightnessctl", "-c", "backlight", "-q", "set",
                    Math.max(1, Math.round(root._pending * 100)) + "%"])
                root._pending = -1
            }
        }
    }

    Process {
        id: reader
        command: ["brightnessctl", "-c", "backlight", "-m"]
        stdout: StdioCollector {
            onStreamFinished: {
                // formato: dispositivo,clase,actual,porcentaje%,max
                const p = text.trim().split(",")
                if (p.length < 5) return
                root.available = true
                if (root._pending >= 0 || flush.running) return
                const v = parseInt(p[3]) / 100
                if (root._init && Math.abs(v - root.value) > 0.005) root.changedExternally()
                root.value = v
                root._init = true
            }
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!reader.running) reader.running = true
    }
}
