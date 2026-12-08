#!/usr/bin/env bash
set -euo pipefail
# Read the actual Lua bindings, including the generated workspace shortcuts.
hyprctl -j binds | jq -r '
  .[] | select(.description != "") |
  ((if (.modmask % 128) >= 64 then "SUPER + " else "" end) +
   (if (.modmask % 8) >= 4 then "CTRL + " else "" end) +
   (if (.modmask % 16) >= 8 then "ALT + " else "" end) +
   (if (.modmask % 2) == 1 then "SHIFT + " else "" end) +
   .key + "  —  " + .description)
' | rofi -dmenu -i -replace -p "Keybindings" >/dev/null
