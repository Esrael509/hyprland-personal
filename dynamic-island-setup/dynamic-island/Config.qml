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

    // Glass: opacity of the island background (0.4 = very clear, 0.9 = almost solid).
    // For real blur see the layer rule in hypr/dynamic-island.lua
    readonly property real glassOpacity: 0.58

    // Radio de borde de la isla (pedido: 32 px)
    readonly property int radius: 32
    // Radio de las tarjetas internas (más chico para que el redondeo sea concéntrico)
    readonly property int radiusInner: 20

    // Fuentes (instala ttf-jetbrains-mono-nerd y ttf-nerd-fonts-symbols)
    readonly property string font: "JetBrainsMono Nerd Font"
    readonly property string iconFont: "Symbols Nerd Font"

    // Nombre del monitor donde aparece la isla (vacío = el primero). Ej: "eDP-1"
    readonly property string monitor: ""
}
