import QtQuick

// Tres barritas animadas mientras suena música
Row {
    id: eq

    property bool running: false

    spacing: 3

    Repeater {
        model: 3
        delegate: Item {
            required property int index
            width: 3
            height: 18

            Rectangle {
                id: bar
                anchors.centerIn: parent
                width: 3
                height: 5
                radius: 1.5
                color: Theme.primary

                SequentialAnimation on height {
                    running: eq.running
                    loops: Animation.Infinite
                    NumberAnimation { to: 16; duration: 280 + index * 90; easing.type: Easing.InOutSine }
                    NumberAnimation { to: 5; duration: 260 + index * 70; easing.type: Easing.InOutSine }
                }
            }
        }
    }
}
