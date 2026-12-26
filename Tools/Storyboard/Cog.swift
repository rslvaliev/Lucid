// Сцена 4: «You are not a cog. You are the play in the gears.»
// Фраза зажата в механизме, потом шестерни расходятся, и в зазоре вырастает PLAY. Весь кадр зависит только от времени.
import SwiftUI
import CoreText
@testable import Engine

@MainActor enum Cog {
    static let length = 3.0, module = 25.0
    static func soft(_ a: Double, _ b: Double, _ t: Double) -> Double { Chaos.soft(a, b, t) }
    /// Насколько механизм разошёлся.
    static func open(_ t: Double) -> Double { soft(0.85, 2.35, t) }
    /// Первая фраза уходит быстрее, чем расходятся шестерни.
    static func away(_ t: Double) -> Double { soft(0.95, 1.6, t) }
    static func camera(_ t: Double) -> Double { 1 + 2.4 * exp(-5.5 * max(t, -0.35)) - 0.012 * t }
    /// Большая шестерня с сердцем. Вблизи она ровно в центре кадра, при отъезде встаёт на своё место.
    static let hub = CGPoint(x: 960, y: 640)
    static func eye(_ t: Double) -> CGPoint { CGPoint(x: 960, y: 540 + 100 / camera(t)) }
    static func into(_ t: Double) -> Double { dive(2.45, 3.0, 13.5, t) }
    static func focus(_ t: Double) -> CGPoint { lerp(mid, CGPoint(x: 960, y: 640 + shift(false, t)), soft(2.3, 2.9, t)) }

    /// Шестерни в зацеплении: от какой ведётся, в какую сторону стоит, сколько зубьев. `up`: уходит вверх, остальные вниз.
    static let train: [(from: Int, dir: Double, teeth: Int, tint: Tint, up: Bool)] = [
        (-1, 0, 12, .violet, false), (0, -38, 9, .orange, true), (0, -150, 8, .cyan, true), (0, 28, 8, .cyan, false), (0, 150, 9, .blue, false), (1, -10, 11, .magenta, true),
        (2, -165, 10, .violet, true), (3, 12, 10, .violet, false), (4, 172, 9, .orange, false), (1, -100, 7, .blue, true), (2, -75, 9, .magenta, true)]
    static func shift(_ up: Bool, _ t: Double) -> Double { (up ? -330 : 320) * open(t) + (up ? -14 : 14) * max(t - 1.2, 0) }

