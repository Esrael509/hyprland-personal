import QtQuick
import QtQuick.Layouts

Item {
    id: root

    property string selected: ""

    Component.onCompleted: {
        Network.wifiPageOpen = true
        Network.refresh()
        Network.rescan()
    }
    Component.onDestruction: Network.wifiPageOpen = false

    function tryConnect(n) {
        if (n.secure && !Network.isSaved(n.ssid)) {
            root.selected = n.ssid
            pass.text = ""
            pass.forceActiveFocus()
        } else {
            root.selected = ""
            Network.connect(n.ssid, "")
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        anchors.topMargin: 4
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Txt {
                Layout.fillWidth: true
                text: "Wi-Fi"
                font.bold: true
                font.pixelSize: 16
            }
            Chip {
                visible: Network.enabled
                text: "Buscar redes"
                onClicked: Network.rescan()
            }
            IconButton {
                size: 34
                iconSize: 15
                icon: ""
                active: Network.enabled
                onClicked: Network.setEnabled(!Network.enabled)
            }
        }

        ListView {
            id: lv
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 8
            model: Network.enabled ? Network.networks : []

            delegate: Rectangle {
                required property var modelData
                width: lv.width
                height: 52
                radius: Config.radiusInner
                color: modelData.active ? Theme.surfaceHi : (ma.containsMouse ? Theme.surfaceHi : Theme.surface)

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 12
                    spacing: 14

                    Glyph {
                        Layout.preferredWidth: 24
                        text: ""
                        color: modelData.active ? Theme.primary : Theme.fg
                        opacity: 0.35 + 0.65 * (modelData.signal / 100)
                    }
                    Txt {
                        Layout.fillWidth: true
                        text: modelData.ssid
                        font.bold: modelData.active
                    }
                    Glyph {
                        visible: modelData.secure
                        text: ""
                        font.pixelSize: 13
                        color: Theme.muted
                    }
                    Txt {
                        text: modelData.signal + "%"
                        font.pixelSize: 12
                        color: Theme.muted
                    }
                    Chip {
                        visible: modelData.active
                        implicitHeight: 28
                        text: "Desconectar"
                        onClicked: Network.disconnect(modelData.ssid)
                    }
                }

                MouseArea {
                    id: ma
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    z: -1
                    onClicked: if (!modelData.active) root.tryConnect(modelData)
                }
            }

            Txt {
                anchors.centerIn: parent
                visible: lv.count === 0
                text: Network.enabled ? "Buscando redes…" : "Wi-Fi apagado"
                color: Theme.muted
            }
        }

        // Contraseña para redes nuevas
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 44
            visible: root.selected !== ""
            radius: height / 2
            color: Theme.surface
            border.width: 1
            border.color: Theme.outline

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 18
                anchors.rightMargin: 6
                spacing: 10

                Glyph {
                    text: ""
                    font.pixelSize: 14
                    color: Theme.muted
                }
                TextInput {
                    id: pass
                    Layout.fillWidth: true
                    echoMode: TextInput.Password
                    color: Theme.fg
                    font.family: Config.font
                    font.pixelSize: 14
                    clip: true
                    onAccepted: {
                        Network.connect(root.selected, text)
                        root.selected = ""
                    }
                    Keys.onEscapePressed: event => { root.selected = ""; event.accepted = true }

                    Txt {
                        visible: pass.text === ""
                        text: "Contraseña de " + root.selected
                        color: Theme.muted
                    }
                }
                Chip {
                    text: "Conectar"
                    active: true
                    onClicked: {
                        Network.connect(root.selected, pass.text)
                        root.selected = ""
                    }
                }
            }
        }

        Txt {
            Layout.fillWidth: true
            visible: Network.error !== "" || Network.connecting
            text: Network.connecting ? "Conectando…" : Network.error
            font.pixelSize: 12
            color: Network.connecting ? Theme.muted : Theme.danger
        }
    }
}
