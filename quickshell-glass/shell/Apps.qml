pragma Singleton
import QtQuick
import Quickshell
import "Fuzzy.js" as Fuzzy

// Application list for the launcher: all apps (most used first), or ranked by the search text.
Singleton {
    id: root

    property string query: ""
    property var results: []

    signal launched()

    function termArgs(args) {
        const base = Config.terminal.split("/").pop()
        if (base === "kitty" || base === "foot") return [Config.terminal].concat(args)
        if (base === "wezterm") return [Config.terminal, "start", "--"].concat(args)
        return [Config.terminal, "-e"].concat(args)
    }

    function launch(e) {
        if (e.runInTerminal) Quickshell.execDetached(root.termArgs(e.command))
        else e.execute()
        History.bump(e.id)
        root.launched()
    }

    function scoreApp(e, q) {
        let s = Fuzzy.score(q, (e.name || "").toLowerCase(), true)
        s = Math.max(s, Fuzzy.score(q, (e.genericName || "").toLowerCase(), true) * 0.6)
        s = Math.max(s, Fuzzy.score(q, (e.id || "").toLowerCase(), false) * 0.4)
        s = Math.max(s, Fuzzy.score(q, (e.comment || "").toLowerCase(), false) * 0.3)
        const kws = e.keywords || []
        for (let i = 0; i < kws.length; i++)
            s = Math.max(s, Fuzzy.score(q, String(kws[i]).toLowerCase(), false) * 0.5)
        if (s > 0) s += Math.min(History.count(e.id), 15) * 1.2
        return s
    }

    function compute() {
        const entries = DesktopEntries.applications.values.filter(e => !e.noDisplay)
        const q = root.query.trim().toLowerCase()

        if (q === "") {
            root.results = entries.slice().sort((a, b) =>
                (History.count(b.id) - History.count(a.id)) || a.name.localeCompare(b.name))
            return
        }
        const scored = []
        entries.forEach(e => {
            const s = root.scoreApp(e, q)
            if (s > 0) scored.push({ e: e, s: s })
        })
        scored.sort((a, b) => (b.s - a.s) || a.e.name.localeCompare(b.e.name))
        root.results = scored.map(x => x.e)
    }

    function refresh() { root.compute() }

    onQueryChanged: root.compute()
    Component.onCompleted: root.compute()

    Connections {
        target: DesktopEntries.applications
        function onValuesChanged() { root.compute() }
    }
}
