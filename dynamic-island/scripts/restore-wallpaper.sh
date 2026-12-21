#!/usr/bin/env bash
# Restaura el último wallpaper al iniciar sesión (o elige uno al azar la primera vez).

dir="$(dirname "$(realpath "$0")")"
img=""
[ -f "$HOME/.cache/wal/wal" ] && img="$(cat "$HOME/.cache/wal/wal")"

if [ ! -f "$img" ]; then
    img="$(find "$HOME/Imágenes/wallpapers" -maxdepth 2 -type f \
        \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) 2>/dev/null | shuf -n1)"
fi

[ -f "$img" ] && exec bash "$dir/set-wallpaper.sh" "$img"
