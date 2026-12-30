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
# - shots: not a clip but the screenshots of the opening's 3D scenes, taken
#   anew for each release so they never age: the default theme's desktop
#   with four windows (desktop), and Tokyo Night's with four tiled ones
#   (tiling). Each is saved with its windows, without them, and with a list
#   of where they were, for build.py to take apart.
# - cursors: in Neovim, with the Kanagawa theme, Shift + Q puts a cursor on
#   each of five selected lines, and text is typed at the start and the end
#   of all of them at once (new in Neovim 0.13).
# - projects: Space, F, P lists the projects in ~/projects (4.22.0's fix:
#   it needed fd), "weather" is typed and Enter pressed: that project's
#   files. The sample projects are made for the recording.
# - aether: Aether opens from its hotkey, a photo is clicked, its colors
#   extracted, and the theme applied as northern-lights (fixed: Aether
#   offered an upgrade that broke it). A photo rather than a theme's
#   wallpaper, which would only make a theme people already have. It's
#   <work dir>/photo/northern-lights.jpg, not kept here:
#   https://commons.wikimedia.org/wiki/File:Lofoten,_Norway_(Unsplash).jpg
#   (by Johannes Groll, CC0). The clicks are at fixed places in the window
#   Aether opens, on a 1920x1080 screen.
# build.py's segments and caption times are cut to the sleeps below;
# change them together.
# Usage: record.sh <work dir> [clip...]   (clips go to <work dir>/raw;
#        all of them unless some are named, to redo just those)
set -uo pipefail
WORK="$1"
shift
CLIPS=" ${*:-shots cursors projects aether} "
OUT="$WORK/raw"
mkdir -p "$OUT"
BIN=/usr/share/ohmydebn/bin
SIZE=$(xdpyinfo | awk '/dimensions:/{print $2}')
SW=${SIZE%x*}
SH=${SIZE#*x}
CURRENT=~/.config/ohmydebn/current/theme.name
AETHER_THEME=~/.config/ohmydebn/themes/northern-lights
PHOTO="$WORK/photo/northern-lights.jpg"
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
if [[ "$CLIPS" == *" aether "* ]] && xdotool search --onlyvisible --name '^Aether$' >/dev/null 2>&1; then
  echo "Aether is open; the aether clip starts with it closed" >&2
  exit 1
fi
if [[ "$CLIPS" == *" aether "* && ! -e "$PHOTO" ]]; then
  echo "The aether clip needs $PHOTO" >&2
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

shot() { # shot <file>: a screenshot, without the pointer
  ffmpeg -y -loglevel error -video_size "$SIZE" -f x11grab -draw_mouse 0 -i "$DISPLAY" -frames:v 1 "$OUT/$1"
}
# window <title>: its id, once it's on screen.
window() {
  local id
  for _ in $(seq 40); do
    id=$(xdotool search --onlyvisible --name "^$1\$" 2>/dev/null | tail -1)
    [[ -n "$id" ]] && { echo "$id"; return; }
    sleep 0.25
  done
  echo "no window called $1" >&2
  return 1
}
term() { # term <title> <command...>: a terminal window running it
  local title="$1"
  shift
  setsid -f alacritty --title "$title" -e "$@" >/dev/null 2>&1 </dev/null
  window "$title" >/dev/null || exit 1
}
# take <name> <window id...>: the screenshots and the windows' places, then
# closes the windows. A window's place is its frame's, title bar included.
take() {
  local name="$1" id
  shift
  shot "$name-full.png"
  for id in "$@"; do
    { xprop -id "$id" _NET_FRAME_EXTENTS; xwininfo -id "$id"; } | awk '
      /FRAME_EXTENTS/{gsub(",", ""); l=$3; r=$4; t=$5; b=$6}
      /Absolute upper-left X/{x=$4} /Absolute upper-left Y/{y=$4} /Width/{w=$2} /Height/{h=$2}
      END{print x - l, y - t, w + l + r, h + t + b}'
  done >"$OUT/$name.txt"
  for id in "$@"; do xdotool windowclose "$id"; done
  sleep 2
  shot "$name-empty.png"
  echo "shots: $name, windows at $(paste -sd';' "$OUT/$name.txt")"
}
# tile <window id> <column> <row>: into a quarter of the screen, as the
# Ctrl + Shift + keypad hotkeys do.
tile() {
  xdotool windowactivate --sync "$1"
  sleep 0.5
  gdbus call --session --dest org.gTile.Control --object-path /org/gTile/Control \
    --method org.gTile.Control.TileFocusedWindow 2 2 "$2" "$3" 1 1 >/dev/null
  sleep 1
}

if [[ "$CLIPS" == *" shots "* ]]; then
  "$BIN/ohmydebn-theme-set" --no-intro ohmydebn >/dev/null 2>&1
  "$BIN/ohmydebn-theme-bg-set" ~/.config/ohmydebn/current/theme/backgrounds/shaded_landscape.png >/dev/null 2>&1
  sleep 2
  term "System Summary" bash -c 'fastfetch; exec sleep 600'
  term OpenCode /usr/bin/opencode-cli
  term Neovim nvim "+/^show_apps_menu" -c "normal! zt" /usr/share/ohmydebn/bin/ohmydebn-menu
  term btop btop
  sleep 6
  IDS=("$(window "System Summary")" "$(window OpenCode)" "$(window Neovim)" "$(window btop)")
  PLACES=("50 60 860 445" "1090 60 780 340" "50 590 860 440" "1010 535 860 495")
  for i in 0 1 2 3; do
    read -r x y w h <<<"${PLACES[$i]}"
    xdotool windowsize "${IDS[$i]}" "$w" "$h" windowmove "${IDS[$i]}" "$x" "$y"
  done
  sleep 3
  take desktop "${IDS[@]}"

  "$BIN/ohmydebn-theme-set" --no-intro tokyo-night >/dev/null 2>&1
  sleep 2
  term Neovim nvim "+/^show_apps_menu" -c "normal! zt" /usr/share/ohmydebn/bin/ohmydebn-menu
  term btop btop
  term cliamp "$BIN/ohmydebn-cliamp-run"
  term "System Summary" bash -c 'fastfetch; exec sleep 600'
  sleep 6
  IDS=("$(window Neovim)" "$(window btop)" "$(window cliamp)" "$(window "System Summary")")
  tile "${IDS[0]}" 0 0
  tile "${IDS[1]}" 1 0
  tile "${IDS[2]}" 0 1
  tile "${IDS[3]}" 1 1
  sleep 3
  take tiling "${IDS[@]}"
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
  "$BIN/ohmydebn-theme-bg-set" ~/.config/ohmydebn/current/theme/backgrounds/shaded_landscape.png >/dev/null 2>&1
  mkdir -p "$WALLPAPERS"
  cp -n "$PHOTO" "$WALLPAPERS/"
  # The newest picture is listed first, and Aether adds samples of its own
  # when it first opens.
  touch -d '+1 day' "$WALLPAPERS/${PHOTO##*/}"
  xdotool mousemove 1250 700
  sleep 2
  rec aether 24 1
  sleep 1
  mark "Ctrl + Shift + A"
  xdotool key ctrl+shift+a
  window Aether >/dev/null || exit 1
  mark "window open"
  sleep 3
  glide 716 380
  mark "Browse local"
  xdotool click 1
  sleep 2
  glide 150 265
  mark "the photo"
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
  xdotool type --delay 80 northern-lights
  sleep 0.6
  glide 576 501
  mark "Save and Apply"
  xdotool click 1
  done_rec aether
  echo "theme after aether: $(cat "$CURRENT")"
  xdotool windowactivate --sync "$(window Aether)" key alt+F4
  sleep 1
fi

if [[ "$(cat "$CURRENT")" != "$ORIG_THEME" ]]; then
  "$BIN/ohmydebn-theme-set" --no-intro "$ORIG_THEME" >/dev/null 2>&1
fi
echo "theme back to $(cat "$CURRENT")"
if [[ "$CLIPS" == *" aether "* && "$ORIG_THEME" != northern-lights ]]; then
  rm -rf "$AETHER_THEME"
fi
xdotool set_desktop "$ORIG_DESKTOP"
sleep 0.5
echo "desktop back on workspace $(( $(xdotool get_desktop) + 1 ))"
