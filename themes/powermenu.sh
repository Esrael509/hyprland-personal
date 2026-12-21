#!/bin/bash

chosen=$(printf \
"Shutdown\0icon\x1f~/.config/rofi/icons/circle-power.svg\n\
Reboot\0icon\x1f~/.config/rofi/icons/reboot.svg\n\
Suspend\0icon\x1f~/.config/rofi/icons/suspend.svg\n\
Logout\0icon\x1f~/.config/rofi/icons/log-out.svg\n\
Lock\0icon\x1f~/.config/rofi/icons/lock-keyhole.svg\n" | \
rofi -dmenu \
     -theme ~/.config/rofi/themes/powermenu.rasi)
case "$chosen" in
	"Shutdown")
		exec poweroff
		;;
	"Reboot")
		exec reboot
		;;
	"Suspend")
		exec hypridle
		;;
	"Logout")
		exec logout
		;;
	"Lock")
		exec hyprlock
		;;
esac

# Genera imágenes y colores desde pywal y abre rofi.
# Uso: launcher.sh [drun|filebrowser|window|run]
# Requiere ImageMagick.
cache="$HOME/.cache/wal"
mkdir -p "$cache"

wall=$(cat "$cache/wal" 2>/dev/null)
im=$(command -v magick || command -v convert)

if [ -n "$wall" ] && [ -f "$wall" ] && [ -n "$im" ]; then
    stamp="$wall $(stat -c '%Y %s' "$wall" 2>/dev/null)"
    prev_stamp=$(cat "$cache/rofi-stamp" 2>/dev/null)

    if [ "$stamp" != "$prev_stamp" ] || [ ! -f "$cache/rofi-blur.png" ] || [ ! -f "$cache/rofi-thumb.png" ]; then
        "$im" "${wall}[0]" -resize x600 -blur 0x10 "$cache/rofi-blur.png.tmp" &&
        "$im" "${wall}[0]" -resize 600x600^ -gravity center -extent 600x600 "$cache/rofi-thumb.png.tmp" &&
        mv -f "$cache/rofi-blur.png.tmp" "$cache/rofi-blur.png" &&
        mv -f "$cache/rofi-thumb.png.tmp" "$cache/rofi-thumb.png" &&
        printf '%s\n' "$stamp" > "$cache/rofi-stamp"
    fi
fi

# Brillo aproximado (0-255) de un color #rrggbb
lum() {
    h=${1#\#}
    r=${h%????}; b=${h#????}; g=${h#??}; g=${g%??}
    echo $(( (299 * 0x$r + 587 * 0x$g + 114 * 0x$b) / 1000 ))
}

bg=$(sed -n 1p "$cache/colors")
fg=$(sed -n 8p "$cache/colors")
bg=${bg:-#1a1b26}
fg=${fg:-#c0caf5}

# Acento: el color más claro de pywal; si todos son oscuros, el del texto
accent=$fg
best=110
for c in $(sed -n 2,7p "$cache/colors"); do
    l=$(lum "$c")
    [ "$l" -gt "$best" ] && best=$l && accent=$c
done

mkdir -p "$cache"
cat > "$cache/rofi-hyde.rasi" <<RASI
* {
    main-bg:   ${bg}b3;
    main-fg:   ${fg};
    main-br:   ${accent};
    select-bg: ${accent};
    select-fg: ${bg};
}
RASI

# "--prepare" solo genera colores e imágenes (lo usa powermenu.sh)
[ "$1" = "--prepare" ] && exit 0
