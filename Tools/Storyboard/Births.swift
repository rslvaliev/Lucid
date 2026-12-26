// Сцена 6, ещё два варианта той же цитаты Ницше. Время своё: 0…4 секунды.
import SwiftUI
import CoreText
@testable import Engine

/// Буква как стеклянная пластина. Размер 1 это половина высоты заглавной.
@MainActor func letterShape(_ ch: Character, wide: Double = 132) -> Shape2D.Contours {
    let g = glyph(Array(String(ch).utf16)[0], 200, wide: wide, weight: 900), k = 1 / 70.5
    var out: Shape2D.Contours = [], cur: [CGPoint] = []
    g.path.cgPath.normalized(using: .winding).flattened(threshold: 0.35).applyWithBlock { e in
        switch e.pointee.type {
        case .moveToPoint: if cur.count > 2 { out.append(cur) }; cur = [e.pointee.points[0]]
        case .addLineToPoint: let p = e.pointee.points[0]; if let l = cur.last, hypot(l.x - p.x, l.y - p.y) > 0.4 { cur.append(p) }
        default: break
        }
    }
    if cur.count > 2 { out.append(cur) }
    return out.map { c in
        var c = c; if let a = c.first, let b = c.last, hypot(a.x - b.x, a.y - b.y) < 0.5 { c.removeLast() }
        return c.map { CGPoint(x: ($0.x - g.step / 2) * k, y: $0.y * k) }
    }
}

@MainActor enum Births {
    static func star(_ at: CGPoint, _ size: Double, _ t: Double) -> Slab {
        Slab(shape: Shape2D.star, tint: .yellow, at: at, size: size, rx: 0.25 * sin(1.9 * t), ry: 0.5 * sin(2.6 * t), rz: 1.2 * t, depth: 0.3, light: 0.4 + 0.5 * t, z: 90)
    }
    static func rays(_ at: CGPoint, _ power: Double, _ t: Double) -> Layer {
        pane([], rays: Rays(from: at, length: 1600, count: 14, tints: [.yellow, .magenta, .violet], t: 3 + 0.8 * t, strength: 0.8 * power))
    }
    static let hues: [Tint] = [.magenta, .cyan, .yellow, .violet, .orange, .blue, .red]
    /// Предметы по кругу: `inner`…`outer` в долях кадра, `count` штук.
    static func things(_ range: Range<Int>, _ t: Double, inner: Double, outer: Double, size: Double, at: CGPoint = mid, wide: Double = 1010, high: Double = 590) -> [Slab] {
        range.flatMap { i -> [Slab] in
            let k = Double(i), r = inner + (outer - inner) * ((k - Double(range.lowerBound) + 0.5) / Double(range.count)).squareRoot(), a = k * 2.39996 + (0.7 - 0.25 * r) * t
            return put(Chaos.kit[(i * 89 + 7) % Chaos.kit.count], at.x + wide * r * cos(a), at.y + high * r * sin(a), size * (0.7 + 0.6 * dice(i, 32)), turn: i,
                       rx: 0.5 * sin(k + t), ry: 0.8 * sin(k * 1.7 + 1.3 * t), rz: 0.6 * sin(k * 2.1 + 0.8 * t), z: r)
        }
    }
    /// Ряд стеклянных букв. `gap` просвет, `lift` танец: сдвиг и наклон каждой буквы.
    static func row(_ text: String, x: Double, y: Double, width: Double, wide: Double, t: Double, mess: Double, from: Int = 0) -> (slabs: [Slab], spots: [CGPoint]) {
        let bare = text.map { glyph(Array(String($0).utf16)[0], 200, wide: wide, weight: 900).step / 70.5 * 1.03 }, size = width / bare.reduce(0, +), steps = bare.map { $0 * size }
        var at = x - steps.reduce(0, +) / 2, out: [Slab] = [], spots: [CGPoint] = []
        for (n, ch) in text.enumerated() {
            let k = Double(n + from), p = CGPoint(x: at + steps[n] / 2, y: y + mess * size * 0.20 * sin(3.2 * t + k * 1.9)); spots.append(p); at += steps[n]
            if ch == " " || ch == "*" { continue }
            out.append(Slab(shape: letterShape(ch, wide: wide), tint: hues[(n + from) % 7], at: p, size: size, rx: mess * 0.32 * sin(2.3 * t + k * 2.1), ry: mess * 0.5 * sin(1.9 * t + k * 1.3), rz: mess * 0.17 * sin(2.7 * t + k * 2.7), depth: 0.30, light: 0.6 * t + k * 0.7, z: 20 + k))
        }
        return (out, spots)
    }

