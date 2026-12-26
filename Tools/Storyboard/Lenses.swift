// Сцена 9, третий заход: Е (линза), Ж (туннель), З (фазы). Белый текст, порядок вместо россыпи. Время своё: 0…3 секунды.
import SwiftUI
@testable import Engine

@MainActor enum Lenses {
    // Е. Ровная сетка фигур спит в фиолетовом. Рядом с курсором всё просыпается, растёт и закручивается, буквы тоже.
    static func grid(_ rows: [Int: String], focus q: CGPoint, power: Double, twist: Double, reach: Double, _ t: Double, hero: Double) -> [Layer] {
        let step = 148.0; var back: [Slab] = [], near: [Slab] = [], text: [(Character, CGPoint, Double, Double)] = []
        for r in -4...4 { for k in -8...8 {
            let half = (rows[r]?.count ?? 1) % 2 == 0 ? step / 2 : 0, p = CGPoint(x: 960 + Double(k) * step + half, y: 540 + Double(r) * step), dx = p.x - q.x, dy = p.y - q.y, d = hypot(dx, dy)
            let g = exp(-pow(d / reach, 2)), out = 1 + power * 0.62 * exp(-pow(d / (reach * 1.5), 2)), a = atan2(dy, dx) + twist * g
            let at = CGPoint(x: q.x + d * out * cos(a), y: q.y + d * out * sin(a)), size = 38 * (1 + power * 1.25 * g), id = Double((r + 4) * 17 + k + 8)
            if let line = rows[r] {
                let c = Array(line), i = k + c.count / 2
                if i >= 0, i < c.count { if c[i] != " ", c[i] != "*" { text.append((c[i], at, 118 * (1 + power * 1.05 * g), twist * g)) }; if c[i] != " " { continue } }
            }
            if d < 1 { continue }
            let wake = min(g * 2.2, 1), name = Chaos.kit[(Int(id) * 89 + 7) % Chaos.kit.count]
            if wake < 0.98 { back += put(name, at.x, at.y, size, turn: Int(id), ry: 0.3 * sin(id + t), rz: twist * g, alpha: 0.42 * (1 - wake) + 0.02, paint: .violet) }
            if wake > 0.04 { near += put(name, at.x, at.y, size, turn: Int(id), rx: 0.2 * g, ry: 0.3 * sin(id + t) + 1.2 * twist * g, rz: twist * g, z: g, alpha: wake) }
        } }
        return [Births.rays(q, 0.55 * power, t), pane(back, halo: 0.15, unit: 300), pane(near, halo: 0.5, unit: 500),
                pen { c in for l in text { ink(c, String(l.0), l.1.x, l.1.y, l.2, rot: l.3 * 57.3, weight: .black) } },
                pane(hero > 0 ? Grips.planet(q, hero, t, yaw: -0.5 * twist) : [], halo: 0.6, unit: 900)]
    }
    static func lens(_ t: Double) -> [Layer] {
        if t < 1 { return grid([0: "TAP*ANY"], focus: mid, power: 1.0, twist: 0, reach: 340, t, hero: 480) + [pane(cursor(1010, 610, 130, press: 0.7), halo: 0.4, unit: 400)] }
        if t < 2 { return grid([-1: "COME", 1: "CLOSER"], focus: mid, power: 1.65, twist: 0, reach: 400, t, hero: 860) + [pane(cursor(1010, 610, 140, press: 0.7), halo: 0.4, unit: 400)] }
        return grid([-1: "TURN", 1: "IT"], focus: mid, power: 1.65, twist: 0.55, reach: 430, t, hero: 860) + [pane(cursor(1170, 700, 140, press: 1), halo: 0.4, unit: 400)]
    }

