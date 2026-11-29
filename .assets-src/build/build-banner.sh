OUT=$(cd "$(dirname "$0")/../.." && pwd)/banner-anime.png
#!/bin/sh
# Null-ADB anime banner builder — Author & Developer: Gab
# Inputs: ../anime-art.png (key visual)  Output: <repo>/banner-anime.png
set -e
ART=$(cd "$(dirname "$0")/.." && pwd)/anime-art.png
OUT=$(cd "$(dirname "$0")/../.." && pwd)/banner-anime.png
F=$(cd "$(dirname "$0")/../fonts" && pwd)
DG=$F/DelaGothicOne_400Regular.ttf
ZK=$F/ZenKakuGothicNew_700Bold.ttf
ZR=$F/ZenKakuGothicNew_500Medium.ttf

# ---------- 1. background: art, darkened to the left for the wordmark ----------
convert -size 1200x320 xc:'#05060f' "$ART" -resize x320 -gravity east -crop 1200x320+0+0 +repage -compose over -composite bg0.png
# Build the overlay the other way round: a black ROI composited through an
# alpha gradient keeps the ramp continuous all the way to transparent.
convert -size 1200x320 xc:'#03050c' -alpha set -channel A -fx '(1-i/w)^1.6' +channel fade-l.png
convert bg0.png fade-l.png -composite bg1.png
# cool the left third toward indigo so the cyan type sits naturally
convert -size 1200x320 xc:'#0a1436' -alpha set -channel A -fx '0.26*(1-i/w)^2.2' +channel fade-c.png
convert bg1.png fade-c.png -composite bg.png

# ---------- 2. wordmark: gradient-filled glyphs with a pink/cyan glow ----------
convert -background black -fill white -font "$DG" -pointsize 74 -kerning 3 -antialias label:"NULL·ADB" -depth 8 -strip wm-mask-raw.png
# force one canonical size, then derive BOTH the colour plate and the mask from it
W=$(identify -format "%w" wm-mask-raw.png); H=$(identify -format "%h" wm-mask-raw.png)
convert wm-mask-raw.png +repage -background black -gravity center -extent ${W}x${H} wm-mask.png
H2=$((H/2)); H3=$((H-H2))
convert -size ${W}x${H2} gradient:'#ffa6e2-#ffffff' wm-top.png
convert -size ${W}x${H3} gradient:'#ffffff-#5fe3ff' wm-bot.png
convert wm-top.png +repage wm-bot.png +repage -append wm-plate.png
convert wm-plate.png +repage wm-mask.png -alpha off -compose CopyOpacity -composite -depth 8 wm.png
# Glows share the glyph mask but are computed on a padded canvas, otherwise the
# blur is clipped and leaves a visible rectangle around the wordmark.
PAD=46; EW=$((W+PAD*2)); EH=$((H+PAD*2))
convert wm-mask.png +repage -gravity center -background black -extent ${EW}x${EH} mask-pad.png
convert -size ${EW}x${EH} xc:'#ff56db' mask-pad.png -alpha copy -compose CopyOpacity -composite -blur 0x24 -depth 8 glow-p.png
convert -size ${EW}x${EH} xc:'#5fdcff' mask-pad.png -alpha copy -compose CopyOpacity -composite -blur 0x10 -depth 8 glow-c.png

# ---------- 3. tag lines ----------
convert -background none -fill '#bfe9ff' -font "$ZK" -pointsize 15 -kerning 9 -antialias label:"ヌル・エーディービー" -depth 8 jp.png
convert -background none -fill '#9fc4e8' -font "$ZR" -pointsize 13 -kerning 5 -antialias label:"ANDROID PERFORMANCE SUITE" -depth 8 tag.png
convert -background none -fill '#ffffff' -font "$ZK" -pointsize 16 -kerning 3 -antialias label:"BY GAB" -depth 8 by.png

# ---------- 4. compose ----------
convert bg.png \
  glow-p.png -geometry +22+46 -composite \
  glow-c.png -geometry +22+46 -composite \
  jp.png -geometry +72+66 -composite \
  wm.png -geometry +68+92 -composite \
  tag.png -geometry +74+186 -composite \
  by.png -geometry +74+214 -composite \
  "$OUT"

# ---------- 5. finishing: vignette, grain, hairline frame ----------
convert -size 1200x320 radial-gradient:'rgba(0,0,0,0)-rgba(0,0,0,0.30)' vig.png
convert "$OUT" vig.png -compose over -composite \
  -modulate 116,142,100 \
  -attenuate 0.18 +noise Gaussian -attenuate 0 -quality 96 \
  "$OUT"
identify "$OUT"
