#!/usr/bin/env bash
# Build a QR code with an image centered in it.
# Usage: qr_with_image.sh <image> <text> <output.png>
# Uses error correction level H so the centered image can cover part of the code.
set -euo pipefail

if [ "$#" -ne 3 ]; then
  echo "usage: $0 <image> <text> <output.png>" >&2
  exit 2
fi

image="$1"
text="$2"
out="$3"
logo_pct=22

tmp_qr="$(mktemp -t qr).png"
trap 'rm -f "$tmp_qr"' EXIT

qrencode -l H -s 12 -m 4 -o "$tmp_qr" "$text"

qr_w="$(magick identify -format '%w' "$tmp_qr")"
logo_w=$(( qr_w * logo_pct / 100 ))

magick "$tmp_qr" \
  \( "$image" -resize "${logo_w}x${logo_w}" -background white -gravity center -extent "${logo_w}x${logo_w}" -bordercolor white -border 16 \) \
  -gravity center -composite "$out"

# Check the code still decodes to the exact text.
decoded="$(zbarimg --quiet --raw "$out")"
if [ "$decoded" != "$text" ]; then
  echo "decode mismatch: got '$decoded'" >&2
  exit 1
fi
echo "ok: $out decodes to the text"
