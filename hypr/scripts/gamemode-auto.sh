#!/usr/bin/env bash
# Auto gamemode for Hyprland (Lua config, 0.55+)
# Disables blur, shadows, animations and gaps while a Steam/Lutris game window exists.

SOCK="$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"
GAMEMODE=0

notify() {
    notify-send -a "Gamemode" -u low -t 3000 -h string:x-canonical-private-synchronous:gamemode "$1" "$2"
}

# Walk up the parent process chain looking for lutris
from_lutris() {
    local pid=$1
    while [ -n "$pid" ] && [ "$pid" -gt 1 ]; do
        tr '\0' ' ' < "/proc/$pid/cmdline" 2>/dev/null | grep -qi lutris && return 0
        pid=$(ps -o ppid= -p "$pid" 2>/dev/null | tr -d ' ')
    done
    return 1
}

# Is any game window currently open?
game_running() {
    local class pid
    while read -r class pid; do
        [[ "$class" =~ ^steam_app_[0-9]+$ || "$class" == "gamescope" ]] && return 0
        [[ -n "$pid" && "$pid" -gt 0 ]] && from_lutris "$pid" && return 0
    done < <(hyprctl clients -j | jq -r '.[] | "\(.class) \(.pid)"')
    return 1
}

enable_gamemode() {
    hyprctl eval 'hl.config({
        animations = { enabled = false },
        general = { gaps_in = 0, gaps_out = 0 },
        decoration = {
            blur   = { enabled = false },
            shadow = { enabled = false },
        },
    })' >/dev/null
    notify "Gamemode ON" "Blur, shadows, animations and gaps disabled"
    GAMEMODE=1
}

disable_gamemode() {
    hyprctl reload >/dev/null   # re-applies your normal hyprland.lua
    notify "Gamemode OFF" "Normal settings restored"
    GAMEMODE=0
}

check() {
    if game_running; then
        [ "$GAMEMODE" -eq 0 ] && enable_gamemode
    else
        [ "$GAMEMODE" -eq 1 ] && disable_gamemode
    fi
}

# Restore settings if the script is killed while gamemode is on
trap '[ "$GAMEMODE" -eq 1 ] && hyprctl reload >/dev/null' EXIT

check
socat -U - "UNIX-CONNECT:$SOCK" | while IFS= read -r line; do
    case "$line" in
        openwindow\>\>*) sleep 1.5; check ;;
        closewindow\>\>*) check ;;
    esac
done