    static func gears(_ t: Double) -> [Slab] {
        var at: [CGPoint] = [], turn: [Double] = [], out: [Slab] = []
        for (i, g) in train.enumerated() {
            if g.from < 0 { at.append(CGPoint(x: 960, y: 640)); turn.append(0.9 * t) } else {
                let p = train[g.from], d = g.dir * .pi / 180, n = Double(g.teeth), far = 0.89 * module * Double(p.teeth + g.teeth)
                at.append(CGPoint(x: at[g.from].x + far * cos(d), y: at[g.from].y + far * sin(d)))
                turn.append(-(Double(p.teeth) / n) * (turn[g.from] - d) + d + .pi + .pi / n)
            }
            out.append(Slab(shape: Shape2D.gear(g.teeth), tint: g.tint, at: CGPoint(x: at[i].x, y: at[i].y + shift(g.up, t)), size: module * Double(g.teeth) * 0.985, rx: 0.10 + 0.05 * sin(t), ry: 0.12 * sin(0.9 * t + 0.6),
                            rz: turn[i], depth: 60 / (module * Double(g.teeth)), light: 0.5 * t + Double(i), alpha: i == 0 ? 1 : 0.85, z: i == 0 ? 2 : Double(i) * 0.01))
        }
        return out
    }
    /// Мелкие шестерни ближе к камере, они заходят на буквы.
    static func near(_ t: Double) -> [Slab] {
        [(74.0, 452.0, 96.0, 7, Tint.magenta, true), (1846, 480, 104, 8, .cyan, true), (330, 1010, 120, 9, .cyan, false), (1600, 1000, 132, 9, .orange, false), (1130, 60, 88, 7, .yellow, true), (770, 268, 62, 6, .orange, true)].enumerated().map { i, g in
            Slab(shape: Shape2D.gear(g.3), tint: g.4, at: CGPoint(x: g.0, y: g.1 + 0.8 * shift(g.5, t)), size: g.2, rx: 0.35 * sin(Double(i) + t), ry: 0.5 * sin(Double(i) * 1.7 + 0.8 * t), rz: (i % 2 == 0 ? 1.3 : -1.3) * t, depth: 0.35, light: t + Double(i), z: 3)
        }
    }
    /// Сердце сидит в шестерне, потом выпрыгивает в зазор и устраивается в углу буквы L.
    static func path(_ t: Double) -> CGPoint {
        let a = soft(0.95, 1.7, t), b = soft(1.6, 2.4, t), y0 = 640 + shift(false, t)
        let x1 = 960.0, nook = nook(t), y1 = y0 + (735 - y0) * a - 60 * sin(.pi * a)
        return CGPoint(x: x1 + (nook.x - x1) * b, y: y1 + (nook.y - y1) * b - 70 * sin(.pi * b) + 8 * sin(4 * t) * b)
    }
    /// Пустой угол над полкой буквы L.
    static func nook(_ t: Double) -> CGPoint { let l = play(t)[1]; return CGPoint(x: l.x + l.wide * 0.70, y: 372) }
    static func heart(_ t: Double) -> [Slab] {
        let here = path(t), size = 78 + 26 * soft(1.0, 1.8, t)
        func one(_ at: CGPoint, _ s: Double, _ tint: Tint, _ alpha: Double, _ z: Double, _ t: Double) -> Slab {
            Slab(shape: Shape2D.heart, tint: tint, at: at, size: s * (1 + 0.06 * sin(6 * t)), rx: 0.15 * sin(1.7 * t), ry: 0.55 * sin(2.2 * t), rz: 0.12 * sin(3 * t), depth: 0.4, light: t, alpha: alpha, z: z) }
        return (1...12).reversed().map { k in
            let n = Double(k), at = path(t - n * 0.03), left = 1 - n / 13
            return one(at, size * (0.3 + 0.55 * left), k < 5 ? .red : k < 9 ? .magenta : .violet, 0.6 * left * min(hypot(at.x - here.x, at.y - here.y) / 90, 1), 3 - n * 0.1, t - n * 0.03)
        } + [one(here, size, .red, 1, 9, t)]
    }

