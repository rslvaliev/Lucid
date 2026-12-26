// Ролик целиком. Каждая сцена это функция от времени: момент → слои кадра снизу вверх.
// Motion blur общий: сцена считается в нескольких моментах внутри выдержки, слои складываются.
import SwiftUI
import AppKit
import CoreText
@testable import Engine

struct Layer {
    var slabs: [Slab] = [], halo = 0.5, unit = 500.0, rays: Rays? = nil
    var draw: ((GraphicsContext) -> Void)? = nil
    var alpha = 1.0, blur = 0.0
    var veil: (from: Double, to: Double, shown: Bool)? = nil      // краска по диагонали: где граница и какая сторона видна
}
func pane(_ s: [Slab], halo: Double = 0.5, unit: Double = 500, rays: Rays? = nil, alpha: Double = 1, blur: Double = 0) -> Layer { Layer(slabs: s, halo: halo, unit: unit, rays: rays, alpha: alpha, blur: blur) }
func pen(alpha: Double = 1, blur: Double = 0, _ draw: @escaping (GraphicsContext) -> Void) -> Layer { Layer(draw: draw, alpha: alpha, blur: blur) }
let nothing = Layer(alpha: 0)

/// Плавный ход 0…1: скорость в начале и в конце нулевая. `fly` стартует сразу и мягко тормозит.
func soft(_ a: Double, _ b: Double, _ t: Double) -> Double { let x = min(max((t - a) / (b - a), 0), 1); return x * x * x * (x * (6 * x - 15) + 10) }
func fly(_ a: Double, _ b: Double, _ t: Double) -> Double { let x = min(max((t - a) / (b - a), 0), 1); return 1 - pow(1 - x, 3) }
func lerp(_ a: Double, _ b: Double, _ k: Double) -> Double { a + (b - a) * k }
func lerp(_ a: CGPoint, _ b: CGPoint, _ k: Double) -> CGPoint { CGPoint(x: lerp(a.x, b.x, k), y: lerp(a.y, b.y, k)) }
/// Дорога по ключам одной гладкой кривой: скорость непрерывна, значение нигде не проскакивает ключ.
func track(_ keys: [(Double, Double)], _ t: Double) -> Double {
    if t <= keys[0].0 { return keys[0].1 }; if t >= keys.last!.0 { return keys.last!.1 }
    func slope(_ i: Int) -> Double { (keys[i + 1].1 - keys[i].1) / (keys[i + 1].0 - keys[i].0) }
    func tangent(_ i: Int) -> Double {
        if i == 0 || i == keys.count - 1 { return 0 }
        let a = slope(i - 1), b = slope(i); if a * b <= 0 { return 0 }
        let h0 = keys[i].0 - keys[i - 1].0, h1 = keys[i + 1].0 - keys[i].0, w1 = 2 * h1 + h0, w2 = h1 + 2 * h0
        return (w1 + w2) / (w1 / a + w2 / b)
    }
    let i = keys.lastIndex { $0.0 <= t }!, h = keys[i + 1].0 - keys[i].0, u = (t - keys[i].0) / h, v = u * u, w = v * u
    return (2 * w - 3 * v + 1) * keys[i].1 + (w - 2 * v + u) * h * tangent(i) + (3 * v - 2 * w) * keys[i + 1].1 + (w - v) * h * tangent(i + 1)
}
/// Камера ныряет: с момента `a` увеличение растёт всё быстрее и к `b` доходит до `times`.
func dive(_ a: Double, _ b: Double, _ times: Double, _ t: Double) -> Double { exp(log(times) * pow(max(t - a, 0) / (b - a), 2)) }

/// Наезд на точку `focus`: она переходит в `to`, всё остальное расходится от неё.
func seen(_ slabs: [Slab], _ focus: CGPoint, _ zoom: Double, to: CGPoint = CGPoint(x: 960, y: 540)) -> [Slab] {
    slabs.map { s in var s = s; s.at = CGPoint(x: to.x + (s.at.x - focus.x) * zoom, y: to.y + (s.at.y - focus.y) * zoom); s.size *= zoom; return s }
}
extension GraphicsContext {
    func seen(_ focus: CGPoint, _ zoom: Double, to: CGPoint = CGPoint(x: 960, y: 540)) -> GraphicsContext {
        var g = self; g.translateBy(x: to.x, y: to.y); g.scaleBy(x: zoom, y: zoom); g.translateBy(x: -focus.x, y: -focus.y); return g
    }
    func faded(_ k: Double) -> GraphicsContext { var g = self; g.opacity *= min(max(k, 0), 1); return g }
}

