#!/bin/bash
# Records the raw clips for a release's social media video; build.py turns
# them into the video. Each release rewrites the clips for its own New and
# Improvements items; this is 4.17.0's, and git history keeps each
# release's from then on. Run it on an OhMyDebn desktop running the new
# release, with a work directory outside the repositories. Whatever the
# clips are, a recording leaves the desktop as it found it: a clip that
# changes a setting puts it back, clips play out on an empty workspace,
# and the real session is never locked.
#
# 4.17.0's clips, both on an empty workspace of this desktop, and neither
# changes a setting: Super + K's hotkey list, searched twice and closed
# without running anything, and the OhMyDebn menu's search finding Learn >
# Keybindings, closed the same way. The list shows this desktop's own
# hotkeys, so check the recording for any you'd rather not post.
# build.py's HOTKEY_SEGS, HOTKEY_CAPTION_AT and MENU_SEGS are cut to the
# sleeps below; change them together.
# Usage: record.sh <work dir>   (clips go to <work dir>/raw)
set -uo pipefail
WORK="$1"
OUT="$WORK/raw"
mkdir -p "$OUT"
BIN=/usr/share/ohmydebn/bin
SIZE=$(xdpyinfo | awk '/dimensions:/{print $2}')

rec() { # rec <name> <seconds>: records in the background
  ffmpeg -y -loglevel error -video_size "$SIZE" -framerate 30 -f x11grab -draw_mouse 0 -i "$DISPLAY" \
    -t "$2" -c:v libx264 -preset ultrafast -crf 14 -pix_fmt yuv420p "$OUT/$1.mp4" &
  REC=$!
}
done_rec() { wait "$REC"; echo "recorded $1 at $(date +%T)"; }
clear_search() { # clear_search <text>: backspaces over what was typed
  xdotool key --delay 40 --repeat "${#1}" BackSpace
}

ORIG_DESKTOP=$(xdotool get_desktop)
xdotool set_desktop 1
# Out of the way, so the pointer highlights no row of the list.
xdotool mousemove $(( ${SIZE%x*} / 2 )) $(( ${SIZE#*x} * 9 / 10 ))
sleep 1

# Super + K's list: everything, then two searches. Opened by its command
# rather than by pressing Super + K, which does the same.
rec hotkeys 17
setsid "$BIN/ohmydebn-hotkeys" </dev/null >/dev/null 2>&1 &
sleep 3
xdotool type --delay 120 "screenshot"; sleep 3.5
clear_search "screenshot"; sleep 0.5
xdotool type --delay 120 "workspace"; sleep 4
# The first Escape clears the search; the second closes the list.
xdotool key Escape; sleep 0.4; xdotool key Escape
done_rec hotkeys

# The same list from the menu: Learn > Keybindings, found by search.
sleep 1
rec menu 9
setsid "$BIN/ohmydebn-menu" </dev/null >/dev/null 2>&1 &
sleep 2; xdotool type --delay 120 "keybindings"; sleep 4
xdotool key Escape; sleep 0.4; xdotool key Escape
done_rec menu

xdotool set_desktop "$ORIG_DESKTOP"
sleep 0.5
echo "desktop back on workspace $(( $(xdotool get_desktop) + 1 ))"
