// Сцены 2–3, три варианта новой цитаты. Слова появляются вместе с искрой. Время общее с Opening: 2,5…7,5 секунды.
import SwiftUI
import CoreText
@testable import Engine

/// Строка одной высоты, растянутая осью ширины ровно на `width`. `dots`: где у букв i должна стоять точка.
@MainActor struct Line {
    var path = Path(), dots: [CGPoint] = []
    private static var cache: [String: Line] = [:]
    static func fit(_ text: String, size: Double, width: Double, dotless: Bool = false) -> Line {
        let key = "\(text)|\(size)|\(width)|\(dotless)"; if let l = cache[key] { return l }
        let units = Array((dotless ? text.replacingOccurrences(of: "i", with: "ı") : text).utf16)
        func long(_ w: Double) -> Double { units.reduce(0) { $0 + glyph($1, size, wide: w).step } }
        var a = 30.0, b = 150.0
        for _ in 0..<14 { let m = (a + b) / 2; if long(m) < width { a = m } else { b = m } }
        let extra = (width - long(a)) / Double(max(units.count - 1, 1))
        var l = Line(), x = -width / 2
        for u in units {
            let g = glyph(u, size, wide: a)
            l.path.addPath(g.path, transform: CGAffineTransform(translationX: x, y: 0))
            if dotless, u == 0x131 { l.dots.append(CGPoint(x: x + g.step / 2, y: -size * 0.40)) }
            x += g.step + extra
        }
        cache[key] = l; return l
    }
}

@MainActor enum Starts {
    static func born(_ t: Double) -> Double { soft(1.9, 2.4, t) }
    /// Общий рост искры и слов: одна кривая на всех, поэтому они выходят из точки как один предмет.
    static func grow(_ t: Double) -> Double { pow(22, soft(1.95, 3.9, t) - 1) * (1 + 0.025 * max(t - 3.2, 0)) }
    static func away(_ t: Double) -> Double { let g = max(t - 6.55, 0); return 1 / (1 + 6 * pow(g, 2.2) * exp(1.6 * g)) }
    static func spark(_ at: CGPoint, _ size: Double, reach: Double, glow: Double, _ t: Double) -> (Layer, Layer) {
        var w = Worlds.spark(at, size: max(size, 0.7), reach: max(reach, 2), glow: glow, 0.9 * t); let rays = w.rays; w.rays = nil
        return (pane([], rays: rays), pane(w.slabs, halo: 0.6, unit: 900))
    }
    static func star(_ i: Int, _ at: CGPoint, _ size: Double, _ tint: Tint, _ t: Double, alpha: Double = 1, z: Double = 0) -> Slab {
        let k = Double(i)
        return Slab(shape: Shape2D.glint, tint: tint, at: at, size: size, rx: 0.4 * sin(k + 1.6 * t), ry: 0.7 * sin(k * 1.7 + 1.9 * t), rz: 0.3 * sin(k + 0.7 * t), depth: 0.28, light: k + t, alpha: alpha, z: z)
    }
    static let hues: [Tint] = [.violet, .pearl, .magenta, .cyan, .yellow, .blue, .orange]

    // А. «One spark is enough. The wind will do the rest.»
    static func wind(_ t: Double) -> [Layer] {
        let z = grow(t) * away(t), blow = soft(4.35, 5.25, t), (rays, body) = spark(mid, (270 - 60 * blow) * z * born(t), reach: 1700 * z, glow: 0.85, t)
        func stream(front: Bool) -> [Slab] {
            let on = soft(4.2, 5.2, t); guard on > 0.01 else { return [] }
            return (0..<230).compactMap { i in
                let k = Double(i), near = dice(i, 78) > 0.88; guard near == front else { return nil }
                let u = dice(i, 71) + (0.16 + 0.12 * dice(i, 74)) * t, x = -140 + 2200 * (u - floor(u)), band = Double(i % 6) - 2.5
                let y = 540 + 165 * band + 95 * sin(x / 330 + band * 0.55 + 0.9 * t) + 50 * (dice(i, 72) - 0.5)
                let s = (near ? 34 + 44 * dice(i, 75) : 8 + 30 * pow(dice(i, 75), 2)) * on
                return star(i, lerp(mid, CGPoint(x: x, y: y), on * away(t)), s * away(t), hues[(i * 3 + i % 6) % 7], t, z: k)
            }
        }
        return [rays, pane(stream(front: false), halo: 0.5, unit: 420),
                pen(alpha: min(born(t), 1) * (1 - blow), blur: 22 * blow) { c in
                    var g = c.seen(mid, z); g.translateBy(x: 1500 * pow(blow, 2), y: 0)
                    word(g, "One spark", 960, 318, 286, glow: false); word(g, "is enough.", 960, 762, 286, glow: false)
                },
                pen(alpha: soft(4.6, 5.3, t), blur: 20 * (1 - soft(4.6, 5.4, t))) { c in
                    let g = c.seen(mid, away(t) * (1 + 0.02 * (t - 5)))
                    for (line, y) in [("The wind will", 262.0), ("do the rest.", 818.0)] {
                        var x = 960 - measure(line, 206) / 2 - 1300 * (1 - fly(4.5, 5.6, t))
                        for (n, ch) in line.enumerated() {
                            let w = measure(String(ch), 206), a = x / 330 + 0.9 * t
                            word(g, String(ch), x + w / 2, y + 40 * sin(a), 206, rot: 6 * cos(a), weight: .black, glow: false); x += w; _ = n
                        }
                    }
                },
                body, pane(stream(front: true), halo: 0.5, unit: 420)]
    }

