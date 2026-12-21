import SwiftUI
import CoreText

#if os(macOS)
typealias NativeFont = NSFont
#else
typealias NativeFont = UIFont
#endif

extension NativeFont {
    #if os(watchOS)
    /// Системный шрифт часов, SF Compact, не умеет менять ширину: узкое и широкое начертания молча становятся обычными.
    /// Поэтому берём полный SF, он лежит в системе рядом. Не нашёлся — остаёмся на системном.
    private static let full: CTFontDescriptor? = {
        let root = ProcessInfo.processInfo.environment["SIMULATOR_ROOT"] ?? ""
        return ["Core/SFUI.ttf", "CoreUI/SFUI.ttf", "SFUI.ttf"].lazy.compactMap { name in
            (CTFontManagerCreateFontDescriptorsFromURL(URL(fileURLWithPath: root + "/System/Library/Fonts/" + name) as CFURL) as? [CTFontDescriptor])?.first
        }.first
    }()
    private static var cuts: [String: CTFontDescriptor] = [:]

    static func sf(ofSize size: CGFloat, weight: Weight, width: Width) -> NativeFont {
        guard let full else { return systemFont(ofSize: size, weight: weight, width: width) }
        let key = "\(weight.rawValue) \(width.rawValue)"
        let cut = cuts[key] ?? {
            // Те же числа, из которых собраны начертания SF на телефоне и Mac.
            let plain = width == .standard
            let thick: Double = switch weight {
            case .light: plain ? 274 : 270
            case .medium: plain ? 510 : 540
            case .semibold: plain ? 590 : 650
            case .bold: plain ? 700 : 760
            case .heavy: plain ? 860 : 870
            case .black: 1000
            default: plain ? 400 : 410
            }
            let wide: Double = switch width { case .compressed: 47; case .condensed: 60; case .expanded: 132; default: 100 }
            let axes = [0x77676874: thick, 0x77647468: wide] as CFDictionary      // wght, wdth
            let made = CTFontDescriptorCreateCopyWithAttributes(full, [kCTFontVariationAttribute: axes] as CFDictionary)
            cuts[key] = made
            return made
        }()
        return CTFontCreateWithFontDescriptor(cut, size, nil) as NativeFont
    }
    #else
    static func sf(ofSize size: CGFloat, weight: Weight, width: Width) -> NativeFont { systemFont(ofSize: size, weight: weight, width: width) }
    #endif
}

/// Одно семейство (SF) на все миры, но у каждого своё начертание.
struct TypeStyle {
    var weight = NativeFont.Weight.black
    var width = NativeFont.Width.compressed
    var uppercase = true
    var slant: CGFloat = 0
    /// Во что перетекают выделенные слова.
    var accent: (weight: NativeFont.Weight, width: NativeFont.Width)? = nil

    /// Начертания собранных экранов: те же, что у нарисованных, по кругу.
    private static let round: [TypeStyle] = [
        TypeStyle(), TypeStyle(weight: .heavy, width: .condensed), TypeStyle(weight: .bold, width: .expanded, uppercase: false), TypeStyle(weight: .medium),
        TypeStyle(weight: .bold, width: .condensed, uppercase: false), TypeStyle(weight: .light), TypeStyle(weight: .heavy, slant: 0.20),
        TypeStyle(weight: .regular, width: .condensed, uppercase: false), TypeStyle(width: .condensed), TypeStyle(weight: .semibold), TypeStyle(weight: .medium, width: .condensed, uppercase: false)]

    static func of(_ quote: Quote) -> TypeStyle {
        switch quote.scene {
        case .drawn(let kind): of(kind)
        case .lesson: TypeStyle(weight: .light, accent: (.black, .condensed))
        case .built(let i): quote.accents.contains(true) ? TypeStyle(weight: .light, accent: (.black, .condensed)) : round[i % round.count]
        }
    }

