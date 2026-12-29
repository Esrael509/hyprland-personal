pragma Singleton
import QtQuick
import Quickshell

// Settings. Edit here to customise the launcher.
Singleton {
    readonly property string home: Quickshell.env("HOME")
    readonly property string stateDir:
        (Quickshell.env("XDG_STATE_HOME") || (home + "/.local/state")) + "/quickshell-spotlight"

    // Look (same language as the dynamic island)
    // Glass: opacity of the launcher background (0.4 = very clear, 0.9 = almost solid).
    // For real blur see the layer rule in hypr/spotlight.lua
    readonly property real glassOpacity: 0.58

    readonly property int radius: 32          // outer radius of the launcher
    readonly property int radiusInner: 20     // result rows (concentric with the outer one)
    readonly property int width: 520          // compact
    readonly property int barHeight: 52       // search bar
    readonly property int rowHeight: 44       // one result row
    readonly property int maxRows: 6
    // false: the whole launcher stays centered and grows up and down.
    // true:  the search bar stays at the screen center and results hang below it.
    readonly property bool keepBarFixed: false
    readonly property string font: "JetBrainsMono Nerd Font"
    readonly property string iconFont: "Symbols Nerd Font"

    // Programs
    readonly property string terminal: Quickshell.env("TERMINAL") || "kitty"

    // Web search. Type "<key> <terms>" (e.g. "yt lofi beats"); anything else uses defaultEngine.
    readonly property string defaultEngine: "ddg"
    readonly property var engines: ({
        ddg: { name: "DuckDuckGo", url: "https://duckduckgo.com/?q=%s" },
        g:   { name: "Google",     url: "https://www.google.com/search?q=%s" },
        yt:  { name: "YouTube",    url: "https://www.youtube.com/results?search_query=%s" },
        w:   { name: "Wikipedia",  url: "https://en.wikipedia.org/w/index.php?search=%s" },
        gh:  { name: "GitHub",     url: "https://github.com/search?q=%s" },
        aur: { name: "AUR",        url: "https://aur.archlinux.org/packages?K=%s" },
        aw:  { name: "Arch Wiki",  url: "https://wiki.archlinux.org/index.php?search=%s" }
    })
}
