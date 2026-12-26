#!/bin/zsh
# Тот же живой баннер двумя гифками, часы и телефон отдельно, 1396×1574, 50 кадров (60 GIF не умеет):
#   ./Tools/banner-gif.sh <папка> <рамка часов.png> <рамка телефона.png>
#   ./Tools/banner-gif.sh <папка> cat        плитка «Turn it.», кошка сама поворачивается, круг 5 секунд
#   ./Tools/banner-gif.sh <папка> smile      блок SMILE 2800×1630, буквы меняют ширину волной, круг 5 секунд
#   ./Tools/banner-gif.sh <папка> hero <крыло.png> <рамка телефона.png>      большой телефон с искрой 2800×3160, круг 6 секунд
#   ./Tools/banner-gif.sh <папка> setup <крыло.png> <рамка телефона.png>     настройка на большом телефоне до первой цитаты, 1400×1580, 16,6 секунды
#   ./Tools/banner-gif.sh <папка> dial <рамка часов.png>                      часы внизу и кольцо предметов, 1400×787, круг 12 секунд
#   ./Tools/banner-gif.sh <папка> light <папка с готовыми гифками>           облегчённые версии: вдвое меньше по сторонам
set -e
root=${0:A:h:h}; tmp=${TMPDIR:-/tmp}/lucid-storyboard-build; work=$(mktemp -d); trap 'rm -r $work' EXIT; export FPS=50
"$root/Tools/storyboard.sh" $work none >/dev/null      # собирает движок, если он менялся
# Шрифты и фигуры настройки берём прямо из приложения: сам Glassware.swift на Mac не собирается, в нём есть UIKit.
{ echo 'import SwiftUI'; echo '@testable import Engine'; for n in 'enum Ink' 'enum Figure' 'struct Glint'; do sed -n "/^$n/,/^}/p" $root/Phone/Glassware.swift; done; } > $tmp/Ware.swift
swiftc -O -sdk /Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk -target arm64-apple-macosx26.0 -I $tmp -L $tmp -lEngine $root/Tools/Banner/{main,Setup}.swift $tmp/Ware.swift -o $tmp/banner
clang -O3 -ffast-math -w $root/Tools/Banner/gif.c -o $tmp/gifmake
mkdir -p "$1"
if [[ $2 == cat ]]; then
  for p in 0 1 2 3 4; do $tmp/banner cat x $((p * 50)) 50 2>/dev/null > $work/$p.raw & done; wait
  cat $work/{0,1,2,3,4}.raw | $tmp/gifmake 1396 1574 2 "$1/Кошка.gif" 5 30; exit      # большое гладкое стекло: без зерна легче на четверть, а вид тот же
fi
if [[ $2 == smile ]]; then $tmp/banner smile x 0 250 | $tmp/gifmake 2800 1630 2 "$1/SMILE.gif"; exit; fi
if [[ $2 == hero ]]; then { $tmp/banner hero x "$3" "$4"; $tmp/banner hero x "$3" "$4"; } | $tmp/gifmake 2800 3160 2 "$1/Телефон с искрой.gif" 5 30 255 5 300; exit; fi
# Кадры считаем кусками одновременно и складываем без потерь, потом сшиваем. Полный размер вышел бы больше 120 МБ, поэтому сразу вдвое меньше.
pack() { ffmpeg -v error -y -f rawvideo -pix_fmt rgb0 -s $1 -r 50 -i - -c:v libx264rgb -preset ultrafast -qp 0 -threads 3 $2; }
join() { for f in $@; do echo "file '$f'"; done > $work/list.txt; ffmpeg -v error -f concat -safe 0 -i $work/list.txt -vf "format=gbrp,scale=1400:-1:flags=lanczos+accurate_rnd" -f rawvideo -pix_fmt rgb0 -; }
if [[ $2 == setup ]]; then
  for p in 0 1 2 3 4 5; do $tmp/banner setup $work "One must have chaos" $root/Tools/Banner $p 6 & done; wait
  for p in 0 1 2; do $tmp/banner reg $work "$3" "$4" $((p * 277)) 277 | pack 2800x3160 $work/$p.mkv & done; wait
  join $work/{0,1,2}.mkv | $tmp/gifmake 1400 1580 2 "$1/Телефон с настройкой.gif" 5 30 255 20; exit
fi
if [[ $2 == dial ]]; then
  for p in 0 1 2 3; do $tmp/banner dial x "$3" $((p * 150)) 150 | pack 2800x1574 $work/$p.mkv & done; wait
  join $work/{0,1,2,3,0,1,2,3}.mkv | $tmp/gifmake 1400 787 2 "$1/Часы и кольцо.gif" 6 30 255 25 600; exit
fi
if [[ $2 == light ]]; then
  light() { local n=${1:t} s=($(ffprobe -v error -show_entries stream=width,height,nb_frames -of default=nk=1:nw=1 "$1")); local w=$((s[1] / 2)) h=$((s[2] / 2)) y
    for y in 6 9 12 15; do      # уступаем сжатию понемногу, пока не уложимся в 10 МБ, которые советует Behance
      ffmpeg -v error -stream_loop 1 -i "$1" -vf "format=gbrp,scale=${w}:${h}:flags=lanczos+accurate_rnd" -f rawvideo -pix_fmt rgb0 - | $tmp/gifmake $w $h 2 "$2/$n" 5 30 255 $y $s[3]
      (( $(stat -f %z "$2/$n") <= 10000000 )) && break
    done; echo "$n: уступка $y"; }
  for g in "$3"/*.gif; do light "$g" "$1" & done; wait; exit
fi
for r in 1 2 3; do for n in watch phone; do for p in 0 1 2; do $tmp/banner screens $work $n $p 3 & done; done; wait; done
one() { $tmp/banner row $work $2 $3 | ffmpeg -v error -f rawvideo -pix_fmt rgb0 -s 2800x1574 -i - -vf "crop=1396:1574:$4:0" -f rawvideo -pix_fmt rgb0 - | $tmp/gifmake 1396 1574 2 "$1"; }
one "$1/Часы.gif" $2 $3 0 & one "$1/Телефон.gif" $2 $3 1404 & wait
