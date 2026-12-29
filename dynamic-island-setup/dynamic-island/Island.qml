import QtQuick
import Quickshell

// La isla: un rectángulo que cambia de tamaño según el "modo".
//   idle            píldora compacta
//   osd-volume/...  indicador temporal
//   toast           notificación nueva
//   <página>        panel expandido con pestañas
Item {
    id: root

    property alias body: body
    property alias trigger: trigger

    property string page: ""
    property string peekMode: ""
    property var toastNotif: null
    property bool ready: false

    readonly property string mode: page !== "" ? page : (peekMode !== "" ? peekMode : "idle")
    readonly property bool expanded: page !== ""
    property string shownMode: "idle"

    readonly property int pageWidth: 620
    readonly property int headerHeight: 68

    // h = alto total de la isla con ese panel abierto (incluye la barra de pestañas)
    readonly property var pages: [
        { id: "home",          icon: "", h: 270 },
        { id: "volume",        icon: "", h: 360 },
        { id: "media",         icon: "", h: 300 },
        { id: "notifications", icon: "", h: 440 },
        { id: "bluetooth",     icon: "", h: 420 },
        { id: "wifi",          icon: "", h: 460 },
        { id: "brightness",    icon: "", h: 230 },
        { id: "kdeconnect",    icon: "", h: 330 },
        { id: "clipboard",     icon: "", h: 460 },
        { id: "wallpapers",    icon: "", h: 400 }
    ]

    focus: true
    Keys.onEscapePressed: close()

    function pageDef(id) {
        for (const p of pages) if (p.id === id) return p
        return null
    }
    function isPage(id) { return pageDef(id) !== null }

    function sizeFor(m) {
        const def = pageDef(m)
        if (def) return Qt.size(pageWidth, def.h)
        if (m === "osd-volume" || m === "osd-brightness") return Qt.size(330, 60)
        if (m === "toast") return Qt.size(460, 92)
        return Media.active ? Qt.size(380, 40) : Qt.size(250, 40)
    }

    function open(id) { if (isPage(id)) page = id }
    function toggle(id) { page = (page === id || !isPage(id)) ? "" : id }
    function close() { page = "" }
    function endPeek() { peekMode = ""; toastNotif = null }
    function peek(m, ms) {
        if (!ready || page !== "") return
        peekMode = m
        peekTimer.interval = ms
        peekTimer.restart()
    }

    onModeChanged: swap.restart()

    // ── Auto-ocultar ──
    readonly property bool hoverActive: bodyHover.hovered || triggerHover.hovered
    readonly property bool wantShown: !Config.autoHide || hoverActive || expanded || peekMode !== ""
    property bool shown: true

    onWantShownChanged: {
        if (wantShown) { hideTimer.stop(); shown = true }
        else hideTimer.restart()
    }
    Component.onCompleted: if (!wantShown) hideTimer.restart()

    Timer { id: hideTimer; interval: Config.hideDelay; onTriggered: root.shown = root.wantShown }

    // Franja invisible en el borde: al pasar el cursor, la isla sale
    Item {
        id: trigger
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        width: 320
        height: 8
        HoverHandler { id: triggerHover }
    }

    Timer { id: peekTimer; onTriggered: root.endPeek() }
    // Evita que el OSD salte al arrancar, cuando PipeWire reporta sus valores iniciales
    Timer { interval: 3000; running: true; onTriggered: root.ready = true }

    Connections {
        target: Audio
        function onChanged() { root.peek("osd-volume", 1600) }
    }
    Connections {
        target: Brightness
        function onChangedExternally() { root.peek("osd-brightness", 1600) }
    }
    Connections {
        target: Notifs
        function onIncoming(n) {
            root.toastNotif = n
            root.peek("toast", 5000)
        }
    }

    Component { id: cIdle;   IdleView {} }
    Component { id: cOsdVol; OsdView { kind: "volume" } }
    Component { id: cOsdBri; OsdView { kind: "brightness" } }
    Component { id: cToast;  ToastView { n: root.toastNotif } }
    Component { id: cHome;   HomePage {} }
    Component { id: cVolume; VolumePage {} }
    Component { id: cMedia;  MediaPage {} }
    Component { id: cNotifs; NotificationsPage {} }
    Component { id: cBt;     BluetoothPage {} }
    Component { id: cWifi;   WifiPage {} }
    Component { id: cBright; BrightnessPage {} }
    Component { id: cKde;    KdeConnectPage {} }
    Component { id: cClip;   ClipboardPage { onDone: root.close() } }
    Component { id: cWall;   WallpapersPage {} }

    function componentFor(m) {
        switch (m) {
        case "home": return cHome
        case "volume": return cVolume
        case "media": return cMedia
        case "notifications": return cNotifs
        case "bluetooth": return cBt
        case "wifi": return cWifi
        case "brightness": return cBright
        case "kdeconnect": return cKde
        case "clipboard": return cClip
        case "wallpapers": return cWall
        case "osd-volume": return cOsdVol
        case "osd-brightness": return cOsdBri
        case "toast": return cToast
        default: return cIdle
        }
    }

    Rectangle {
        id: body

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: root.shown ? Config.edgeGap : -(height - 6)
        width: root.sizeFor(root.mode).width
        height: root.sizeFor(root.mode).height
        radius: Config.radius
        color: Theme.glass
        border.width: 1
        border.color: Theme.glassEdge
        clip: true

        Behavior on width  { NumberAnimation { duration: 440; easing.type: Easing.OutBack; easing.overshoot: 0.9 } }
        Behavior on height { NumberAnimation { duration: 440; easing.type: Easing.OutBack; easing.overshoot: 0.9 } }
        Behavior on color  { ColorAnimation { duration: 400 } }
        Behavior on anchors.bottomMargin { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }

        HoverHandler { id: bodyHover }

        Glass {
            anchors.fill: parent
            radius: body.radius
        }

        // Clics sobre la isla cuando está compacta o mostrando un aviso
        MouseArea {
            anchors.fill: parent
            enabled: !root.expanded
            acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
            onClicked: mouse => {
                if (mouse.button === Qt.MiddleButton) {
                    if (Media.active) Media.active.togglePlaying()
                } else if (mouse.button === Qt.RightButton) {
                    if (root.peekMode !== "") root.endPeek()
                    else root.open("notifications")
                } else {
                    root.open(root.peekMode === "toast" ? "notifications" : "home")
                }
            }
            onWheel: wheel => Audio.setVolume(Audio.volume + (wheel.angleDelta.y > 0 ? 0.05 : -0.05))
        }

        // Barra de pestañas
        Row {
            id: tabs
            y: 14
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 6
            opacity: root.expanded ? 1 : 0
            visible: opacity > 0.01

            Behavior on opacity { NumberAnimation { duration: 220 } }

            Repeater {
                model: root.pages
                delegate: IconButton {
                    required property var modelData
                    icon: modelData.icon
                    active: root.page === modelData.id
                    onClicked: root.page = modelData.id

                    Rectangle {
                        visible: modelData.id === "notifications" && Notifs.count > 0
                        x: parent.width - 13
                        y: 2
                        width: 11
                        height: 11
                        radius: 5.5
                        color: Theme.danger
                        border.width: 2
                        border.color: Theme.bg
                    }
                }
            }
        }

        // Contenido (tamaño fijo para que se "revele" sin reacomodarse mientras crece)
        Item {
            id: content

            readonly property int topPad: root.isPage(root.shownMode) ? root.headerHeight : 0

            anchors.horizontalCenter: parent.horizontalCenter
            y: topPad
            width: root.sizeFor(root.shownMode).width
            height: root.sizeFor(root.shownMode).height - topPad

            Loader {
                anchors.fill: parent
                sourceComponent: root.componentFor(root.shownMode)
            }
        }

        SequentialAnimation {
            id: swap
            NumberAnimation { target: content; property: "opacity"; to: 0; duration: 110 }
            ScriptAction { script: root.shownMode = root.mode }
            NumberAnimation { target: content; property: "opacity"; to: 1; duration: 200 }
        }
    }
}
