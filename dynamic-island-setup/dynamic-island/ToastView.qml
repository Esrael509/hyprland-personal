import QtQuick
import QtQuick.Layouts

// Aviso de notificación nueva (aparece unos segundos en la isla)
Item {
    id: root

    property var n

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 18
        anchors.rightMargin: 22
        spacing: 14

        NotifIcon {
            Layout.preferredWidth: 46
            Layout.preferredHeight: 46
            radius: 16
            n: root.n
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1
            Txt {
                Layout.fillWidth: true
                text: root.n ? root.n.appName : ""
                font.pixelSize: 11
                color: Theme.muted
            }
            Txt {
                Layout.fillWidth: true
                text: root.n ? root.n.summary : ""
                font.bold: true
                font.pixelSize: 15
            }
            Txt {
                Layout.fillWidth: true
                text: root.n ? root.n.body : ""
                textFormat: Text.StyledText
                maximumLineCount: 1
                font.pixelSize: 13
                color: Theme.muted
            }
        }
    }
}
