pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// KDE Connect vía kdeconnect-cli + D-Bus (scripts/kdeconnect.sh)
Singleton {
    id: root

    property var devices: []

    function refresh() {
        if (!proc.running) proc.running = true
    }
    function run(id, args) {
        Quickshell.execDetached(["kdeconnect-cli", "-d", id].concat(args))
    }
    function ping(id) { run(id, ["--ping"]) }
    function ring(id) { run(id, ["--ring"]) }
    function sendClipboard(id) { run(id, ["--send-clipboard"]) }

    Process {
        id: proc
        command: ["bash", Quickshell.shellPath("scripts/kdeconnect.sh")]
        stdout: StdioCollector {
            onStreamFinished: {
                root.devices = text.trim().split("\n").filter(l => l.length).map(l => {
                    const f = l.split("|")
                    return { id: f[0], name: f[1], battery: parseInt(f[2]), charging: f[3] === "true" }
                })
            }
        }
    }
}
