pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "Fuzzy.js" as Fuzzy
import "Calc.js" as Calc

// Turns the text typed in the search box into a ranked list of results,
// and knows how to run each kind of result.
//
// Modes (by prefix):
//   <text>        apps, calculator, system actions, URLs, web search
//   > <command>   run a shell command
//   / <name>      search files   (also "f <name>")
//   cb <text>     clipboard history   (also "v <text>")
//   yt <terms>    web search with an engine key (see Config.engines)
Singleton {
    id: root

    property string query: ""
    property var results: []
    property string mode: "apps"
    property string armedId: ""

    property var fileHits: []
    property var clipItems: []
    property bool filePending: false

    readonly property string modeLabel:
        ({ apps: "", files: "Files", cmd: "Command", clip: "Clipboard", web: "Web" })[mode] || ""

    // Emitted after an item ran, so the UI can close
    signal ran()

    readonly property var system: [
        { id: "lock",     title: "Lock Screen", subtitle: "Lock the session",     glyph: "\uf023", words: ["lock", "screen"],
          cmd: "command -v hyprlock >/dev/null && hyprlock || loginctl lock-session", confirm: false },
        { id: "sleep",    title: "Sleep",       subtitle: "Suspend to RAM",        glyph: "\uf186", words: ["sleep", "suspend"],
          cmd: "systemctl suspend", confirm: false },
        { id: "logout",   title: "Log Out",     subtitle: "End the session",       glyph: "\uf08b", words: ["logout", "log out", "exit"],
          cmd: "loginctl terminate-user \"$USER\"", confirm: true },
        { id: "reboot",   title: "Restart",     subtitle: "Reboot the computer",   glyph: "\uf021", words: ["restart", "reboot"],
          cmd: "systemctl reboot", confirm: true },
        { id: "poweroff", title: "Shut Down",   subtitle: "Power off the computer", glyph: "\uf011", words: ["shutdown", "shut down", "power off", "poweroff"],
          cmd: "systemctl poweroff", confirm: true }
    ]

    // ───────────── helpers ─────────────

    function fileTerm() { return root.query.replace(/^(\/|f\s)\s*/i, "").trim() }

    function dirname(p) {
        const d = p.replace(/\/[^\/]*\/?$/, "")
        return d === "" ? "/" : d
    }

    function isUrl(q) {
        if (/\s/.test(q)) return false
        if (/^https?:\/\/\S+$/i.test(q) || /^www\.\S+\.\S+$/i.test(q)) return true
        return /^[\w-]+(\.[\w-]+)*\.(com|org|net|io|dev|app|co|mx|es|ai|me|tv|gg|xyz|info|edu|gov)(\/\S*)?$/i.test(q)
    }

    function searchUrl(key, terms) {
        return Config.engines[key].url.replace("%s", encodeURIComponent(terms))
    }

    function termArgs(args) {
        const base = Config.terminal.split("/").pop()
        if (base === "kitty" || base === "foot") return [Config.terminal].concat(args)
        if (base === "wezterm") return [Config.terminal, "start", "--"].concat(args)
        return [Config.terminal, "-e"].concat(args)
    }

    function launch(e) {
        if (e.runInTerminal) Quickshell.execDetached(termArgs(e.command))
        else e.execute()
    }

    function appItem(e, subtitle) {
        return {
            kind: "app", id: "app:" + e.id, title: e.name,
            subtitle: subtitle || e.genericName || e.comment || "",
            label: "Application", icon: e.icon, glyph: "\uf135", entry: e
        }
    }

    function fileItem(p) {
        const isDir = p.endsWith("/")
        const clean = isDir ? p.slice(0, -1) : p
        const slash = clean.lastIndexOf("/")
        let dir = clean.slice(0, slash)
        if (dir.startsWith(Config.home)) dir = "~" + dir.slice(Config.home.length)
        return {
            kind: "file", id: "file:" + p, title: clean.slice(slash + 1), subtitle: dir || "/",
            label: isDir ? "Folder" : "File", glyph: isDir ? "\uf07b" : "\uf15b", payload: clean
        }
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

    // ───────────── ranking ─────────────

    function compute() {
        const raw = root.query
        const q = raw.trim()
        let out = []
        let m = "apps"

        if (raw.startsWith(">")) {
            m = "cmd"
            const c = raw.slice(1).trim()
            if (c) out.push({ kind: "cmd", id: "cmd:" + c, title: c, subtitle: "Run in shell",
                              label: "Command", glyph: "\uf120", payload: c })

        } else if (/^(\/|f\s)/i.test(raw)) {
            m = "files"
            out = root.fileHits.map(p => root.fileItem(p))

        } else if (/^(cb|v)\s/i.test(raw)) {
            m = "clip"
            const t = raw.replace(/^(cb|v)\s+/i, "").toLowerCase()
            out = root.clipItems
                .filter(i => t === "" || i.text.toLowerCase().indexOf(t) !== -1)
                .slice(0, 30)
                .map(i => ({
                    kind: "clip", id: "clip:" + i.id,
                    title: i.image ? "Image" : i.text.replace(/\s+/g, " ").slice(0, 120),
                    subtitle: "Press Enter to copy", label: "Clipboard",
                    glyph: i.image ? "\uf03e" : "\uf0c5", payload: i.id
                }))

        } else {
            const bang = /^([a-z]+)\s+(.+)$/i.exec(q)
            if (bang && Config.engines[bang[1].toLowerCase()]) {
                m = "web"
                const key = bang[1].toLowerCase()
                out.push({ kind: "web", id: "web:" + key + ":" + bang[2],
                           title: "Search " + Config.engines[key].name + " for “" + bang[2] + "”",
                           subtitle: "Open in browser", label: "Web", glyph: "\uf002",
                           payload: root.searchUrl(key, bang[2]) })
            } else {
                // calculator
                const calc = q ? Calc.evaluate(q) : null
                if (calc) out.push({ kind: "calc", id: "calc", title: calc.text, subtitle: q + "  =   (Enter copies)",
                                     label: "Calculator", glyph: "\uf1ec", payload: calc.text })

                // apps
                const entries = DesktopEntries.applications.values.filter(e => !e.noDisplay)
                if (q === "") {
                    entries.filter(e => History.count(e.id) > 0)
                        .sort((a, b) => History.count(b.id) - History.count(a.id))
                        .slice(0, 6)
                        .forEach(e => out.push(root.appItem(e, "Recent")))
                } else {
                    const ql = q.toLowerCase()
                    const scored = []
                    entries.forEach(e => {
                        const s = root.scoreApp(e, ql)
                        if (s > 0) scored.push({ e: e, s: s })
                    })
                    scored.sort((a, b) => (b.s - a.s) || a.e.name.localeCompare(b.e.name))
                    scored.slice(0, 7).forEach(x => out.push(root.appItem(x.e)))

                    // system actions
                    if (q.length >= 2) {
                        root.system.forEach(s => {
                            if (s.words.some(w => w.startsWith(ql)))
                                out.push({ kind: "system", id: "sys:" + s.id, title: s.title, subtitle: s.subtitle,
                                           label: "System", glyph: s.glyph, payload: s.cmd, confirm: s.confirm })
                        })
                    }

                    // URL / web fallback
                    if (root.isUrl(q))
                        out.push({ kind: "url", id: "url", title: "Open " + q, subtitle: "Open in browser",
                                   label: "Web", glyph: "\uf0ac",
                                   payload: /^https?:\/\//i.test(q) ? q : "https://" + q })
                    out.push({ kind: "web", id: "web:" + q, title: "Search the web for “" + q + "”",
                               subtitle: Config.engines[Config.defaultEngine].name, label: "Web", glyph: "\uf002",
                               payload: root.searchUrl(Config.defaultEngine, q) })
                }
            }
        }

        root.mode = m
        root.results = out
    }

    // ───────────── running ─────────────

    function run(item, alt) {
        if (!item) return

        // Dangerous actions need Enter twice
        if (item.confirm && root.armedId !== item.id) {
            root.armedId = item.id
            return
        }

        switch (item.kind) {
        case "app":
            root.launch(item.entry)
            History.bump(item.entry.id)
            break
        case "calc":
            Quickshell.execDetached(["wl-copy", item.payload])
            break
        case "url":
        case "web":
            Quickshell.execDetached(["xdg-open", item.payload])
            break
        case "file":
            Quickshell.execDetached(["xdg-open", alt ? root.dirname(item.payload) : item.payload])
            break
        case "cmd":
        case "system":
            Quickshell.execDetached(["sh", "-c", item.payload])
            break
        case "clip":
            Quickshell.execDetached(["sh", "-c", "cliphist decode \"$1\" | wl-copy", "sh", item.payload])
            break
        }
        root.ran()
    }

    // Called by the UI every time the launcher opens
    function refresh() {
        root.armedId = ""
        if (!clipProc.running) clipProc.running = true
        root.compute()
    }

    function startFiles() {
        if (fileProc.running) { root.filePending = true; return }
        const t = root.fileTerm()
        if (t.length < 2) { root.fileHits = []; root.compute(); return }
        fileProc.command = ["bash", Quickshell.shellPath("scripts/files.sh"), t]
        fileProc.running = true
    }

    onQueryChanged: {
        root.armedId = ""
        if (/^(\/|f\s)/i.test(root.query)) fileTimer.restart()
        root.compute()
    }

    Component.onCompleted: root.compute()

    Connections {
        target: DesktopEntries.applications
        function onValuesChanged() { root.compute() }
    }

    Timer { id: fileTimer; interval: 160; onTriggered: root.startFiles() }

    Process {
        id: fileProc
        stdout: StdioCollector {
            onStreamFinished: {
                if (root.filePending) return
                root.fileHits = text.split("\n").filter(l => l).slice(0, 40)
                root.compute()
            }
        }
        onExited: {
            if (root.filePending) {
                root.filePending = false
                root.startFiles()
            }
        }
    }

    Process {
        id: clipProc
        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                const out = []
                text.split("\n").forEach(l => {
                    const i = l.indexOf("\t")
                    if (i < 0) return
                    const t = l.slice(i + 1)
                    out.push({ id: l.slice(0, i), text: t, image: t.startsWith("[[ binary data") })
                })
                root.clipItems = out.slice(0, 80)
                if (root.mode === "clip") root.compute()
            }
        }
    }
}
