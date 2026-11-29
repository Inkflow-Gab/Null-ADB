#!/bin/sh
# Null-ADB asset baker — Author & Developer: Gab
# Takes banner-anime.png (1200x320) and produces every shipped variant:
#   ../anime-banner-full.jpg   full art 16:9, for README / social
#   ../anime-banner.webp       compact copy for the WebUI hero
set -e
R=$(cd "$(dirname "$0")/../.." && pwd)
ART=$(cd "$(dirname "$0")/.." && pwd)/anime-art.png
SRC=$R/banner-anime.png

# full 16:9 key visual with the same wordmark treatment, for the README
convert -size 1600x900 xc:'#05060f' $ART -resize 1600x900^ -gravity east -crop 1600x900+0+0 +repage -compose over -composite full0.png
convert -size 1600x900 xc:'#03050c' -alpha set -channel A -fx '(1-i/w)^1.5' +channel fullfade.png
convert full0.png fullfade.png -composite -modulate 112,138,100 full1.png

FD=$(cd "$(dirname "$0")/../fonts" && pwd)
DG=$FD/DelaGothicOne_400Regular.ttf
ZK=$FD/ZenKakuGothicNew_700Bold.ttf
ZR=$FD/ZenKakuGothicNew_500Medium.ttf
convert -background black -fill white -font "$DG" -pointsize 132 -kerning 6 -antialias label:"NULL·ADB" -depth 8 wf-mask-raw.png
W=$(identify -format "%w" wf-mask-raw.png); H=$(identify -format "%h" wf-mask-raw.png)
convert wf-mask-raw.png +repage -background black -gravity center -extent ${W}x${H} wf-mask.png
H2=$((H/2)); H3=$((H-H2))
convert -size ${W}x${H2} gradient:'#ffa6e2-#ffffff' wf-t.png
convert -size ${W}x${H3} gradient:'#ffffff-#5fe3ff' wf-b.png
convert wf-t.png +repage wf-b.png +repage -append wf-plate.png
convert wf-plate.png +repage wf-mask.png -alpha copy -compose CopyOpacity -composite -depth 8 wf.png
PAD=64; EW=$((W+PAD*2)); EH=$((H+PAD*2))
convert wf-mask.png +repage -gravity center -background black -extent ${EW}x${EH} wf-pad.png
convert -size ${EW}x${EH} xc:'#ff56db' wf-pad.png -alpha copy -compose CopyOpacity -composite -blur 0x34 -depth 8 wf-gp.png
convert -size ${EW}x${EH} xc:'#5fdcff' wf-pad.png -alpha copy -compose CopyOpacity -composite -blur 0x16 -depth 8 wf-gc.png
convert -background none -fill '#bfe9ff' -font "$ZK" -pointsize 26 -kerning 14 -antialias label:"ヌル・エーディー" -depth 8 wf-jp.png
convert -background none -fill '#a8c9ea' -font "$ZR" -pointsize 24 -kerning 9 -antialias label:"ANDROID PERFORMANCE SUITE" -depth 8 wf-tag.png
convert -background none -fill '#ffffff' -font "$ZK" -pointsize 30 -kerning 5 -antialias label:"BY GAB" -depth 8 wf-by.png

convert full1.png \
  wf-gp.png -geometry +32+400 -composite \
  wf-gc.png -geometry +32+400 -composite \
  wf-jp.png   -geometry +104+352 -composite \
  wf.png      -geometry +100+400 -composite \
  wf-tag.png  -geometry +106+596 -composite \
  wf-by.png   -geometry +106+640 -composite \
  -quality 93 $R/anime-banner-full.jpg

# compact WebUI hero copy
convert "$SRC" -resize 900x -quality 88 $R/anime-banner.webp
identify $R/anime-banner-full.jpg $R/anime-banner.webp
