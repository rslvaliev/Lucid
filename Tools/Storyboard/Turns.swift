// Сцена 9 с другими фигурами: варианты Г (ключ) и Д (бриллиант). Время своё: 0…3 секунды.
import SwiftUI
@testable import Engine

@MainActor enum Turns {
    static func box(_ w: Double, _ h: Double, _ r: Double = 0.12) -> Shape2D.Contours {
        [[(w - r, -h + r, -90.0), (w - r, h - r, 0), (-w + r, h - r, 90), (-w + r, -h + r, 180)].flatMap { c in
            (0...8).map { k -> CGPoint in let a = (c.2 + 11.25 * Double(k)) * .pi / 180; return CGPoint(x: c.0 + r * cos(a), y: c.1 + r * sin(a)) } }]
    }
    static func circle(_ r: Double, _ x: Double = 0, _ y: Double = 0) -> [CGPoint] { (0..<60).map { let a = Double($0) / 60 * 2 * .pi; return CGPoint(x: x + r * cos(a), y: y + r * sin(a)) } }

    // Г. Ключ. Его кольцо это буква O из слова ONE, буквы TAP это бородка ключа.
    static func key(_ t: Double) -> [Layer] {
        if t < 1 {
            let sway = 10 * sin(2 * t), y = 395 + sway
            let parts = [Slab(shape: [circle(1), circle(0.56)], tint: .yellow, at: CGPoint(x: 395, y: y), size: 300, rx: 0.12, ry: -0.18, depth: 0.22, light: 0.6 * t, z: 1),
                         Slab(shape: box(8.6, 0.9, 0.4), tint: .yellow, at: CGPoint(x: 1240, y: y), size: 66, rx: 0.12, depth: 1.0, light: 0.6 * t + 1, z: 2)]
            let teeth = [("T", 930.0), ("A", 1282), ("P", 1640)].enumerated().map { i, l in
                Grips.glass(Character(l.0), CGPoint(x: l.1, y: y + 238), 186, .yellow, rx: 0.12, ry: 0.10 * sin(t + Double(i)), wide: 122, light: 0.6 * t + Double(i), z: 3) }
            return [Births.rays(CGPoint(x: 395, y: y), 1, t), pane(Births.things(0..<84, t, inner: 0.66, outer: 1.12, size: 56), halo: 0.4, unit: 400),
                    pane(teeth, halo: 0.5, unit: 900), pane(parts, halo: 0.5, unit: 900), pane(cursor(560, 560, 165, press: 0.7), halo: 0.4, unit: 400)]
        }
        let hole = CGPoint(x: 960, y: 650)
        func lock(_ open: Double, _ glow: Double) -> [Slab] {
            let arch: [CGPoint] = (0...40).map { k in let a = Double.pi * (1 + Double(k) / 40); return CGPoint(x: cos(a), y: sin(a)) } + [CGPoint(x: 1, y: 1.1), CGPoint(x: 0.66, y: 1.1)] + (0...40).map { k in let a = Double.pi * (2 - Double(k) / 40); return CGPoint(x: 0.66 * cos(a), y: 0.66 * sin(a)) } + [CGPoint(x: -0.66, y: 1.1), CGPoint(x: -1, y: 1.1)]
            return [Slab(shape: [arch], tint: .cyan, at: CGPoint(x: 960 + 90 * open, y: 300 - 50 * open), size: 275, rz: 0.30 * open, depth: 0.24, light: 0.5 * t, z: 0),
                    Slab(shape: box(1.75, 1, 0.22), tint: .violet, at: CGPoint(x: 960, y: 735), size: 455, rx: 0.06, ry: 0.06 * sin(t), depth: 0.18, light: 0.4 * t, z: 1)]
        }
        let slot: Shape2D.Contours = [circle(0.52, 0, -0.35), [CGPoint(x: -0.20, y: 0.05), CGPoint(x: 0.20, y: 0.05), CGPoint(x: 0.42, y: 0.95), CGPoint(x: -0.42, y: 0.95)]]
        func keyhole(_ size: Double) -> [Layer] {
            [pane([Slab(shape: [circle(1), circle(0.80)], tint: .yellow, at: hole, size: size, depth: 0.2, light: 0.5 * t, z: 1)], halo: 0.6, unit: 700),
             pen { c in
                 var p = Path(); for s in slot { p.addLines(s.map { CGPoint(x: hole.x + 0.72 * size * $0.x, y: hole.y + 0.72 * size * $0.y) }); p.closeSubpath() }
                 var g = c; g.addFilter(.shadow(color: Color(red: 1, green: 0.8, blue: 0.3), radius: 34)); g.fill(p, with: .linearGradient(Gradient(colors: [.white, Color(red: 1, green: 0.82, blue: 0.3)]), startPoint: CGPoint(x: 0, y: hole.y - size), endPoint: CGPoint(x: 0, y: hole.y + size))) }]
        }
        if t < 2 {
            let list: [(Character, Double, Double, Double)] = [("C", 300, 150, -0.3), ("L", 580, 158, -0.15), ("S", 1318, 158, 0.12), ("E", 1540, 150, 0.22), ("R", 1735, 140, 0.32)]
            return [Births.rays(hole, 1, t), pane(Births.things(100..<166, t, inner: 0.82, outer: 1.15, size: 72), halo: 0.4, unit: 400), pane(lock(0, 0), halo: 0.5, unit: 1000)] + keyhole(215) + [
                    pane(list.enumerated().map { i, l in Grips.glass(l.0, CGPoint(x: l.1, y: hole.y + 14 * sin(2.2 * t + Double(i))), l.2, .yellow, ry: l.3, wide: 112, light: 0.5 * t + Double(i), z: 9) }, halo: 0.45, unit: 800),
                    pane(put("key", 1010, 985, 270, rx: -0.6, ry: 0.4, rz: 0.22 + .pi, z: 20), halo: 0.6, unit: 900)]
        }
        let turn = 0.9 + 1.3 * (t - 2.5), line = Array("TURN IT")
        let ring = line.enumerated().compactMap { i, ch -> Slab? in
            guard ch != " " else { return nil }
            let a = -.pi / 2 + (Double(i) - 3) * 0.43 + 0.12; return Grips.glass(ch, CGPoint(x: hole.x + 480 * cos(a) * 1.15, y: hole.y + 380 * sin(a) + 60), 104, .yellow, rz: a + .pi / 2, wide: 122, light: 0.5 * t + a, z: 30) }
        return [Births.rays(hole, 1.3, t), Births.rays(CGPoint(x: hole.x + 1, y: hole.y), 0.9, t + 2), pane(Births.things(200..<270, t, inner: 0.66, outer: 1.15, size: 66), halo: 0.4, unit: 400),
                pane(lock(1, 1), halo: 0.5, unit: 1000)] + keyhole(235) + [
                pane([Slab(shape: [circle(1), circle(0.52)], tint: .orange, at: CGPoint(x: hole.x + 205 * cos(turn), y: hole.y + 205 * sin(turn)), size: 158, rx: 0.3 * sin(turn), ry: 0.3, rz: turn, depth: 0.3, light: t, z: 5),
                      Slab(shape: box(1, 0.3, 0.12), tint: .orange, at: CGPoint(x: hole.x + 20 * cos(turn), y: hole.y + 20 * sin(turn)), size: 85, ry: 0.3, rz: turn, depth: 0.5, light: t, z: 4)], halo: 0.6, unit: 700),
                pane(ring, halo: 0.45, unit: 800), pane(cursor(hole.x + 330 * cos(turn), hole.y + 300 * sin(turn), 150, press: 1), halo: 0.4, unit: 400)]
    }

