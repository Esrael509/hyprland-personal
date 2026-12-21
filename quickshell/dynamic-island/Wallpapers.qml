pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Lista los wallpapers y los aplica con scripts/set-wallpaper.sh
// (que a su vez corre pywal y awww/swww).
Singleton {
    id: root

    property var files: []

    function refresh() {
        if (!lister.running) lister.running = true
    }
    function apply(path) {
        Quickshell.execDetached(["bash", Quickshell.shellPath("scripts/set-wallpaper.sh"), path])
    }
    function random() {
        if (files.length === 0) return
        apply(files[Math.floor(Math.random() * files.length)])
    }

    Process {
        id: lister
        command: ["find", Config.wallpaperDir, "-maxdepth", "2", "-type", "f", "(",
            "-iname", "*.jpg", "-o", "-iname", "*.jpeg", "-o", "-iname", "*.png",
            "-o", "-iname", "*.webp", "-o", "-iname", "*.gif", ")"]
        stdout: StdioCollector {
            onStreamFinished: root.files = text.split("\n").filter(l => l).sort()
        }
    }
}
