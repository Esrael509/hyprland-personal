.pragma library

// Small calculator: recursive-descent parser, no eval().
// Supports + - * / % ^ (**), parentheses, unary minus, constants and functions.

const FUNCS = {
    sqrt: Math.sqrt, cbrt: Math.cbrt,
    sin: Math.sin, cos: Math.cos, tan: Math.tan,
    asin: Math.asin, acos: Math.acos, atan: Math.atan,
    ln: Math.log, log: Math.log10, log2: Math.log2, exp: Math.exp,
    abs: Math.abs, round: Math.round, floor: Math.floor, ceil: Math.ceil
}
const CONSTS = { pi: Math.PI, e: Math.E, tau: 2 * Math.PI }

function tokenize(s) {
    const t = []
    let i = 0
    while (i < s.length) {
        const c = s.charAt(i)
        if (c === " ") { i++; continue }
        if (/[0-9.]/.test(c)) {
            let j = i
            while (j < s.length && /[0-9.]/.test(s.charAt(j))) j++
            const str = s.slice(i, j)
            if (!/^(\d+\.?\d*|\.\d+)$/.test(str)) return null
            t.push({ n: parseFloat(str) })
            i = j
            continue
        }
        if (/[a-z]/.test(c)) {
            let j = i
            while (j < s.length && /[a-z0-9]/.test(s.charAt(j))) j++
            t.push({ id: s.slice(i, j) })
            i = j
            continue
        }
        if ("+-*/%^(),".indexOf(c) >= 0) { t.push({ op: c }); i++; continue }
        return null
    }
    return t
}

function format(v) {
    return String(Number(v.toPrecision(12)))
}

// Returns { value, text } or null when the input is not a real expression
function evaluate(src) {
    const s = src.toLowerCase().replace(/×/g, "*").replace(/÷/g, "/").replace(/\*\*/g, "^")
    const toks = tokenize(s)
    if (!toks || toks.length === 0) return null

    let p = 0
    let hasOp = false

    function isOp(c) { const t = toks[p]; return !!t && t.op === c }

    function expr() {
        let v = term()
        while (isOp("+") || isOp("-")) {
            const o = toks[p++].op
            hasOp = true
            const r = term()
            v = o === "+" ? v + r : v - r
        }
        return v
    }
    function term() {
        let v = unary()
        while (isOp("*") || isOp("/") || isOp("%")) {
            const o = toks[p++].op
            hasOp = true
            const r = unary()
            v = o === "*" ? v * r : (o === "/" ? v / r : v % r)
        }
        return v
    }
    function unary() {
        if (isOp("-")) { p++; return -unary() }
        if (isOp("+")) { p++; return unary() }
        return power()
    }
    function power() {
        const b = atom()
        if (isOp("^")) {
            p++
            hasOp = true
            return Math.pow(b, unary())
        }
        return b
    }
    function atom() {
        const t = toks[p++]
        if (!t) throw new Error("eof")
        if (t.n !== undefined) return t.n
        if (t.op === "(") {
            const v = expr()
            if (!isOp(")")) throw new Error("paren")
            p++
            return v
        }
        if (t.id) {
            if (FUNCS[t.id] && isOp("(")) {
                p++
                const a = expr()
                if (!isOp(")")) throw new Error("paren")
                p++
                hasOp = true
                return FUNCS[t.id](a)
            }
            if (CONSTS[t.id] !== undefined) return CONSTS[t.id]
        }
        throw new Error("token")
    }

    try {
        const v = expr()
        if (p !== toks.length || !hasOp || !isFinite(v)) return null
        return { value: v, text: format(v) }
    } catch (e) {
        return null
    }
}
