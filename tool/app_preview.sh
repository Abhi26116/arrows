#!/usr/bin/env bash
# Records the App Store app previews and encodes them.
#
#   ./tool/app_preview.sh [iphone|ipad]      (default: both)
#
# Films the scenes of tool/app_preview.dart, all six at once, joins them with
# short dissolves and encodes the result to what the App Store accepts:
#
#   iphone  886x1920   6.5"/6.7" portrait
#   ipad   1200x1600   12.9" portrait
#
# Both are H.264, 30fps, 15-30 seconds. Apple wants an audio track even when
# there is nothing to hear, so a silent one is muxed in.
set -euo pipefail

cd "$(dirname "$0")/.."

scenes=(cube board shapes themes streak home)
# How many frames each scene dissolves into the next for.
dissolve=6

command -v ffmpeg >/dev/null || {
  echo "ffmpeg is not installed — brew install ffmpeg" >&2
  exit 1
}

record() {
  local device="$1" out crop work scene pids=() failed=0
  case "$device" in
    iphone) out=store/preview/app_preview_iphone_6.7.mp4; crop=886:1920 ;;
    ipad)   out=store/preview/app_preview_ipad_12.9.mp4;  crop=1200:1600 ;;
    *) echo "unknown device: $device" >&2; return 1 ;;
  esac

  work="$(mktemp -d "${TMPDIR:-/tmp}/arrows_preview_${device}.XXXXXX")"
  mkdir -p store/preview

  echo "==> $device: filming ${#scenes[@]} scenes"
  for scene in "${scenes[@]}"; do
    flutter test tool/app_preview.dart \
      --dart-define=SCREENSHOT_MODE=true \
      --dart-define=DEVICE="$device" \
      --dart-define=SCENE="$scene" \
      --dart-define=OUT="$work/$scene.mkv" >"$work/$scene.log" 2>&1 &
    pids+=($!)
  done
  for i in "${!pids[@]}"; do
    wait "${pids[$i]}" || {
      failed=1
      echo "==> $device: ${scenes[$i]} failed, see $work/${scenes[$i]}.log" >&2
    }
  done
  [ "$failed" = 0 ] || return 1

  # Each dissolve starts that many frames before the film so far runs out.
  local inputs=() graph="" last="" total=0 n=0 frames
  for scene in "${scenes[@]}"; do
    frames=$(ffprobe -v error -count_packets -select_streams v \
      -show_entries stream=nb_read_packets -of csv=p=0 "$work/$scene.mkv")
    inputs+=(-i "$work/$scene.mkv")
    # The render lands a pixel or two off the exact preview size; crop rather
    # than scale so nothing is stretched.
    graph+="[$n:v]crop=$crop:0:0,format=gbrp,settb=1/30,setpts=N[s$n];"
    if [ "$n" = 0 ]; then
      last=s0
      total=$frames
    else
      total=$((total - dissolve))
      graph+="[$last][s$n]xfade=transition=fade"
      graph+=":duration=$(seconds $dissolve):offset=$(seconds $total)[x$n];"
      last="x$n"
      total=$((total + frames))
    fi
    n=$((n + 1))
  done
  graph+="[$last]scale=out_color_matrix=bt709:out_range=tv,format=yuv420p[v]"

  echo "==> $device: $total frames, $(seconds $total)s"
  if [ "$total" -lt 450 ] || [ "$total" -gt 900 ]; then
    echo "the App Store wants 15-30s, i.e. 450-900 frames" >&2
    return 1
  fi

  ffmpeg -y -loglevel error "${inputs[@]}" \
    -f lavfi -i anullsrc=channel_layout=stereo:sample_rate=44100 \
    -filter_complex "$graph" -map "[v]" -map "$n:a" -t "$(seconds $total)" \
    -c:v libx264 -profile:v high -level 4.0 -r 30 -crf 16 -preset slow \
    -colorspace bt709 -color_primaries bt709 -color_trc bt709 -color_range tv \
    -c:a aac -b:a 128k -movflags +faststart \
    "$out"

  rm -rf "$work"

  echo "==> $out"
  ffprobe -v error -show_entries format=duration,size \
    -show_entries stream=codec_name,width,height,r_frame_rate \
    -of default=noprint_wrappers=1 "$out"
  echo
}

seconds() {
  awk -v f="$1" 'BEGIN { printf "%.4f", f / 30 }'
}

if [ $# -eq 0 ]; then
  record iphone
  record ipad
else
  record "$1"
fi
