#!/bin/bash

#sudo pacman -S playerctl

STATUS=$(playerctl status 2>/dev/null)

if [ "$STATUS" = "Playing" ]; then
    PLAY_ICON="~/.config/rofi/icons/circle-stop.svg"
    PLAY_TEXT="Pause"
else
    PLAY_ICON="~/.config/rofi/icons/circle-play.svg"
    PLAY_TEXT="Play"
fi

chosen=$(printf \
"$PLAY_TEXT\0icon\x1f~/.config/rofi/icons/circle-play.svg\n\
Next\0icon\x1f~/.config/rofi/icons/fast-forward.svg\n\
Previous\0icon\x1f~/.config/rofi/icons/rewind.svg\n\
Stop\0icon\x1f~/.config/rofi/icons/circle-stop.svg\n\
Player\0icon\x1f~/.config/rofi/icons/disc-2.svg\n" | \
rofi -dmenu \
    -show-icons \
    -p "Music" \
    -mesg "$(playerctl metadata --format '{{ title }}' 2>/dev/null)" \
    -theme ~/.config/rofi/themes/powermenu.rasi)

case "$chosen" in
    "Play")
        playerctl play
        ;;
    "Pause")
        playerctl pause
        ;;
    "Next")
        playerctl next
        ;;
    "Previous")
        playerctl previous
        ;;
    "Stop")
        playerctl stop
        ;;
    "Player")
        aly-music-player
        ;;
esac

ln -sfn "$(cat ~/.cache/wal/wal)" ~/.cache/wal/current_wallpaper
