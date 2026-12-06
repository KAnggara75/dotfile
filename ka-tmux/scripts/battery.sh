#!/usr/bin/env bash

# Resolve isolated per-user runtime/temp directory to prevent symlink attacks and multi-user collisions
USER_TMP_DIR="${XDG_RUNTIME_DIR:-}"
if [ -z "$USER_TMP_DIR" ]; then
  USER_TMP_DIR="$(getconf DARWIN_USER_TEMP_DIR 2>/dev/null || true)"
fi
USER_TMP_DIR="${USER_TMP_DIR:-/tmp}"
CACHE_FILE="${USER_TMP_DIR%/}/tmux_battery_cache_${UID:-$(id -u)}"
CACHE_TTL=15

# Return cached output if fresh enough (< CACHE_TTL seconds)
if [ -f "$CACHE_FILE" ]; then
  now=$(date +%s)
  mtime=$(stat -f %m "$CACHE_FILE" 2>/dev/null || stat -c %Y "$CACHE_FILE" 2>/dev/null || echo 0)
  if (( now - mtime < CACHE_TTL )); then
    cat "$CACHE_FILE"
    exit 0
  fi
fi

get_battery() {
  local percent=""
  local state=""
  local icon="󰁹"

  if [ "${OSTYPE:0:6}" = "darwin" ] || [ "$(uname -s)" = "Darwin" ]; then
    local batt_info
    batt_info="$(pmset -g batt 2>/dev/null)"
    # Extract percentage using bash regex without spawning grep, head, or tr
    if [[ "$batt_info" =~ ([0-9]+)% ]]; then
      percent="${BASH_REMATCH[1]}"
    fi
    # Detect charging vs AC power (plugged in, not charging) without external processes
    if [[ "$batt_info" != *"not charging"* ]] && [[ "$batt_info" != *discharging* ]] && [[ "$batt_info" == *charging* ]]; then
      state="charging"
    elif [[ "$batt_info" == *"AC Power"* ]] || [[ "$batt_info" == *"AC attached"* ]]; then
      state="ac"
    fi
  elif [ -d /sys/class/power_supply ]; then
    for bat in /sys/class/power_supply/BAT* /sys/class/power_supply/battery; do
      if [ -f "$bat/capacity" ]; then
        percent="$(< "$bat/capacity")"
        if [ -f "$bat/status" ]; then
          local st
          st="$(< "$bat/status")"
          if [[ "$st" == "Charging" || "$st" == "charging" ]]; then
            state="charging"
          elif [[ "$st" == "Not charging" || "$st" == "Full" ]]; then
            state="ac"
          fi
        fi
        break
      fi
    done
  fi

  [ -z "$percent" ] && return

  if [ "$state" = "charging" ]; then
    icon="󰂄"
  elif [ "$state" = "ac" ]; then
    icon="󰚥"
  else
    if [ "$percent" -ge 90 ]; then
      icon="󰁹"
    elif [ "$percent" -ge 80 ]; then
      icon="󰂂"
    elif [ "$percent" -ge 70 ]; then
      icon="󰂁"
    elif [ "$percent" -ge 60 ]; then
      icon="󰂀"
    elif [ "$percent" -ge 50 ]; then
      icon="󰁿"
    elif [ "$percent" -ge 40 ]; then
      icon="󰁾"
    elif [ "$percent" -ge 30 ]; then
      icon="󰁽"
    elif [ "$percent" -ge 20 ]; then
      icon="󰁼"
    elif [ "$percent" -ge 10 ]; then
      icon="󰁻"
    else
      icon="󰁺"
    fi
  fi

  local result
  result="$(printf "%s %s%%" "$icon" "$percent")"
  echo -n "$result" > "$CACHE_FILE" 2>/dev/null
  echo -n "$result"
}

get_battery
