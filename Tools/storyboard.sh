#!/bin/zsh
# Кадры для раскадровки ролика: ./Tools/storyboard.sh <папка> [кадры]. Сцены и ракурсы описаны в Storyboard/main.swift.
# Движок и сцены собираются отдельно и только если изменились: сборка движка занимает почти всё время.
set -e
root=${0:A:h:h}; out=$1; mkdir -p $out; tmp=${TMPDIR:-/tmp}/lucid-storyboard-build; mkdir -p $tmp
flags=(-O -sdk /Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk -target arm64-apple-macosx26.0)
engine=($root/Lucid/{Quotes,Editions,English,Fate,Motion,Lettering,Glass,Shapes,Scenes,MoreScenes,NewShapes,NewScenesA,NewScenesB,Things,Dances,Shelf,Stage,Sections,Choice,Spark,Gate,ContentView,Hand}.swift $root/Phone/GlassButton.swift)
scenes=($root/Tools/Storyboard/{Watch,Reel,Acts1,Acts2,Acts3,Chaos,Cog,Mural,Starts,Births,Louder,Orb,Grips,Turns,Lenses,Music,Touch,Gems,Finals,main}.swift)
if [[ ! -f $tmp/libEngine.a || -n $(find $engine ${0:A} -newer $tmp/libEngine.a) ]]; then
  (cd $tmp && swiftc $flags -enable-testing -parse-as-library -wmo -emit-library -static -emit-module -module-name Engine $engine -o libEngine.a)
fi
if [[ ! -x $tmp/storyboard || -n $(find $scenes $tmp/libEngine.a -newer $tmp/storyboard) ]]; then
  swiftc $flags -I $tmp -L $tmp -lEngine $scenes -o $tmp/storyboard
fi
$tmp/storyboard $out ${@:2}
