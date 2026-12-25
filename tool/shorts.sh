#!/usr/bin/env bash
# Records the YouTube Shorts / Instagram Reels clips.
#
#   ./tool/shorts.sh [name ...]      (default: all of them)
#
# The clips are listed in tool/shorts.dart: which level, which caption, which
# colour. Each is played to the end through the shipping game and encoded to
# store/shorts/<name>.mp4, 1080x1920 H.264 at 30fps, with the sounds the game
# played while it was filmed.
set -euo pipefail

cd "$(dirname "$0")/.."

# How many to film at once. More, or a busy computer, and filming falls behind
# the game's clock; the clip then fails instead of showing a broken combo.
at_once=2

command -v ffmpeg >/dev/null || {
  echo "ffmpeg is not installed — brew install ffmpeg" >&2
  exit 1
}

if [ $# -eq 0 ]; then
  # shellcheck disable=SC2046
  set -- $(sed -n "s/^  '\([a-z0-9_]*\)': _Clip($/\1/p" tool/shorts.dart)
fi

work="$(mktemp -d "${TMPDIR:-/tmp}/arrows_shorts.XXXXXX")"
mkdir -p store/shorts

record() {
  local name="$1"
  flutter test tool/shorts.dart \
    --dart-define=SCREENSHOT_MODE=true \
    --dart-define=CLIP="$name" \
    --dart-define=OUT="$work/$name.mkv" >"$work/$name.log" 2>&1 || {
    echo "==> $name failed, see $work/$name.log" >&2
    return 1
  }
  python3 tool/mix_sounds.py "$work/$name.mkv.sounds" "$(ffprobe -v error \
    -show_entries format=duration -of csv=p=0 "$work/$name.mkv")" \
    "$work/$name.wav"
  # Every clip as loud as the next, whatever its sounds and however fast it is.
  local loud
  loud="$(ffmpeg -hide_banner -nostats -i "$work/$name.wav" -af ebur128 \
    -f null - 2>&1 | awk '$1 == "I:" { v = $2 } END { print v }')"
  ffmpeg -y -loglevel error -i "$work/$name.mkv" -i "$work/$name.wav" \
    -af "volume=$(awk -v at="$loud" 'BEGIN { print -15 - at }')dB" \
    -vf "scale=out_color_matrix=bt709:out_range=tv,format=yuv420p" \
    -c:v libx264 -profile:v high -level 4.1 -r 30 -crf 18 \
    -colorspace bt709 -color_primaries bt709 -color_trc bt709 -color_range tv \
    -c:a aac -b:a 128k -movflags +faststart \
    "store/shorts/$name.mp4"
  echo "==> store/shorts/$name.mp4, $(ffprobe -v error \
    -show_entries format=duration -of csv=p=0 "store/shorts/$name.mp4")s"
}

failed=0
while [ $# -gt 0 ]; do
  pids=()
  for name in "${@:1:$at_once}"; do
    record "$name" &
    pids+=($!)
  done
  for pid in "${pids[@]}"; do wait "$pid" || failed=1; done
  shift $(($# < at_once ? $# : at_once))
done
[ "$failed" = 0 ] || exit 1
rm -rf "$work"
