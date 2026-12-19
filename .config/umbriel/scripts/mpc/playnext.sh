#!/usr/bin/env bash

song=$(
    mpc listall | rofi -dmenu -theme ~/.config/rofi/themes/modern-playnext.rasi -i \
        \
        -sort \
        -p "Play Next" #-matching fuzzy \
)

[[ -n "$song" ]] && mpc insert "$song"
