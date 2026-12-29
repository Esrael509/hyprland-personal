pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property real volume: sink && sink.audio ? sink.audio.volume : 0
    readonly property bool muted: sink && sink.audio ? sink.audio.muted : false

    readonly property var sinks: Pipewire.nodes.values.filter(n => n.isSink && !n.isStream && n.audio)
    readonly property var apps: Pipewire.nodes.values.filter(n =>
        n.isStream && n.audio && n.properties && n.properties["media.class"] === "Stream/Output/Audio")

    // Se emite cuando cambia volumen o mute (para mostrar el OSD)
    signal changed()

    function setVolume(v) {
        if (!sink || !sink.audio) return
        sink.audio.muted = false
        sink.audio.volume = Math.max(0, Math.min(1, v))
    }
    function toggleMute() {
        if (sink && sink.audio) sink.audio.muted = !sink.audio.muted
    }
    function nodeName(n) {
        return n.nickname || n.description || n.name
    }
    function appName(n) {
        const p = n.properties || {}
        return p["application.name"] || p["media.name"] || n.name
    }

    // Hay que "bindear" los nodos para poder leer/escribir su audio
    PwObjectTracker { objects: Pipewire.nodes.values }

    Connections {
        target: root.sink ? root.sink.audio : null
        ignoreUnknownSignals: true
        function onVolumeChanged() { root.changed() }
        function onMutedChanged() { root.changed() }
    }
}
