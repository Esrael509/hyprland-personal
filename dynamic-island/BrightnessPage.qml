import QtQuick
import QtQuick.Layouts

Item {
    id: root

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 22
        anchors.topMargin: 6
        spacing: 16

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Glyph {
                Layout.preferredWidth: 30
                text: ""
                font.pixelSize: 22
                color: Theme.primary
            }
            SliderBar {
                Layout.fillWidth: true
                value: Brightness.value
                onMoved: v => Brightness.set(v)
            }
            Txt {
                Layout.preferredWidth: 44
                horizontalAlignment: Text.AlignRight
                text: Math.round(Brightness.value * 100) + "%"
            }
        }

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 8

            Repeater {
                model: [0.1, 0.25, 0.5, 0.75, 1.0]
                delegate: Chip {
                    required property real modelData
                    text: Math.round(modelData * 100) + "%"
                    active: Math.abs(Brightness.value - modelData) < 0.03
                    onClicked: Brightness.set(modelData)
                }
            }
        }

        Txt {
            Layout.fillWidth: true
            visible: !Brightness.available
            horizontalAlignment: Text.AlignHCenter
            text: "brightnessctl no detecta ninguna pantalla con brillo ajustable"
            font.pixelSize: 12
            color: Theme.danger
        }

        Item { Layout.fillHeight: true }
    }
}
