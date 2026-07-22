#!/bin/bash

# Configuration: Browser or App class
# Common classes: "google-chrome", "firefox", "ticktick", "Microsoft-edge"
# If you use the standalone app, it is usually "ticktick"
TARGET_CLASS="ticktick|google-chrome|firefox|zen-alpha|brave-browser"

# 1. Fetch Hyprland Clients
CLIENTS=$(hyprctl -j clients)

# 2. Find the window that looks like TickTick
# We look for a window title matching the timer pattern (digit:digit) or containing "TickTick"
DATA=$(echo "$CLIENTS" | jq -r --arg class "$TARGET_CLASS" '
  .[] | select(.class | test($class; "i")) | 
  select(.title | test("TickTick|Focus"; "i")) |
  {address: .address, title: .title}
' | head -n 1)

# Extract info
ADDRESS=$(echo "$DATA" | jq -r .address)
TITLE=$(echo "$DATA" | jq -r .title)

# 3. Handle Arguments (Clicks)
if [[ "$1" == "focus" ]]; then
    if [[ "$ADDRESS" != "null" && -n "$ADDRESS" ]]; then
        hyprctl dispatch focuswindow address:$ADDRESS
    else
        notify-send "TickTick" "Window not found."
    fi
    exit 0
fi

# 4. Parse Title for Output
# TickTick titles usually look like: "24:59 - Focus - TickTick" or "Focus"
if [[ "$TITLE" =~ ([0-9]{2}:[0-9]{2}) ]]; then
    TIME="${BASH_REMATCH[1]}"
    echo "{\"text\": \"🍅 $TIME\", \"tooltip\": \"$TITLE\", \"class\": \"active\"}"
elif [[ "$TITLE" == *"Break"* ]]; then
    echo "{\"text\": \"☕ Break\", \"tooltip\": \"$TITLE\", \"class\": \"break\"}"
elif [[ -n "$TITLE" ]]; then
    echo "{\"text\": \"🍅 Idle\", \"tooltip\": \"TickTick is open\", \"class\": \"idle\"}"
else
    # Fallback if window is closed
    echo "{\"text\": \"\", \"tooltip\": \"TickTick not running\", \"class\": \"hidden\"}"
fi
