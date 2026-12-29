import QtQuick

// Nerd Font icon inside a fixed square box so every icon lines up
Text {
    id: g

    property real box: font.pixelSize * 1.3

    width: box
    height: box
    color: Theme.fg
    font.family: Config.iconFont
    font.pixelSize: 18
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
    lineHeightMode: Text.FixedHeight
    lineHeight: box
}
