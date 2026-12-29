import QtQuick
import QtQuick.Layouts
import Quickshell

Rectangle {
    id: row

    property var item
    property bool current: false

    signal activated()
    signal hovered()

    readonly property bool armed: item && Search.armedId === item.id
    readonly property string iconPath: {
        if (!item || !item.icon) return ""
        if (item.icon.startsWith("/")) return "file://" + item.icon
        return Quickshell.iconPath(item.icon, true) || ""
    }

    implicitHeight: Config.rowHeight
    radius: Config.radiusInner
    color: current ? Theme.surfaceHi : "transparent"
    border.width: current ? 1 : 0
    border.color: Theme.outline

    Behavior on color { ColorAnimation { duration: 110 } }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 14
        spacing: 10

        Item {
            Layout.preferredWidth: 28
            Layout.preferredHeight: 28

            Image {
                anchors.fill: parent
                visible: row.iconPath !== ""
                source: row.iconPath
                sourceSize: Qt.size(56, 56)
                asynchronous: true
                fillMode: Image.PreserveAspectFit
            }
            Rectangle {
                anchors.fill: parent
                visible: row.iconPath === ""
                radius: 10
                color: row.armed ? Theme.danger : Theme.surface

                Glyph {
                    anchors.centerIn: parent
                    text: row.item ? row.item.glyph : ""
                    font.pixelSize: 14
                    color: row.armed ? Theme.bg : Theme.primary
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            Txt {
                Layout.fillWidth: true
                text: row.item ? row.item.title : ""
                font.pixelSize: 14
                font.bold: row.current
            }
            Txt {
                Layout.fillWidth: true
                visible: text !== ""
                text: row.armed ? "Press Enter again to confirm" : (row.item ? row.item.subtitle : "")
                font.pixelSize: 11
                color: row.armed ? Theme.danger : Theme.muted
            }
        }

        Txt {
            text: row.item ? row.item.label : ""
            font.pixelSize: 10
            color: Theme.muted
        }
        Txt {
            visible: row.current
            text: "↵"
            font.pixelSize: 14
            color: Theme.primary
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPositionChanged: if (!row.current) row.hovered()
        onClicked: row.activated()
    }
}
