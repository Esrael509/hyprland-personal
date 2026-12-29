import QtQuick
import QtQuick.Layouts

// The launcher body: a rounded "island" that grows from a small pill into the
// full search box, then stretches downward as results appear.
Item {
    id: root

    property bool open: false

    readonly property bool animating: body.opacity > 0.01
    readonly property int count: Search.results.length
    readonly property int rowH: Config.rowHeight
    readonly property int rowGap: 3
    readonly property int barH: Config.barHeight
    readonly property int pad: 6
    readonly property int footerH: 26
    readonly property int listH: count > 0 ? Math.min(count, Config.maxRows) * (rowH + rowGap) - rowGap : 0
    readonly property int bodyH: barH + (count > 0 ? pad + listH + pad + footerH : 0)
    readonly property var currentItem: list.currentIndex >= 0 ? Search.results[list.currentIndex] : null

    signal closeRequested()

    function reset(t) {
        input.text = t
        input.cursorPosition = input.text.length
        Search.query = t
        Search.refresh()
        list.currentIndex = 0
        focusTimer.restart()
    }

    function move(d) {
        if (count === 0) return
        if (Math.abs(d) === 1) list.currentIndex = (list.currentIndex + d + count) % count
        else list.currentIndex = Math.max(0, Math.min(count - 1, list.currentIndex + d))
        list.positionViewAtIndex(list.currentIndex, ListView.Contain)
    }

    function activate(alt) {
        if (list.currentIndex >= 0) Search.run(Search.results[list.currentIndex], alt)
    }

    Timer { id: focusTimer; interval: 30; onTriggered: input.forceActiveFocus() }

    Connections {
        target: Search
        function onResultsChanged() {
            list.currentIndex = 0
            list.positionViewAtBeginning()
        }
    }

    // Dimmed backdrop; clicking it closes the launcher
    Rectangle {
        anchors.fill: parent
        color: "transparent"
        opacity: root.open ? 1 : 0

        Behavior on opacity { NumberAnimation { duration: 200 } }

        MouseArea {
            anchors.fill: parent
            onClicked: root.closeRequested()
        }
    }

    Rectangle {
        id: body

        anchors.horizontalCenter: parent.horizontalCenter
        // Centered on the screen (the 0.5 px-safe rounding avoids blurry text)
        y: Math.round(Config.keepBarFixed ? (parent.height - root.barH) / 2 : (parent.height - height) / 2)
        width: root.open ? Config.width : 200
        height: root.open ? root.bodyH : root.barH
        radius: Config.radius
        color: Theme.glass
        border.width: 1
        border.color: Theme.glassEdge
        clip: true
        opacity: root.open ? 1 : 0
        scale: root.open ? 1 : 0.94
        transformOrigin: Item.Top

        Behavior on width   { NumberAnimation { duration: 420; easing.type: Easing.OutBack; easing.overshoot: 0.8 } }
        Behavior on height  { NumberAnimation { duration: 380; easing.type: Easing.OutBack; easing.overshoot: 0.7 } }
        Behavior on opacity { NumberAnimation { duration: 180 } }
        Behavior on scale   { NumberAnimation { duration: 380; easing.type: Easing.OutBack; easing.overshoot: 1.2 } }
        Behavior on color   { ColorAnimation { duration: 400 } }

        Glass {
            anchors.fill: parent
            radius: body.radius
        }

        // Swallow clicks so they don't reach the backdrop
        MouseArea { anchors.fill: parent }

        // ── Search bar ──
        Item {
            id: bar
            width: parent.width
            height: root.barH

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 20
                anchors.rightMargin: 16
                spacing: 12

                Glyph {
                    text: "\uf002"
                    font.pixelSize: 17
                    color: Theme.primary
                }

                TextInput {
                    id: input
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                    color: Theme.fg
                    selectionColor: Theme.primary
                    selectedTextColor: Theme.bg
                    font.family: Config.font
                    font.pixelSize: 17
                    clip: true
                    onTextChanged: Search.query = text

                    Txt {
                        visible: input.text === ""
                        text: "Search apps, files, math…"
                        font.pixelSize: 17
                        color: Theme.muted
                    }

                    Keys.onPressed: event => {
                        const ctrl = (event.modifiers & Qt.ControlModifier) !== 0
                        if (event.key === Qt.Key_Down || event.key === Qt.Key_Tab
                                || (ctrl && (event.key === Qt.Key_J || event.key === Qt.Key_N))) {
                            root.move(1); event.accepted = true
                        } else if (event.key === Qt.Key_Up || event.key === Qt.Key_Backtab
                                || (ctrl && (event.key === Qt.Key_K || event.key === Qt.Key_P))) {
                            root.move(-1); event.accepted = true
                        } else if (event.key === Qt.Key_PageDown) {
                            root.move(Config.maxRows); event.accepted = true
                        } else if (event.key === Qt.Key_PageUp) {
                            root.move(-Config.maxRows); event.accepted = true
                        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                            root.activate((event.modifiers & Qt.ShiftModifier) !== 0)
                            event.accepted = true
                        } else if (event.key === Qt.Key_Escape) {
                            root.closeRequested(); event.accepted = true
                        }
                    }
                }

                // Shows which mode the prefix switched on (Files, Command…)
                Rectangle {
                    visible: Search.modeLabel !== ""
                    implicitWidth: modeText.implicitWidth + 20
                    implicitHeight: 24
                    radius: height / 2
                    color: Theme.primary

                    Txt {
                        id: modeText
                        anchors.centerIn: parent
                        text: Search.modeLabel
                        font.pixelSize: 12
                        font.bold: true
                        color: Theme.bg
                    }
                }
            }
        }

        // ── Results ──
        Rectangle {
            visible: root.count > 0
            x: 16
            y: root.barH
            width: parent.width - 32
            height: 1
            color: Theme.outline
            opacity: 0.5
        }

        ListView {
            id: list
            x: 8
            y: root.barH + root.pad
            width: parent.width - 16
            height: root.listH
            clip: true
            spacing: root.rowGap
            model: Search.results
            currentIndex: 0
            boundsBehavior: Flickable.StopAtBounds

            delegate: ResultRow {
                required property var modelData
                required property int index
                width: list.width
                item: modelData
                current: ListView.isCurrentItem
                onHovered: list.currentIndex = index
                onActivated: {
                    list.currentIndex = index
                    root.activate(false)
                }
            }
        }

        // ── Footer with key hints ──
        Row {
            visible: root.count > 0
            x: 20
            y: root.barH + root.pad + root.listH + root.pad
            height: root.footerH
            spacing: 16

            Txt { text: "↑↓ select"; font.pixelSize: 10; color: Theme.muted; height: parent.height }
            Txt { text: "↵ open";    font.pixelSize: 10; color: Theme.muted; height: parent.height }
            Txt {
                visible: root.currentItem !== null && root.currentItem.kind === "file"
                text: "⇧↵ show in folder"
                font.pixelSize: 10
                color: Theme.muted
                height: parent.height
            }
            Txt { text: "esc close"; font.pixelSize: 10; color: Theme.muted; height: parent.height }
        }
    }
}
