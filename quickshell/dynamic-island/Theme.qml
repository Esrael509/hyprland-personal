pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Colores tomados de pywal (~/.cache/wal/colors.json) y recargados en vivo.
Singleton {
    id: root

    property color bg: "#0d0d12"
    property color fg: "#e8e8f0"
    property color primary: "#8ab4f8"
    property color secondary: "#c58af9"
    property color tertiary: "#81c995"
    property color danger: "#f28b82"
    property string wallpaper: ""

    readonly property color surface: Qt.tint(bg, Qt.rgba(fg.r, fg.g, fg.b, 0.07))
    readonly property color surfaceHi: Qt.tint(bg, Qt.rgba(fg.r, fg.g, fg.b, 0.15))
    readonly property color muted: Qt.rgba(fg.r, fg.g, fg.b, 0.55)
    readonly property color outline: Qt.rgba(primary.r, primary.g, primary.b, 0.35)

    function apply(txt) {
        try {
            const j = JSON.parse(txt)
            const c = j.colors
            root.bg = j.special.background
            root.fg = j.special.foreground
            root.primary = c.color4
            root.secondary = c.color5
            root.tertiary = c.color6
            root.danger = c.color1
            root.wallpaper = j.wallpaper ?? ""
        } catch (e) {
            console.warn("Theme: no pude leer colors.json:", e)
        }
    }

    FileView {
        path: Config.home + "/.cache/wal/colors.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.apply(text())
    }
}
