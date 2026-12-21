pragma Singleton
import QtQuick
import Quickshell

// Ajustes generales. Edita aquí lo que quieras cambiar.
Singleton {
    readonly property string home: Quickshell.env("HOME")

    // Carpeta de donde se leen los wallpapers
    readonly property string wallpaperDir: home + "/Imágenes/wallpapers"

    // Auto-ocultar: la isla se esconde en el borde y sale al pasar el cursor
    readonly property bool autoHide: true
    readonly property int hideDelay: 600   // ms antes de esconderse
    readonly property int edgeGap: 10      // separación con el borde de la pantalla

    // Radio de borde de la isla (pedido: 24 px)
    readonly property int radius: 24
    // Radio de las tarjetas internas (más chico para que el redondeo sea concéntrico)
    readonly property int radiusInner: 20

    // Fuentes (instala ttf-jetbrains-mono-nerd y ttf-nerd-fonts-symbols)
    readonly property string font: "JetBrainsMono Nerd Font"
    readonly property string iconFont: "Symbols Nerd Font"

    // Nombre del monitor donde aparece la isla (vacío = el primero). Ej: "eDP-1"
    readonly property string monitor: ""
}
