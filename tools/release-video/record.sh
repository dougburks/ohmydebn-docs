#!/bin/bash
# Records the raw clips for a release's social media video; build.py turns
# them into the video. Each release rewrites the clips for its own New and
# Improvements items; this is 4.22.0's, and git history keeps each
# release's from then on. Run it on an OhMyDebn desktop running the new
# release, with a work directory outside the repositories. Whatever the
# clips are, a recording leaves the desktop as it found it: a clip that
# changes a setting puts it back, clips play out on an empty workspace,
# and the real session is never locked.
#
# 4.22.0's were recorded in a throwaway test VM (tests/e2e in the ohmydebn
# repo: install-test.sh --keep), in its desktop session, on a 1920x1080
# screen. Set that size before login (PreferredMode in xorg.conf.d):
# changing it in the session set off the Mesa crash AGENTS.md describes.
# Software rendering is smooth enough, theme intros included. The clips:
# - cursors: in Neovim, with the Kanagawa theme, Shift + Q puts a cursor on
#   each of five selected lines, and text is typed at the start and the end
#   of all of them at once (new in Neovim 0.13).
# - projects: Space, F, P lists the projects in ~/projects (4.22.0's fix:
#   it needed fd), "weather" is typed and Enter pressed: that project's
#   files. The sample projects are made for the recording.
# - aether: Aether opens from its hotkey, a wallpaper in ~/Wallpapers is
#   clicked, its colors extracted, and the theme applied as neon-moon (fixed:
#   Aether offered an upgrade that broke it). The clicks are at fixed
#   places in the window Aether opens, on a 1920x1080 screen.
# build.py's segments and caption times are cut to the sleeps below;
# change them together.
# Usage: record.sh <work dir> [clip...]   (clips go to <work dir>/raw;
#        all of them unless some are named, to redo just those)
set -uo pipefail
WORK="$1"
shift
CLIPS=" ${*:-cursors projects aether} "
OUT="$WORK/raw"
mkdir -p "$OUT"
BIN=/usr/share/ohmydebn/bin
SIZE=$(xdpyinfo | awk '/dimensions:/{print $2}')
SW=${SIZE%x*}
SH=${SIZE#*x}
CURRENT=~/.config/ohmydebn/current/theme.name
AETHER_THEME=~/.config/ohmydebn/themes/neon-moon
PROJECTS=(home-server photo-backup weather-station)
WALLPAPERS=~/Wallpapers

rec() { # rec <name> <seconds> [draw_mouse]: records in the background
  ffmpeg -y -loglevel error -video_size "$SIZE" -framerate 30 -f x11grab -draw_mouse "${3:-0}" -i "$DISPLAY" \
    -t "$2" -c:v libx264 -preset ultrafast -crf 14 -pix_fmt yuv420p "$OUT/$1.mp4" &
  REC=$!
  T0=$(date +%s%N)
}
done_rec() { wait "$REC"; echo "recorded $1 at $(date +%T)"; }
# mark <what>: prints when something happens in the clip, for build.py.
mark() { echo "  $(( ($(date +%s%N) - T0) / 10000000 ))  $1 (hundredths of a second)"; }

glide() { # glide <x> <y>: moves the pointer there as a hand would
  local x y i
  eval "$(xdotool getmouselocation --shell | grep -E '^[XY]=' | tr 'XY' 'xy')"
  for i in $(seq 1 24); do
    xdotool mousemove $(( x + ($1 - x) * i / 24 )) $(( y + ($2 - y) * i / 24 ))
    sleep 0.015
  done
}

if [[ "$CLIPS" == *" aether "* && -e "$AETHER_THEME" ]]; then
  echo "$AETHER_THEME is already there; the aether clip would replace it" >&2
  exit 1
fi
if [[ "$CLIPS" == *" cursors "* || "$CLIPS" == *" projects "* ]]; then
  for p in "${PROJECTS[@]}"; do
    [[ -e ~/projects/$p ]] && { echo "$HOME/projects/$p is already there" >&2; exit 1; }
  done
fi
ORIG_THEME=$(cat "$CURRENT")
ORIG_DESKTOP=$(xdotool get_desktop)
xdotool set_desktop 1
# Out of the way, so the pointer highlights nothing.
xdotool mousemove $(( SW / 2 )) $(( SH - 5 ))
sleep 1

nvim_open() { # nvim_open <file>: Neovim in a terminal window, ready
  setsid -f alacritty --title Neovim -e nvim "$1" >/dev/null 2>&1 </dev/null
  sleep 5
}
nvim_close() { xdotool search --name '^Neovim$' windowactivate --sync key Escape Escape; xdotool type ':qa!'; xdotool key Return; sleep 1; }

if [[ "$CLIPS" == *" cursors "* || "$CLIPS" == *" projects "* ]]; then
  "$BIN/ohmydebn-theme-set" --no-intro kanagawa >/dev/null 2>&1
  sleep 2
  for p in "${PROJECTS[@]}"; do
    mkdir -p ~/projects/"$p"
    git -C ~/projects/"$p" init -q
  done
  printf '# Home server\n\nWhat runs where.\n' >~/projects/home-server/README.md
  printf '#!/bin/bash\n# Copy these folders to the backup server\nDocuments\nMusic\nPictures\nProjects\nVideos\n' >~/projects/photo-backup/backup.sh
  printf '# Weather station\n\nReads the sensor on the balcony every minute.\n' >~/projects/weather-station/README.md
  printf 'print("21.5 C")\n' >~/projects/weather-station/sensor.py
fi

if [[ "$CLIPS" == *" cursors "* ]]; then
  nvim_open ~/projects/photo-backup/backup.sh
  xdotool type --delay 100 'ggjj'
  sleep 1
  rec cursors 15
  sleep 1
  mark "selecting lines"
  xdotool type --delay 220 'V4j'
  sleep 0.8
  mark "Shift + Q"
  xdotool key shift+q
  sleep 1.3
  mark "typing at the start"
  xdotool type --delay 130 'Irsync -a '
  sleep 0.9
  xdotool key Escape
  sleep 0.4
  mark "typing at the end"
  xdotool type --delay 130 'A server:'
  sleep 1
  xdotool key Escape
  sleep 0.5
  mark "Esc: one cursor again"
  xdotool key Escape
  done_rec cursors
  nvim_close
fi

if [[ "$CLIPS" == *" projects "* ]]; then
  nvim_open ~/projects/home-server/README.md
  rec projects 12
  sleep 1
  mark "Space F P"
  xdotool type --delay 450 ' fp'
  sleep 2
  mark "typing weather"
  xdotool type --delay 140 weather
  sleep 1
  mark "Enter: its files"
  xdotool key Return
  sleep 2
  mark "Enter: a file"
  xdotool key Return
  done_rec projects
  nvim_close
fi

for p in "${PROJECTS[@]}"; do
  [[ "$CLIPS" == *" cursors "* || "$CLIPS" == *" projects "* ]] && rm -rf ~/projects/"$p"
done

if [[ "$CLIPS" == *" aether "* ]]; then
  "$BIN/ohmydebn-theme-set" --no-intro ohmydebn >/dev/null 2>&1
  mkdir -p "$WALLPAPERS"
  cp -n /usr/share/ohmydebn-themes/hackerman/backgrounds/1-synth-scape.jpg "$WALLPAPERS/"
  cp -n /usr/share/ohmydebn-themes/everforest/backgrounds/1-tree-tops.webp "$WALLPAPERS/"
  cp -n /usr/share/ohmydebn-themes/lupine/backgrounds/03-pastel-clouds.webp "$WALLPAPERS/"
  xdotool mousemove 1250 700
  sleep 2
  rec aether 24 1
  sleep 1
  mark "Ctrl + Shift + A"
  xdotool key ctrl+shift+a
  xdotool search --sync --onlyvisible --name '^Aether$' >/dev/null
  mark "window open"
  sleep 3
  glide 716 380
  mark "Browse local"
  xdotool click 1
  sleep 2
  glide 445 265
  mark "the wallpaper"
  xdotool click 1
  sleep 2
  glide 816 490
  mark "Extract"
  xdotool click 1
  sleep 2
  glide 750 752
  mark "Apply theme"
  xdotool click 1
  sleep 1
  xdotool key ctrl+a
  xdotool type --delay 110 neon-moon
  sleep 0.6
  glide 576 501
  mark "Save and Apply"
  xdotool click 1
  done_rec aether
  echo "theme after aether: $(cat "$CURRENT")"
  xdotool search --name '^Aether$' windowactivate --sync key alt+F4
  sleep 1
fi

if [[ "$(cat "$CURRENT")" != "$ORIG_THEME" ]]; then
  "$BIN/ohmydebn-theme-set" --no-intro "$ORIG_THEME" >/dev/null 2>&1
fi
echo "theme back to $(cat "$CURRENT")"
if [[ "$CLIPS" == *" aether "* && "$ORIG_THEME" != neon-moon ]]; then
  rm -rf "$AETHER_THEME"
fi
xdotool set_desktop "$ORIG_DESKTOP"
sleep 0.5
echo "desktop back on workspace $(( $(xdotool get_desktop) + 1 ))"
