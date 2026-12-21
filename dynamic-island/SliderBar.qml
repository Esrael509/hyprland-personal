import QtQuick

// Slider en forma de píldora. value va de 0 a 1.
Item {
    id: s

    property real value: 0
    property color fill: Theme.primary

    signal moved(real v)

    implicitHeight: 36

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: Theme.surface

        Rectangle {
            width: Math.max(parent.height, parent.width * s.value)
            height: parent.height
            radius: height / 2
            color: s.fill

            Behavior on width {
                enabled: !ma.pressed
                NumberAnimation { duration: 90 }
            }
        }
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        function set(x) { s.moved(Math.max(0, Math.min(1, x / width))) }
        onPressed: mouse => set(mouse.x)
        onPositionChanged: mouse => { if (pressed) set(mouse.x) }
    }
}