/// Темп: пока фразу читают, время сцены идёт медленнее, на перелётах скорость обычная.
/// `calm`: с какого по какой момент сцены притормозить и сколько секунд добавить. Скорость меняется плавно, время нигде не стоит.
@MainActor enum Pace {
    static let calm: [String: [(from: Double, to: Double, extra: Double)]] = [
        "01": [(0.45, 1.55, 0.3)], "03": [(0.1, 1.75, 0.5)], "05": [(0.1, 1.2, 0.3), (1.5, 2.5, 0.8)],
        "06": [(0.35, 1.45, 0.4), (1.65, 2.35, 0.6), (2.6, 3.5, 0.7)], "07": [(1.85, 2.65, 0.8)], "08": [(0.6, 1.7, 0.4), (1.95, 2.85, 0.6)],
        "09": [(0.2, 0.95, 0.6), (1.0, 1.7, 0.6), (1.95, 2.7, 0.7)], "10": [(0.25, 1.7, 1.2), (2.25, 3.65, 0.6), (4.2, 5.5, 1.0)], "11": [(0.1, 1.1, 0.2)],
        "12": [(0.2, 0.95, 0.6), (1.2, 1.9, 0.6), (2.05, 2.75, 0.6)], "13": [(1.3, 2.85, 0.9)]]
    /// Во сколько раз короче сделать выдержку, чтобы размытие совпадало с настоящей скоростью.
    static var shutter = 1.0
    /// Середина выдержки текущего кадра во времени своей сцены.
    static var now: Double? = nil
    /// То же для гироскопа: он живёт в сценах 8–10 по общим часам, поэтому к кадру добавляется начало сцены.
    static func middle(_ t: Double) -> Double {
        guard let now else { return (floor(t * 60) + 0.5) / 60 }
        return [0, 3.5, 6.5].map { now + $0 }.min { abs($0 - t) < abs($1 - t) }!
    }
    static func extra(_ name: String) -> Double { (calm[name] ?? []).reduce(0) { $0 + $1.extra } }
    /// Доля добавленного времени к моменту `x` = 0…1: разгон и торможение по 30 % окна, между ними ровно.
    private static func part(_ x: Double) -> Double {
        let f = 0.3; func ramp(_ v: Double) -> Double { v * v * v - v * v * v * v / 2 }
        if x <= 0 { return 0 }; if x >= 1 { return 1 }
        if x < f { return f * ramp(x / f) / (1 - f) }; if x > 1 - f { return 1 - f * ramp((1 - x) / f) / (1 - f) }
        return (f / 2 + x - f) / (1 - f)
    }
    /// Когда момент сцены `t` показывают на экране.
    static func shown(_ name: String, _ t: Double) -> Double { t + (calm[name] ?? []).reduce(0) { $0 + $1.extra * part((t - $1.from) / ($1.to - $1.from)) } }
    /// Обратно: какой момент сцены стоит на экране в секунду `u`.
    static func moment(_ name: String, _ u: Double) -> Double {
        var a = u - extra(name), b = u; for _ in 0..<48 { let m = (a + b) / 2; if shown(name, m) < u { a = m } else { b = m } }
        return (a + b) / 2
    }
}

@MainActor enum Reel {
    static func compose(_ t: Double, n: Int, _ make: (Double) -> [Layer]) -> some View {
        let middle = make(t), times = (0..<n).map { t + (Double($0) / Double(max(n - 1, 1)) - 0.5) / 110 * Pace.shutter }
        let samples = n == 1 ? [middle] : times.map(make)
        return ZStack {
            Color.black
            ForEach(middle.indices, id: \.self) { i in one(middle[i], samples.map { $0[i] }) }
        }.frame(width: W, height: H).clipped()
    }
    @ViewBuilder private static func one(_ m: Layer, _ all: [Layer]) -> some View {
        if m.alpha > 0.004, m.draw != nil || !m.slabs.isEmpty || m.rays != nil {
            let share = 1 / Double(all.count)
            Group {
                if m.draw != nil {
                    Canvas { c, _ in c.drawLayer { sum in for l in all { var g = sum; g.blendMode = .plusLighter; g.opacity = share; g.drawLayer { l.draw?($0) } } } }
                } else {
                    Canvas { c, _ in drawWorld(c, middle: world(m), samples: all.map(world), unit: m.unit) }
                }
            }
            .mask { if let v = m.veil { LinearGradient(stops: [.init(color: .white.opacity(v.shown ? 1 : 0), location: v.from), .init(color: .white.opacity(v.shown ? 0 : 1), location: v.to)], startPoint: .topLeading, endPoint: .bottomTrailing) } else { Color.white } }
            .blur(radius: m.blur).opacity(m.alpha)
        }
    }
    private static func world(_ l: Layer) -> World {
        // За кадром ничего не рисуем
        let s = l.slabs.filter { $0.size > 0.6 && $0.alpha > 0.01 && $0.at.x > -1.8 * $0.size - 60 && $0.at.x < W + 1.8 * $0.size + 60 && $0.at.y > -1.8 * $0.size - 60 && $0.at.y < H + 1.8 * $0.size + 60 }
            .map { s in var s = s; s.fine = 14; s.shades = 24; return s }
        return World(s, halo: l.halo, rays: l.rays)
    }

