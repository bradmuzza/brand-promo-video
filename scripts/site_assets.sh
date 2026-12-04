#!/usr/bin/env bash
# Download the logo, fonts, large images and videos listed in brand.json.
# Usage: site_assets.sh <brand.json> <out_dir>
set -euo pipefail
brand="$1"; out="$2"; mkdir -p "$out"
python3 - "$brand" <<'EOF' > "$out/.urls"
import json, sys, urllib.parse as u
b = json.load(open(sys.argv[1])); base = b.get("url", "")
urls = []
if b.get("logo"): urls.append(("logo", b["logo"]))
if b.get("ogImage"): urls.append(("og", b["ogImage"]))
for i, f in enumerate((b.get("fonts") or {}).get("files", [])): urls.append((f"font{i}", f))
for i, im in enumerate(b.get("images", [])): urls.append((f"img{i:02d}", im["src"]))
for i, v in enumerate(b.get("videos", [])): urls.append((f"vid{i:02d}", v if isinstance(v, str) else v.get("src")))
for name, x in urls:
    if x and not x.startswith("data:"): print(name, u.urljoin(base, x))
EOF
UA="Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0 Safari/537.36"
n=0
while read -r name url; do
  ext="$(echo "${url%%\?*}" | sed -E 's/.*\.([A-Za-z0-9]{2,5})$/\1/')"
  [ "$ext" = "$url" ] && ext=bin
  if curl -sfL --max-time 30 -o "$out/$name.$ext" "$url" || curl -sfL --max-time 30 -A "$UA" -o "$out/$name.$ext" "$url"; then n=$((n+1)); else echo "skip $name"; rm -f "$out/$name.$ext"; fi
done < "$out/.urls"
rm -f "$out/.urls"
echo "$n files -> $out"; ls "$out" | head -40
