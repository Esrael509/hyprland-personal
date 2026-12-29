pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

// Active media player: the one you picked, else the one playing, else the first.
Singleton {
    id: root

    property var manual: null

    readonly property var list: Mpris.players.values
    readonly property int count: list.length

    readonly property var active: {
        const l = root.list
        if (root.manual && l.indexOf(root.manual) !== -1) return root.manual
        return l.find(p => p.isPlaying) ?? l[0] ?? null
    }
    readonly property bool playing: active ? active.isPlaying : false
    readonly property string title: active ? (active.trackTitle || "") : ""
    readonly property string artist: active ? (active.trackArtist || "") : ""
    readonly property string art: active ? (active.trackArtUrl || "") : ""
    readonly property string identity: active ? (active.identity || "") : ""

    // Switch to the next player (browser, Spotify, phone via KDE Connect…)
    function cycle() {
        const l = root.list
        if (l.length < 2) return
        root.manual = l[(l.indexOf(root.active) + 1) % l.length]
    }
}
