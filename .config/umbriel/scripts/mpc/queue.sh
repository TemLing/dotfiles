#!/usr/bin/env bash

current=$(mpc status '%songpos%')

queue=$(
    env -u MPC_FORMAT \
        mpc -f '%artist% - %title%' playlist |
        awk -v current="$current" '
        NR >= current && NR < current + 8 {
            if (NR == current)
                printf "%d\t▶ %s\n", NR, $0
            else
                printf "%d\t  %s\n", NR, $0
        }
    '
)

selected=$(
    printf '%s\n' "$queue" |
        cut -f2- |
        rofi -dmenu \
            -theme ~/.config/rofi/themes/noctalia.rasi -i \
            -matching fuzzy \
            -p "Queue" \
)

[[ -z "$selected" ]] && exit 0

position=$(
    printf '%s\n' "$queue" |
        awk -F'\t' -v selected="$selected" '$2 == selected {print $1; exit}'
)

[[ -n "$position" ]] && mpc play "$position"
