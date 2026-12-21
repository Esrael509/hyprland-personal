
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

Singleton {
    id: root

    // Reproductor activo: el que esté sonando, o si no el primero.
    readonly property var active: {
        const list = Mpris.players.values
        return list.find(p => p.isPlaying) ?? list[0] ?? null
    }

    // Metadatos
    readonly property bool playing: active ? active.isPlaying : false
    readonly property string title: active ? (active.trackTitle || "") : ""
    readonly property string artist: active ? (active.trackArtist || "") : ""
    readonly property string art: active ? (active.trackArtUrl || "") : ""
    readonly property string identity: active ? (active.identity || "") : ""

    // Progreso de reproducción (segundos)
    readonly property real position: active ? active.position : 0
    readonly property real duration: active ? active.length : 0

    // Comprueba si el reproductor permite cambiar de posición
    readonly property bool canSeek: active
        ? (active.canSeek && active.positionSupported)
        : false

    // Cambiar posición de reproducción
    function seekTo(seconds) {
        if (!active || !canSeek)
            return

        active.position = Math.max(0, Math.min(seconds, duration))
    }

    // Avanzar o retroceder
    function seekBy(seconds) {
        if (!active || !canSeek)
            return

        seekTo(position + seconds)
    }
}

