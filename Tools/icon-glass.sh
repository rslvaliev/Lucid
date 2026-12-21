#!/bin/zsh
# Иконки из стекла приложения: ./Tools/icon-glass.sh <папка> [engine|solo]. С engine лучи рисует сам движок, solo то же без эха за искрой. Рядом с документами Icon Composer кладёт PNG 1024×1024.
set -e
root=${0:A:h:h}; out=$1; tmp=$(mktemp -d); mkdir -p $out
sed 's/    private init(_ deep: UInt32/    init(_ deep: UInt32/' $root/Lucid/Glass.swift > $tmp/Glass.swift     # свои цвета стекла нужны только иконке
swiftc -O -sdk /Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk -target arm64-apple-macosx26.0 $tmp/Glass.swift $root/Lucid/Shapes.swift $root/Tools/Icons/Glass/main.swift -o $tmp/icon
$tmp/icon $out $2
tool="/Applications/Xcode.app/Contents/Applications/Icon Composer.app/Contents/Executables/ictool"
for d in $out/*.icon; do for p in iOS watchOS; do
  "$tool" $d --export-image --output-file ${d%.icon}-$p.png --platform $p --rendition Default --width 1024 --height 1024 --scale 1 > $tmp/${d:t}-$p.log 2>&1 &
done; done; wait
rm -rf $tmp
