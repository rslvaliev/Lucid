# Собирает программу живых баннеров в $tmp/banner. Подключается через source из banner.sh и banner-gif.sh, нужны $root, $tmp, $work и $sdk.
"$root/Tools/storyboard.sh" $work none >/dev/null      # собирает движок, если он менялся
# Шрифты и фигуры настройки берём прямо из приложения: сам Glassware.swift на Mac не собирается, в нём есть UIKit.
{ echo 'import SwiftUI'; echo '@testable import Engine'; for n in 'enum Ink' 'enum Figure' 'struct Glint'; do sed -n "/^$n/,/^}/p" $root/Phone/Glassware.swift; done; } > $tmp/Ware.swift
swiftc -O -sdk $sdk -target arm64-apple-macosx26.0 -I $tmp -L $tmp -lEngine $root/Tools/Banner/{main,Setup}.swift $tmp/Ware.swift -o $tmp/banner
