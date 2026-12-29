#!/usr/bin/env bash
# File search for the launcher.  Usage: files.sh <term>
# Uses fd when installed (fast), otherwise falls back to find.
q="$1"
[ -n "$q" ] || exit 0

if command -v fd >/dev/null 2>&1; then
    exec fd -F -i --max-results 40 --exclude node_modules --exclude .cache -- "$q" "$HOME"
else
    find "$HOME" -maxdepth 6 -iname "*${q}*" -not -path '*/.*' 2>/dev/null | head -n 40
fi
