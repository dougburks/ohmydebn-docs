#!/bin/bash
# Records the raw clips for a release's social media video; build.py turns
# them into the video. Each release rewrites the clips for its own New and
# Improvements items; this is 4.18.0's, and git history keeps each
# release's from then on. Run it on an OhMyDebn desktop running the new
# release, with a work directory outside the repositories. Whatever the
# clips are, a recording leaves the desktop as it found it: a clip that
# changes a setting puts it back, clips play out on an empty workspace,
# and the real session is never locked.
#
# 4.18.0's clips, both on an empty workspace of this desktop:
# - ai: the panel's AI button picker (what clicking the robot opens), then
#   its "Choose another assistant" item, which lists every assistant.
#   Closed without starting anything; the default assistant is untouched.
# - carousel: a terminal showing the release notes, the theme carousel
#   floating over it, three themes to the left to Matte Black, and Enter:
#   its ship-at-sea intro plays on the desktop behind the terminal. This
#   one changes the theme, so the script puts back the theme and the
#   background it found afterwards (and says so if it couldn't).
# build.py's AI_SEGS, CAROUSEL_SEGS and the caption times are cut to the
# sleeps below; change them together.
# Usage: record.sh <work dir> [clip...]   (clips go to <work dir>/raw;
#        all of them unless some are named, to redo just those)
# OHMYDEBN_MENU runs another ohmydebn-menu for the ai clip, such as a
# checkout's with a fix the installed package doesn't have yet.
set -uo pipefail
WORK="$1"
shift
CLIPS=" ${*:-ai carousel} "
OUT="$WORK/raw"
mkdir -p "$OUT"
BIN=/usr/share/ohmydebn/bin
MENU="${OHMYDEBN_MENU:-$BIN/ohmydebn-menu}"
DOCS="$(cd "$(dirname "$0")/../.." && pwd)"
SIZE=$(xdpyinfo | awk '/dimensions:/{print $2}')
SW=${SIZE%x*}
SH=${SIZE#*x}

rec() { # rec <name> <seconds>: records in the background
  ffmpeg -y -loglevel error -video_size "$SIZE" -framerate 30 -f x11grab -draw_mouse 0 -i "$DISPLAY" \
    -t "$2" -c:v libx264 -preset ultrafast -crf 14 -pix_fmt yuv420p "$OUT/$1.mp4" &
  REC=$!
}
done_rec() { wait "$REC"; echo "recorded $1 at $(date +%T)"; }
close_menus() { # Escape until no OhMyDebn menu is left (each steps back one level)
  for _ in 1 2 3 4 5; do
    pgrep -f "^(/bin/)?bash .*ohmydebn-menu( |\$)" >/dev/null || return 0
    xdotool key Escape; sleep 0.5
  done
}

# What the carousel clip changes, to put back afterwards.
ORIG_THEME=$(<~/.config/ohmydebn/current/theme.name)
ORIG_BG=$(readlink -f ~/.config/ohmydebn/current/background)
# Its number, counted the way ohmydebn-theme-bg-next counts for
# --background: the user's own backgrounds for the theme and the theme's,
# sorted by byte, from 1.
ORIG_BG_INDEX=$(find -L ~/.config/ohmydebn/backgrounds/"$ORIG_THEME"/ ~/.config/ohmydebn/current/theme/backgrounds/ \
  -maxdepth 1 -type f 2>/dev/null | LC_ALL=C sort | while read -r f; do readlink -f "$f"; done |
  grep -nxF "$ORIG_BG" | cut -d: -f1)
echo "theme $ORIG_THEME, background ${ORIG_BG##*/} (#${ORIG_BG_INDEX:-?})"

ORIG_DESKTOP=$(xdotool get_desktop)
xdotool set_desktop 1
# Out of the way, so the pointer highlights no row of a list.
xdotool mousemove $(( SW / 2 )) $(( SH * 9 / 10 ))
sleep 1

# The robot's picker, opened by its command rather than by clicking the
# panel, which runs the same. The first two seconds show the panel alone,
# for build.py to zoom in on the robot.
# Its search looks through the whole menu rather than these rows, so the
# last row, Choose another assistant, is reached with Down.
if [[ "$CLIPS" == *" ai "* ]]; then
  rec ai 15
  sleep 2
  setsid bash "$MENU" ai-button </dev/null >/dev/null 2>&1 &
  sleep 3
  for _ in 1 2 3 4; do xdotool key Down; sleep 0.45; done
  sleep 0.8
  xdotool key Return; sleep 5
  close_menus
  done_rec ai
fi

if [[ "$CLIPS" == *" carousel "* ]]; then

  # A terminal to show the carousel and the intro in front of: the release
  # notes, read-only, in Neovim, left of center so the desktop shows around it.
  setsid alacritty --title "OhMyDebn release notes" -e nvim -R "+/^## 4.18.0" "+normal zt" \
    "$DOCS/docs/release-notes.md" </dev/null >/dev/null 2>&1 &
  TERM_PID=$!
  sleep 2.5
  TERM_WIN=$(xdotool search --sync --pid "$TERM_PID" | tail -1)
  xdotool windowsize "$TERM_WIN" $(( SW * 46 / 100 )) $(( SH * 62 / 100 ))
  xdotool windowmove "$TERM_WIN" $(( SW * 14 / 100 )) $(( SH * 17 / 100 ))
  xdotool mousemove $(( SW / 2 )) $(( SH * 9 / 10 ))
  sleep 1.5

  rec carousel 24
  sleep 1
  setsid "$BIN/ohmydebn-theme-carousel" </dev/null >/dev/null 2>&1 &
  sleep 3
  for _ in 1 2 3; do xdotool key Left; sleep 1.4; done
  sleep 1.3
  xdotool key Return
  # The intro: about seven and a half seconds, then the still.
  done_rec carousel

  sleep 2
  kill "$TERM_PID" 2>/dev/null
  sleep 1

  # Put the theme and background back, without an intro.
  "$BIN/ohmydebn-theme-set" --no-intro ${ORIG_BG_INDEX:+--background "$ORIG_BG_INDEX"} "$ORIG_THEME" >/dev/null 2>&1
  NOW_BG=$(readlink -f ~/.config/ohmydebn/current/background)
  if [[ "$NOW_BG" == "$ORIG_BG" ]]; then
    echo "theme and background put back: $ORIG_THEME, ${ORIG_BG##*/}"
  else
    echo "WARNING: background is now $NOW_BG, not $ORIG_BG; set it back from the carousel" >&2
  fi
fi

xdotool set_desktop "$ORIG_DESKTOP"
sleep 0.5
echo "desktop back on workspace $(( $(xdotool get_desktop) + 1 ))"
