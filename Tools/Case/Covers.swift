// Семь обложек кейса, 1616×1264 (на Behance это 808×632 вдвое крупнее): ./Tools/case.sh <папка> cover
// Слово Lucid там, где оно не стеклянное, ставится живым текстом в Figma. LUCID_WATCH: рамка часов для обложки 4.
import SwiftUI
import CoreText
@testable import Engine

/// Буква как контуры пластины: 1 это половина высоты заглавной, середина буквы в нуле. `step` ширина с отступами.
@MainActor func letter(_ ch: Character, wide: Double, weight: Double = 900) -> (shape: Shape2D.Contours, step: Double) {
    let axes = [0x77676874: weight, 0x77647468: wide] as CFDictionary, size = 200.0
    let font = CTFontCreateCopyWithAttributes(NSFont.systemFont(ofSize: size, weight: .black) as CTFont, size, nil, CTFontDescriptorCreateWithAttributes([kCTFontVariationAttribute: axes] as CFDictionary))
    var u = Array(String(ch).utf16), g: [CGGlyph] = [0], step = [CGSize.zero]
    CTFontGetGlyphsForCharacters(font, &u, &g, 1); CTFontGetAdvancesForGlyphs(font, .horizontal, g, &step, 1)
    let half = CTFontGetCapHeight(font) / 2; var flip = CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: -step[0].width / 2, ty: half)
    var out: Shape2D.Contours = [], cur: [CGPoint] = []
    func close() { if cur.count > 2 { if hypot(cur[0].x - cur.last!.x, cur[0].y - cur.last!.y) < 0.5 { cur.removeLast() }; out.append(cur.map { CGPoint(x: $0.x / half, y: $0.y / half) }) }; cur = [] }
    CTFontCreatePathForGlyph(font, g[0], &flip)!.normalized(using: .winding).flattened(threshold: 0.2).applyWithBlock { e in
        switch e.pointee.type {
        case .moveToPoint: close(); cur = [e.pointee.points[0]]
        case .addLineToPoint: let p = e.pointee.points[0]; if hypot(cur.last!.x - p.x, cur.last!.y - p.y) > 0.4 { cur.append(p) }
        default: break
        }
    }
    close(); return (out, step[0].width / half)
}
func chance(_ a: Int, _ b: Double) -> Double { let s = sin(Double(a) * 12.9898 + b * 78.233) * 43758.5453; return s - floor(s) }