    private static func of(_ scene: SceneKind) -> TypeStyle {
        switch scene {
        case .star, .opart, .crown, .equalizer, .volcano, .bell, .flag, .melody: TypeStyle()
        case .grid, .chain, .coins, .anchor, .pyramid, .bulb, .scales: TypeStyle(weight: .heavy, width: .condensed)
        case .tower, .pawn, .domino, .quotes: TypeStyle(width: .condensed)
        case .rings, .heart, .planet, .balloon, .pulse, .yinyang, .galaxy: TypeStyle(weight: .bold, width: .expanded, uppercase: false)
        case .glasses, .cat, .cup, .fish, .letter: TypeStyle(weight: .bold, width: .condensed, uppercase: false)
        case .eye, .tunnel, .mask, .eclipse, .pendulum, .snow: TypeStyle(weight: .light)
        case .collage, .door, .smile, .kite, .puzzle, .magnet, .hat, .compass: TypeStyle(weight: .light, accent: (.black, .condensed))
        case .fire, .bolt, .rocket, .plane, .comet: TypeStyle(weight: .heavy, slant: 0.20)
        case .harmonograph, .infinity, .moon, .jellyfish, .rain, .mirror, .book: TypeStyle(weight: .regular, width: .condensed, uppercase: false)
        case .wings, .diamond, .butterfly, .lotus, .quill, .dandelion: TypeStyle(weight: .light, width: .condensed, uppercase: false)
        case .key, .house, .tree, .candle, .linked, .ladder: TypeStyle(weight: .medium, width: .condensed, uppercase: false)
        case .metronomes, .helix, .flock, .gears, .target, .vinyl, .stairs: TypeStyle(weight: .semibold)
        case .hourglass, .clock, .lighthouse, .ferris, .stones: TypeStyle(weight: .medium)
        case .mountains, .sailboat, .umbrella, .cubes, .windmill, .waves, .sprout, .helm, .cards: TypeStyle(weight: .heavy)
        }
    }
}

/// Слово как набор букв-контуров. Все начертания SF состоят из одинаковых точек,
/// поэтому каждая буква может быть смесью нескольких начертаний сразу.
struct Outline {
    struct Letter {
        var verbs: [UInt8] = [], points: [CGPoint] = []
        var advance: CGFloat = 0

        /// Обводит букву, беря каждую точку из `at`.
        func add(to out: inout Path, _ at: (Int) -> CGPoint) {
            var i = 0
            for v in verbs {
                switch v {
                case 0: out.move(to: at(i)); i += 1
                case 1: out.addLine(to: at(i)); i += 1
                case 2: out.addQuadCurve(to: at(i + 1), control: at(i)); i += 2
                case 3: out.addCurve(to: at(i + 2), control1: at(i), control2: at(i + 1)); i += 3
                default: out.closeSubpath()
                }
            }
        }
    }
    private(set) var letters: [Letter] = []
    private(set) var width: CGFloat = 0

    init(_ text: String, size: CGFloat, weight: NativeFont.Weight, width: NativeFont.Width, slant: CGFloat = 0) {
        let font = NativeFont.sf(ofSize: size, weight: weight, width: width)
        let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: [.font: font]))
        self.width = CTLineGetTypographicBounds(line, nil, nil, nil)
        var starts: [CGFloat] = []
        for run in CTLineGetGlyphRuns(line) as! [CTRun] {
            let n = CTRunGetGlyphCount(run)
            var glyphs = [CGGlyph](repeating: 0, count: n), places = [CGPoint](repeating: .zero, count: n)
            CTRunGetGlyphs(run, CFRange(), &glyphs)
            CTRunGetPositions(run, CFRange(), &places)
            let face = (CTRunGetAttributes(run) as NSDictionary)[kCTFontAttributeName] as! CTFont
            for i in 0..<n {
                var v: [UInt8] = [], p: [CGPoint] = []
                CTFontCreatePathForGlyph(face, glyphs[i], nil)?.applyWithBlock { e in
                    v.append(UInt8(e.pointee.type.rawValue))
                    for j in 0..<[1, 1, 2, 3, 0][Int(e.pointee.type.rawValue)] {
                        let q = e.pointee.points[j]
                        p.append(CGPoint(x: q.x + slant * q.y, y: -q.y))
                    }
                }
                letters.append(Letter(verbs: v, points: p))
                starts.append(places[i].x)
            }
        }
        for i in letters.indices { letters[i].advance = (i + 1 < starts.count ? starts[i + 1] : self.width) - starts[i] }
    }

    /// Только ширина, без контуров.
    static func width(_ text: String, _ font: NativeFont) -> CGFloat {
        CTLineGetTypographicBounds(CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: [.font: font])), nil, nil, nil)
    }

    var path: Path {
        var out = Path(), x: CGFloat = 0
        for l in letters { l.add(to: &out) { CGPoint(x: x + l.points[$0].x, y: l.points[$0].y) }; x += l.advance }
        return out
    }

    func matches(_ other: Outline) -> Bool {
        letters.count == other.letters.count && zip(letters, other.letters).allSatisfy { $0.verbs == $1.verbs && $0.points.count == $1.points.count }
    }
}

