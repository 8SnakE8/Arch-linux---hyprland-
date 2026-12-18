#!/usr/bin/env bash
# Toggle animations, blur and shadows depending on AC state + notify via swaync.

ac_online() {
  for ps in /sys/class/power_supply/*; do
    [[ "$(cat "$ps/type" 2>/dev/null)" == "Mains" ]] || continue
    [[ "$(cat "$ps/online" 2>/dev/null)" == "1" ]] && return 0
  done
  return 1
}

last=""

# usage: apply [force|notify]
apply() {
  local mode="$1" changed=0
  if ac_online; then v=true; else v=false; fi
  [[ "$v" != "$last" ]] && changed=1
  [[ "$mode" != "force" && $changed -eq 0 ]] && return
  last="$v"

  hyprctl eval "hl.config({
    animations = { enabled = $v },
    decoration = {
      blur   = { enabled = $v },
      shadow = { enabled = $v },
    },
  })"

  if [[ "$mode" == "notify" && $changed -eq 1 ]]; then
    if [[ "$v" == "true" ]]; then
      notify-send -a "Power" -u low -i battery-full-charging-symbolic \
        -h string:x-canonical-private-synchronous:power-state \
        "Charger plugged in" "Animations, blur and shadows enabled"
    else
      notify-send -a "Power" -u normal -i battery-caution-symbolic \
        -h string:x-canonical-private-synchronous:power-state \
        "Running on battery" "Animations, blur and shadows disabled"
    fi
  fi
}

apply force   # correct state on startup (no notification)

# 1) plug/unplug events -> apply + notify
udevadm monitor --udev --subsystem-match=power_supply | while read -r _; do
  apply notify
done &

# 2) re-apply after any config reload (silent)
SOCK="$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"
socat -u "UNIX-CONNECT:$SOCK" - | while read -r line; do
  [[ "$line" == configreloaded* ]] && { sleep 0.3; apply force; }
done

