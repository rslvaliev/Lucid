// Сцена 6 с другими цитатами Ницше: варианты Г и Д. Время своё: 0…4 секунды.
import SwiftUI
@testable import Engine

@MainActor enum Louder {
    /// Шнур: светящаяся стеклянная нить. `from`…`to` доля длины.
    static func cord(_ c: GraphicsContext, _ at: (Double) -> CGPoint, _ from: Double, _ to: Double, width: Double, _ a: Color, _ b: Color) {
        guard to > from else { return }
        var p = Path(); p.addLines((0...160).map { at(from + (to - from) * Double($0) / 160) })
        let end = CGPoint(x: W, y: 0), round = StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round)
        var g = c; g.addFilter(.shadow(color: a.opacity(0.8), radius: width * 1.1))
        g.stroke(p, with: .linearGradient(Gradient(colors: [a, b]), startPoint: .zero, endPoint: end), style: round)
        c.stroke(p.applying(CGAffineTransform(translationX: -width * 0.12, y: -width * 0.2)), with: .color(.white.opacity(0.55)), style: StrokeStyle(lineWidth: width * 0.22, lineCap: .round))
    }
    static func embers(_ at: CGPoint, _ count: Int, _ reach: Double, _ t: Double) -> [Slab] {
        (0..<count).map { i in
            let k = Double(i), a = k * 2.39996 + 0.3 * t, r = reach * pow(dice(i, 61), 1.4) + 60
            return Slab(shape: Shape2D.glint, tint: [.yellow, .orange, .red, .pearl, .magenta][i % 5], at: CGPoint(x: at.x + 1.3 * r * cos(a), y: at.y + r * sin(a)), size: 7 + 26 * pow(dice(i, 62), 3), ry: 0.8 * sin(k + 2 * t), rz: k + t, depth: 0.2, light: k)
        }
    }

    // Г. «I am no man, I am dynamite.»
    static let stick: Shape2D.Contours = [[(0.18, -0.88, -90.0), (0.18, 0.88, 0), (-0.18, 0.88, 90), (-0.18, -0.88, 180)].flatMap { c in
        (0...6).map { k -> CGPoint in let a = (c.2 + 15 * Double(k)) * .pi / 180; return CGPoint(x: c.0 + 0.12 * cos(a), y: c.1 + 0.12 * sin(a)) }
    }]
    static func dynamite(_ t: Double) -> [Layer] {
        let hot = Color(red: 1, green: 0.52, blue: 0.12), pink = Color(red: 0.95, green: 0.18, blue: 0.55)
        if t < 1.55 {
            func path(_ u: Double) -> CGPoint { CGPoint(x: 2020 - 2100 * u + 150 * sin(9.5 * u), y: 540 + 330 * sin(8.2 * u + 0.5) * (0.75 + 0.25 * u)) }
            let at = 0.10 + 0.30 * t, fire = path(at)
            return [Births.rays(fire, 1, t), pane(Births.things(0..<64, t, inner: 0.86, outer: 1.12, size: 58), halo: 0.4, unit: 400), pane(embers(fire, 110, 760, t), halo: 0.6, unit: 300),
                    pen { c in cord(c, path, at, 1, width: 30, pink, hot) },
                    pen { c in ink(c, "I am", 560, 320, 330, weight: .black); ink(c, "no man,", 960, 760, 330, weight: .black) },
                    pen { c in for (a, b) in [(0.50, 0.585), (0.74, 0.82), (0.93, 1.0)] { cord(c, path, a, b, width: 30, pink, hot) } },
                    pane([Births.star(fire, 150, t)], halo: 0.8, unit: 700)]
        }
        let word = Array("DYNAMITE")
        if t < 2.7 {
            let fire = CGPoint(x: 1290, y: 175)
            let spots = word.indices.map { i -> (CGPoint, Double) in let k = Double(i) - 3.5; return (CGPoint(x: 960 + k * 222, y: 700 + 12 * k * k * 0.5 + 10 * sin(2 * t + k)), 0.035 * k + 0.03 * sin(2.4 * t + k * 2)) }
            return [Births.rays(fire, 1, t), pane(embers(fire, 70, 620, t), halo: 0.6, unit: 300),
                    pen { c in for (p, r) in spots {
                        let top = CGPoint(x: p.x + 345 * sin(r), y: p.y - 345 * cos(r))
                        func path(_ u: Double) -> CGPoint { let v = 1 - u, m = CGPoint(x: top.x + 40 * sin(p.x), y: 250); return CGPoint(x: v * v * top.x + 2 * v * u * m.x + u * u * fire.x, y: v * v * top.y + 2 * v * u * m.y + u * u * fire.y) }
                        cord(c, path, 0, 1, width: 13, pink, hot)
                    } },
                    pane(spots.enumerated().map { i, s in Slab(shape: stick, tint: [.red, .magenta, .orange][i % 3], at: s.0, size: 340, rx: 0.10, ry: 0.22 * sin(1.4 * t + Double(i)), rz: s.1, depth: 0.42, light: 0.5 * t + Double(i), z: Double(i)) }, halo: 0.5, unit: 900),
                    pen { c in
                        ink(c, "I am", 500, 185, 290, weight: .black)
                        for (i, s) in spots.enumerated() { ink(c, String(word[i]), s.0.x + 20 * sin(1.4 * t + Double(i)), s.0.y, 190, rot: s.1 * 57.3, weight: .black) }
                    },
                    pane([Births.star(fire, 130, t)], halo: 0.8, unit: 700)]
        }
        let heart = CGPoint(x: 960, y: 690), u = t - 2.7
        func blast(_ range: Range<Int>, _ a: Double, _ b: Double, _ size: Double) -> [Slab] { Births.things(range, t, inner: a, outer: b, size: size, at: heart, wide: 1150, high: 800) }
        let letters = word.indices.map { i -> Slab in
            let k = Double(i) - 3.5, s = 122 + 6 * k * k
            return Slab(shape: letterShape(word[i], wide: 118), tint: Births.hues[(i * 3 + 6) % 7], at: CGPoint(x: 960 + k * (212 + 3 * abs(k)) , y: 300 + 22 * k * k + 20 * sin(3 * t + k * 2)), size: s,
                        rx: -0.30, ry: 0.16 * k, rz: 0.10 * k + 0.06 * sin(3 * t + k), depth: 0.45, light: 0.6 * t + k, z: 30 + k)
        }
        let shards = (0..<34).map { i -> Slab in
            let k = Double(i), a = k * 2.39996, r = 0.35 + 0.75 * dice(i, 66) + 0.2 * u
            return Slab(shape: stick, tint: [.red, .magenta, .orange][i % 3], at: CGPoint(x: heart.x + 1150 * r * cos(a), y: heart.y + 760 * r * sin(a)), size: 34 + 50 * dice(i, 67), rx: 0.8 * sin(k + t), ry: sin(k * 1.7 + t), rz: a + .pi / 2, depth: 0.5, light: k, z: r)
        }
        return [Births.rays(heart, 1.25, t), Births.rays(CGPoint(x: heart.x + 1, y: heart.y), 0.8, t + 3), pane(blast(0..<64, 0.28, 1.1, 50) + shards, halo: 0.5, unit: 500), pane(embers(heart, 130, 900, t), halo: 0.6, unit: 300),
                pane([Births.star(heart, 330, t)], halo: 0.9, unit: 900), pane(letters, halo: 0.55, unit: 900), pane(blast(70..<80, 0.95, 1.15, 100), halo: 0.4, unit: 400)]
    }

    // Д. «Without music, life would be a mistake.»
    static func music(_ t: Double) -> [Layer] {
        let violet = Color(red: 0.55, green: 0.32, blue: 1), sea = Color(red: 0.15, green: 0.75, blue: 1)
        func staff(_ c: GraphicsContext, _ wild: Double, middle: Double = 540, gap: Double = 92) {
            for j in 0..<5 { let k = Double(j) - 2
                cord(c, { u in let x = -60 + 2040 * u; return CGPoint(x: x, y: wave(x, wild) + middle - 540 + k * gap * (1 - 0.75 * wild * sin(x / 260 + k))) }, 0, 1, width: 11, violet, sea) }
        }
        func wave(_ x: Double, _ wild: Double) -> Double { 540 + (95 + 60 * wild) * sin(x / 330 + 2.2 * t) }
        func band(_ list: [(String, Double, Double, Double)]) -> [Slab] {
            list.enumerated().flatMap { i, s in put(s.0, s.1, wave(s.1, 0) + s.2, s.3, turn: i, rx: 0.2 * sin(Double(i) + t), ry: 0.5 * sin(Double(i) * 1.7 + 1.5 * t), rz: 0.25 * sin(Double(i) * 2.1 + 2 * t), z: Double(i)) }
        }
        if t < 1.55 {
            let up = [-1, 1, 0, -2, 1, -1, 0.5, 0, 1, -1, 1.5, 0, -1, 1]
            return [Births.rays(mid, 0.7, t), pen { c in staff(c, 0) },
                    pane(band([("note", 120, -330, 105), ("guitar", 400, 330, 130), ("drum", 730, -350, 105), ("bell", 1010, 340, 95), ("mic", 1290, -330, 115), ("headphones", 1560, 330, 120), ("piano", 1800, -300, 110), ("record", 80, 300, 105), ("note", 1000, -330, 80), ("note", 1840, 260, 90)]), halo: 0.45, unit: 500),
                    pen { c in
                        for (line, y, size) in [("Without", -150.0, 262.0), ("music,", 150, 300)] {
                            var x = 960 - measure(line, size) / 2
                            for (n, ch) in line.enumerated() { let w = measure(String(ch), size), at = x + w / 2; ink(c, String(ch), at, wave(at, 0) + y + 24 * up[n + (y > 0 ? 7 : 0)], size, rot: 14 * cos(at / 330 + 2.2 * t), weight: .black); x += w }
                        }
                    },
                    pane(band([("note", 300, 60, 92), ("note", 1640, 40, 100), ("note", 1180, 0, 66)]), halo: 0.5, unit: 400)]
        }
        if t < 2.7 {
            let spin = 1.1 * (t - 1.5), r = 392.0, line = "life would be", total = measure(line, 158)
            return [Births.rays(mid, 0.9, t), pen { c in staff(c, 0.2) },
                    pane((0..<26).flatMap { i -> [Slab] in let k = Double(i), a = k * 2.39996 + 0.4 * t, q = 0.72 + 0.4 * dice(i, 44); return put(["note", "bell", "note", "guitar", "drum", "mic", "note", "headphones", "piano"][i % 9], 960 + 1000 * q * cos(a), 540 + 620 * q * sin(a), 46 + 44 * dice(i, 45), turn: i, ry: 0.6 * sin(k + t), rz: 0.3 * sin(k * 2 + t), z: k) }, halo: 0.45, unit: 400),
                    pane([Slab(shape: Shape2D.ring(0.10), tint: .violet, at: mid, size: 520, rx: 0.16, ry: 0.12 * sin(t), depth: 0.07, light: 1.4 * t, z: 0),
                          Slab(shape: Shape2D.ring(0.25), tint: .magenta, at: mid, size: 215, rx: 0.16, ry: 0.12 * sin(t), depth: 0.10, light: t, z: 1)], halo: 0.5, unit: 1000),
                    pen { c in
                        for k in 0..<9 { let q = 250 + Double(k) * 31; c.stroke(Path(ellipseIn: CGRect(x: 960 - q, y: 540 - 0.985 * q, width: 2 * q, height: 1.97 * q)), with: .color(.white.opacity(0.10)), lineWidth: 2.5) }
                        var x = -total / 2
                        for ch in line { let w = measure(String(ch), 158), a = -.pi / 2 + spin - 0.6 + (x + w / 2) / r * 1.02; if ch != " " { ink(c, String(ch), 960 + r * cos(a), 540 + r * sin(a), 158, rot: (a + .pi / 2) * 57.3, weight: .black) }; x += w }
                    },
                    pane([Births.star(mid, 118, t)], halo: 0.8, unit: 700)]
        }
        var word = Births.row("MISTAKE", x: 930, y: 650, width: 1600, wide: 88, t: t, mess: 0.7, from: 0)
        word.slabs[2].rz += .pi * 0.93; word.slabs[2].at.y -= 60; word.slabs[4].rz += .pi; word.slabs[5].rz -= 0.42; word.slabs[5].at.y += 50
        let dot = CGPoint(x: 1812, y: 850)
        return [Births.rays(dot, 0.9, t), pen { c in staff(c, 1, middle: 600, gap: 110) },
                pane((0..<34).flatMap { i -> [Slab] in let k = Double(i), a = k * 2.39996 + 0.5 * t, q = 0.62 + 0.52 * dice(i, 47); return put(["note", "note", "record", "guitar", "note", "mic", "bell"][i % 7], 960 + 1000 * q * cos(a), 540 + 600 * q * sin(a), 44 + 46 * dice(i, 48), turn: i, rx: 0.4 * sin(k), ry: 0.7 * sin(k * 1.3 + t), rz: 1.4 * sin(k * 2 + t), z: k) }.filter { hypot($0.at.x - dot.x, $0.at.y - dot.y) > 230 && hypot($0.at.x - 300, $0.at.y - 235) > 210 }, halo: 0.45, unit: 400),
                pen { c in ink(c, "a", 300, 235, 330, rot: -9, weight: .black) },
                pane(word.slabs, halo: 0.55, unit: 900), pane([Births.star(dot, 105, t)], halo: 0.8, unit: 700)]
    }
}