    // Б. Звезда сидит внутри буквы O слова CHAOS, камера ныряет в неё, потом звезда сама встаёт в слово STAR.
    static func letters(_ t: Double) -> [Layer] {
        if t < 1.55 {
            let chaos = row("CHAOS", x: 960, y: 548, width: 1640, wide: 100, t: t, mess: 1), o = chaos.spots[3], v = Chaos.camera(t) * (1 + 0.02 * t)
            return [rays(CGPoint(x: 960 + (o.x - 960) * v, y: 540 + (o.y - 540) * v), 0.75, t),
                    pane(seen(things(0..<74, t, inner: 0.40, outer: 1.12, size: 54), mid, v), halo: 0.35, unit: 400),
                    pen { c in let g = c.seen(mid, v); ink(g, "One must have", 960, 165, 142, weight: .black); ink(g, "within", 960, 925, 170, weight: .black) },
                    pane(seen(chaos.slabs + [star(o, 84, t)], mid, v), halo: 0.5, unit: 900),
                    pane(seen(things(80..<94, t, inner: 0.95, outer: 1.12, size: 78), mid, v), halo: 0.4, unit: 400)]
        }
        if t < 2.6 {
            let ring = Slab(shape: letterShape("O"), tint: .violet, at: mid, size: 760 * (1 + 0.5 * (t - 2)), rx: 0.18, ry: -0.34, rz: 0.12, depth: 0.34, light: 0.6 * t, z: 1)
            return [rays(mid, 1, t), pane(things(100..<170, t, inner: 0.25, outer: 0.62, size: 30, wide: 900, high: 620), halo: 0.4, unit: 300, alpha: 0.9),
                    pane([ring], halo: 0.6, unit: 1100),
                    pen { c in ink(c, "to give", 610, 420, 128, weight: .black); ink(c, "birth to a", 1230, 680, 128, weight: .black) },
                    pane([star(mid, 170, t)], halo: 0.7, unit: 700),
                    pane(things(170..<184, t, inner: 0.95, outer: 1.1, size: 92), halo: 0.4, unit: 400)]
        }
        let up = row("DANCING", x: 960, y: 275, width: 1600, wide: 88, t: t, mess: 0.8, from: 2), low = row("ST*R", x: 960, y: 765, width: 1500, wide: 122, t: t, mess: 0.8, from: 1)
        return [rays(low.spots[2], 0.9, t), pane(things(190..<236, t, inner: 0.98, outer: 1.12, size: 44), halo: 0.4, unit: 400),
                pane(up.slabs + low.slabs, halo: 0.5, unit: 900), pane([star(low.spots[2], 235, t)], halo: 0.7, unit: 900)]
    }

