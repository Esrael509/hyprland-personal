import QtQuick
import QtQuick.Layouts

// Píldora compacta: reloj + estado, o música si hay reproductor
Item {
    id: root

    readonly property bool hasMedia: Media.active !== null

    Row {
        visible: !root.hasMedia
        anchors.centerIn: parent
        spacing: 14

        Glyph {
            text: ""
            font.pixelSize: 14
            color: Network.enabled && Network.ssid !== "" ? Theme.fg : Theme.muted
        }
        Txt {
            text: Time.time
            font.pixelSize: 15
            font.bold: true
        }
        Glyph {
            text: Audio.muted ? "" : ""
            font.pixelSize: 14
            color: Audio.muted ? Theme.muted : Theme.fg
        }
        Rectangle {
            visible: Notifs.count > 0
            anchors.verticalCenter: parent.verticalCenter
            width: 7
            height: 7
            radius: 3.5
            color: Theme.primary
        }
    }

    RowLayout {
        visible: root.hasMedia
        anchors.fill: parent
        anchors.leftMargin: 7
        anchors.rightMargin: 16
        spacing: 10

        RoundedImage {
            Layout.preferredWidth: 26
            Layout.preferredHeight: 26
            radius: 13
            source: Media.art
        }
        Txt {
            Layout.fillWidth: true
            font.pixelSize: 13
            text: Media.artist !== "" ? Media.title + "  ·  " + Media.artist : Media.title
        }
        Equalizer {
            running: Media.playing
        }
        Txt {
            text: Time.time
            font.pixelSize: 13
            color: Theme.muted
        }
    }
}
