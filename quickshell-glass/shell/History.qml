pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Launch counts, so the apps you use most rank first.
// Stored in ~/.local/state/quickshell-spotlight/history.json
Singleton {
    id: root

    property var counts: ({})

    function count(id) { return root.counts[id] || 0 }

    function bump(id) {
        const c = Object.assign({}, root.counts)
        c[id] = (c[id] || 0) + 1
        root.counts = c
        file.setText(JSON.stringify(c))
    }

    Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", Config.stateDir])

    FileView {
        id: file
        path: Config.stateDir + "/history.json"
        onLoaded: {
            try { root.counts = JSON.parse(text()) } catch (e) { root.counts = ({}) }
        }
    }
}
