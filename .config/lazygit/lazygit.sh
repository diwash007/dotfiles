#!/bin/sh
# Launch lazygit with the TokyoNight variant matching the macOS appearance.
# config.yml holds the dark palette; theme-light.yml is layered on top in light mode.
# Used by the zsh `lazygit` function and the tmux prefix+g popup.
dir="${XDG_CONFIG_HOME:-$HOME/.config}/lazygit"
files="$dir/config.yml"
if command -v defaults >/dev/null 2>&1 &&
  [ "$(defaults read -g AppleInterfaceStyle 2>/dev/null)" != Dark ]; then
  files="$files,$dir/theme-light.yml"
fi
LG_CONFIG_FILE="$files" exec lazygit "$@"
