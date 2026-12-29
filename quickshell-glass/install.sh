#!/usr/bin/env bash
# Install the glass launcher, power menu and music card for the current user (no package needed).
#
#   ./install.sh               install dependencies (Arch/CachyOS) + the launcher
#   ./install.sh --no-deps     only copy the files
#   ./install.sh --uninstall   remove it
#
# Installs to:
#   ~/.local/share/quickshell-glass   the Quickshell config
#   ~/.local/bin/qs-glass             the control command
#   ~/.config/hypr/glass.{lua,conf}   keybinding snippets
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
share="$HOME/.local/share/quickshell-glass"
bin="$HOME/.local/bin/qs-glass"
hyprdir="$HOME/.config/hypr"

PKGS=(
    quickshell qt6-declarative qt6-wayland
    xdg-utils python-pywal imagemagick
    ttf-jetbrains-mono-nerd ttf-nerd-fonts-symbols
)

aur_alias() {
    case "$1" in
        quickshell)   echo quickshell-git ;;
        python-pywal) echo python-pywal16 ;;
        *)            echo "$1" ;;
    esac
}

install_deps() {
    if ! command -v pacman >/dev/null; then
        echo "pacman not found. Install these with your package manager (Arch names):"
        echo "  ${PKGS[*]}"
        return
    fi
    local repo=() aur=() p
    for p in "${PKGS[@]}"; do
        if pacman -Si "$p" >/dev/null 2>&1; then repo+=("$p"); else aur+=("$(aur_alias "$p")"); fi
    done
    echo "==> Installing from the repos: ${repo[*]}"
    sudo pacman -S --needed "${repo[@]}"
    if [ "${#aur[@]}" -gt 0 ]; then
        local helper=""
        command -v paru >/dev/null && helper=paru
        [ -z "$helper" ] && command -v yay >/dev/null && helper=yay
        if [ -n "$helper" ]; then
            echo "==> Installing from the AUR with $helper: ${aur[*]}"
            "$helper" -S --needed "${aur[@]}"
        else
            echo "!! Install these from the AUR manually: ${aur[*]}"
        fi
    fi
}

uninstall() {
    echo "==> Removing"
    # Stop the running launcher (by config path, so nothing else is touched)
    local qs; qs="$(command -v qs || command -v quickshell || true)"
    [ -n "$qs" ] && "$qs" kill -p "$share" 2>/dev/null || true
    rm -rf "$share" "$bin" "$hyprdir/glass.lua" "$hyprdir/glass.conf"
    echo "Done. Remove 'require(\"glass\")' / 'source = ~/.config/hypr/glass.conf' from your Hyprland config."
    exit 0
}

case "${1:-}" in
    --uninstall) uninstall ;;
    --no-deps) ;;
    "") install_deps ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
esac

echo "==> Installing the launcher"
rm -rf "$share"
mkdir -p "$share" "$(dirname "$bin")" "$hyprdir"
cp -r "$here/shell/." "$share/"
install -m755 "$here/bin/qs-glass" "$bin"

echo "==> Writing Hyprland snippets"
for f in glass.lua glass.conf; do
    sed "s#@BIN@#$bin#g" "$here/hypr/$f" > "$hyprdir/$f"
done

cat <<EOF

Installed. Two steps left:

  1) Add ONE of these to your Hyprland config:
       Lua       (hyprland.lua):   require("glass")
       hyprlang  (hyprland.conf):  source = ~/.config/hypr/glass.conf

  2) Reload Hyprland (or run:  $bin daemon &) and press SUPER+A.

Notes:
  - Keys: SUPER+A launcher, SUPER+BACKSPACE power menu, SUPER+M music (SUPER+CTRL+SHIFT+M pins it).
    Edit ~/.config/hypr/glass.lua to change them.
  - Colours follow pywal; run 'wal -i <image> -n' once if you have not.
EOF
