#!/usr/bin/env bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Selenium CLI Runner
# @raycast.mode silent

# Optional parameters:
# @raycast.icon 🧪
# @raycast.packageName Automation & Testing

# Documentation:
# @raycast.description Launch interactive Selenium Automation Test Runner CLI in Ghostty or default terminal
# @raycast.author KAnggara75

set -eo pipefail

TARGET_SCRIPT="/Users/i/work/selenium/run-cli.sh"

if [[ ! -f "$TARGET_SCRIPT" ]]; then
  echo "❌ Error: $TARGET_SCRIPT tidak ditemukan." >&2
  exit 1
fi

chmod +x "$TARGET_SCRIPT"

# Launch in Ghostty if available, otherwise fallback to Terminal.app
if [[ -d "/Applications/Ghostty.app" ]]; then
  # Detect screen where mouse / Raycast is currently active
  POS=$(osascript -l JavaScript -e '
ObjC.import("AppKit");
var screens = $.NSScreen.screens;
var mouse = $.NSEvent.mouseLocation;
var primaryVisible = screens.js[0].visibleFrame;

var targetScreen = screens.js[0];
for (var i = 0; i < screens.count; i++) {
    var f = screens.js[i].frame;
    if (mouse.x >= f.origin.x && mouse.x < f.origin.x + f.size.width &&
        mouse.y >= f.origin.y && mouse.y < f.origin.y + f.size.height) {
        targetScreen = screens.js[i];
        break;
    }
}

var vf = targetScreen.visibleFrame;
var winW = 1600;
var winH = 950;
var targetCenterX = vf.origin.x + (vf.size.width - winW) / 2;
var targetCenterY = vf.origin.y + (vf.size.height - winH) / 2;
var primaryTop = primaryVisible.origin.y + primaryVisible.size.height;
var posX = Math.round(targetCenterX - primaryVisible.origin.x);
var posY = Math.round(primaryTop - (targetCenterY + winH));

posX + " " + posY;
' 2>/dev/null || true)

  POS_ARGS=()
  read -r POS_X POS_Y <<< "$POS"
  if [[ -n "$POS_X" && -n "$POS_Y" ]]; then
    POS_ARGS+=(
      "--window-save-state=never"
      "--window-position-x=$POS_X"
      "--window-position-y=$POS_Y"
    )
  fi

  open -na Ghostty --args --fullscreen=false "${POS_ARGS[@]}" --window-width=200 --window-height=70 -e "$TARGET_SCRIPT"
  echo "🚀 Launching Selenium CLI in Ghostty on active monitor..."
elif [[ -d "/Applications/iTerm.app" ]]; then
  open -na iTerm "$TARGET_SCRIPT"
  echo "🚀 Launching Selenium CLI in iTerm..."
else
  osascript <<EOF
tell application "Terminal"
    activate
    do script "$TARGET_SCRIPT"
end tell
EOF
  echo "🚀 Launching Selenium CLI in Terminal..."
fi