@MainActor func covers() {
    let W = 1616.0, H = 1264.0, mid = CGPoint(x: W / 2, y: H / 2)
    func ink(_ c: GraphicsContext, _ s: [Slab], halo: Double = 0, unit: Double = 900, rays: Rays? = nil) { let w = World(smooth(s), halo: halo, rays: rays); drawWorld(c, middle: w, samples: [w], unit: unit) }
    func cover(_ n: String, _ draw: @escaping (GraphicsContext) -> Void) { save(Canvas { c, _ in draw(c) }, W, H, "cover-" + n, clear: false) }
    func put(_ name: String, _ at: CGPoint, _ size: Double, _ rx: Double, _ ry: Double, _ rz: Double, light: Double = 0.3, spread: Double = 0.06) -> [Slab] { Things.all[name]!.put(at, size, turn: 0, rx: rx, ry: ry, rz: rz, light: light, spread: spread) }
    func glint(_ at: CGPoint, _ size: Double, rx: Double = 0.10, ry: Double = -0.36, rz: Double = 0.03, tint: Tint = .pearl) -> Slab { Slab(shape: Shape2D.glint, tint: tint, at: at, size: size, rx: rx, ry: ry, rz: rz, depth: 0.19, light: 0.35) }

    // 1. Призма: белый луч входит в искру и выходит всеми цветами приложения.
    cover("1") { c in
        let o = CGPoint(x: 560, y: 560), hues: [Tint] = [.red, .orange, .yellow, .lime, .green, .cyan, .blue, .violet, .magenta]
        var g = c; g.blendMode = .plusLighter
        let from = -0.50, wide = 0.115
        for (blur, power) in [(60.0, 0.30)] { for (i, h) in hues.enumerated() {      // мягкий свет под стеклом
            let a = from + (Double(i) + 0.5) * wide; var p = Path(); p.move(to: o)
            p.addLine(to: CGPoint(x: o.x + 1700 * cos(a - wide / 2), y: o.y + 1700 * sin(a - wide / 2))); p.addLine(to: CGPoint(x: o.x + 1700 * cos(a + wide / 2), y: o.y + 1700 * sin(a + wide / 2))); p.closeSubpath()
            var l = g; l.addFilter(.blur(radius: blur)); l.opacity = power; l.fill(p, with: .color(h.main))
        } }
        let fan = hues.enumerated().map { i, h -> Slab in
            let a = from + (Double(i) + 0.5) * wide, w = wide * 0.40, wedge = [(0.05, -1.0), (1, -1), (1, 1), (0.05, 1)].map { CGPoint(x: $0.0 * cos(a + $0.1 * w), y: $0.0 * sin(a + $0.1 * w)) }
            return Slab(shape: [wedge], tint: h, at: o, size: 1500, rx: 0.16, ry: -0.24, rz: 0, depth: 0.075, light: 2.6 + 0.12 * Double(i), z: Double(i) * 0.01)
        }
        ink(c, fan, halo: 0.10, unit: 500)
        // Входящий белый луч
        let far = CGPoint(x: -200, y: 850); var p = Path(); let d = CGVector(dx: o.x - far.x, dy: o.y - far.y), l = hypot(d.dx, d.dy), nx = -d.dy / l, ny = d.dx / l
        p.move(to: CGPoint(x: far.x + nx * 34, y: far.y + ny * 34)); p.addLine(to: CGPoint(x: o.x + nx * 26, y: o.y + ny * 26)); p.addLine(to: CGPoint(x: o.x - nx * 26, y: o.y - ny * 26)); p.addLine(to: CGPoint(x: far.x - nx * 34, y: far.y - ny * 34)); p.closeSubpath()
        for (b, k) in [(70.0, 0.8), (22, 0.7), (2, 0.95)] { var q = g; q.addFilter(.blur(radius: b)); q.opacity = k; q.fill(p, with: .color(b > 10 ? Color(red: 0.72, green: 0.62, blue: 1) : .white)) }
        ink(c, [glint(o, 330, rx: 0.12, ry: -0.42, rz: 0.06)], halo: 0.35, unit: 500)
    }

    // 2. Имя из 560 фигур: сколько в приложении, столько и здесь.
    cover("2") { c in
        let wide = 34.0, parts = "LUCID".map { letter($0, wide: wide, weight: 1000) }, total = parts.reduce(0) { $0 + $1.step } - 0.12, high = 560.0, k = (W - 70) / total
        var path = Path(), x = 35.0 - 0.06 * k
        for l in parts { for r in l.shape { path.addLines(r.map { CGPoint(x: x + l.step / 2 * k + $0.x * k, y: mid.y + $0.y * high) }); path.closeSubpath() }; x += l.step * k }
        // Раскладка: каждый раз ставим фигуру туда, где свободный круг самый большой.
        let q = 4.0, gw = Int(W / q), gh = Int(H / q); var bits = [UInt8](repeating: 0, count: gw * gh)
        let cx = CGContext(data: &bits, width: gw, height: gh, bitsPerComponent: 8, bytesPerRow: gw, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: 0)!
        cx.translateBy(x: 0, y: Double(gh)); cx.scaleBy(x: 1 / q, y: -1 / q); cx.setFillColor(gray: 1, alpha: 1); cx.addPath(path.cgPath); cx.fillPath(using: .evenOdd)
        var gap = [Float](repeating: 0, count: gw * gh)
        let edge = bits.indices.filter { i in bits[i] <= 128 && [i - 1, i + 1, i - gw, i + gw].contains { $0 >= 0 && $0 < bits.count && bits[$0] > 128 } }.map { (Float($0 % gw), Float($0 / gw)) }
        for i in bits.indices where bits[i] > 128 { var m = Float(9999); let X = Float(i % gw), Y = Float(i / gw); for e in edge { let a = e.0 - X, b = e.1 - Y; m = min(m, a * a + b * b) }; gap[i] = min(m.squareRoot(), Float(min(min(X, Float(gw) - X), min(Y, Float(gh) - Y)))) }
        c.fill(path, with: .color(Color(red: 0.12, green: 0.065, blue: 0.30)), style: FillStyle(eoFill: true))
        let names = Things.all.keys.sorted().filter { !["phone", "watch", "spiderweb", "bed", "coin", "script"].contains($0) }
        var slabs: [Slab] = []
        for n in 0..<560 {
            let i = gap.indices.max { gap[$0] < gap[$1] }!, r = gap[i]; guard r > 1 else { print("место кончилось", n); break }
            let X = Float(i % gw), Y = Float(i / gw), t = Double(n), own = min(r, Float(22 - 11 * chance(n, 3)))        // не все одного размера
            slabs += put(names[(n * 71 + 5) % names.count], CGPoint(x: (Double(X) + 0.5) * q, y: (Double(Y) + 0.5) * q), Double(own) * q * 1.12, 0.14, 0.45 * sin(t * 1.9), 0.25 * sin(t * 2.7), light: t * 0.1)
            for j in gap.indices where gap[j] > 0 { let a = Float(j % gw) - X, b = Float(j / gw) - Y; gap[j] = min(gap[j], (a * a + b * b).squareRoot() - own) }
        }
        ink(c, slabs, halo: 0.15, unit: 120)
    }

    // 3. Имя огромными стеклянными буквами в одной общей перспективе.
    cover("3") { c in
        let parts = "LUCID".map { letter($0, wide: 52) }, total = parts.reduce(0) { $0 + $1.step } * 1.04, hues: [Tint] = [.violet, .cyan, .magenta, .yellow, .blue]
        var x = -total / 2; let at = CGPoint(x: 972, y: 650), k = 3.0 / total
        let word = parts.enumerated().map { i, l -> Slab in
            let m = x + l.step * 1.04 / 2; x += l.step * 1.04
            return Slab(shape: l.shape.map { $0.map { CGPoint(x: ($0.x + m) * k, y: $0.y * k) } }, tint: hues[i], at: at, size: 562, rx: 0.14, ry: 0.66, rz: -0.09, depth: 0.40, light: 0.2 + 0.35 * Double(i), z: Double(4 - i))
        }
        ink(c, [], unit: 900, rays: Rays(from: CGPoint(x: 1180, y: 560), length: 1900, count: 16, tints: [.violet, .cyan, .magenta, .yellow, .blue], t: 5.3, strength: 0.9))
        ink(c, word, halo: 0.25, unit: 900)
    }

    // 4. Искра вырывается из часов. Два фона: синий и чёрный, на чёрном вместо лучей светится сама искра.
    if let file = ProcessInfo.processInfo.environment["LUCID_WATCH"], let frame = NSImage(contentsOfFile: file) {
        let k = 1500.0 / 2640, w = 1680 * k, x0 = 210.0, y0 = -118.0, screen = CGRect(x: x0 + 215 * k, y: y0 + 575 * k, width: 1250 * k, height: 1490 * k)
        let glass = RoundedRectangle(cornerRadius: 270 * k, style: .continuous).path(in: screen)
        let o = CGPoint(x: screen.midX, y: screen.midY), icon = 1330.0, star = iconStar(o, icon)
        for (name, dark) in [("4", false), ("4-dark", true)] {
            cover(name) { c in
                c.fill(Path(CGRect(x: 0, y: 0, width: W, height: H)), with: .color(dark ? .black : Color(red: 0.122, green: 0.455, blue: 1)))
                c.fill(RoundedRectangle(cornerRadius: 300 * k, style: .continuous).path(in: screen.insetBy(dx: -40 * k, dy: -40 * k)), with: .color(.black))
                if !dark { var g = c; g.clip(to: glass); iconLight(g, o, icon, star: false) }
                c.draw(Image(nsImage: frame), in: CGRect(x: x0, y: y0, width: w, height: 1500))
                let shape = smooth([star]).map { line(outline($0, 1)) }
                if dark {      // светится сама искра: её же контур, размытый от широкого к плотному, ложится и на часы, и на фон
                    for (radius, power, tone) in [(230.0, 1.0, Color(red: 0.40, green: 0.22, blue: 1)), (110.0, 0.75, Color(red: 0.48, green: 0.30, blue: 1)), (40.0, 0.55, Color(red: 0.66, green: 0.52, blue: 1))] {
                        var h = c; h.blendMode = .plusLighter; h.addFilter(.blur(radius: radius)); for p in shape { h.fill(p, with: .color(tone.opacity(power)), style: FillStyle(eoFill: true)) }
                    }
                } else {
                    var s = c; s.addFilter(.blur(radius: 46)); s.opacity = 0.55; s.translateBy(x: 36, y: 74)
                    for p in shape { s.fill(p, with: .color(Color(red: 0, green: 0.02, blue: 0.16)), style: FillStyle(eoFill: true)) }
                }
                ink(c, [star], halo: 0, unit: icon)
            }
        }
    }

    // 5. Глаз открыт: вместо радужки искра с лучами, как на иконке.
    /// `inner`: полувысота раскрытого глаза, `outer`: полуразмеры рамы век, она всегда шире кадра. Доли от 860 точек.
    func eye(_ c: GraphicsContext, _ o: CGPoint, icon: Double, outer: (Double, Double), inner: Double) {
        iconLight(c, o, icon)
        // Веки: одна миндалевидная рама, шире кадра
        func almond(_ x: Double, _ y: Double) -> [CGPoint] { let n = 40; return (0..<n).map { let u = Double($0) / Double(n); return CGPoint(x: -x + 2 * x * u, y: -y * pow(sin(u * .pi), 0.8)) } + (0..<n).map { let u = Double($0) / Double(n); return CGPoint(x: x - 2 * x * u, y: y * pow(sin(u * .pi), 0.8)) } }
        let lid = Slab(shape: [almond(outer.0, outer.1), almond(1.12, inner)], tint: .violet, at: o, size: 860, rx: 0.05, ry: 0, rz: -0.06, depth: 0.22, light: 0.4)
        c.fill(line(outline(lid, 1)), with: .color(Color(red: 0.10, green: 0.04, blue: 0.36)), style: FillStyle(eoFill: true))      // лучи не просвечивают сквозь веко
        ink(c, [lid], halo: 0.1, unit: 800)
    }
    cover("5") { c in eye(c, mid, icon: 720, outer: (1.62, 1.06), inner: 0.62) }
    // Она же вертикальная, 1616×2102, для карточек на сайте: глаз раскрыт выше, искра крупнее.
    let tall = CGPoint(x: W / 2, y: 930)
    save(Canvas { c, _ in eye(c, tall, icon: 900, outer: (2.4, 2.1), inner: 0.92) }, W, 2102, "cover-tall", clear: false)
    // И горизонтальная, 1920×1080, для шапки README: веки видны сверху и снизу, уголки глаза уходят за края.
    save(Canvas { c, _ in var c = c; c.translateBy(x: 960, y: 540); c.scaleBy(x: 1.16, y: 1.16); eye(c, .zero, icon: 530, outer: (1.9, 1.06), inner: 0.415) }, 1920, 1080, "cover-wide", clear: false)

    // 6. Воронка из настоящих строк приложения, в середине искра.
    cover("6") { c in
        let lines = QuoteBook.all.filter { $0.passport?.rights == .own }.compactMap { $0.told(in: .en)?.text.replacingOccurrences(of: "*", with: "").replacingOccurrences(of: "\n", with: " ") }
        let texts = (0..<3).map { arm in Array(lines.indices.map { lines[($0 * 37 + arm * 53) % lines.count] }.joined(separator: "   ")) }, o = CGPoint(x: 850, y: 600)
        ink(c, [], rays: Rays(from: o, length: 1500, count: 16, tints: [.violet, .blue, .violet], t: 4.4, strength: 1))
        let font = Font.system(size: 100, weight: .heavy).width(.expanded), arms = 3, grow = 0.135, tilt = -0.30, squash = 0.70, core = 330.0
        var ready: [Character: (GraphicsContext.ResolvedText, Double)] = [:]
        func point(_ r: Double, _ a: Double) -> CGPoint { let x = r * cos(a), y = r * sin(a) * squash, far = 1 + 0.00030 * y; return CGPoint(x: o.x + (x * cos(tilt) - y * sin(tilt)) * far, y: o.y + (x * sin(tilt) + y * cos(tilt)) * far) }
        for arm in 0..<arms {
            let text = texts[arm]; var a = 0.0, i = 0
            while true {
                let r = core * exp(grow * a); if r > 2300 { break }
                let ch = text[i % text.count]; i += 1
                if ready[ch] == nil { let t = c.resolve(Text(String(ch)).font(font).foregroundStyle(.white)); ready[ch] = (t, t.measure(in: CGSize(width: 999, height: 999)).width) }
                let size = r * 0.27, adv = ready[ch]!.1 * size / 100, da = adv / r / (1 + grow * grow).squareRoot(), m = a + da / 2, rm = core * exp(grow * m), tm = m + Double(arm) * 2 * .pi / Double(arms)
                a += da; if ch == " " { continue }
                let p = point(rm, tm), e = 0.004, along = point(rm * exp(grow * e), tm + e), out = point(rm * 0.996, tm), l = rm * e, h = rm * 0.004, s = size / 100
                guard p.x > -200, p.x < W + 200, p.y > -200, p.y < H + 200 else { continue }
                var g = c; g.opacity = min(1, 0.30 + (rm - core) / 330)
                g.concatenate(CGAffineTransform(a: (along.x - p.x) / l * s, b: (along.y - p.y) / l * s, c: (out.x - p.x) / h * s, d: (out.y - p.y) / h * s, tx: p.x, ty: p.y))
                g.draw(ready[ch]!.0, at: .zero)
            }
        }
        ink(c, [glint(CGPoint(x: o.x, y: o.y - 66), 130)], halo: 0.5, unit: 500)
    }

    // 7. Туннель: стеклянные рамы в форме искры уходят вглубь и закручиваются.
    cover("7") { c in
        let o = CGPoint(x: 900, y: 560), n = 26
        func ring(_ hole: Double) -> Shape2D.Contours { [Shape2D.glint[0], Shape2D.glint[0].map { CGPoint(x: $0.x * hole, y: $0.y * hole) }] }
        ink(c, [], rays: Rays(from: o, length: 1700, count: 16, tints: [.violet, .blue, .cyan], t: 5, strength: 0.8))
        let hues: [Tint] = [.violet, .violet, .blue, .cyan, .cyan, .pearl]
        let rings = (0..<n).map { i -> Slab in
            let k = Double(i) / Double(n - 1), size = 60 * pow(48, 1 - k), u = k * 4.99, j = Int(u)
            return Slab(shape: ring(0.84), tint: Tint.mix(hues[j], hues[j + 1], u - Double(j)), at: CGPoint(x: o.x - 90 * pow(1 - k, 2), y: o.y + 120 * pow(1 - k, 2)), size: size, rx: 0.14, ry: -0.24, rz: 0.16 * Double(i), depth: 0.22, light: 2.2 + 0.30 * Double(i), z: Double(-i))
        }
        for r in rings.reversed() { ink(c, [r], halo: 0.10, unit: min(300, r.size)) }       // по одной: ближняя рама закрывает свет дальней
        ink(c, [glint(o, 58)], halo: 0.8, unit: 500)
    }
}
