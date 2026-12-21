import QtQuick
import QtQuick.Layouts

Item {
    id: root

    signal done()

    readonly property var filtered: {
        const q = search.text.toLowerCase()
        return Clipboard.items.filter(i => q === "" || i.text.toLowerCase().indexOf(q) !== -1)
    }

    Component.onCompleted: {
        Clipboard.refresh()
        search.forceActiveFocus()
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        anchors.topMargin: 4
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 36
                radius: height / 2
                color: Theme.surface

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    spacing: 8

                    Glyph {
                        text: ""
                        font.pixelSize: 13
                        color: Theme.muted
                    }
                    TextInput {
                        id: search
                        Layout.fillWidth: true
                        color: Theme.fg
                        font.family: Config.font
                        font.pixelSize: 14
                        clip: true

                        Txt {
                            visible: search.text === ""
                            text: "Buscar en el historial"
                            color: Theme.muted
                        }
                    }
                }
            }
            Chip {
                text: "Borrar todo"
                tint: Theme.danger
                onClicked: Clipboard.wipe()
            }
        }

        ListView {
            id: lv
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 6
            model: root.filtered

            delegate: Rectangle {
                required property var modelData
                width: lv.width
                height: 42
                radius: Config.radiusInner
                color: ma.containsMouse ? Theme.surfaceHi : Theme.surface

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 8
                    spacing: 10

                    Glyph {
                        text: modelData.image ? "" : ""
                        font.pixelSize: 14
                        color: Theme.muted
                    }
                    Txt {
                        Layout.fillWidth: true
                        text: modelData.image ? "Imagen" : modelData.text.replace(/\s+/g, " ")
                        font.pixelSize: 13
                    }
                    IconButton {
                        size: 26
                        iconSize: 11
                        icon: ""
                        onClicked: Clipboard.remove(modelData)
                    }
                }

                MouseArea {
                    id: ma
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    z: -1
                    onClicked: {
                        Clipboard.copy(modelData)
                        root.done()
                    }
                }
            }

            Txt {
                anchors.centerIn: parent
                visible: lv.count === 0
                text: "Historial vacío"
                color: Theme.muted
            }
        }
    }
}
