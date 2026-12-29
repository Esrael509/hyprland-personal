# Dynamic Island para Hyprland (Quickshell)

Controla: volumen, música (MPRIS), notificaciones, Bluetooth, Wi-Fi, brillo,
KDE Connect, portapapeles y wallpapers. Colores en vivo desde pywal, radio de borde 32 px.

## Instalar
    chmod +x install.sh && ./install.sh
Luego añade `source = ~/.config/hypr/dynamic-island.conf` a tu hyprland.conf.

## Uso
- Clic en la píldora: panel principal. Clic derecho: notificaciones. Clic central: play/pausa.
- Rueda sobre la píldora: volumen. Esc o clic fuera: cerrar.
- Atajos (editables en dynamic-island.lua): Super+D inicio, Super+N notificaciones, Super+W wifi, Super+K KDE Connect, Super+Shift+A volumen / M música / B bluetooth / V portapapeles / W wallpapers.
- IPC: `qs -c dynamic-island ipc call island toggle <home|volume|media|notifications|bluetooth|wifi|brightness|kdeconnect|clipboard|wallpapers>`

## Personalizar
Todo en `~/.config/quickshell/dynamic-island/Config.qml`: radio, fuentes, carpeta de wallpapers, monitor.
Tamaños de cada panel: lista `pages` en `Island.qml`.

## Problemas típicos
- Sin iconos: instala ttf-jetbrains-mono-nerd y ttf-nerd-fonts-symbols.
- Notificaciones no llegan: otro demonio (mako/dunst/swaync) está activo.
- Portapapeles vacío: falta `wl-paste --watch cliphist store` (está en el snippet).
- Colores no cambian: revisa que exista ~/.cache/wal/colors.json (`wal -i imagen -n`).
- Errores de QML: `qs -c dynamic-island` en terminal los muestra.
