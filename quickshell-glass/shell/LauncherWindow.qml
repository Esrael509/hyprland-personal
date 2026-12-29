import QtQuick
import Quickshell
import Quickshell.Wayland

// App-grid launcher: search box on top, icon grid below.
PanelWindow {
    id: win

    property bool open: false
    property var targetScreen: Quickshell.screens[0]

    readonly property int cols: 6

    signal closeRequested()

    screen: targetScreen
    visible: open || panel.animating
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    WlrLayershell.namespace: "glass-launcher"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: win.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    onOpenChanged: {
        if (!open) return
        input.text = ""
        Apps.query = ""
        Apps.refresh()
        grid.currentIndex = 0
        grid.positionViewAtBeginning()
        focusTimer.restart()
    }

    function move(d) {
        const n = Apps.results.length
        if (n === 0) return
        grid.currentIndex = Math.max(0, Math.min(n - 1, grid.currentIndex + d))
        grid.positionViewAtIndex(grid.currentIndex, GridView.Contain)
    }

    function launchCurrent() {
        if (grid.currentIndex >= 0 && grid.currentIndex < Apps.results.length)
            Apps.launch(Apps.results[grid.currentIndex])
    }

    Timer { id: focusTimer; interval: 30; onTriggered: input.forceActiveFocus() }

    Connections {
        target: Apps
        function onResultsChanged() {
            grid.currentIndex = 0
            grid.positionViewAtBeginning()
        }
        function onLaunched() { if (win.open) win.closeRequested() }
    }

    // Dimmed backdrop; clicking it closes the launcher
    Rectangle {
        anchors.fill: parent
        color: "transparent"
        opacity: win.open ? 1 : 0

        Behavior on opacity { NumberAnimation { duration: 200 } }

        MouseArea {
            anchors.fill: parent
            onClicked: win.closeRequested()
        }
    }

    GlassPanel {
        id: panel

        anchors.centerIn: parent
        open: win.open
        contentW: 600
        contentH: 420

        // ── Search bar ──
        Rectangle {
            id: bar
            x: 22
            y: 20
            width: parent.width - 44
            height: 48
            radius: height / 2
            color: Theme.surface
            border.width: 1
            border.color: Qt.rgba(Theme.fg.r, Theme.fg.g, Theme.fg.b, 0.10)

            Glyph {
                id: searchIcon
                x: 16
                anchors.verticalCenter: parent.verticalCenter
                text: "\uf002"
                font.pixelSize: 17
                color: Theme.primary
            }

            TextInput {
                id: input
                anchors.left: searchIcon.right
                anchors.leftMargin: 10
                anchors.right: countLabel.left
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.fg
                selectionColor: Theme.primary
                selectedTextColor: Theme.bg
                font.family: Config.font
                font.pixelSize: 17
                clip: true
                onTextChanged: Apps.query = text

                Txt {
                    visible: input.text === ""
                    text: "Search applications…"
                    font.pixelSize: 17
                    color: Theme.muted
                }

                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Right) { win.move(1); event.accepted = true }
                    else if (event.key === Qt.Key_Left) { win.move(-1); event.accepted = true }
                    else if (event.key === Qt.Key_Down) { win.move(win.cols); event.accepted = true }
                    else if (event.key === Qt.Key_Up) { win.move(-win.cols); event.accepted = true }
                    else if (event.key === Qt.Key_Tab) { win.move(1); event.accepted = true }
                    else if (event.key === Qt.Key_Backtab) { win.move(-1); event.accepted = true }
                    else if (event.key === Qt.Key_PageDown) { win.move(win.cols * 3); event.accepted = true }
                    else if (event.key === Qt.Key_PageUp) { win.move(-win.cols * 3); event.accepted = true }
                    else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) { win.launchCurrent(); event.accepted = true }
                    else if (event.key === Qt.Key_Escape) { win.closeRequested(); event.accepted = true }
                }
            }

            Txt {
                id: countLabel
                anchors.right: parent.right
                anchors.rightMargin: 18
                anchors.verticalCenter: parent.verticalCenter
                text: Apps.results.length + " apps"
                font.pixelSize: 11
                color: Theme.muted
            }
        }

        // ── App grid ──
        GridView {
            id: grid
            x: 14
            y: 86
            width: parent.width - 28
            height: parent.height - 86 - 14
            cellWidth: Math.floor(width / win.cols)
            cellHeight: 92
            clip: true
            model: Apps.results
            currentIndex: 0
            boundsBehavior: Flickable.StopAtBounds

            delegate: Item {
                id: cell

                required property var modelData
                required property int index

                readonly property bool current: GridView.isCurrentItem
                readonly property string iconPath: {
                    if (!modelData.icon) return ""
                    if (modelData.icon.startsWith("/")) return "file://" + modelData.icon
                    return Quickshell.iconPath(modelData.icon, true) || ""
                }

                width: grid.cellWidth
                height: grid.cellHeight

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 4
                    radius: Config.radiusInner + 4
                    color: cell.current ? Theme.surfaceHi : "transparent"
                    border.width: cell.current ? 1 : 0
                    border.color: Theme.outline

                    Behavior on color { ColorAnimation { duration: 110 } }
                }

                Item {
                    id: iconBox
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 16
                    width: 44
                    height: 44
                    scale: cell.current ? 1.06 : 1

                    Behavior on scale { NumberAnimation { duration: 120 } }

                    Image {
                        anchors.fill: parent
                        visible: cell.iconPath !== ""
                        source: cell.iconPath
                        sourceSize: Qt.size(112, 112)
                        asynchronous: true
                        fillMode: Image.PreserveAspectFit
                    }
                    Rectangle {
                        anchors.fill: parent
                        visible: cell.iconPath === ""
                        radius: 16
                        color: Theme.surface

                        Glyph {
                            anchors.centerIn: parent
                            text: "\uf135"
                            font.pixelSize: 24
                            color: Theme.primary
                        }
                    }
                }

                Txt {
                    x: 8
                    y: 78
                    width: parent.width - 16
                    height: 30
                    text: cell.modelData.name
                    font.pixelSize: 12
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignTop
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPositionChanged: grid.currentIndex = cell.index
                    onClicked: Apps.launch(cell.modelData)
                }
            }

            Txt {
                anchors.centerIn: parent
                visible: grid.count === 0
                text: "No applications found"
                color: Theme.muted
            }
        }
    }
}
