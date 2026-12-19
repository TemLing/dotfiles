#!/usr/bin/env bash

song=$(
    mpc listall | rofi -dmenu -theme ~/.config/rofi/themes/modernmango-playnext.rasi -i \
        \
        -sort \
        -p "Play Next" #-matching fuzzy \
)

[[ -n "$song" ]] && mpc insert "$song"
