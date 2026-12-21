#!/usr/bin/env bash
set -euo pipefail
# Keep the high resolution original in git. Only write resized copies to the build.
dir=_site/assets/img
mkdir -p "$dir"
for size in 400 800; do
  stem=gp
  if [[ $size = 400 ]]; then stem=gp-400; fi
  convert assets/img/gp.jpg -auto-orient -colorspace sRGB -resize "${size}x${size}^" \
    -gravity center -extent "${size}x${size}" -strip -quality 85 "$dir/$stem.webp"
done
convert assets/img/gp.jpg -auto-orient -colorspace sRGB -resize '800x800^' -gravity center \
  -extent 800x800 -strip -sampling-factor 4:2:0 -quality 85 -interlace Plane "$dir/gp.jpg"
