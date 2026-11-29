#!/bin/sh
# Null-ADB minimalist banner builder — Author & Developer: Gab
# Inputs: ../minimal-art.png (key visual)  Output: <repo>/banner.png, <repo>/banner.jpg
#
# Deliberately flat: one wordmark in a single ink colour, a thin rule, a wide
# letter-spaced tag line. No glow, no gradient fill, no grain, no vignette —
# the art already carries the gradient, the type only has to sit still on it.
set -e
SRC=$(cd "$(dirname "$0")/.." && pwd)/minimal-art.png
R=$(cd "$(dirname "$0")/../.." && pwd)
F=$(cd "$(dirname "$0")/../fonts" && pwd)
DG=$F/DelaGothicOne_400Regular.ttf
ZK=$F/ZenKakuGothicNew_500Medium.ttf
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT

WIDTH=1200
HEIGHT=320
# wordmark: 76pt Dela gives ~57px of ink; -trim removes label padding so every
# offset below is measured from real pixels, not from bounding-box slack.
KOFF=104   # top of the wordmark ink
TAGY=196   # tag line
RULEY=220  # hairline rule
BYY=234    # byline

# ---------- 1. background ----------
# Anchored to the right edge: the figure stays in the right third and the empty
# left side becomes the wordmark field. No darkening stack beyond one wash.
convert -size ${WIDTH}x${HEIGHT} xc:'#0b1020' "$SRC" \
  -resize x${HEIGHT}^ -gravity east -crop ${WIDTH}x${HEIGHT}+0+0 +repage \
  -compose over -composite "$T/bg.png"

convert -size ${WIDTH}x${HEIGHT} xc:'#0b1020' -alpha set -channel A \
  -fx '0.30*(1-i/w)^1.9' +channel "$T/wash.png"
convert "$T/bg.png" "$T/wash.png" -composite "$T/bg2.png"

# ---------- 2. type ----------
convert -background none -fill '#f3e6d8' -font "$DG" -pointsize 76 \
  -kerning 4 -antialias label:"NULL·ADB" -trim +repage -depth 8 "$T/wm.png"

convert -background none -fill '#cbbbb0' -font "$ZK" -pointsize 13 \
  -kerning 8 -antialias label:"ANDROID PERFORMANCE SUITE" -trim +repage -depth 8 "$T/tag.png"

convert -background none -fill '#e8b6c8' -font "$ZK" -pointsize 12 \
  -kerning 5 -antialias label:"BY GAB" -trim +repage -depth 8 "$T/by.png"

convert -size 190x1 xc:'rgba(243,230,216,0.38)' "$T/rule.png"

# ---------- 3. compose ----------
# Compose in truecolor, then quantise once with dithering: Floyd-Steinberg keeps
# the dusk gradient smooth at ~100 KB, while quantising the raw 3 MB art
# (or letting IM pick its own palette) bands it visibly.
convert "$T/bg2.png" \
  "$T/wm.png"   -geometry +78+${KOFF}  -composite \
  "$T/tag.png"  -geometry +84+${TAGY}  -composite \
  "$T/rule.png" -geometry +84+${RULEY} -composite \
  "$T/by.png"   -geometry +84+${BYY}   -composite \
  -dither FloydSteinberg -colors 256 -depth 8 -strip "$R/banner.png"

convert "$R/banner.png" -background '#0b1020' -flatten \
  -sampling-factor 4:2:0 -quality 88 -strip "$R/banner.jpg"

identify "$R/banner.png" "$R/banner.jpg"
