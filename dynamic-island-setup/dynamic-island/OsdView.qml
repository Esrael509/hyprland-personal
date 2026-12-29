import QtQuick
import QtQuick.Layouts

// OSD de volumen / brillo
Item {
    id: root

    property string kind: "volume"
    readonly property real val: kind === "volume" ? Audio.volume : Brightness.value

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 20
        spacing: 12

        Glyph {
            Layout.preferredWidth: 28
            text: root.kind === "volume" ? (Audio.muted ? "" : "") : ""
            font.pixelSize: 20
        }
        SliderBar {
            Layout.fillWidth: true
            implicitHeight: 28
            value: root.val
            fill: root.kind === "volume" && Audio.muted ? Theme.muted : Theme.primary
            onMoved: v => root.kind === "volume" ? Audio.setVolume(v) : Brightness.set(v)
        }
        Txt {
            Layout.preferredWidth: 40
            horizontalAlignment: Text.AlignRight
            text: Math.round(root.val * 100) + "%"
        }
    }
}
