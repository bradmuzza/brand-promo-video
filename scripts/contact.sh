#!/usr/bin/env bash
# One labelled contact sheet of every image and video under a folder (6 frames per video).
# Labels are drawn with Pillow, so ffmpeg builds without drawtext work too.
# Usage: contact.sh <assets_dir> [out.jpg]
set -euo pipefail
dir="$1"; out="${2:-$dir/contact.jpg}"; tmp="$(mktemp -d)"; i=0
: > "$tmp/labels.txt"
while IFS= read -r -d '' f; do
  name="$(basename "$f")"; t="$tmp/$(printf %04d $i).jpg"
  lower="$(printf %s "$f" | tr "[:upper:]" "[:lower:]")"
  case "$lower" in
    *.mp4|*.mov|*.webm|*.m4v)
      d="$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$f" </dev/null | cut -d. -f1)"
      ffmpeg -nostdin -v error -y -i "$f" -vf "fps=6/${d:-6},scale=200:-1,tile=6x1" -frames:v 1 "$t" || continue
      label="$name ${d}s" ;;
    *.jpg|*.jpeg|*.png|*.webp|*.avif)
      ffmpeg -nostdin -v error -y -i "$f" -vf "scale=-1:200" -frames:v 1 "$t" || continue
      label="$name" ;;
    *) continue ;;
  esac
  printf '%s\t%s\n' "$t" "$label" >> "$tmp/labels.txt"; i=$((i+1))
done < <(find "$dir" -type f ! -name 'contact*.jpg' ! -name '*.sheet.jpg' ! -name '*.tile.jpg' ! -name '*.json' -print0 | sort -z)
[ $i -eq 0 ] && { echo "no media in $dir"; rm -rf "$tmp"; exit 2; }
python3 -c 'import PIL' 2>/dev/null || python3 -m pip install -q pillow >/dev/null 2>&1 || python3 -m pip install -q --user --break-system-packages pillow >/dev/null 2>&1 || python3 -m pip install -q --user pillow
python3 - "$tmp/labels.txt" "$out" <<'EOF'
import sys, subprocess
try:
    from PIL import Image, ImageDraw
except ImportError:
    subprocess.run([sys.executable, "-m", "pip", "install", "-q", "pillow"]); from PIL import Image, ImageDraw
items = [l.rstrip("\n").split("\t") for l in open(sys.argv[1]) if l.strip()]
tiles = []
for path, label in items:
    im = Image.open(path).convert("RGB")
    t = Image.new("RGB", (im.width, im.height + 22), "black"); t.paste(im, (0, 22))
    ImageDraw.Draw(t).text((5, 5), label[:60], fill="white"); tiles.append(t)
W, rows, row, w = 1200, [], [], 0
for t in tiles:
    if row and w + t.width > W: rows.append(row); row, w = [], 0
    row.append(t); w += t.width + 4
rows.append(row)
H = sum(max(i.height for i in r) + 4 for r in rows)
c = Image.new("RGB", (W, H), "white"); y = 0
for r in rows:
    x = 0
    for t in r: c.paste(t.crop((0, 0, min(t.width, W - x), t.height)), (x, y)); x += t.width + 4
    y += max(i.height for i in r) + 4
c.save(sys.argv[2], quality=80); print(f"{len(tiles)} items -> {sys.argv[2]} ({W}x{H})")
EOF
rm -rf "$tmp"
