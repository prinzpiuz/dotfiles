#!/bin/sh
# Clipboard history picker: cliphist stores every copy (text and images),
# fuzzel shows the list. cliphist lines are "<id><TAB><preview>"; fuzzel shows
# only the preview and returns the whole line, which cliphist needs.
#   clipboard.sh         pick an entry and copy it back to the clipboard
#   clipboard.sh delete  pick an entry and remove it from the history
# Esc returns nothing; the script then stops, so the clipboard is untouched.
set -u
mode=${1:-pick}
case $mode in
    pick)   prompt="clipboard ❯  " ;;
    delete) prompt="delete ❯  " ;;
    *) echo "usage: clipboard.sh [pick|delete]" >&2; exit 2 ;;
esac

choice=$(cliphist list | fuzzel --dmenu --with-nth=2 --prompt="$prompt" --placeholder="Clipboard history") || exit 0
[ -n "$choice" ] || exit 0

if [ "$mode" = pick ]; then
    printf '%s\n' "$choice" | cliphist decode | wl-copy
else
    printf '%s\n' "$choice" | cliphist delete
    notify-send -a clipboard -t 2000 "Clipboard" "Entry deleted from history"
fi
