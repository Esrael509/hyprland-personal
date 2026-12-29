.pragma library

// Initials of a name: "Visual Studio Code" -> "vsc"
function initials(s) {
    return s.split(/[\s\-_.]+/).map(w => w.charAt(0)).join("")
}

// Score of query q against string s (both lowercase). 0 = no match, 100 = exact.
// With fuzzy = true it also tries initials and in-order subsequences.
function score(q, s, fuzzy) {
    if (!s) return 0
    if (s === q) return 100
    if (s.startsWith(q)) return 90

    const i = s.indexOf(q)
    if (i > 0) {
        const c = s.charAt(i - 1)
        return (c === " " || c === "-" || c === "_" || c === ".") ? 75 : 50
    }

    if (!fuzzy || q.length < 2) return 0
    if (initials(s).startsWith(q)) return 65

    let qi = 0, last = -2, bonus = 0
    for (let si = 0; si < s.length && qi < q.length; si++) {
        if (s.charAt(si) === q.charAt(qi)) {
            if (si === last + 1) bonus += 3
            last = si
            qi++
        }
    }
    return qi === q.length ? 20 + Math.min(bonus, 20) : 0
}
