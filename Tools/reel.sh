#!/bin/zsh
# Чистовые клипы ролика, 4K 60 кадров, ProRes. Кладёт в Ролик/Клипы, откуда их берёт Ролик/Lucid.aep.
#   ./Tools/reel.sh 04 13     только эти сцены
#   CLIPS='Клипы 2' ./Tools/reel.sh 04      в другую папку внутри Ролик
# Таблица сцен и накладки на стыках: Reel.scenes в Tools/Storyboard/Reel.swift.
set -e
root=${0:A:h:h}; bin=${TMPDIR:-/tmp}/lucid-storyboard-build/storyboard; work=$(mktemp -d)
"$root/Tools/storyboard.sh" $work reel 01 0 1000 >/dev/null      # пересобирает программу, если код менялся
clips="$root/Ролик/${CLIPS:-Клипы}"; mkdir -p "$clips"
# Рисует все кадры сцены. Если видеочип сбросил задачу, новые процессы дорисовывают недостающие.
# Когда круг почти ничего не дал, процессов становится меньше.
frames() {
  local n=4 have=0 was all=$($bin $1 frames $2)
  while (( n > 0 )); do
    was=$have; seq 0 $((n - 1)) | xargs -P $n -I{} sh -c "\"$bin\" \"$1\" reel $2 {} $n $3 >/dev/null 2>&1 || true"
    have=$(ls $1 | grep -c png || true); (( have >= all )) && return 0
    (( have - was < 10 )) && n=$((n - 1)); echo "Сцена $2: $have из $all, дорисовываю" >&2
  done; echo "Сцена $2: не все кадры нарисованы" >&2; return 1
}
for s in $@; do
  mkdir $work/$s
  frames $work/$s $s 2
  ffmpeg -v error -y -framerate 60 -i $work/$s/s${s}_%04d.png -vf "scale=out_color_matrix=bt709:out_range=tv,format=yuv422p10le" -c:v prores_ks -profile:v 2 -vendor apl0 \
    -color_primaries bt709 -color_trc bt709 -colorspace bt709 $work/$s.mov
  # Готовый клип подменяем целиком: открытый After Effects не увидит недописанный файл
  mv $work/$s.mov "$clips/.$s.mov"; mv "$clips/.$s.mov" "$clips/Сцена $s.mov"
  rm -r $work/$s; echo "Сцена $s готова"
done
