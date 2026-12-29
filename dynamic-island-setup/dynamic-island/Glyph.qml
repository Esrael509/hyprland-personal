import QtQuick

// Icono de Nerd Font dentro de una caja cuadrada fija, para que todos queden alineados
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
