#!/bin/zsh
# Живой баннер «Часы и телефон» для кейса, 2800×1574, 60 кадров, бесшовный круг:
#   ./Tools/banner.sh <файл.mp4> <рамка часов.png> <рамка телефона.png>
# Цитаты, касания и ритм описаны в Banner/main.swift, рамки берутся из макета.
set -e
root=${0:A:h:h}; tmp=${TMPDIR:-/tmp}/lucid-storyboard-build; work=$(mktemp -d); trap 'rm -r $work' EXIT
"$root/Tools/storyboard.sh" $work none >/dev/null      # собирает движок, если он менялся
swiftc -O -sdk /Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk -target arm64-apple-macosx26.0 -I $tmp -L $tmp -lEngine $root/Tools/Banner/main.swift -o $tmp/banner
# Второй и третий круг дорисовывают кадры, если видеочип сбросил задачу
for r in 1 2 3; do for n in watch phone; do for p in 0 1 2; do $tmp/banner screens $work $n $p 3 & done; done; wait; done
$tmp/banner row $work $2 $3 | ffmpeg -v error -y -f rawvideo -pix_fmt rgb0 -s 2800x1574 -framerate 60 -i - -vf "scale=out_color_matrix=bt709:out_range=tv,format=yuv420p" \
  -c:v libx264 -preset medium -crf ${CRF:-14} -color_primaries bt709 -color_trc iec61966-2-1 -colorspace bt709 -movflags +faststart $1