    // Ж. Туннель из одного и того же сердца: оно вложено само в себя, слова летят навстречу вместе с ним.
    static let frame: Shape2D.Contours = { let h = Shape2D.heart[0]; return [h, h.map { CGPoint(x: $0.x * 0.88, y: $0.y * 0.88 - 0.004) }] }()
    static func tunnel(_ t: Double) -> [Layer] {
        let word = t < 1 ? "Tap" : t < 2 ? "Closer" : "Turn it", twist = t < 2 ? 0.0 : 0.15, first = t < 1 ? 3 : 0, ratio = 1.42, c0 = CGPoint(x: 960, y: 530)
        let hues: [Tint] = [.yellow, .orange, .red, .magenta, .violet, .blue, .cyan]
        func size(_ d: Double) -> Double { 62 * pow(ratio, d) }
        let shift = (t - floor(t)) * 0.8
        let rings = (first..<13).map { i -> Slab in let d = Double(i) + shift
            return Slab(shape: frame, tint: hues[i % 7], at: c0, size: size(d), rx: 0.10, ry: 0.16 * sin(0.9 * t + 0.35 * d), rz: -twist * (12 - d) + 0.04 * sin(t), depth: 0.20, light: 0.5 * t + 0.6 * d, alpha: 1, z: d) }
        let core = put("heart", c0.x, c0.y, size(Double(first) + shift - 1) * 1.05, rx: 0.1, ry: 0.5 * sin(1.4 * t), rz: -twist * 12, z: 0)
        let lines = pen { c in
            guard t >= 1 else { ink(c, "Tap", 960, 505, 250, weight: .black); return }
            for i in stride(from: 2, to: t < 2 ? 13 : 11, by: 2) {
                let d = Double(i) + shift - 0.5, s = size(d), turn = -twist * (12 - d)
                var g = c; g.translateBy(x: c0.x, y: c0.y); g.rotate(by: .radians(turn))
                ink(g, word, 0, -0.36 * s, 0.27 * s, weight: .black); ink(g, word, 0, 0.27 * s, 0.215 * s, weight: .black)
            }
        }
        return [Births.rays(c0, 0.8, t), pane(rings, halo: 0.4, unit: 900), pane(t < 1 ? [] : core, halo: 0.7, unit: 500), lines,
                pane(t < 1 ? cursor(1130, 640, 170, press: 0.8) : t < 2 ? [] : cursor(1330, 700, 160, press: 1), halo: 0.4, unit: 400)]
    }

    // З. Фазы: одна бабочка оставляет за собой все свои положения, как на старых снимках движения. Огромное слово стоит внутри следа.
    static func echoes(_ n: Int, _ path: (Double) -> (x: Double, y: Double, size: Double, ry: Double, rz: Double), from: Double = 0, to: Double = 1) -> [Slab] {
        let hues: [Tint] = [.blue, .cyan, .violet, .magenta, .red, .orange, .yellow]
        return (0..<n).flatMap { i -> [Slab] in
            let u = Double(i) / Double(n - 1); guard u >= from, u <= to else { return [] }
            let p = path(u), last = i == n - 1
            return put("butterfly", p.x, p.y, p.size, rx: 0.15, ry: p.ry, rz: p.rz, z: Double(i), alpha: last ? 1 : 0.30 + 0.55 * u, paint: last ? nil : hues[min(Int(u * 7), 6)])
        }
    }
    static func phases(_ t: Double) -> [Layer] {
        if t < 1 {
            func path(_ u: Double) -> (x: Double, y: Double, size: Double, ry: Double, rz: Double) { (250 + 1040 * u, 860 - 330 * sin(1.75 * u), 110 + 190 * u, 1.1 - 0.7 * u, 0.5 - 0.35 * u) }
            return [Births.rays(CGPoint(x: 1290, y: 540), 0.9, t), pane(echoes(13, path, to: 0.80), halo: 0.35, unit: 600), pen { c in ink(c, "Tap", 960, 520, 760, weight: .black) },
                    pane(echoes(13, path, from: 0.81), halo: 0.5, unit: 800), pane(cursor(1330, 620, 170, press: 0.7), halo: 0.4, unit: 400)]
        }
        if t < 2 {
            func path(_ u: Double) -> (x: Double, y: Double, size: Double, ry: Double, rz: Double) { let k = pow(u, 1.8); return (120 + 1380 * u, 170 + 560 * u + 300 * sin(3.1 * u), 40 + 370 * k, 1.2 * cos(5 * u), 0.5 - 0.35 * u) }
            return [Births.rays(CGPoint(x: 1500, y: 720), 0.9, t), pane(echoes(17, path, to: 0.55), halo: 0.35, unit: 600), pen { c in ink(c, "Closer", 960, 380, 480, weight: .black) },
                    pane(echoes(17, path, from: 0.56), halo: 0.5, unit: 1000)]
        }
        func path(_ u: Double) -> (x: Double, y: Double, size: Double, ry: Double, rz: Double) { let a = -2.55 + 5.45 * u; return (960 + 730 * sin(a), 520 - 375 * cos(a), 130 + 105 * u, 2.9 * (1 - u), 0.12 * sin(a)) }
        return [Births.rays(mid, 0.9, t), pane(echoes(21, path, to: 0.62), halo: 0.35, unit: 700), pen { c in ink(c, "Turn it", 960, 500, 300, weight: .black) },
                pane(echoes(21, path, from: 0.63), halo: 0.5, unit: 900), pane(cursor(path(1).x + 110, path(1).y - 30, 150, press: 1), halo: 0.4, unit: 400)]
    }
}