    /// PLAY во всю ширину кадра: ось ширины шрифта непрерывная, поэтому буквы перетекают без ступеней. `x`: левый край буквы.
    static func play(_ t: Double) -> [(path: Path, x: Double, wide: Double)] {
        let size = 610.0, base = NSFont.systemFont(ofSize: size, weight: .black) as CTFont
        let raw = "PLAY".utf16.enumerated().map { i, unit -> (Path, Double) in
            let k = 0.5 - 0.5 * cos(3.4 * (t - 1.75) - Double(i) * 1.15 + 0.6), axes = [0x77676874: 1000.0, 0x77647468: 50 + 82 * k] as CFDictionary
            let cut = CTFontCreateWithFontDescriptor(CTFontDescriptorCreateWithAttributes([kCTFontVariationAttribute: axes] as CFDictionary), size, nil), font = CTFontCreateCopyWithAttributes(base, size, nil, CTFontCopyFontDescriptor(cut))
            var ch = [unit], glyph: [CGGlyph] = [0], step = [CGSize.zero]
            CTFontGetGlyphsForCharacters(font, &ch, &glyph, 1); CTFontGetAdvancesForGlyphs(font, .horizontal, glyph, &step, 1)
            var flip = CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: 0, ty: CTFontGetCapHeight(font) / 2)
            return (Path(CTFontCreatePathForGlyph(font, glyph[0], &flip)!), step[0].width)
        }
        let k = 1740 / raw.reduce(0) { $0 + $1.1 }; var x = 90.0
        return raw.map { p, w in defer { x += w * k }; return (p.applying(CGAffineTransform(scaleX: k, y: 1)), x, w * k) }
    }
    static func text(_ c: GraphicsContext, _ t: Double) {
        let big = CGSize(width: 9999, height: 9999), s = away(t), z = camera(t)
        func fit(_ line: String, _ width: Double) -> Double { 100 * width / c.resolve(Text(line).font(.system(size: 100, weight: .black).width(.expanded))).measure(in: big).width }
        if s < 1 {      // первая половина держится за механизм и расходится вместе с ним
            let g = c.seen(hub, z, to: eye(t))
            word(g, "YOU ARE NOT A", 960, 196 - 480 * s, fit("YOU ARE NOT A", 1700), weight: .black)
            let slide = 1500 * pow(s, 1.5) - 12 * t
            word(g, "C", 380 - slide, 640, 580, rot: -30 * s, weight: .black); word(g, "G.", 1540 + slide, 640, 580, rot: 30 * s, weight: .black)
        }
        let come = Chaos.fly(1.15, 1.6, t), go = soft(1.45, 2.05, t)
        if t > 1.15, go < 1 {
            var g = c; g.opacity = min(come * 2, 1) * (1 - soft(1.85, 2.05, t))
            g.translateBy(x: 960, y: 500 - 640 * pow(go, 1.6)); g.scaleBy(x: (0.55 + 0.45 * come) * (1 + 0.03 * (t - 1.2)), y: come)
            word(g, "YOU ARE THE", 0, 0, fit("YOU ARE THE", 1800), weight: .black)
        }
        if t > 1.86 {   // PLAY раздвигает шестерни: растёт в высоту, а ширина букв гуляет волной
            let rise = Chaos.fly(1.86, 2.4, t)
            for g in play(t) {
                var c = c; c.translateBy(x: g.x, y: 430); c.scaleBy(x: 1, y: max(rise, 0.001))
                c.fill(g.path, with: .linearGradient(Gradient(colors: [.white, .white, Color(red: 0.66, green: 0.47, blue: 1)]), startPoint: CGPoint(x: 0, y: -160), endPoint: CGPoint(x: 0, y: 470)))
            }
            let last = Chaos.fly(1.95, 2.5, t)
            var g = c; g.opacity = min(last * 2, 1); g.translateBy(x: 960, y: 800 + 260 * (1 - last)); g.scaleBy(x: 1 + 0.02 * (t - 2), y: 1 + 0.02 * (t - 2))
            word(g, "IN THE GEARS.", 0, 0, fit("IN THE GEARS.", 1680), weight: .black)
        }
    }

    static func frame(_ t: Double, n: Int = 7) -> some View {
        let times = (0..<n).map { t + (Double($0) / Double(max(n - 1, 1)) - 0.5) / 110 * Pace.shutter }
        func world(_ make: @escaping (Double) -> [Slab], _ halo: Double, _ unit: Double, rays: Rays? = nil) -> some View {
            func ready(_ t: Double) -> World {
                var w = World(seen(seen(make(t), hub, camera(t), to: eye(t)), focus(t), into(t)), halo: halo, rays: rays)
                for i in w.slabs.indices { w.slabs[i].fine = 14; w.slabs[i].shades = 24 }; return w }
            let middle = ready(t), all = times.map(ready)
            return Canvas { c, _ in drawWorld(c, middle: middle, samples: all, unit: unit) }
        }
        func big(_ s: Slab) -> Bool { s.z == 2 }
        return ZStack {
            Color.black
            world({ gears($0).filter { !big($0) } }, 0.35, 600, rays: Rays(from: CGPoint(x: 960, y: 540), length: 1500, count: 14, tints: [.magenta, .orange, .violet], t: 3 + 0.8 * t, strength: (0.25 + 0.6 * open(t)) * (1 - soft(2.5, 2.9, t))))
            Color.black.opacity(0.30)
            world({ gears($0).filter(big) }, 0.5, 700)
            Canvas { c, _ in c.drawLayer { sum in for s in times { var g = sum; g.blendMode = .plusLighter; g.opacity = 1 / Double(n); g.drawLayer { text($0.seen(focus(s), into(s)), s) } } } }
            world({ near($0) }, 0.4, 400)
            world({ heart($0) }, 0.7, 500)
        }.frame(width: W, height: H).opacity(soft(-0.35, 0.02, t)).background(Color.black)
    }
}
