pragma Singleton
import QtQuick
import Quickshell

// Settings. Edit here to customise the widgets.
Singleton {
    readonly property string home: Quickshell.env("HOME")
    readonly property string stateDir:
        (Quickshell.env("XDG_STATE_HOME") || (home + "/.local/state")) + "/quickshell-glass"

    // Glass: opacity of the panel background (0.4 = very clear, 0.9 = almost solid).
    // Real blur comes from the layer rule in hypr/glass.lua
    readonly property real glassOpacity: 0.58

    readonly property int radius: 32          // outer radius of every panel
    readonly property int radiusInner: 20     // cards inside (concentric with the outer one)
    readonly property string font: "JetBrainsMono Nerd Font"
    readonly property string iconFont: "Symbols Nerd Font"

    readonly property string terminal: Quickshell.env("TERMINAL") || "kitty"

    // Music card position when opened: edge "top" | "bottom", align "left" | "center" | "right"
    // Music card: centred horizontally, this many px below the vertical centre
    readonly property int musicYOffset: 140
}
