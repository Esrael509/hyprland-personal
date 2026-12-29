import QtQuick

// Glass finish drawn over a translucent background:
//  - soft sheen from the top, like light on a pane
//  - faint pywal-coloured glow rising from the bottom edge
//  - thin inner edge highlight
// Put it as the first child of the panel and give it the panel's radius.
Item {
    id: g

    property real radius: Config.radius

    Rectangle {
        anchors.fill: parent
        radius: g.radius
        gradient: Gradient {
            GradientStop { position: 0.0;  color: Theme.sheen }
            GradientStop { position: 0.4;  color: Qt.rgba(Theme.fg.r, Theme.fg.g, Theme.fg.b, 0.025) }
            GradientStop { position: 1.0;  color: Qt.rgba(Theme.fg.r, Theme.fg.g, Theme.fg.b, 0) }
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: g.radius
        gradient: Gradient {
            GradientStop { position: 0.0;  color: Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0) }
            GradientStop { position: 1.0;  color: Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.10) }
        }
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: 1
        radius: Math.max(0, g.radius - 1)
        color: "transparent"
        border.width: 1
        border.color: Qt.rgba(Theme.fg.r, Theme.fg.g, Theme.fg.b, 0.07)
    }
}
