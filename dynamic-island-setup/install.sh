#!/usr/bin/env bash
# Instalador de la Dynamic Island para Hyprland + Quickshell
# Uso:  ./install.sh              (instala paquetes en Arch + copia la config)
#       ./install.sh --no-pkgs    (solo copia la config)
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
dest="$HOME/.config/quickshell/dynamic-island"

PKGS=(
    quickshell qt6-declarative qt6-wayland
    pipewire pipewire-pulse wireplumber
    brightnessctl networkmanager bluez bluez-utils
    kdeconnect cliphist wl-clipboard
    python-pywal imagemagick awww
    ttf-jetbrains-mono-nerd ttf-nerd-fonts-symbols
    libnotify procps-ng
)

aur_alias() {
    case "$1" in
        quickshell)  echo quickshell-git ;;
        python-pywal) echo python-pywal16 ;;
        awww)        echo awww-git ;;
        *)           echo "$1" ;;
    esac
}

install_arch() {
    local repo=() aur=() p
    for p in "${PKGS[@]}"; do
        if pacman -Si "$p" >/dev/null 2>&1; then repo+=("$p"); else aur+=("$(aur_alias "$p")"); fi
    done
    echo "==> Paquetes oficiales: ${repo[*]}"
    sudo pacman -S --needed "${repo[@]}"
    if [ "${#aur[@]}" -gt 0 ]; then
        local helper=""
        command -v paru >/dev/null && helper=paru
        [ -z "$helper" ] && command -v yay >/dev/null && helper=yay
        if [ -n "$helper" ]; then
            echo "==> Paquetes AUR con $helper: ${aur[*]}"
            "$helper" -S --needed "${aur[@]}"
        else
            echo "!! Instala manualmente desde el AUR: ${aur[*]}"
        fi
    fi
    sudo systemctl enable --now bluetooth.service || true
}

if [ "${1:-}" != "--no-pkgs" ]; then
    if command -v pacman >/dev/null; then
        install_arch
    else
        echo "No detecté pacman. Instala con tu gestor de paquetes (nombres de Arch):"
        echo "  ${PKGS[*]}"
        echo "Luego vuelve a correr:  ./install.sh --no-pkgs"
    fi
fi

echo "==> Copiando la isla a $dest"
mkdir -p "$(dirname "$dest")"
[ -d "$dest" ] && mv "$dest" "$dest.bak.$(date +%s)"
cp -r "$here/dynamic-island" "$dest"
chmod +x "$dest"/scripts/*.sh

echo "==> Plantilla de pywal para Hyprland"
mkdir -p "$HOME/.config/wal/templates" "$HOME/Imágenes/wallpapers"
cp "$here/wal/colors-hyprland.conf" "$here/wal/colors-hyprland.lua" "$HOME/.config/wal/templates/"

echo "==> Snippet de Hyprland"
mkdir -p "$HOME/.config/hypr"
cp "$here/hypr/dynamic-island.conf" "$here/hypr/dynamic-island.lua" "$HOME/.config/hypr/"

# Paleta inicial para que existan los archivos que Hyprland y la isla leen
if command -v wal >/dev/null; then
    img="$(find "$HOME/Imágenes/wallpapers" -maxdepth 2 -type f \
        \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) 2>/dev/null | head -n1 || true)"
    if [ -n "$img" ]; then
        echo "==> Generando paleta inicial con $img"
        bash "$dest/scripts/set-wallpaper.sh" "$img" || true
    else
        echo "!! Pon imágenes en ~/Imágenes/wallpapers y ejecuta:"
        echo "   wal -i ~/Imágenes/wallpapers/tu-imagen.jpg -n"
        echo "   (Hyprlang falla al hacer source si ~/.cache/wal/colors-hyprland.conf no existe)"
    fi
fi

cat <<EOF

Listo. Falta:
  1) Añade a tu config de Hyprland:
       Lua  (hyprland.lua, Hyprland 0.55+):   require("dynamic-island")
       Hyprlang (hyprland.conf):              source = ~/.config/hypr/dynamic-island.conf
  2) Desactiva otros demonios de notificaciones (mako, dunst, swaync).
  3) Reinicia Hyprland o ejecuta:  qs -c dynamic-island
  4) Prueba:  notify-send "Hola" "Funciona"
EOF
