import QtQuick
import QtQuick.Effects

// Imagen con esquinas redondeadas
Item {
    id: r

    property url source
    property real radius: Config.radiusInner

    Rectangle {
        anchors.fill: parent
        radius: r.radius
        color: Theme.surface
    }

    Image {
        id: img
        anchors.fill: parent
        source: r.source
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        visible: false
        sourceSize.width: r.width > 0 ? r.width * 2 : 64
        sourceSize.height: r.height > 0 ? r.height * 2 : 64
    }

    Item {
        id: mask
        anchors.fill: parent
        layer.enabled: true
        visible: false
        Rectangle {
            anchors.fill: parent
            radius: r.radius
        }
    }

    MultiEffect {
        anchors.fill: parent
        source: img
        maskEnabled: true
        maskSource: mask
        visible: img.status === Image.Ready
    }
}
