#!/bin/bash
# Records the raw clips for a release's social media video; build.py turns
# them into the video. Each release rewrites the clips for its own New and
# Improvements items; this is 4.20.0's, and git history keeps each
# release's from then on. Run it on an OhMyDebn desktop running the new
# release, with a work directory outside the repositories. Whatever the
# clips are, a recording leaves the desktop as it found it: a clip that
# changes a setting puts it back, clips play out on an empty workspace,
# and the real session is never locked.
#
# 4.20.0's Improvements (usage data off in AI tools and Brave) are settings
# with nothing on screen to film (Brave Origin has no switch for its
# analytics), so build.py shows them as a card. Its one clip, on an empty
# workspace of this desktop:
# - search: the OhMyDebn menu, "agent" typed into its search, down to
#   Setup > Defaults > Agent, Enter: the list of AI assistants to make the
#   default. "keybindings" typed into that list's search finds Learn >
#   Keybindings, from elsewhere in the menu, and Enter opens the hotkey
#   list (4.20.0's fix: it used to be handed to the list, which could
#   change a default instead). Nothing is chosen in the list, so the
#   default AI assistant stays as it was; the script checks.
# build.py's SEARCH_SEGS and the caption times are cut to the sleeps
# below; change them together.
# Usage: record.sh <work dir> [clip...]   (clips go to <work dir>/raw;
#        all of them unless some are named, to redo just those)
# OHMYDEBN_MENU runs another ohmydebn-menu, such as a checkout's with a fix
# the installed package doesn't have yet.
set -uo pipefail
WORK="$1"
shift
CLIPS=" ${*:-search} "
OUT="$WORK/raw"
mkdir -p "$OUT"
BIN=/usr/share/ohmydebn/bin
MENU="${OHMYDEBN_MENU:-$BIN/ohmydebn-menu}"
SIZE=$(xdpyinfo | awk '/dimensions:/{print $2}')
SW=${SIZE%x*}
SH=${SIZE#*x}

rec() { # rec <name> <seconds>: records in the background
  ffmpeg -y -loglevel error -video_size "$SIZE" -framerate 30 -f x11grab -draw_mouse 0 -i "$DISPLAY" \
    -t "$2" -c:v libx264 -preset ultrafast -crf 14 -pix_fmt yuv420p "$OUT/$1.mp4" &
  REC=$!
}
done_rec() { wait "$REC"; echo "recorded $1 at $(date +%T)"; }
close_menus() { # Escape until no OhMyDebn menu or hotkey list is left
  for _ in 1 2 3 4 5; do
    pgrep -f "^(/bin/)?bash .*ohmydebn-(menu|hotkeys)( |\$)" >/dev/null || return 0
    xdotool key Escape; sleep 0.5
  done
}

ORIG_AI=$(cat ~/.config/ohmydebn/current/default-ai 2>/dev/null || echo unset)
ORIG_DESKTOP=$(xdotool get_desktop)
xdotool set_desktop 1
# Out of the way, so the pointer highlights no row of a list.
xdotool mousemove $(( SW / 2 )) $(( SH * 9 / 10 ))
sleep 1

if [[ "$CLIPS" == *" search "* ]]; then
  rec search 19
  sleep 1
  setsid bash "$MENU" </dev/null >/dev/null 2>&1 &
  sleep 2
  xdotool type --delay 110 agent
  sleep 1
  # Setup > Defaults > Agent is the fourth match.
  for _ in 1 2 3; do xdotool key Down; sleep 0.4; done
  sleep 0.6
  xdotool key Return
  sleep 2.5
  xdotool type --delay 110 keybindings
  sleep 1.4
  xdotool key Return
  # The hotkey list, for a while.
  done_rec search
  close_menus
fi

NOW_AI=$(cat ~/.config/ohmydebn/current/default-ai 2>/dev/null || echo unset)
if [[ "$NOW_AI" == "$ORIG_AI" ]]; then
  echo "default AI assistant unchanged: $NOW_AI"
else
  echo "WARNING: default AI assistant is now $NOW_AI, not $ORIG_AI; set it back in Setup > Defaults > Agent" >&2
fi

xdotool set_desktop "$ORIG_DESKTOP"
sleep 0.5
echo "desktop back on workspace $(( $(xdotool get_desktop) + 1 ))"
