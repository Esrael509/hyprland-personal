import QtQuick
import Quickshell

// Icono de una notificación (imagen embebida, icono de app o campana)
Item {
    id: root

    property var n
    property real radius: 12

    readonly property string src: {
        if (!n) return ""
        if (n.image && n.image !== "") return n.image
        if (n.appIcon && n.appIcon !== "") {
            if (n.appIcon.startsWith("/")) return "file://" + n.appIcon
            return Quickshell.iconPath(n.appIcon, true) || ""
        }
        return ""
    }

    RoundedImage {
        anchors.fill: parent
        radius: root.radius
        source: root.src
        visible: root.src !== ""
    }

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: Theme.surfaceHi
        visible: root.src === ""

        Glyph {
            anchors.centerIn: parent
            text: ""
            color: Theme.primary
        }
    }
}
