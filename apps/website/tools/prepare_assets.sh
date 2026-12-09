#!/usr/bin/env bash
# Rebuild website media from committed Pocket Mayhem source assets.
# Requires cwebp. No package installation or artwork generation is performed.
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
website_dir="$(cd "$script_dir/.." && pwd)"
repository_dir="$(cd "$website_dir/../.." && pwd)"
game_dir="$repository_dir/games/pocket_mayhem"
output_dir="$website_dir/public/assets"

if ! command -v cwebp >/dev/null 2>&1; then
  printf 'cwebp is required to prepare website images.\n' >&2
  exit 1
fi

mkdir -p "$output_dir/fonts"

# Preserve composition and aspect ratio; only resize and encode.
cwebp -quiet -q 86 -m 6 -sharp_yuv -metadata none -resize 1440 0 \
  "$game_dir/assets/images/workshop_hero.png" -o "$output_dir/workshop.webp"
cwebp -quiet -q 88 -m 6 -sharp_yuv -metadata none -resize 512 0 \
  "$game_dir/assets/images/app_icon.png" -o "$output_dir/mascot-icon.webp"

for scene in home puzzle delivery; do
  cwebp -quiet -q 88 -m 6 -sharp_yuv -metadata none -resize 780 0 \
    "$game_dir/docs/media/$scene.png" -o "$output_dir/$scene.webp"
done

# The small existing H.264 capture already has faststart metadata for playback.
cp "$game_dir/docs/media/gameplay.mp4" "$output_dir/gameplay.mp4"

# Keep the complete, licensed variable fonts; no compressor is required.
for family in Fredoka DMSans; do
  cp "$game_dir/assets/fonts/$family.ttf" "$output_dir/fonts/$family.ttf"
  cp "$game_dir/assets/fonts/$family-LICENSE.txt" "$output_dir/fonts/$family-LICENSE.txt"
done

printf 'Prepared website assets in %s\n' "$output_dir"
du -h "$output_dir"/*.webp "$output_dir/gameplay.mp4" "$output_dir/fonts"/*.ttf
