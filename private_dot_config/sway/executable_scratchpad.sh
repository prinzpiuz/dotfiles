#!/bin/sh
# Show or hide a terminal program in the sway scratchpad (a floating kitty
# window over the current window). Used by:
#   Alt+p  scratchpad.sh scratchpad-ipython IPython ipython
#   Alt+f  scratchpad.sh scratchpad-yazi Files yazi
# If it is not running, for example after quitting the program, start it; the
# sway for_window rule for its app_id floats it, sizes it and shows it.
# The window is matched by app_id, which the program cannot change (the title
# can change; shells and yazi set it to the current folder or command).
# Usage: scratchpad.sh <app_id> <title> <command> [args...]
set -u
if [ $# -lt 3 ]; then
    echo "usage: $0 <app_id> <title> <command> [args...]" >&2
    exit 2
fi
app_id=$1
title=$2
shift 2

if swaymsg -t get_tree | grep -q "\"app_id\": \"$app_id\""; then
    swaymsg "[app_id=\"$app_id\"] scratchpad show" > /dev/null
else
    # Lighter background and padding so it stands out over a black terminal.
    kitty --class "$app_id" --title "$title" \
        -o background=#161616 -o window_padding_width=10 "$@" &
fi
