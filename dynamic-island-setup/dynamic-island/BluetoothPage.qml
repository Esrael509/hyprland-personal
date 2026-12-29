import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth

Item {
    id: root

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var devs: {
        if (!adapter) return []
        return adapter.devices.values.slice()
            .filter(d => d.connected || d.paired || d.bonded || adapter.discovering)
            .sort((a, b) => (b.connected - a.connected) || String(a.name).localeCompare(String(b.name)))
    }

    function iconFor(d) {
        const i = d.icon || ""
        if (i.indexOf("head") !== -1 || i.indexOf("audio") !== -1) return ""
        if (i.indexOf("phone") !== -1) return ""
        if (i.indexOf("keyboard") !== -1) return ""
        if (i.indexOf("mouse") !== -1) return ""
        return ""
    }
    function statusFor(d) {
        if (d.pairing) return "Emparejando…"
        if (d.state === BluetoothDeviceState.Connecting) return "Conectando…"
        if (d.connected) return "Conectado"
        if (d.paired || d.bonded) return "Emparejado"
        return "Nuevo dispositivo"
    }

    Txt {
        anchors.centerIn: parent
        visible: !root.adapter
        text: "No se encontró un adaptador Bluetooth"
        color: Theme.muted
    }

    ColumnLayout {
        visible: root.adapter !== null
        anchors.fill: parent
        anchors.margins: 20
        anchors.topMargin: 4
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Txt {
                Layout.fillWidth: true
                text: "Bluetooth"
                font.bold: true
                font.pixelSize: 16
            }
            Chip {
                visible: root.adapter ? root.adapter.enabled : false
                text: root.adapter && root.adapter.discovering ? "Buscando…" : "Buscar"
                active: root.adapter ? root.adapter.discovering : false
                onClicked: if (root.adapter) root.adapter.discovering = !root.adapter.discovering
            }
            IconButton {
                size: 34
                iconSize: 15
                icon: ""
                active: root.adapter ? root.adapter.enabled : false
                onClicked: if (root.adapter) root.adapter.enabled = !root.adapter.enabled
            }
        }

        ListView {
            id: lv
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 8
            model: root.devs

            delegate: Rectangle {
                required property var modelData
                width: lv.width
                height: 56
                radius: Config.radiusInner
                color: modelData.connected ? Theme.surfaceHi : (ma.containsMouse ? Theme.surfaceHi : Theme.surface)

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    spacing: 14

                    Glyph {
                        Layout.preferredWidth: 24
                        text: root.iconFor(modelData)
                        color: modelData.connected ? Theme.primary : Theme.fg
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0
                        Txt {
                            Layout.fillWidth: true
                            text: modelData.name
                            font.bold: modelData.connected
                        }
                        Txt {
                            Layout.fillWidth: true
                            text: root.statusFor(modelData)
                            font.pixelSize: 11
                            color: Theme.muted
                        }
                    }
                    Txt {
                        visible: modelData.connected && modelData.batteryAvailable
                        text: Math.round(modelData.battery * 100) + "%"
                        font.pixelSize: 12
                        color: Theme.tertiary
                    }
                }

                MouseArea {
                    id: ma
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (modelData.connected) modelData.disconnect()
                        else if (modelData.paired || modelData.bonded) modelData.connect()
                        else modelData.pair()
                    }
                }
            }

            Txt {
                anchors.centerIn: parent
                visible: lv.count === 0
                text: root.adapter && root.adapter.enabled ? "Sin dispositivos. Pulsa Buscar." : "Bluetooth apagado"
                color: Theme.muted
            }
        }
    }
}
