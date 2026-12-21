#!/bin/zsh
# Рендер на Mac: ./Tools/preview.sh <папка> test motion0…motion5 scenes1…scenes5 later1…later5 strip touch near1…near5 hand fit1…fit4 turn1…turn6 wrist phone phones1…phones5 edges edgeswatch sweep1…sweep6 sweepwatch sections link button bench benchwatch benchphone video0…video5
set -e
root=${0:A:h:h}; out=$1; shift
mkdir -p $out
sdk=/Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk
swiftc -O -sdk $sdk -target arm64-apple-macosx26.0 $root/Lucid/{Quotes,Editions,English,Fate,Motion,Lettering,Glass,Shapes,Scenes,MoreScenes,NewShapes,NewScenesA,NewScenesB,Things,Dances,Shelf,Stage,Sections,Choice,Spark,Gate,ContentView,Hand}.swift $root/Phone/GlassButton.swift $root/Tools/main.swift -o $out/preview
# Режимы независимы, поэтому идут параллельно; ошибка любого роняет скрипт.
pids=()
for m in $@; do $out/preview $out $m & pids+=($!); done
code=0
for p in $pids; do wait $p || code=1; done
exit $code
