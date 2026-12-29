#!/usr/bin/env bash
# Imprime una línea por dispositivo alcanzable:  id|nombre|batería|cargando
kdeconnect-cli -a --id-name-only 2>/dev/null | while read -r id name; do
    [ -n "$id" ] || continue
    p="/modules/kdeconnect/devices/$id/battery"
    b=$(busctl --user get-property org.kde.kdeconnect "$p" org.kde.kdeconnect.device.battery charge 2>/dev/null | awk '{print $2}')
    c=$(busctl --user get-property org.kde.kdeconnect "$p" org.kde.kdeconnect.device.battery isCharging 2>/dev/null | awk '{print $2}')
    printf '%s|%s|%s|%s\n' "$id" "$name" "${b:--1}" "${c:-false}"
done
