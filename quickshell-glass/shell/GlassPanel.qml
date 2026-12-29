import QtQuick

// A glass panel that grows in when opened. Children go into a fixed-size content area
// (contentW x contentH) that is revealed as the panel grows, so layouts never reflow
// while animating.
Rectangle {
    id: p

    property bool open: false
    property real contentW: 600
    property real contentH: 300

    default property alias content: holder.data
    readonly property bool animating: opacity > 0.01

    width: open ? contentW : contentW * 0.82
    height: open ? contentH : contentH * 0.82
    radius: Config.radius
    color: Theme.glass
    border.width: 1
    border.color: Theme.glassEdge
    clip: true
    opacity: open ? 1 : 0
    scale: open ? 1 : 0.94

    Behavior on width   { NumberAnimation { duration: 420; easing.type: Easing.OutBack; easing.overshoot: 0.8 } }
    Behavior on height  { NumberAnimation { duration: 420; easing.type: Easing.OutBack; easing.overshoot: 0.8 } }
    Behavior on opacity { NumberAnimation { duration: 180 } }
    Behavior on scale   { NumberAnimation { duration: 380; easing.type: Easing.OutBack; easing.overshoot: 1.1 } }
    Behavior on color   { ColorAnimation { duration: 400 } }

    Glass {
        anchors.fill: parent
        radius: p.radius
    }

    // Clicks on the panel must not reach whatever is behind it
    MouseArea { anchors.fill: parent }

    Item {
        id: holder
        width: p.contentW
        height: p.contentH
        anchors.centerIn: parent
    }
}
