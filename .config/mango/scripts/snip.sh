#!/usr/bin/env bash

FILE="$HOME/Pictures/Screenshots/Screenshot-$(date +%F-%H%M%S).png"
mkdir -p "$HOME/Pictures/Screenshots"

grim -l 0 -g "$(slurp)" - | tee "$FILE" | wl-copy --type image/png
