#!/usr/bin/env bash

song=$(
    mpc listall | rofi -dmenu -theme ~/.config/rofi/themes/modern-playnext.rasi -i \
        -matching fuzzy \
        -sort \
        -p "Play Next"
)

[[ -n "$song" ]] && mpc insert "$song"
