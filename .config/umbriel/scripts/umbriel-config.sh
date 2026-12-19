#!/usr/bin/env bash

term="kitty"
option=$(
    printf "%s\n" \
        "appearance" \
        "general" \
        "input" \
        "outputs" \
        "keybinds" \
        "layout" \
        "rules" \
        "scratchpads" |
        rofi -dmenu -p "Edit" -theme ~/.config/rofi/themes/modern-config-edit.rasi
)

case "$option" in
    "appearance") "$term" --hold -e nvim "$HOME/.config/umbriel/conf.d/appearance.toml" ;;

    "general") "$term" --hold -e nvim "$HOME/.config/umbriel/conf.d/general.toml" ;;

    "input") "$term" --hold -e nvim "$HOME/.config/umbriel/conf.d/input.toml" ;;

    "outputs") "$term" --hold -e nvim "$HOME/.config/umbriel/conf.d/outputs.toml" ;;

    "keybinds") "$term" --hold -e nvim "$HOME/.config/umbriel/conf.d/keybinds.toml" ;;

    "layout") "$term" --hold -e nvim "$HOME/.config/umbriel/conf.d/layout.toml" ;;

    "rules") "$term" --hold -e nvim "$HOME/.config/umbriel/conf.d/rules.toml" ;;

    "scratchpads") "$term" --hold -e nvim "$HOME/.config/umbriel/conf.d/scratchpads.toml" ;;
esac