    // Б. «Happiness is no bigger than a spark. But it is enough for the dark.»
    static func dark(_ t: Double) -> [Layer] {
        let swap = soft(4.5, 5.3, t), lit = soft(2.0, 4.0, t), out = away(t), size = (22 + 150 * lit + 70 * swap) * born(t) * out
        let (rays, body) = spark(mid, size, reach: (260 + 900 * lit + 900 * swap) * out, glow: 0.55 + 0.3 * swap, t)
        func block(_ rows: [(String, Double, Double, Double)], _ reach: Double, _ alpha: Double) -> Layer {
            pen(alpha: alpha) { c in
                var g = c.seen(mid, (1 + 0.02 * (t - 3)) * out)
                for r in rows {
                    let l = Line.fit(r.0, size: 350, width: r.3), at = CGPoint(x: mid.x - r.1, y: mid.y - r.2)
                    var h = g; h.translateBy(x: r.1, y: r.2)
                    h.fill(l.path, with: .radialGradient(Gradient(stops: [.init(color: .white, location: 0), .init(color: Color(red: 0.86, green: 0.78, blue: 1), location: 0.45), .init(color: Color(red: 0.36, green: 0.22, blue: 0.75).opacity(0.55), location: 0.75), .init(color: Color(red: 0.2, green: 0.1, blue: 0.5).opacity(0.05), location: 1)]), center: at, startRadius: 0, endRadius: reach))
                }
                _ = g; g = c
            }
        }
        let motes = (0..<70).map { i -> Slab in
            let k = Double(i), a = k * 2.39996 + 0.05 * t, r = (0.15 + dice(i, 81)) * (0.4 + 0.6 * lit)
            return star(i, CGPoint(x: 960 + 1000 * r * out * cos(a), y: 540 + 600 * r * out * sin(a)), (5 + 20 * pow(dice(i, 82), 3)) * out, i % 3 == 0 ? .pearl : .violet, t, alpha: lit)
        }
        return [rays,
                block([("Happiness is", 960, 200, 1700), ("no", 415, 540, 610), ("bigger", 1465, 540, 690), ("than a spark.", 960, 880, 1700)], 120 + 1250 * lit, born(t) * (1 - swap)),
                block([("But it is", 960, 200, 1700), ("en", 440, 540, 660), ("ugh", 1480, 540, 660), ("for the dark.", 960, 880, 1700)], 200 + 1800 * swap, swap),
                pane(motes, halo: 0.5, unit: 300), body]
    }

    // В. «It is high time to light the stars again.» Искра это точка над i, остальные точки загораются от неё.
    static func dots(_ t: Double) -> [Layer] {
        let rows: [(String, Double)] = [("It is high", 225), ("time to light", 560), ("the stars again.", 890)]
        let size = 340.0, lines = rows.map { Line.fit($0.0, size: size, width: 1740, dotless: true) }
        let spots = zip(rows, lines).flatMap { r, l in l.dots.map { CGPoint(x: 960 + $0.x, y: r.1 + $0.y) } }
        let hero = spots.count > 3 ? spots[3] : mid                     // точка над i в слове light
        let back = soft(2.1, 4.0, t), zoom = lerp(5.5, 1, pow(back, 0.55)) * (1 + 0.018 * max(t - 4, 0)) * away(t), focus = lerp(hero, mid, back)
        func place(_ p: CGPoint) -> CGPoint { CGPoint(x: 960 + (p.x - focus.x) * zoom, y: 540 + (p.y - focus.y) * zoom) }
        let at = place(hero), s = 62 * lerp(0.6, 1.75, back) * zoom * born(t)
        let (rays, body) = spark(at, s, reach: 1500 * soft(1.9, 3.2, t) * away(t), glow: 0.75, t)
        func lit(_ p: CGPoint, _ i: Int) -> Double { let d = hypot(p.x - hero.x, p.y - hero.y); return soft(2.7 + d / 900, 3.3 + d / 900, t) }
        let others = spots.enumerated().filter { $0.offset != 3 }.map { i, p in star(i, place(p), 66 * zoom * lit(p, i), hues[(i * 2 + 2) % 7], t, z: 5) }
        let sky = (0..<150).map { i -> Slab in
            let near = dice(i, 93) > 0.86, p = CGPoint(x: -60 + 2040 * dice(i, 91), y: -40 + 1160 * dice(i, 92))
            return star(i + 9, place(p), (near ? 26 + 34 * dice(i, 94) : 5 + 17 * pow(dice(i, 94), 2)) * zoom * lit(p, i), hues[i % 7], t, alpha: near ? 1 : 0.8)
        }
        return [rays, pane(sky, halo: 0.55, unit: 360),
                pen(alpha: soft(1.95, 2.5, t)) { c in
                    let g = c.seen(focus, zoom)
                    for (r, l) in zip(rows, lines) {
                        var h = g; h.translateBy(x: 960, y: r.1)
                        h.fill(l.path, with: .radialGradient(Gradient(stops: [.init(color: .white, location: 0), .init(color: .white, location: 0.6), .init(color: .white.opacity(0), location: 1)]), center: CGPoint(x: hero.x - 960, y: hero.y - r.1), startRadius: 0, endRadius: 200 + 3200 * soft(2.0, 3.9, t)))
                    }
                },
                pane(others, halo: 0.7, unit: 420), body]
    }
    static func layers(_ kind: String, _ t: Double) -> [Layer] { kind == "a" ? wind(t) : kind == "b" ? dark(t) : dots(t) }
}
