import QtQuick
import QtQuick.Layouts

Item {
    id: root

    Component.onCompleted: Wallpapers.refresh()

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
                text: "Wallpapers"
                font.bold: true
                font.pixelSize: 16
            }
            Chip {
                text: "Aleatorio"
                onClicked: Wallpapers.random()
            }
        }

        GridView {
            id: grid
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            cellWidth: Math.floor(width / 3)
            cellHeight: 122
            model: Wallpapers.files

            delegate: Item {
                required property var modelData
                width: grid.cellWidth
                height: grid.cellHeight

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 4
                    radius: 26
                    color: "transparent"
                    border.width: 2
                    border.color: Theme.wallpaper === modelData ? Theme.primary : "transparent"

                    RoundedImage {
                        anchors.fill: parent
                        anchors.margins: 4
                        radius: 22
                        source: "file://" + modelData
                        scale: ma.containsMouse ? 1.03 : 1
                        Behavior on scale { NumberAnimation { duration: 120 } }
                    }
                }

                MouseArea {
                    id: ma
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Wallpapers.apply(modelData)
                }
            }

            Txt {
                anchors.centerIn: parent
                visible: grid.count === 0
                horizontalAlignment: Text.AlignHCenter
                text: "No hay imágenes en\n" + Config.wallpaperDir
                color: Theme.muted
            }
        }
    }
}
