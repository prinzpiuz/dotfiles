#!/bin/sh
# Reload sway only when the config is valid, and say so with a notification.
# On errors the running config stays as it is and the first errors are shown.
if out=$(sway -C 2>&1); then
    swaymsg reload > /dev/null && notify-send -a sway -t 3000 "sway" "Config reloaded"
else
    notify-send -a sway -u critical "sway config has errors, not reloaded" \
        "$(printf '%s\n' "$out" | grep -F '[ERROR]' | sed 's/^.*\] //' | head -n 3)"
    exit 1
fi
