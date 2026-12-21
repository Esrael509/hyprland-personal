#!/usr/bin/env bash
# Uso: set-wallpaper.sh /ruta/a/imagen
# 1) genera la paleta con pywal  2) pone el fondo con awww (o swww)
# Quickshell detecta el cambio en ~/.cache/wal/colors.json y se recolorea solo.

img="$(realpath -- "${1:-}" 2>/dev/null)"
[ -f "$img" ] || { echo "No existe la imagen: ${1:-}" >&2; exit 1; }

# -n = pywal NO toca el fondo (lo hace awww), -q = silencioso
if command -v wal >/dev/null 2>&1; then
    wal -i "$img" -n -q
    # Con config en Lua, los bordes solo se actualizan al recargar
    if [ -f "$HOME/.config/hypr/hyprland.lua" ] && command -v hyprctl >/dev/null 2>&1; then
        hyprctl reload >/dev/null 2>&1
    fi
fi

if command -v awww >/dev/null 2>&1; then
    W=awww; D=awww-daemon
elif command -v swww >/dev/null 2>&1; then
    W=swww; D=swww-daemon
else
    echo "Instala awww (o swww) para poner el fondo." >&2
    exit 1
fi

if ! pgrep -x "$D" >/dev/null 2>&1; then
    setsid -f "$D" >/dev/null 2>&1
    sleep 0.7
fi

"$W" img "$img" --transition-type grow --transition-pos top --transition-duration 1.4 --transition-fps 60

