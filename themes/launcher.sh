#!/bin/sh
# Genera imagen única y paleta desde pywal y abre rofi (Estilo HyDE 4).
# Uso: launcher.sh [drun|filebrowser|window|run]

THEME="$HOME/.config/rofi/themes/esrael_2.rasi"
CACHE="$HOME/.cache/wal"
MODE="${1:-drun}"

mkdir -p "$CACHE"

# 1. Leer wallpaper y colores de pywal de una sola pasada
wall=$(cat "$CACHE/wal" 2>/dev/null)
stamp="$wall $(stat -c %Y "$wall" 2>/dev/null)"

# 2. Generar UNA sola imagen ajustada a la ventana (sin blur pesado o con blur ligero)
# Nota: Cambia 800x500 por el tamaño exacto de tu window en esrael_2.rasi
if [ -f "$wall" ] && [ "$stamp" != "$(cat "$CACHE/rofi-stamp" 2>/dev/null)" ]; then
    im=$(command -v magick || command -v convert)
    if [ -n "$im" ]; then
        "$im" -define jpeg:size=1600x1000 "${wall}[0]" \
            -resize 800x500^ \
            -gravity center \
            -extent 800x500 \
            "$CACHE/rofi-bg.png" && \
        printf '%s\n' "$stamp" > "$CACHE/rofi-stamp"
    fi
fi

# 3. Extraer paleta y calcular acento en una sola lectura de archivo con awk
eval "$(awk '
    NR == 1 { bg = $0 }
    NR == 8 { fg = $0 }
    NR >= 2 && NR <= 7 {
        c = substr($0, 2)
        r = strtonum("0x" substr(c, 1, 2))
        g = strtonum("0x" substr(c, 3, 2))
        b = strtonum("0x" substr(c, 5, 2))
        lum = int((299*r + 587*g + 114*b) / 1000)
        if (lum > best) { best = lum; accent = $0 }
    }
    END {
        if (!bg) bg = "#1a1b26"
        if (!fg) fg = "#c0caf5"
        if (!accent) accent = fg
        printf "bg=%s\nfg=%s\naccent=%s\n", bg, fg, accent
    }
' best=110 "$CACHE/colors" 2>/dev/null)"

cat > "$CACHE/rofi-hyde.rasi" <<RASI
* {
    main-bg:   ${bg}cc;
    main-fg:   ${fg};
    main-br:   ${accent};
    select-bg: ${accent};
    select-fg: ${bg};
    wall-img:  url("$CACHE/rofi-bg.png", height);
}
RASI

# 4. Ejecutar rofi AL FINAL, cuando imagen y colores ya están listos
exec rofi \
    -show "$MODE" \
    -show-icons \
    -theme "$THEME"
