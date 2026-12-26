#!/bin/bash
# Records the raw clips for a release's social media video; build.py turns
# them into the video. Each release rewrites the clips for its own New and
# Improvements items; this is 4.21.0's, and git history keeps each
# release's from then on. Run it on an OhMyDebn desktop running the new
# release, with a work directory outside the repositories. Whatever the
# clips are, a recording leaves the desktop as it found it: a clip that
# changes a setting puts it back, clips play out on an empty workspace,
# and the real session is never locked.
#
# 4.21.0's were recorded in a throwaway test VM (tests/e2e in the ohmydebn
# repo: install-test.sh --keep), in its desktop session, on a 1920x1080
# screen. Set that size before login (PreferredMode in xorg.conf.d):
# changing it in the session set off the Mesa crash AGENTS.md describes.
# Software rendering is smooth enough, theme intros included. The clips:
# - picker: the theme picker opens, S opens its search, "everforest" is
#   typed and Enter pressed straight away: it's applied, with its intro
#   (4.21.0's fix: it could apply the theme selected before typing).
# - remove: with a theme of the user's own in use (a copy of Catppuccin
#   Latte named my-own-theme), R twice in the picker removes it, and the
#   desktop goes back to OhMyDebn's default theme (4.21.0's fix: it kept
#   the look of a theme that was no longer there).
# - cliamp: cliamp 3 opens from its hotkey and plays a radio playlist. It
#   has to be installed already.
# build.py's segments and caption times are cut to the sleeps below;
# change them together.
# Usage: record.sh <work dir> [clip...]   (clips go to <work dir>/raw;
#        all of them unless some are named, to redo just those)
set -uo pipefail
WORK="$1"
shift
CLIPS=" ${*:-picker remove cliamp} "
OUT="$WORK/raw"
mkdir -p "$OUT"
BIN=/usr/share/ohmydebn/bin
SIZE=$(xdpyinfo | awk '/dimensions:/{print $2}')
SW=${SIZE%x*}
SH=${SIZE#*x}
CURRENT=~/.config/ohmydebn/current/theme.name
OWN=~/.config/ohmydebn/themes/my-own-theme

rec() { # rec <name> <seconds>: records in the background
  ffmpeg -y -loglevel error -video_size "$SIZE" -framerate 30 -f x11grab -draw_mouse 0 -i "$DISPLAY" \
    -t "$2" -c:v libx264 -preset ultrafast -crf 14 -pix_fmt yuv420p "$OUT/$1.mp4" &
  REC=$!
}
done_rec() { wait "$REC"; echo "recorded $1 at $(date +%T)"; }

if [[ "$CLIPS" == *" remove "* && -e "$OWN" ]]; then
  echo "$OWN is already there; the remove clip would delete it" >&2
  exit 1
fi
ORIG_THEME=$(cat "$CURRENT")
ORIG_DESKTOP=$(xdotool get_desktop)
xdotool set_desktop 1
# Out of the way, so the pointer highlights nothing.
xdotool mousemove $(( SW / 2 )) $(( SH - 5 ))
sleep 1

if [[ "$CLIPS" == *" picker "* ]]; then
  "$BIN/ohmydebn-theme-set" --no-intro ohmydebn >/dev/null 2>&1
  sleep 2
  rec picker 18
  sleep 1
  xdotool key ctrl+super+t
  sleep 2.5
  xdotool key s
  sleep 0.8
  xdotool type --delay 140 everforest
  xdotool key Return
  done_rec picker
  echo "theme after picker: $(cat "$CURRENT")"
fi

if [[ "$CLIPS" == *" remove "* ]]; then
  cp -r /usr/share/ohmydebn-themes/catppuccin-latte "$OWN"
  "$BIN/ohmydebn-theme-set" --no-intro my-own-theme >/dev/null 2>&1
  sleep 3
  rec remove 13
  sleep 1.5
  xdotool key ctrl+super+t
  sleep 2.5
  xdotool key r
  sleep 1.8
  xdotool key r
  sleep 5
  # The picker stays open after a removal.
  xdotool key Escape
  done_rec remove
  echo "theme after remove: $(cat "$CURRENT"); my-own-theme $([[ -e "$OWN" ]] && echo still there || echo gone)"
fi

if [[ "$CLIPS" == *" cliamp "* ]]; then
  "$BIN/ohmydebn-theme-set" --no-intro ohmydebn >/dev/null 2>&1
  sleep 2
  rec cliamp 17
  sleep 1
  xdotool key ctrl+alt+m
  sleep 4
  xdotool key Return
  sleep 2.5
  xdotool key Return
  sleep 6
  cliamp status 2>&1 | head -2
  done_rec cliamp
  xdotool search --name '^cliamp$' windowactivate --sync key q
fi

if [[ "$(cat "$CURRENT")" != "$ORIG_THEME" ]]; then
  "$BIN/ohmydebn-theme-set" --no-intro "$ORIG_THEME" >/dev/null 2>&1
fi
echo "theme back to $(cat "$CURRENT")"
xdotool set_desktop "$ORIG_DESKTOP"
sleep 0.5
echo "desktop back on workspace $(( $(xdotool get_desktop) + 1 ))"
