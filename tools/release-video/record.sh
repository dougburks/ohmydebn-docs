#!/bin/bash
# Records the raw clips for a release's social media video; build.py turns
# them into the video. Each release rewrites the clips for its own New and
# Improvements items; this is 4.19.0's, and git history keeps each
# release's from then on. Run it on an OhMyDebn desktop running the new
# release, with a work directory outside the repositories. Whatever the
# clips are, a recording leaves the desktop as it found it: a clip that
# changes a setting puts it back, clips play out on an empty workspace,
# and the real session is never locked.
#
# 4.19.0's clips, both on an empty workspace of this desktop:
# - herdr: Apps > AI, down to Herdr App (agent GUI), Enter: Herdr opens on
#   the space it already has, fastfetch runs in its terminal, its window
#   closes (Alt+F4) and Herdr opens again with fastfetch still there.
#   Needs herdr-app installed and opened once beforehand, with its
#   welcome closed, one space made, and its terminal cleared. The terminal
#   keeps running in herdr-core, and the clip leaves it cleared again.
# - carousel: a terminal showing the release notes, the theme carousel
#   floating over it, four themes to the left to Lupine, and Enter: its
#   cherry-blossom intro plays on the desktop behind the terminal. This
#   one changes the theme, so the script puts back the theme and the
#   background it found afterwards (and says so if it couldn't).
# build.py's HERDR_SEGS, CAROUSEL_SEGS and the caption times are cut to
# the sleeps below; change them together.
# Usage: record.sh <work dir> [clip...]   (clips go to <work dir>/raw;
#        all of them unless some are named, to redo just those)
# OHMYDEBN_MENU runs another ohmydebn-menu for the herdr clip, such as a
# checkout's with a fix the installed package doesn't have yet.
set -uo pipefail
WORK="$1"
shift
CLIPS=" ${*:-herdr carousel} "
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

if [[ "$CLIPS" == *" herdr "* ]] && pgrep -x herdr-app >/dev/null; then
  echo "close Herdr's window first" >&2
  exit 1
fi

ORIG_DESKTOP=$(xdotool get_desktop)
xdotool set_desktop 1
# Out of the way, so the pointer highlights no row of a list.
xdotool mousemove $(( SW / 2 )) $(( SH * 9 / 10 ))
sleep 1

# Apps > AI, opened by the menu's own argument rather than through the
# OhMyDebn menu. Herdr App (agent GUI) is its thirteenth row; its search looks
# through the whole menu, so the row is reached with Down.
if [[ "$CLIPS" == *" herdr "* ]]; then
  rec herdr 22
  sleep 1
  setsid bash "$MENU" ai </dev/null >/dev/null 2>&1 &
  sleep 2
  for _ in $(seq 12); do xdotool key Down; sleep 0.3; done
  sleep 0.8
  xdotool key Return
  HERDR_WIN=$(xdotool search --sync --class herdr-app | head -1)
  sleep 2.5
  xdotool windowactivate --sync "$HERDR_WIN"
  xdotool type --delay 70 fastfetch; xdotool key Return
  sleep 3
  # Closed, then the desktop alone for a moment: the terminal goes on in
  # herdr-core.
  xdotool key alt+F4
  sleep 2
  setsid /usr/share/ohmydebn/bin/ohmydebn-herdr-app </dev/null >/dev/null 2>&1 &
  HERDR_WIN=$(xdotool search --sync --class herdr-app | head -1)
  done_rec herdr
  # Leave it as it was: the terminal cleared, the window closed.
  xdotool windowactivate --sync "$HERDR_WIN"
  xdotool type clear; xdotool key Return
  sleep 0.5
  xdotool key alt+F4
  sleep 1
fi

if [[ "$CLIPS" == *" carousel "* ]]; then

  # A terminal to show the carousel and the intro in front of: the release
  # notes, read-only, in Neovim, left of center so the desktop shows around it.
  setsid alacritty --title "OhMyDebn release notes" -e nvim -R "+/^## 4.19.0" "+normal zt" \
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
  for _ in 1 2 3 4; do xdotool key Left; sleep 1.2; done
  sleep 1.3
  xdotool key Return
  # Lupine's intro: seven and a half seconds, then the still.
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
