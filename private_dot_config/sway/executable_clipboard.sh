#!/bin/sh
# Clipboard history picker: cliphist stores every copy (text and images),
# fuzzel shows the list. cliphist lines are "<id><TAB><preview>"; fuzzel shows
# only the preview and returns the whole line, which cliphist needs.
#   clipboard.sh         pick an entry and copy it back to the clipboard
#   clipboard.sh delete  pick an entry and remove it from the history
# Esc returns nothing; the script then stops, so the clipboard is untouched.
#
# Image entries get a thumbnail as their fuzzel icon (Rofi's dmenu protocol,
# "\0icon\x1f<path>"). Thumbnails are made once per entry with
# gdk-pixbuf-thumbnailer and kept in ~/.cache/cliphist/thumbs, which is not
# tracked in chezmoi; thumbnails of entries no longer in the history are removed.
set -u
mode=${1:-pick}
case $mode in
    pick)   prompt="clipboard ❯  " ;;
    delete) prompt="delete ❯  " ;;
    *) echo "usage: clipboard.sh [pick|delete]" >&2; exit 2 ;;
esac

thumbs=${XDG_CACHE_HOME:-$HOME/.cache}/cliphist/thumbs
mkdir -p "$thumbs"
list=$(cliphist list)

# Image ids, from previews like "[[ binary data 34 KiB png 1920x1080 ]]".
image_ids=$(printf '%s\n' "$list" \
    | sed -n 's/^\([0-9]*\)\t\[\[ binary data .* \(png\|jpeg\|jpg\|bmp\|gif\|webp\) .*\]\]$/\1/p')

for id in $image_ids; do
    [ -s "$thumbs/$id.png" ] && continue
    tmp=$(mktemp) || exit 1
    cliphist decode "$id" > "$tmp" && gdk-pixbuf-thumbnailer -s 128 "$tmp" "$thumbs/$id.png" \
        || echo "clipboard.sh: no thumbnail for entry $id" >&2
    rm -f "$tmp"
done

for f in "$thumbs"/*.png; do
    [ -e "$f" ] || continue
    id=$(basename "$f" .png)
    printf '%s\n' "$image_ids" | grep -qx "$id" || rm -f "$f"
done

choice=$(printf '%s\n' "$list" | while IFS= read -r line; do
        id=${line%%"	"*}
        if [ -s "$thumbs/$id.png" ]; then
            printf '%s\0icon\037%s\n' "$line" "$thumbs/$id.png"
        else
            printf '%s\n' "$line"
        fi
    done | fuzzel --dmenu --with-nth=2 --line-height=36 \
        --prompt="$prompt" --placeholder="Clipboard history") || exit 0
[ -n "$choice" ] || exit 0

if [ "$mode" = pick ]; then
    printf '%s\n' "$choice" | cliphist decode | wl-copy
else
    printf '%s\n' "$choice" | cliphist delete
    notify-send -a clipboard -t 2000 "Clipboard" "Entry deleted from history"
fi
