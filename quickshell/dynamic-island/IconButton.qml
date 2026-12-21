import QtQuick

Rectangle {
    id: b

    property string icon
    property bool active: false
    property int size: 40
    property real iconSize: 18

    signal clicked()
    signal rightClicked()

    implicitWidth: size
    implicitHeight: size
    radius: height / 2
    color: active ? Theme.primary : (ma.containsMouse ? Theme.surfaceHi : Theme.surface)
    scale: ma.pressed ? 0.92 : 1

    Behavior on color { ColorAnimation { duration: 140 } }
    Behavior on scale { NumberAnimation { duration: 90 } }

    Glyph {
        anchors.centerIn: parent
        text: b.icon
        font.pixelSize: b.iconSize
        color: b.active ? Theme.bg : Theme.fg
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => mouse.button === Qt.RightButton ? b.rightClicked() : b.clicked()
    }
}
