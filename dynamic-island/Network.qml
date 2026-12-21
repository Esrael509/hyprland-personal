pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Wi-Fi vía nmcli (NetworkManager)
Singleton {
    id: root

    property bool enabled: true
    property bool wifiPageOpen: false
    property bool connecting: false
    property string error: ""
    property var networks: []
    property var saved: []

    readonly property var current: networks.find(n => n.active) ?? null
    readonly property string ssid: current ? current.ssid : ""
    readonly property int strength: current ? current.signal : 0

    function isSaved(name) { return saved.indexOf(name) !== -1 }

    function refresh() {
        if (!radio.running) radio.running = true
        if (!list.running) list.running = true
        if (!savedProc.running) savedProc.running = true
    }
    function rescan() {
        Quickshell.execDetached(["nmcli", "dev", "wifi", "rescan"])
        rescanTimer.restart()
    }
    function setEnabled(on) {
        root.enabled = on
        Quickshell.execDetached(["nmcli", "radio", "wifi", on ? "on" : "off"])
        rescanTimer.restart()
    }
    function connect(name, password) {
        root.error = ""
        root.connecting = true
        connProc.command = password
            ? ["nmcli", "dev", "wifi", "connect", name, "password", password]
            : ["nmcli", "dev", "wifi", "connect", name]
        connProc.running = true
    }
    function disconnect(name) {
        Quickshell.execDetached(["nmcli", "connection", "down", "id", name])
        rescanTimer.restart()
    }

    // nmcli -t escapa los ":" como "\:"
    function _split(line) {
        return line.replace(/\\:/g, "\u0001").split(":").map(s => s.replace(/\u0001/g, ":"))
    }

    Timer { id: rescanTimer; interval: 1800; onTriggered: root.refresh() }

    Timer {
        interval: root.wifiPageOpen ? 4000 : 20000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    Process {
        id: radio
        command: ["nmcli", "radio", "wifi"]
        stdout: StdioCollector { onStreamFinished: root.enabled = text.trim() === "enabled" }
    }

    Process {
        id: list
        command: ["nmcli", "-t", "-f", "IN-USE,SSID,SIGNAL,SECURITY", "dev", "wifi", "list", "--rescan", "no"]
        stdout: StdioCollector {
            onStreamFinished: {
                const map = {}
                text.split("\n").forEach(l => {
                    if (!l) return
                    const f = root._split(l)
                    if (!f[1]) return
                    const n = {
                        active: f[0] === "*",
                        ssid: f[1],
                        signal: parseInt(f[2]) || 0,
                        secure: (f[3] || "") !== "" && f[3] !== "--"
                    }
                    const o = map[n.ssid]
                    if (!o || n.active || (!o.active && n.signal > o.signal)) map[n.ssid] = n
                })
                root.networks = Object.values(map).sort((a, b) => (b.active - a.active) || (b.signal - a.signal))
            }
        }
    }

    Process {
        id: savedProc
        command: ["nmcli", "-t", "-f", "NAME,TYPE", "connection", "show"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.saved = text.split("\n").filter(l => l).map(l => root._split(l))
                    .filter(f => f[1] === "802-11-wireless").map(f => f[0])
            }
        }
    }

    Process {
        id: connProc
        stderr: StdioCollector {
            onStreamFinished: root.error = text.trim().split("\n")[0]
        }
        onExited: (code, status) => {
            root.connecting = false
            root.refresh()
        }
    }
}
