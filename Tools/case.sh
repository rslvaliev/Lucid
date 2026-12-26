#!/bin/zsh
# Картинки для кейса на Behance: ./Tools/case.sh <папка> [какие]. Что рисуется, описано в Case/main.swift.
set -e
root=${0:A:h:h}; out=$1; mkdir -p $out; tmp=${TMPDIR:-/tmp}/lucid-storyboard-build
"$root/Tools/storyboard.sh" $out none >/dev/null      # собирает движок, если он менялся
swiftc -O -sdk /Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk -target arm64-apple-macosx26.0 -I $tmp -L $tmp -lEngine $root/Tools/Case/*.swift -o $tmp/case
$tmp/case $out ${@:2}