/// Свёрстанная цитата: кегль, строки и контуры слов. Считается один раз на цитату.
final class Lettering {
    struct Word {
        let text: String
        let base: Outline, accent: Outline?   // свой стиль и широкий, если слово играет
        /// Место в строке берём по самому широкому состоянию, чтобы переносы никогда не менялись.
        var room: CGFloat { max(base.width, accent?.width ?? 0) }
    }

    let words: [Word], lines: [Range<Int>], size: CGFloat, height: CGFloat
    private let author: Outline?, authorSize: CGFloat
    private static let space: CGFloat = 0.20, pitch: CGFloat = 1.09
    private static var cache: [String: Lettering] = [:]

    static func of(_ quote: Quote, width: CGFloat) -> Lettering {
        let key = "\(quote.id)-\(quote.language)-\(width)"
        if let known = cache[key] { return known }
        let made = Lettering(quote, width: width)
        cache[key] = made
        return made
    }

    private init(_ quote: Quote, width box: CGFloat) {
        let style = TypeStyle.of(quote)
        let parts = (style.uppercase ? quote.text.uppercased() : quote.text).split(separator: " ").map(String.init)
        let glued = parts.indices.map { i in
            i > 0 && (parts[i] == "—" || (parts[i - 1].count <= 2 && parts[i - 1].allSatisfy(\.isLetter)))
        }
        let authorSize = 13 * box / 176
        let authorRoom = quote.author == nil ? 0 : authorSize * 1.19 + 5

        // Самый крупный кегль, при котором цитата с автором занимает не больше половины экрана.
        // Подбираем по одной ширине слов, а контуры строим один раз в конце: цитата раскладывается прямо во время перехода.
        var size = (box * 0.185).rounded(), lines: [Range<Int>] = []
        while true {
            let font = NativeFont.sf(ofSize: size, weight: style.weight, width: style.width)
            let wide = style.accent.map { NativeFont.sf(ofSize: size, weight: $0.weight, width: $0.width) }
            let rooms = parts.indices.map { i in
                max(Outline.width(parts[i], font), wide.map { quote.accents[i] ? Outline.width(parts[i], $0) : 0 } ?? 0)
            }
            let gap = Self.space * size
            if let found = Self.breakLines(rooms, glued, box, gap, fits: { size <= 9 || (CGFloat($0) * Self.pitch + 0.10) * size + authorRoom <= box * 0.66 }) {
                lines = found
                let widest = lines.map { Self.lineWidth(rooms, $0, gap) }.max() ?? 0
                if size <= 9 || widest + style.slant * size <= box { break }
            }
            size -= 0.5
        }
        let words = parts.indices.map { i in
            let base = Outline(parts[i], size: size, weight: style.weight, width: style.width, slant: style.slant)
            var accent: Outline?
            if let a = style.accent, quote.accents[i] {
                accent = Outline(parts[i], size: size, weight: a.weight, width: a.width, slant: style.slant)
            }
            return Word(text: parts[i], base: base, accent: accent)
        }
        self.words = words; self.lines = lines; self.size = size; self.authorSize = authorSize
        author = quote.author.map { Outline($0, size: authorSize, weight: .medium, width: .compressed) }
        height = (CGFloat(lines.count) * Self.pitch + 0.10) * size + authorRoom
    }

    private static func lineWidth(_ w: [CGFloat], _ r: Range<Int>, _ gap: CGFloat) -> CGFloat {
        r.reduce(0) { $0 + w[$1] } + gap * CGFloat(r.count - 1)
    }

    /// `glued`: слово нельзя переносить отдельно от предыдущего. `fits` решает по числу строк, стоит ли продолжать.
    private static func breakLines(_ w: [CGFloat], _ glued: [Bool], _ box: CGFloat, _ gap: CGFloat, fits: (Int) -> Bool) -> [Range<Int>]? {
        var groups: [Range<Int>] = []
        for i in w.indices { if glued[i], let g = groups.popLast() { groups.append(g.lowerBound..<(i + 1)) } else { groups.append(i..<(i + 1)) } }
        func wrap(_ limit: CGFloat) -> [Range<Int>] {
            var out: [Range<Int>] = []
            for g in groups {
                if let l = out.last, lineWidth(w, l.lowerBound..<g.upperBound, gap) <= limit { out[out.count - 1] = l.lowerBound..<g.upperBound } else { out.append(g) }
            }
            return out
        }
        // Самая узкая колонка с тем же числом строк: в конце не висит одинокое слово.
        let full = wrap(box)
        guard fits(full.count) else { return nil }
        var lo: CGFloat = 0, hi = box
        for _ in 0..<12 { let mid = (lo + hi) / 2; if wrap(mid).count == full.count { hi = mid } else { lo = mid } }
        return wrap(hi)
    }

