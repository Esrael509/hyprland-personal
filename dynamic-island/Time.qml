pragma Singleton
import QtQuick
import Quickshell

Singleton {
    readonly property string time: Qt.formatDateTime(clock.date, "HH:mm")
    readonly property string date: {
        const s = Qt.locale().toString(clock.date, "dddd d 'de' MMMM")
        return s.charAt(0).toUpperCase() + s.slice(1)
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}
