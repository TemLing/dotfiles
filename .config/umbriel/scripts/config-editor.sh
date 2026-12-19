#!/usr/bin/env bash

term="kitty"
option=$(
    printf "%s\n" \
        "umbriel" \
        "mango" \
        "niri" \
        "kitty" \
        "matugen" \
        "fastfetch" \
        "mpd" \
        "rmpc" |
        rofi -dmenu -p "Edit" -theme ~/.config/rofi/themes/modern-config-edit.rasi
)

case "$option" in
    "umbriel") "$(dirname -- "$0")/umbriel-config.sh" ;;

    "mango") "$term" --hold -e nvim "$HOME/.config/mango/config.conf" ;;

    "niri") "$term" --hold -e nvim "$HOME/.config/niri/config.kdl" ;;

    "kitty") "$term" --hold -e nvim "$HOME/.config/kitty/kitty.conf" ;;

    "matugen") "$term" --hold -e nvim "$HOME/.config/matugen/config.toml" ;;

    "fastfetch") "$term" --hold -e nvim "$HOME/.config/fastfetch/config.jsonc" ;;

    "mpd") "$term" --hold -e nvim "$HOME/.config/mpd/mpd.conf" ;;

    "rmpc") "$term" --hold -e nvim "$HOME/.config/rmpc/config.ron" ;;
esac
