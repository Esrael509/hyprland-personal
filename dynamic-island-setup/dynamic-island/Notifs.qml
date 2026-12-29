pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

// Servidor de notificaciones. Desactiva mako/dunst/swaync: solo puede haber uno.
Singleton {
    id: root

    property bool dnd: false
    // Más recientes primero
    readonly property var items: server.trackedNotifications.values.slice().reverse()
    readonly property int count: server.trackedNotifications.values.length

    signal incoming(var n)

    function clearAll() {
        const arr = server.trackedNotifications.values.slice()
        arr.forEach(n => n.dismiss())
    }

    NotificationServer {
        id: server
        keepOnReload: true
        actionsSupported: true
        bodyMarkupSupported: true
        imageSupported: true
        onNotification: n => {
            n.tracked = true
            if (!root.dnd) root.incoming(n)
        }
    }
}
