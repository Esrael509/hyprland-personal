import QtQuick

// Botón grande de ajuste rápido (Wi-Fi, Bluetooth...)
Rectangle {
    id: t

    property string icon
    property string title
    property string subtitle
    property bool active: false

    signal clicked()

    radius: Config.radiusInner
    color: active ? Theme.primary : (ma.containsMouse ? Theme.surfaceHi : Theme.surface)
    scale: ma.pressed ? 0.97 : 1

    Behavior on color { ColorAnimation { duration: 140 } }
    Behavior on scale { NumberAnimation { duration: 90 } }

    Glyph {
        id: g
        x: 14
        width: 26
        anchors.verticalCenter: parent.verticalCenter
        text: t.icon
        font.pixelSize: 20
        color: t.active ? Theme.bg : Theme.fg
    }

    Column {
        anchors.left: g.right
        anchors.leftMargin: 10
        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        spacing: 1

        Txt {
            width: parent.width
            text: t.title
            font.bold: true
            color: t.active ? Theme.bg : Theme.fg
        }
        Txt {
            width: parent.width
            text: t.subtitle
            font.pixelSize: 12
            color: t.active ? Qt.rgba(Theme.bg.r, Theme.bg.g, Theme.bg.b, 0.7) : Theme.muted
        }
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: t.clicked()
    }
}