    /// `wide` у каждой буквы своё: 0 обычная, 1 самая широкая.
    struct Placed { let word: Int, x: CGFloat, y: CGFloat, wide: [Double], advances: [CGFloat] }

    /// Волна бежит по буквам: одни раздвигаются, другие в это время уступают им место.
    private static func wave(_ i: Int, age: Double, time: Double) -> Double {
        (0.5 + 0.5 * sin(2.1 * time - 0.62 * Double(i) + 0.6 * sin(0.43 * time))) * ease((age - 1.8) / 1.6)
    }

    /// Где стоит каждое слово в этот момент. Координаты от середины блока.
    func place(age: Double, time: Double) -> [Placed] {
        let gap = Self.space * size
        var y = 0.95 * size - height / 2, out: [Placed] = []
        for r in lines {
            let set = r.map { i in
                let w = words[i], wide = w.base.letters.indices.map { w.accent == nil ? 0 : Self.wave($0, age: age, time: time) }
                return (i, wide, wide.indices.map { j -> CGFloat in
                    let a = w.base.letters[j].advance
                    return a + ((w.accent?.letters[j].advance ?? a) - a) * wide[j]
                })
            }
            var x = -(set.reduce(0) { $0 + $1.2.reduce(0, +) } + gap * CGFloat(r.count - 1)) / 2
            for (i, wide, advances) in set {
                out.append(Placed(word: i, x: x, y: y, wide: wide, advances: advances))
                x += advances.reduce(0, +) + gap
            }
            y += Self.pitch * size
        }
        return out
    }

    private func add(_ p: Placed, to out: inout Path) {
        let w = words[p.word]
        var x = p.x
        for (j, k) in p.wide.enumerated() {
            let a = w.base.letters[j].points, b = w.accent?.letters[j].points ?? a
            w.base.letters[j].add(to: &out) { i in CGPoint(x: x + a[i].x + (b[i].x - a[i].x) * k, y: p.y + a[i].y + (b[i].y - a[i].y) * k) }
            x += p.advances[j]
        }
    }

    private func outline(age: Double, time: Double) -> Path {
        var out = Path()
        for p in place(age: age, time: time) { add(p, to: &out) }
        return out
    }

    var authorWidth: CGFloat { author?.width ?? 0 }

    /// Если в цитате никто не играет, контур не меняется и считается один раз.
    private lazy var still: Path? = words.contains { $0.accent != nil } ? nil : outline(age: 0, time: 0)

    /// Насколько проявилось слово номер `i` через `age` секунд. Автор идёт последним.
    private func shown(_ i: Int, _ age: Double) -> Double {
        ease((age - 0.15 - min(0.12, 1.2 / Double(words.count + 1)) * Double(i)) / 0.75)
    }

    /// Рисует цитату вокруг начала координат. Слова по очереди выходят из прозрачности и блюра.
    func draw(_ c: GraphicsContext, age: Double, time: Double) {
        func appear(_ i: Int, _ paint: (GraphicsContext) -> Void) {
            let r = shown(i, age)
            guard r > 0.002 else { return }
            var g = c
            if r < 1 {
                g.opacity = r
                g.addFilter(.blur(radius: size * 0.45 * (1 - r)))
            }
            paint(g)
        }
        if shown(words.count, age) >= 1 {
            c.fill(still ?? outline(age: age, time: time), with: .color(.white))
        } else {
            for p in place(age: age, time: time) {
                appear(p.word) { g in
                    var word = Path()
                    add(p, to: &word)
                    g.fill(word, with: .color(.white))
                }
            }
        }
        if let author {
            appear(words.count) { g in
                var name = g
                name.translateBy(x: -author.width / 2, y: height / 2 - 0.24 * authorSize)
                name.fill(author.path, with: .color(Color(white: 0.68)))
            }
        }
    }
}
