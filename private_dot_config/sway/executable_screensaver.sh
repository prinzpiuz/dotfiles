#!/bin/sh
# Alt+Shift+9: FlipClock now; the first key press or mouse movement after that
# closes it and shows the lock screen. (A locked session shows only the lock
# screen, so the clock cannot run on top of swaylock.)
# A second swayidle notices the input: after 1 s without input it is idle, and
# its resume runs on the next input. The 1 s keeps the key press itself, or
# releasing the keys, from locking at once.
# The desktop stays unlocked behind the clock until that input; Alt+9 locks
# at once.
set -u
lock='swaylock -f -i /home/prinzpiuz/wallpapers/debian_logo4k.png -s fill -c 000000'

# Already showing (for example started by the idle timeout).
pgrep -x flipclock > /dev/null && exit 0

SDL_VIDEODRIVER=wayland SDL_VIDEO_ALLOW_SCREENSAVER=1 flipclock &
clock=$!
# Lock first, then close the clock: swaylock -f returns once the session is
# locked, so the desktop is never shown in between.
swayidle timeout 1 true resume "$lock; pkill -x flipclock" &
idle=$!
# The clock exits after the lock (or with Esc/q, which also counts as input);
# then this swayidle is no longer needed.
wait "$clock"
kill "$idle" 2> /dev/null