    // Д. Бриллиант. Свет входит белым, выходит радугой, и слова преломляются вместе с ним.
    static let spectrum: [Color] = [Color(red: 1, green: 0.22, blue: 0.30), Color(red: 1, green: 0.55, blue: 0.10), Color(red: 1, green: 0.88, blue: 0.20), Color(red: 0.25, green: 0.95, blue: 0.45), Color(red: 0.15, green: 0.80, blue: 1), Color(red: 0.35, green: 0.42, blue: 1), Color(red: 0.80, green: 0.30, blue: 1)]
    static func beam(_ c: GraphicsContext, _ from: CGPoint, _ angle: Double, _ spread: Double, _ color: Color, _ power: Double, start: Double = 0) {
        var p = Path(); let l = 2300.0
        p.move(to: CGPoint(x: from.x + start * cos(angle - spread), y: from.y + start * sin(angle - spread)))
        p.addLine(to: CGPoint(x: from.x + l * cos(angle - spread), y: from.y + l * sin(angle - spread))); p.addLine(to: CGPoint(x: from.x + l * cos(angle + spread), y: from.y + l * sin(angle + spread)))
        p.addLine(to: CGPoint(x: from.x + start * cos(angle + spread), y: from.y + start * sin(angle + spread))); p.closeSubpath()
        var g = c; g.blendMode = .plusLighter; g.addFilter(.blur(radius: 7))
        g.fill(p, with: .radialGradient(Gradient(colors: [color.opacity(power), color.opacity(power * 0.55), color.opacity(0.08)]), center: from, startRadius: 0, endRadius: 1250))
    }
    static func gem(_ at: CGPoint, _ size: Double, _ t: Double, ry: Double, rz: Double = 0) -> [Slab] { put("diamond", at.x, at.y, size, rx: 0.12, ry: ry, rz: rz, z: 5) }
    static func outline(_ gem: [Slab]) -> Path {
        var p = Path(); for s in gem { for r in s.shape { p.addLines(r.map { q in
            let x = q.x * cos(s.rz) - q.y * sin(s.rz), y = q.x * sin(s.rz) + q.y * cos(s.rz); return CGPoint(x: s.at.x + s.size * x * cos(s.ry), y: s.at.y + s.size * y * cos(s.rx)) }); p.closeSubpath() } }
        return p
    }
    static func diamond(_ t: Double) -> [Layer] {
        if t < 1 {
            let at = CGPoint(x: 1120, y: 520), g = gem(at, 300, t, ry: 0.4 + 0.2 * t)
            return [pen { c in
                        beam(c, CGPoint(x: at.x, y: at.y), .pi + 0.10, 0.020, .white, 0.95)
                        for i in 0..<7 { beam(c, at, -0.42 + 0.14 * Double(i), 0.068, spectrum[i], 0.85, start: 120) }
                    },
                    pane(Births.things(0..<70, t, inner: 0.80, outer: 1.12, size: 54), halo: 0.4, unit: 400),
                    pen { c in ink(c, "Tap", 470, 520, 400, weight: .black) },
                    pane(g, halo: 0.7, unit: 1000), pane(cursor(1160, 590, 165, press: 0.7), halo: 0.4, unit: 400)]
        }
        if t < 2 {
            let g = gem(CGPoint(x: 960, y: 560), 640, t, ry: 0.18 + 0.2 * (t - 1.5)), cut = outline(g)
            return [pen { c in for i in 0..<7 { beam(c, mid, -0.30 + 0.10 * Double(i), 0.05, spectrum[i], 0.6); beam(c, mid, .pi - 0.30 + 0.10 * Double(i), 0.05, spectrum[6 - i], 0.6) } },
                    pane(Births.things(100..<150, t, inner: 0.88, outer: 1.14, size: 74), halo: 0.4, unit: 400),
                    pen { c in ink(c, "Closer", 960, 500, 470, weight: .black) },
                    pane(g, halo: 0.6, unit: 1200),
                    pen { c in      // внутри камня слово дробится по граням и расходится по цветам
                        for (i, s) in g.enumerated() {
                            var one = c; one.clip(to: outline([s])); one.opacity = 0.9
                            let dx = 34 * sin(Double(i) * 2.4), dy = 46 * cos(Double(i) * 1.7), k = 1.06 + 0.05 * sin(Double(i))
                            for (n, col) in [spectrum[0], spectrum[3], spectrum[5]].enumerated() {
                                var h = one; h.blendMode = .plusLighter; h.translateBy(x: 960 + dx + 20 * (Double(n) - 1), y: 500 + dy + 6 * (Double(n) - 1)); h.scaleBy(x: k, y: k)
                                h.fill(Path(Storyline.word("Closer", 470)), with: .color(col))
                            }
                        }
                        _ = cut
                    }]
        }
        let at = mid, spin = 0.16 + 0.5 * (t - 2.5), g = gem(at, 330, t, ry: 0.75, rz: 0.10)
        return [pen { c in for i in 0..<14 { beam(c, at, spin + Double(i) * .pi / 7, 0.17, spectrum[i % 7], 0.80, start: 60) } },
                pen { c in for i in 0..<14 {
                    let a = spin + Double(i) * .pi / 7, flip = cos(a) < 0; var h = c; h.translateBy(x: at.x, y: at.y); h.rotate(by: .radians(a)); h.translateBy(x: 655, y: 0); if flip { h.rotate(by: .radians(.pi)) }
                    h.fill(Path(Storyline.word("Turn it", 138)), with: .color(.white))
                } },
                pane(Births.things(220..<250, t, inner: 1.0, outer: 1.12, size: 60), halo: 0.4, unit: 400),
                pane(g, halo: 0.8, unit: 1000), pane(cursor(1130, 640, 160, press: 1), halo: 0.4, unit: 400)]
    }
}
@MainActor enum Storyline { static func word(_ s: String, _ size: Double) -> CGPath { outline(s, size, weight: .black).cgPath } }
