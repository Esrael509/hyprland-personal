import QtQuick
import QtQuick.Layouts

Rectangle {
    id: card

    property var n

    implicitHeight: lay.implicitHeight + 24
    height: implicitHeight
    radius: Config.radiusInner
    color: Theme.surface

    RowLayout {
        id: lay
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 12
        spacing: 12

        NotifIcon {
            Layout.preferredWidth: 38
            Layout.preferredHeight: 38
            Layout.alignment: Qt.AlignTop
            n: card.n
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Txt {
                Layout.fillWidth: true
                text: card.n ? card.n.appName : ""
                font.pixelSize: 11
                color: Theme.muted
            }
            Txt {
                Layout.fillWidth: true
                text: card.n ? card.n.summary : ""
                font.bold: true
            }
            Txt {
                Layout.fillWidth: true
                visible: text !== ""
                text: card.n ? card.n.body : ""
                textFormat: Text.StyledText
                wrapMode: Text.Wrap
                maximumLineCount: 3
                font.pixelSize: 13
                color: Theme.muted
            }
            Flow {
                Layout.fillWidth: true
                Layout.topMargin: 4
                spacing: 6
                visible: card.n && card.n.actions.length > 0

                Repeater {
                    model: card.n ? card.n.actions : []
                    delegate: Chip {
                        required property var modelData
                        text: modelData.text
                        onClicked: modelData.invoke()
                    }
                }
            }
        }

        IconButton {
            Layout.alignment: Qt.AlignTop
            size: 28
            iconSize: 12
            icon: ""
            onClicked: if (card.n) card.n.dismiss()
        }
    }
}
