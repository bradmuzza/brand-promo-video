#!/usr/bin/env bash
# Download recent Instagram posts/reels for a public handle and build one contact sheet.
# Usage: ig_pull.sh <handle> <out_dir> [count]
# yt-dlp can't always read a whole profile. If <out_dir>/urls.txt exists (one post/reel URL per line,
# collected from the profile page in a browser), those posts are downloaded instead.
# Env: IG_COOKIES_BROWSER=chrome|safari|firefox to use a signed-in browser session.
set -euo pipefail
handle="${1#@}"; out="$2"; n="${3:-8}"
command -v yt-dlp >/dev/null || { echo "yt-dlp missing: brew install yt-dlp (or pip install yt-dlp)"; exit 1; }
mkdir -p "$out"
cookies=(); [ -n "${IG_COOKIES_BROWSER:-}" ] && cookies=(--cookies-from-browser "$IG_COOKIES_BROWSER")
if [ -f "$out/urls.txt" ]; then src=(-a "$out/urls.txt"); else src=(--playlist-end "$n" "https://www.instagram.com/$handle/"); fi
yt-dlp ${cookies[@]+"${cookies[@]}"} -q --no-warnings --ignore-errors --write-info-json --write-thumbnail \
  -o "$out/%(id)s.%(ext)s" "${src[@]}" 2>&1 | grep -v "No video formats found" | tail -5 || true
# Photo and carousel posts have no video; yt-dlp skips them. Their thumbnails (when written) still go on the contact sheet.

shopt -s nullglob
media=("$out"/*.mp4 "$out"/*.jpg "$out"/*.webp)
[ ${#media[@]} -eq 0 ] && { echo "No media downloaded. Collect post links into $out/urls.txt, try IG_COOKIES_BROWSER=chrome, or ask for screenshots."; exit 2; }
bash "$(dirname "$0")/contact.sh" "$out" "$out/contact.jpg"
for j in "$out"/*.info.json; do
  python3 -c "import json,sys;d=json.load(open(sys.argv[1]));print(d.get('id'),'|',(d.get('description') or '').replace(chr(10),' ')[:120])" "$j"
done
