import QtQuick
import QtQuick.Layouts

Item {
    id: root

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
                text: "Notificaciones"
                font.bold: true
                font.pixelSize: 16
            }
            Chip {
                text: Notifs.dnd ? "No molestar: activo" : "No molestar"
                active: Notifs.dnd
                onClicked: Notifs.dnd = !Notifs.dnd
            }
            Chip {
                text: "Limpiar todo"
                onClicked: Notifs.clearAll()
            }
        }

        ListView {
            id: lv
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 8
            model: Notifs.items

            delegate: NotifCard {
                required property var modelData
                n: modelData
                width: lv.width
            }

            Txt {
                anchors.centerIn: parent
                visible: lv.count === 0
                text: "Sin notificaciones"
                color: Theme.muted
            }
        }
    }
}
