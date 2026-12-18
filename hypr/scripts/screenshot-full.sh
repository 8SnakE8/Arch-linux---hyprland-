#!/usr/bin/env bash
dir="${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots"
mkdir -p "$dir"
file="$dir/$(date +'%Y-%m-%d_%H-%M-%S').png"

grim "$file" || exit 1
wl-copy --type image/png < "$file"

notify-send -a "Screenshot" -i "$file" "Full screenshot saved" "Copied to clipboard"