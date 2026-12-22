#!/usr/bin/env bash
set -euo pipefail
# Keep the high resolution original in git. Only write resized copies to the build.
filename=$(bundle exec ruby -ryaml -e '
  name=YAML.safe_load_file("_data/profile.yml").fetch("image")
  abort "Use a JPEG, PNG or WebP filename in assets/img" unless name.to_s.match?(/\A[[:alnum:]][[:alnum:]_. -]*\.(?:jpe?g|png|webp)\z/i)
  puts name
')
source_image="assets/img/$filename"
[[ -s "$source_image" ]] || { echo "Missing portrait: $source_image" >&2; exit 1; }
dir=_site/assets/img
mkdir -p "$dir"
for size in 400 800; do
  stem=gp
  if [[ $size = 400 ]]; then stem=gp-400; fi
  convert "$source_image" -auto-orient -colorspace sRGB -resize "${size}x${size}^" \
    -gravity center -extent "${size}x${size}" -strip -quality 85 "$dir/$stem.webp"
done
convert "$source_image" -auto-orient -colorspace sRGB -resize '800x800^' -gravity center \
  -extent 800x800 -strip -sampling-factor 4:2:0 -quality 85 -interlace Plane "$dir/gp.jpg"
