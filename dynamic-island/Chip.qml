import QtQuick

Rectangle {
    id: c

    property string text
    property bool active: false
    property color tint: Theme.primary

    signal clicked()

    implicitHeight: 32
    implicitWidth: Math.min(label.implicitWidth, 240) + 28
    radius: height / 2
    color: active ? tint : (ma.containsMouse ? Theme.surfaceHi : Theme.surface)

    Behavior on color { ColorAnimation { duration: 140 } }

    Txt {
        id: label
        anchors.fill: parent
        anchors.leftMargin: 14
        anchors.rightMargin: 14
        horizontalAlignment: Text.AlignHCenter
        text: c.text
        font.pixelSize: 13
        color: c.active ? Theme.bg : Theme.fg
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: c.clicked()
    }
}
