import QtQuick
import QtQuick.Layouts

Item {
    id: root

    Component.onCompleted: KdeConnect.refresh()

    Timer {
        interval: 5000
        running: true
        repeat: true
        onTriggered: KdeConnect.refresh()
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        anchors.topMargin: 4
        spacing: 10

        Txt {
            text: "KDE Connect"
            font.bold: true
            font.pixelSize: 16
        }

        ListView {
            id: lv
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 8
            model: KdeConnect.devices

            delegate: Rectangle {
                required property var modelData
                width: lv.width
                height: 76
                radius: Config.radiusInner
                color: Theme.surface

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 14
                    spacing: 14

                    Glyph {
                        Layout.preferredWidth: 24
                        text: ""
                        font.pixelSize: 22
                        color: Theme.primary
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2
                        Txt {
                            Layout.fillWidth: true
                            text: modelData.name
                            font.bold: true
                        }
                        Txt {
                            text: modelData.battery >= 0
                                ? (modelData.charging ? " " : "") + modelData.battery + "% de batería"
                                : "Conectado"
                            font.pixelSize: 12
                            color: modelData.battery >= 0 && modelData.battery <= 20 ? Theme.danger : Theme.muted
                        }
                    }
                    Chip {
                        text: "Ping"
                        onClicked: KdeConnect.ping(modelData.id)
                    }
                    Chip {
                        text: "Sonar"
                        onClicked: KdeConnect.ring(modelData.id)
                    }
                    Chip {
                        text: "Portapapeles"
                        onClicked: KdeConnect.sendClipboard(modelData.id)
                    }
                }
            }

            Txt {
                anchors.centerIn: parent
                visible: lv.count === 0
                horizontalAlignment: Text.AlignHCenter
                text: "Sin dispositivos alcanzables.\nAbre KDE Connect en el teléfono (misma red)."
                color: Theme.muted
            }
        }
    }
}
