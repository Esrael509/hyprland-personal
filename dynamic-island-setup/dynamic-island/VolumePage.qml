import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Pipewire

Item {
    id: root

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 22
        anchors.topMargin: 6
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            IconButton {
                icon: Audio.muted ? "" : ""
                active: Audio.muted
                onClicked: Audio.toggleMute()
            }
            SliderBar {
                Layout.fillWidth: true
                value: Audio.volume
                fill: Audio.muted ? Theme.muted : Theme.primary
                onMoved: v => Audio.setVolume(v)
            }
            Txt {
                Layout.preferredWidth: 44
                horizontalAlignment: Text.AlignRight
                text: Math.round(Audio.volume * 100) + "%"
            }
        }

        Txt {
            text: "Salida"
            font.pixelSize: 12
            color: Theme.muted
        }
        Flow {
            Layout.fillWidth: true
            spacing: 8

            Repeater {
                model: Audio.sinks
                delegate: Chip {
                    required property var modelData
                    text: Audio.nodeName(modelData)
                    active: modelData === Audio.sink
                    onClicked: Pipewire.preferredDefaultAudioSink = modelData
                }
            }
        }

        Txt {
            text: "Aplicaciones"
            font.pixelSize: 12
            color: Theme.muted
        }
        ListView {
            id: apps
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 8
            model: Audio.apps

            delegate: RowLayout {
                required property var modelData
                width: apps.width
                spacing: 12

                Txt {
                    Layout.preferredWidth: 150
                    text: Audio.appName(modelData)
                    font.pixelSize: 13
                }
                SliderBar {
                    Layout.fillWidth: true
                    implicitHeight: 24
                    value: modelData.audio ? modelData.audio.volume : 0
                    onMoved: v => { if (modelData.audio) modelData.audio.volume = v }
                }
            }

            Txt {
                anchors.centerIn: parent
                visible: apps.count === 0
                text: "Ninguna app está reproduciendo audio"
                font.pixelSize: 13
                color: Theme.muted
            }
        }
    }
}