    /// Сцены ролика: `lead` и `tail` запас до и после своего места, на нём соседние клипы накладываются.
    static let scenes: [(name: String, lead: Double, length: Double, tail: Double)] = [
        ("01", 0, 2.5, 0), ("02", 0, 2.5, 0), ("03", 0, 2.5, 0), ("04", 0.35, 3, 0.1), ("05", 0.35, 3, 0.1), ("06", 0.1, 4, 0), ("07", 0.4, 3, 0.15),
        ("08", 0.35, 3.5, 0), ("09", 0, 3, 0), ("10", 0, 6, 0.1), ("11", 0.35, 4, 0), ("12", 0, 3, 0), ("13", 0.35, 3.5, 0)]
    @ViewBuilder static func frame(_ name: String, _ t: Double, n: Int) -> some View {
        switch name {
        case "01": compose(t, n: n) { Opening.layers($0) }
        case "02": compose(t, n: n) { Opening.layers($0 + 2.5) }
        case "03": compose(t, n: n) { Opening.layers($0 + 5) }
        case "04": Cog.frame(t, n: n)
        case "05": compose(t, n: n) { Door.layers($0) }
        case "06": compose(t, n: n) { Music.layers($0) }
        case "07": if t < 0 { Color.black.frame(width: W, height: H) } else { compose(t, n: min(n, 5)) { Numbers.layers($0) } }      // запас до начала рисует сцена 6
        case "08": compose(t, n: min(n, 5)) { Burst.layers($0) }
        case "09": compose(t, n: n) { Touch.layers($0) }
        case "10": compose(t, n: n) { Quotes.layers($0) }
        case "11": compose(t, n: n) { Choose.layers($0) }
        case "12": compose(t, n: n) { Sections.layers($0) }
        default: compose(t, n: n) { Ending.layers($0) }
        }
    }
    /// `reel <сцена> <первый кадр> <шаг> [масштаб] [проредить]`: кадры сцены вместе с запасом, нумерация с нуля.
    static func count(_ name: String) -> Int { let s = scenes.first { $0.name == name }!; return Int(((s.lead + s.length + Pace.extra(name) + s.tail) * 60).rounded()) }
    static func run(_ a: [String]) {
        let s = scenes.first { $0.name == a[0] }!, first = Int(a[1])!, step = Int(a[2])!, scale = a.count > 3 ? Double(a[3])! : 1, thin = a.count > 4 ? Int(a[4])! : 1
        Orb.density = scale
        let count = count(s.name) / thin
        for i in stride(from: first, to: count, by: step) { autoreleasepool {
            let file = out.appendingPathComponent(String(format: "s%@_%04d.png", s.name, i))
            if FileManager.default.fileExists(atPath: file.path) { return }
            // Под полной загрузкой видеочип может сбросить задачу, и дальше процесс отдаёт только чёрное.
            // Маячок под кадром это выдаёт: нет белой полоски, значит кадр не нарисован. Тогда выходим, дорисует новый процесс.
            let u = (Double(i * thin) + 0.5) / 60 - s.lead, t = Pace.moment(s.name, u)
            Pace.now = t
            Pace.shutter = (Pace.moment(s.name, u + 0.004) - Pace.moment(s.name, u - 0.004)) / 0.008
            let view = VStack(spacing: 0) { frame(s.name, t, n: thin > 1 ? 3 : 7); Canvas { c, z in c.fill(Path(CGRect(origin: .zero, size: z)), with: .color(.white)) }.frame(width: W, height: 8) }
            let r = ImageRenderer(content: view); r.scale = scale; r.isOpaque = true
            let wide = Int(W * scale), high = Int(H * scale), tail = Int(8 * scale)
            func fail() -> Never { FileHandle.standardError.write(Data("сцена \(s.name), кадр \(i): видеочип сбросил задачу\n".utf8)); exit(3) }
            guard let pic = r.cgImage, let c = CGContext(data: nil, width: wide, height: high + tail, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { fail() }
            c.draw(pic, in: CGRect(x: 0, y: 0, width: wide, height: high + tail))
            let mark = c.data!.load(fromByteOffset: (high + tail / 2) * c.bytesPerRow + wide / 2 * 4, as: UInt8.self)
            guard mark > 200, let whole = c.makeImage()?.cropping(to: CGRect(x: 0, y: 0, width: wide, height: high)), let png = NSBitmapImageRep(cgImage: whole).representation(using: .png, properties: [:]) else { fail() }
            try! png.write(to: file, options: .atomic)
        } }
    }
}

/// Курсор: `x`, `y` это кончик стрелки, `press` 0…1 насколько нажат.
func cursor(_ x: Double, _ y: Double, _ size: Double, press: Double = 0, alpha: Double = 1) -> [Slab] {
    let shape: Shape2D.Contours = [[(-0.55, -0.95), (-0.55, 0.62), (-0.19, 0.29), (0.05, 0.86), (0.32, 0.75), (0.08, 0.19), (0.57, 0.17)].map { CGPoint(x: $0.0, y: $0.1) }]
    let s = size * (1 - 0.16 * press)
    return [Slab(shape: shape, tint: .pearl, at: CGPoint(x: x + 0.52 * s, y: y + 0.95 * s), size: s, rx: 0.12 + 0.2 * press, ry: 0.32, depth: 0.2, light: 0.3, alpha: alpha, z: 9)]
}
/// Короткое нажатие с центром в момент `at`, без отскока.
func tap(_ at: Double, _ t: Double) -> Double { exp(-pow((t - at) / 0.085, 2)) }

/// Буква SF любой ширины: ось ширины непрерывная, поэтому слово перетекает без ступеней.
func glyph(_ unit: UInt16, _ size: Double, wide: Double, weight: Double = 1000) -> (path: Path, step: Double) {
    let axes = [0x77676874: weight, 0x77647468: wide] as CFDictionary
    let cut = CTFontDescriptorCreateWithAttributes([kCTFontVariationAttribute: axes] as CFDictionary)
    let font = CTFontCreateCopyWithAttributes(NSFont.systemFont(ofSize: size, weight: .black) as CTFont, size, nil, cut)
    var ch = [unit], g: [CGGlyph] = [0], step = [CGSize.zero]
    CTFontGetGlyphsForCharacters(font, &ch, &g, 1); CTFontGetAdvancesForGlyphs(font, .horizontal, g, &step, 1)
    var flip = CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: 0, ty: CTFontGetCapHeight(font) / 2)
    return (CTFontCreatePathForGlyph(font, g[0], &flip).map { Path($0) } ?? Path(), step[0].width)
}
/// Ширина строки без холста.
func measure(_ t: String, _ size: Double, weight: NSFont.Weight = .black, width: NSFont.Width = .expanded) -> Double {
    (t as NSString).size(withAttributes: [.font: NSFont.systemFont(ofSize: 200, weight: weight, width: width)]).width * size / 200
}
@MainActor private var outlines: [String: Path] = [:]
/// Строка контуром, центр в нуле, как у `word`. Обычный текст при медленном наезде дёргается по пикселям, контур едет ровно.
@MainActor func outline(_ t: String, _ size: Double, weight: NSFont.Weight = .bold) -> Path {
    let key = "\(t)|\(size)|\(weight.rawValue)"; if let p = outlines[key] { return p }
    let font = NSFont.systemFont(ofSize: size, weight: weight, width: .expanded)
    let line = CTLineCreateWithAttributedString(NSAttributedString(string: t, attributes: [.font: font]))
    var up: CGFloat = 0, down: CGFloat = 0, gap: CGFloat = 0; let wide = CTLineGetTypographicBounds(line, &up, &down, &gap)
    var out = Path()
    for run in CTLineGetGlyphRuns(line) as! [CTRun] {
        let n = CTRunGetGlyphCount(run), own = (CTRunGetAttributes(run) as NSDictionary)[kCTFontAttributeName] as! CTFont
        var g = [CGGlyph](repeating: 0, count: n), p = [CGPoint](repeating: .zero, count: n)
        CTRunGetGlyphs(run, CFRange(), &g); CTRunGetPositions(run, CFRange(), &p)
        for i in 0..<n {
            var m = CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: p[i].x - wide / 2, ty: (up - down) / 2)
            if let shape = CTFontCreatePathForGlyph(own, g[i], &m) { out.addPath(Path(shape)) }
        }
    }
    outlines[key] = out; return out
}
@MainActor func ink(_ c: GraphicsContext, _ t: String, _ x: Double, _ y: Double, _ size: Double, rot: Double = 0, weight: NSFont.Weight = .bold) {
    var g = c; g.translateBy(x: x, y: y); g.rotate(by: .degrees(rot)); g.fill(outline(t, size, weight: weight), with: .color(.white))
}
