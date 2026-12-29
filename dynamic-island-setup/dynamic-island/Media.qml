pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

// Reproductor activo: el que esté sonando, o si no el primero.
Singleton {
    id: root

    readonly property var active: {
        const list = Mpris.players.values
        return list.find(p => p.isPlaying) ?? list[0] ?? null
    }
    readonly property bool playing: active ? active.isPlaying : false
    readonly property string title: active ? (active.trackTitle || "") : ""
    readonly property string artist: active ? (active.trackArtist || "") : ""
    readonly property string art: active ? (active.trackArtUrl || "") : ""
    readonly property string identity: active ? (active.identity || "") : ""
}
