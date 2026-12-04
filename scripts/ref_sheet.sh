#!/usr/bin/env bash
# Summarise a reference video: duration, cut times and one timestamped contact sheet.
# Usage: ref_sheet.sh <file-or-url> <out_dir>
set -euo pipefail
src="$1"; out="$2"; mkdir -p "$out"
if [[ "$src" =~ ^https?:// ]]; then
  command -v yt-dlp >/dev/null || { echo "yt-dlp missing: brew install yt-dlp"; exit 1; }
  cookies=(); [ -n "${IG_COOKIES_BROWSER:-}" ] && cookies=(--cookies-from-browser "$IG_COOKIES_BROWSER")
  yt-dlp ${cookies[@]+"${cookies[@]}"} -q --no-warnings -f "mp4/best" -o "$out/ref.%(ext)s" "$src"
  src="$(ls "$out"/ref.* | head -1)"
fi
d="$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$src")"
wh="$(ffprobe -v error -select_streams v -show_entries stream=width,height -of csv=p=0 "$src" | head -1)"
# Cut points (scene change > 0.3)
cuts="$(ffmpeg -hide_banner -i "$src" -vf "select='gt(scene,0.3)',showinfo" -an -f null - 2>&1 \
  | { grep -o 'pts_time:[0-9.]*' || true; } | cut -d: -f2 | awk '{printf "%.1f ", $1}')"
ncuts="$(echo "$cuts" | wc -w | tr -d ' ')"
# 16 frames evenly spaced, each stamped with its time
ffmpeg -nostdin -v error -y -i "$src" -vf "fps=16/$d,scale=220:-1,tile=8x2" \
  -frames:v 1 "$out/ref_sheet.jpg"
echo "sheet: 16 frames, left to right then the second row, one every $(echo "$d / 16" | bc -l | cut -c1-4)s"
printf "duration %.1fs  size %s  cuts %s (avg shot %.1fs)\ncut times: %s\nsheet: %s\n" \
  "$d" "$wh" "$ncuts" "$(echo "$d / ($ncuts + 1)" | bc -l)" "$cuts" "$out/ref_sheet.jpg"
