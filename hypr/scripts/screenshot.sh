#!/usr/bin/env bash
# usage: screenshot.sh [area|full]
mode="${1:-area}"


# if a selection is already open, pressing the bind again cancels it
if [[ "$mode" == "area" ]] && pgrep -x slurp >/dev/null; then
    pkill -x slurp
    exit 0
fi

dir="${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots"
mkdir -p "$dir"
file="$dir/$(date +'%Y-%m-%d_%H-%M-%S').png"

if [[ "$mode" == "area" ]]; then
    geom=$(slurp -d) || exit 0        # cancelled with Esc -> exit quietly
    grim -g "$geom" "$file" || exit 1
else
    grim "$file" || exit 1
fi

# copy to clipboard
wl-copy --type image/png < "$file"

# notification; clicking it opens swappy
(
    action=$(notify-send -a "Screenshot" -i "$file" \
        -A "default=Annotate" -w \
        "Screenshot saved" "Copied to clipboard\nClick to annotate")

    if [[ "$action" == "default" ]]; then
        swappy -f "$file" -o "${file%.png}-edited.png"
    fi
) &