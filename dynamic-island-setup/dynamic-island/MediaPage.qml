import QtQuick
import QtQuick.Layouts

Item {
    id: root

    readonly property var p: Media.active

    function fmt(s) {
        if (!isFinite(s) || s < 0) s = 0
        const m = Math.floor(s / 60)
        const r = Math.floor(s % 60)
        return m + ":" + (r < 10 ? "0" : "") + r
    }

    // Mpris no avisa la posición sola: hay que pedirla mientras se muestra
    Timer {
        running: Media.playing
        interval: 1000
        repeat: true
        onTriggered: if (root.p) root.p.positionChanged()
    }

    Txt {
        anchors.centerIn: parent
        visible: !root.p
        text: "Nada reproduciéndose"
        color: Theme.muted
    }

    RowLayout {
        visible: root.p !== null
        anchors.fill: parent
        anchors.margins: 22
        anchors.topMargin: 4
        spacing: 22

        RoundedImage {
            Layout.preferredWidth: 170
            Layout.preferredHeight: 170
            Layout.alignment: Qt.AlignVCenter
            radius: 24
            source: Media.art
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 4

            Item { Layout.fillHeight: true }

            Txt {
                Layout.fillWidth: true
                text: Media.title !== "" ? Media.title : "Sin título"
                font.pixelSize: 20
                font.bold: true
            }
            Txt {
                Layout.fillWidth: true
                text: Media.artist
                color: Theme.muted
            }
            Txt {
                Layout.fillWidth: true
                text: Media.identity
                font.pixelSize: 11
                color: Theme.muted
            }

            SliderBar {
                Layout.fillWidth: true
                Layout.topMargin: 10
                implicitHeight: 8
                fill: Theme.primary
                value: root.p && root.p.length > 0 ? root.p.position / root.p.length : 0
                onMoved: v => {
                    if (root.p && root.p.canSeek && root.p.length > 0) root.p.position = v * root.p.length
                }
            }
            RowLayout {
                Layout.fillWidth: true
                Txt {
                    text: root.p ? root.fmt(root.p.position) : "0:00"
                    font.pixelSize: 11
                    color: Theme.muted
                }
                Item { Layout.fillWidth: true }
                Txt {
                    text: root.p ? root.fmt(root.p.length) : "0:00"
                    font.pixelSize: 11
                    color: Theme.muted
                }
            }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 14

                IconButton {
                    icon: ""
                    onClicked: if (root.p) root.p.previous()
                }
                IconButton {
                    size: 52
                    iconSize: 20
                    active: true
                    icon: Media.playing ? "" : ""
                    onClicked: if (root.p) root.p.togglePlaying()
                }
                IconButton {
                    icon: ""
                    onClicked: if (root.p) root.p.next()
                }
            }

            Item { Layout.fillHeight: true }
        }
    }
}
