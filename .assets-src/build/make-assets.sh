#!/bin/sh
# Null-ADB asset baker — Author & Developer: Gab
# Takes the composed banner and the minimal key visual and produces every
# shipped variant, all from the same four-colour palette:
#   <repo>/anime-banner-full.jpg   16:9 key visual for README / social
#   <repo>/anime-banner.webp       compact copy for lightweight embedding
#   <repo>/webroot/assets/anime-art.png   the hero backdrop in the WebUI
#
# No glow, no grain, no vignette: the minimal banner is flat on purpose, and
# these derivatives keep that (one wash behind the type, nothing else).
set -e
R=$(cd "$(dirname "$0")/../.." && pwd)
SRC=$(cd "$(dirname "$0")/.." && pwd)/minimal-art.png
F=$(cd "$(dirname "$0")/../fonts" && pwd)
DG=$F/DelaGothicOne_400Regular.ttf
ZK=$F/ZenKakuGothicNew_500Medium.ttf
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT

INK='#0b1020'
CREAM='#f3e6d8'
MUTED='#cbbbb0'

# ---------------------------------------------------------------- 16:9 key visual
# Art on the right, wordmark on the left, one hairline rule. Same composition
# language as the banner, just wider.
convert -size 1600x900 xc:"$INK" "$SRC" \
  -resize 1600x900^ -gravity east -crop 1600x900+0+0 +repage \
  -compose over -composite "$T/full0.png"
convert -size 1600x900 xc:"$INK" -alpha set -channel A \
  -fx '0.38*(1-i/w)^1.7' +channel "$T/fullwash.png"
convert "$T/full0.png" "$T/fullwash.png" -composite "$T/full1.png"

convert -background none -fill "$CREAM" -font "$DG" -pointsize 150 \
  -kerning 8 -antialias label:"NULL·ADB" -trim +repage -depth 8 "$T/wf.png"
convert -background none -fill "$MUTED" -font "$ZK" -pointsize 24 \
  -kerning 15 -antialias label:"ANDROID PERFORMANCE SUITE" -trim +repage -depth 8 "$T/wf-tag.png"
convert -background none -fill '#e8b6c8' -font "$ZK" -pointsize 22 \
  -kerning 8 -antialias label:"BY GAB" -trim +repage -depth 8 "$T/wf-by.png"
convert -size 330x1 xc:'rgba(243,230,216,0.38)' "$T/wf-rule.png"

convert "$T/full1.png" \
  "$T/wf.png"      -geometry +104+330 -composite \
  "$T/wf-tag.png"  -geometry +112+512 -composite \
  "$T/wf-rule.png" -geometry +112+560 -composite \
  "$T/wf-by.png"   -geometry +112+582 -composite \
  -sampling-factor 4:2:0 -quality 90 -strip "$R/anime-banner-full.jpg"

# ---------------------------------------------------------------- webp / hero art
convert "$R/banner.png" -resize 900x -quality 86 -strip "$R/anime-banner.webp"

# The hero backdrop is the artwork alone, placed by measurement rather than by
# eye: in the 3936x1049 source the figure occupies x 2658-2841, y 411-921, on a
# horizon row at 902. This crop keeps her right of centre with the horizon low
# in frame, so the CSS can put the dial over empty dusk on the left.
convert "$SRC" -crop 1060x960+1860+40 +repage -resize 760x360! \
  -dither FloydSteinberg -colors 220 -depth 8 -strip "$R/webroot/assets/anime-art.png"

identify "$R/anime-banner-full.jpg" "$R/anime-banner.webp" "$R/webroot/assets/anime-art.png"
