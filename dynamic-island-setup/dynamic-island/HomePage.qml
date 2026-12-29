import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth

Item {
    id: root

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property int btConnected: adapter ? adapter.devices.values.filter(d => d.connected).length : 0

    // Columna izquierda: ancho fijo, con anclas (más predecible que un RowLayout)
    Item {
        id: left
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.margins: 20
        anchors.topMargin: 4
        width: 220

        Txt {
            id: clock
            anchors.top: parent.top
            anchors.left: parent.left
            text: Time.time
            font.pixelSize: 54
            font.bold: true
        }
        Txt {
            anchors.top: clock.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            text: Time.date
            color: Theme.muted
        }
        Row {
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            spacing: 6

            Glyph {
                id: note
                text: "\uf001"
                font.pixelSize: 13
                color: Theme.muted
            }
            Txt {
                width: parent.width - note.width - parent.spacing
                height: note.height
                text: Media.title !== "" ? Media.title : "Nada reproduciéndose"
                font.pixelSize: 13
                color: Theme.muted
            }
        }
    }

    // Tarjetas: ocupan todo el espacio restante
    GridLayout {
        anchors.left: left.right
        anchors.leftMargin: 20
        anchors.right: parent.right
        anchors.rightMargin: 20
        anchors.top: parent.top
        anchors.topMargin: 4
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 20
        columns: 2
        rowSpacing: 10
        columnSpacing: 10

        Tile {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 1
            Layout.preferredHeight: 1
            icon: "\uf1eb"
            title: "Wi-Fi"
            subtitle: !Network.enabled ? "Apagado" : (Network.ssid !== "" ? Network.ssid : "Sin conexión")
            active: Network.enabled
            onClicked: Network.setEnabled(!Network.enabled)
        }
        Tile {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 1
            Layout.preferredHeight: 1
            icon: "\uf293"
            title: "Bluetooth"
            subtitle: !root.adapter ? "No disponible"
                : (!root.adapter.enabled ? "Apagado"
                : (root.btConnected > 0 ? root.btConnected + " conectado(s)" : "Encendido"))
            active: root.adapter ? root.adapter.enabled : false
            onClicked: if (root.adapter) root.adapter.enabled = !root.adapter.enabled
        }
        Tile {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 1
            Layout.preferredHeight: 1
            icon: "\uf1f6"
            title: "No molestar"
            subtitle: Notifs.dnd ? "Activado" : "Desactivado"
            active: Notifs.dnd
            onClicked: Notifs.dnd = !Notifs.dnd
        }
        Tile {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 1
            Layout.preferredHeight: 1
            icon: "\uf026"
            title: "Silenciar"
            subtitle: Audio.muted ? "Silenciado" : Math.round(Audio.volume * 100) + "%"
            active: Audio.muted
            onClicked: Audio.toggleMute()
        }
    }
}
