#!/usr/bin/env bash
# thin-dmg.sh <in.dmg> <out.dmg>
# Strips every architecture but arm64 from the Mach-O files of the app in a
# DMG, re-signs the app ad hoc and writes a compressed DMG. The DMG's own
# layout (background, Applications link) is kept.
set -euo pipefail
in=$1 out=$2
work=$(mktemp -d)
mnt="$work/mnt"
mkdir "$mnt"
trap 'hdiutil detach -quiet -force "$mnt" 2>/dev/null || true; rm -rf "$work"' EXIT

hdiutil convert -quiet "$in" -format UDRW -o "$work/rw.dmg"
hdiutil attach -quiet -nobrowse -mountpoint "$mnt" "$work/rw.dmg"
app=$(find "$mnt" -maxdepth 1 -name '*.app' | head -n1)
[[ -n "$app" ]] || { echo "no .app in $in" >&2; exit 1; }

before=$(du -sk "$app" | cut -f1)
thinned=0
while IFS= read -r -d '' f; do
  archs=$(lipo -archs "$f" 2>/dev/null) || continue   # not Mach-O
  [[ "$archs" == *" "* ]] || continue                  # already thin
  [[ " $archs " == *" arm64 "* ]] || { echo "no arm64 in $f ($archs)" >&2; exit 1; }
  lipo "$f" -thin arm64 -output "$f.thin"
  chmod "$(stat -f %Lp "$f")" "$f.thin"
  mv -f "$f.thin" "$f"
  thinned=$((thinned + 1))
done < <(find "$app" -type f -size +0 -print0)

codesign --force --deep --sign - "$app"
codesign --verify --deep --strict "$app"
after=$(du -sk "$app" | cut -f1)
echo "thinned $thinned files: $((before / 1024)) MB -> $((after / 1024)) MB"

hdiutil detach -quiet "$mnt"
rm -f "$out"
hdiutil convert -quiet "$work/rw.dmg" -format UDZO -imagekey zlib-level=9 -o "$out"