    // В. Голова, внутри которой крутится хаос. Из макушки вылетает звезда.
    static let profile: [CGPoint] = {
        let p: [(Double, Double)] = [(-0.50, 1.25), (-0.42, 0.86), (-0.46, 0.55), (-0.68, 0.25), (-0.80, -0.12), (-0.74, -0.50), (-0.48, -0.82), (-0.06, -0.96), (0.34, -0.86), (0.58, -0.58), (0.64, -0.30), (0.60, -0.12), (0.70, 0.06), (0.83, 0.21), (0.66, 0.29), (0.71, 0.39), (0.63, 0.44), (0.68, 0.52), (0.59, 0.59), (0.63, 0.73), (0.48, 0.84), (0.20, 0.80), (0.12, 0.98), (0.20, 1.25)]
        var out: [CGPoint] = []
        for i in p.indices {
            func q(_ k: Int) -> CGPoint { let v = p[(i + k + p.count) % p.count]; return CGPoint(x: v.0, y: v.1) }
            let a = q(-1), b = q(0), c = q(1), d = q(2)
            for s in 0..<8 {
                let u = Double(s) / 8, u2 = u * u, u3 = u2 * u
                func f(_ a: Double, _ b: Double, _ c: Double, _ d: Double) -> Double { 0.5 * (2 * b + (c - a) * u + (2 * a - 5 * b + 4 * c - d) * u2 + (3 * b - a - 3 * c + d) * u3) }
                out.append(CGPoint(x: f(a.x, b.x, c.x, d.x), y: f(a.y, b.y, c.y, d.y)))
            }
        }
        return out
    }()
    static let rim: Shape2D.Contours = {
        let n = profile.count, inner = profile.indices.map { i -> CGPoint in
            let a = profile[(i + n - 2) % n], b = profile[(i + 2) % n], l = max(hypot(b.x - a.x, b.y - a.y), 1e-6)
            return CGPoint(x: profile[i].x - (b.y - a.y) / l * 0.045, y: profile[i].y + (b.x - a.x) / l * 0.045)
        }
        return [profile, inner]
    }()
    static func head(_ at: CGPoint, _ size: Double, _ t: Double) -> [Layer] {
        var path = Path(); path.addLines(profile.map { CGPoint(x: at.x + $0.x * size, y: at.y + $0.y * size) }); path.closeSubpath()
        return [pen { c in c.fill(path, with: .radialGradient(Gradient(colors: [Color(red: 0.30, green: 0.13, blue: 0.62), Color(red: 0.07, green: 0.03, blue: 0.18)]), center: CGPoint(x: at.x - 0.05 * size, y: at.y - 0.3 * size), startRadius: 0, endRadius: 1.1 * size)) },
                pane([Slab(shape: rim, tint: .violet, at: at, size: size, ry: 0.10 * sin(t), depth: 0.10, light: 0.5 * t, z: 1)], halo: 0.5, unit: 900)]
    }
    static func mind(_ t: Double) -> [Layer] {
        if t < 1.55 {
            let at = CGPoint(x: 960, y: 560), s = 520.0, core = CGPoint(x: at.x - 0.08 * s, y: at.y - 0.28 * s)
            return [rays(core, 0.8, t)] + head(at, s, t) + [
                pane(things(0..<76, 1.6 * t, inner: 0.12, outer: 1, size: 35, at: core, wide: 0.56 * s, high: 0.53 * s).filter { abs($0.at.y - core.y) > 84 }, halo: 0.4, unit: 300),
                pen { c in
                    ink(c, "One", 290, 270, 136, weight: .black); ink(c, "must", 290, 425, 136, weight: .black); ink(c, "have", 290, 580, 136, weight: .black); ink(c, "within", 1640, 425, 136, weight: .black)
                    for (n, ch) in "CHAOS".enumerated() { let k = Double(n); ink(c, String(ch), core.x + (k - 2) * 111, core.y + 20 * sin(3.4 * t + k * 1.9), 134, rot: 9 * sin(3 * t + k * 2.3), weight: .black) }
                },
                pane(things(76..<88, 1.6 * t, inner: 0.9, outer: 1.02, size: 46, at: core, wide: 0.54 * s, high: 0.5 * s).filter { abs($0.at.y - core.y) > 95 }, halo: 0.4, unit: 300)]
        }
        func burst(_ from: CGPoint, _ count: Int, _ size: Double, _ reach: Double, skip: Int) -> [Slab] {
            (0..<count).flatMap { i -> [Slab] in
                let k = Double(i), a = -.pi / 2 + (dice(i, Double(55 + skip)) - 0.5) * 2.7, r = reach * (0.16 + 0.95 * dice(i, Double(56 + skip)))
                return put(Chaos.kit[(i * 61 + skip) % Chaos.kit.count], from.x + 1.25 * r * cos(a), from.y + r * sin(a) + 0.25 * r * pow(cos(a), 2), size * (0.5 + 0.8 * r / reach), turn: i, rx: 0.5 * sin(k + t), ry: 0.8 * sin(k * 1.7 + t), rz: 0.7 * sin(k * 2.1 + t), z: r)
            }
        }
        if t < 2.6 {
            let at = CGPoint(x: 960, y: 950), top = CGPoint(x: 940, y: 480)
            return [rays(CGPoint(x: 940, y: 330), 1, t), pane(burst(top, 78, 46, 820, skip: 3), halo: 0.4, unit: 400)] + head(at, 520, t) + [
                pane(things(300..<340, 1.6 * t, inner: 0.1, outer: 1, size: 36, at: CGPoint(x: 920, y: 800), wide: 285, high: 250), halo: 0.4, unit: 300),
                pen { c in ink(c, "to give", 330, 560, 150, weight: .black); ink(c, "birth to a", 1520, 560, 126, weight: .black) },
                pane([star(CGPoint(x: 940, y: 320), 215, t)], halo: 0.7, unit: 800)]
        }
        let at = CGPoint(x: 960, y: 1330), top = CGPoint(x: 940, y: 860), hero = CGPoint(x: 560, y: 600)
        func path(_ u: Double) -> CGPoint {      // лента от макушки к звезде
            let a = top, b = CGPoint(x: 1120, y: 640), c = CGPoint(x: 940, y: 400), v = 1 - u
            return CGPoint(x: v * v * v * a.x + 3 * v * v * u * b.x + 3 * v * u * u * c.x + u * u * u * hero.x, y: v * v * v * a.y + 3 * v * v * u * b.y + 3 * v * u * u * c.y + u * u * u * hero.y)
        }
        let tail = (0..<26).map { i -> Slab in
            let u = Double(i) / 26; var s = star(path(u), 40 + 150 * u, t - 0.03 * Double(26 - i)); s.tint = [.blue, .cyan, .violet, .magenta, .red, .orange][min(i * 6 / 26, 5)]; s.alpha = 0.15 + 0.6 * u; s.z = Double(i); return s
        }
        return [rays(hero, 1, t), pane(burst(top, 70, 48, 1050, skip: 9), halo: 0.4, unit: 400)] + head(at, 520, t) + [
            pen { c in ink(c, "a dancing", 960, 215, 262, weight: .black); ink(c, "star.", 1420, 610, 300, weight: .black) },
            pane(tail, halo: 0.5, unit: 500), pane([star(hero, 260, t)], halo: 0.7, unit: 900)]
    }
}
