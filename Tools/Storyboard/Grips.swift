// Сцена 9, ещё два варианта. Время своё: 0…3 секунды. Планета приходит из слова ONE и в конце стоит в центре.
import SwiftUI
@testable import Engine

@MainActor enum Grips {
    static func planet(_ at: CGPoint, _ w: Double, _ t: Double, yaw: Double = 0) -> [Slab] { scene(.planet, 8.7 + 0.85 * t, at.x, at.y, w, yaw: yaw, tilt: 0.06 * sin(t)).slabs }
    static func glass(_ ch: Character, _ at: CGPoint, _ size: Double, _ tint: Tint, rx: Double = 0, ry: Double = 0, rz: Double = 0, wide: Double = 120, light: Double = 0, z: Double = 0) -> Slab {
        Slab(shape: letterShape(ch, wide: wide), tint: tint, at: at, size: size, rx: rx, ry: ry, rz: rz, depth: 0.30, light: light, z: z)
    }

    // Б. Слово делает то, что говорит: TAP нажимается, CLOSER подлетает, TURN IT поворачивается.
    static func words(_ t: Double) -> [Layer] {
        if t < 1 {
            let w = Births.row("TAP", x: 700, y: 520, width: 1180, wide: 128, t: t, mess: 0.45, from: 3), dot = CGPoint(x: 1560, y: 660)
            return [Births.rays(dot, 0.9, t), pane(Births.things(0..<92, t, inner: 0.60, outer: 1.12, size: 56).filter { hypot($0.at.x - dot.x, ($0.at.y - dot.y) * 1.5) > 330 }, halo: 0.4, unit: 400),
                    pane(w.slabs, halo: 0.5, unit: 900), Orb(moons: 0.5 + 0.5 * t).layer(dot, radius: 172), pane(cursor(1610, 735, 165, press: 0.7), halo: 0.4, unit: 400)]
        }
        if t < 2 {
            let list: [(Character, Double, Double, Double)] = [("C", 185, 195, -0.6), ("L", 500, 262, -0.4), ("S", 1375, 250, 0.35), ("E", 1645, 190, 0.5), ("R", 1832, 135, 0.7)]
            return [Births.rays(CGPoint(x: 930, y: 540), 1.2, t), pane(Births.things(100..<164, t, inner: 0.80, outer: 1.15, size: 78), halo: 0.4, unit: 400),
                    pane(list.enumerated().map { i, l in glass(l.0, CGPoint(x: l.1, y: 540 + 26 * sin(2.4 * t + Double(i) * 1.8)), l.2, Births.hues[(i * 2 + 1) % 7], ry: l.3, rz: 0.06 * sin(2 * t + Double(i)), wide: 110, light: 0.6 * t + Double(i), z: l.2) }, halo: 0.5, unit: 900),
                    Orb(moons: 0.5 + 0.5 * t).layer(CGPoint(x: 930, y: 540), radius: 232),
                    pane(Births.things(190..<200, t, inner: 0.95, outer: 1.12, size: 130), halo: 0.4, unit: 500)]
        }
        let line = Array("TURN IT"), turn = -0.07 + 0.5 * (t - 2.5)
        let letters = line.enumerated().compactMap { i, ch -> Slab? in
            guard ch != " " else { return nil }
            let a = (Double(i) - 3) * 0.29 + turn, s = 40 + 98 * cos(a)      // буквы стоят дугой под кольцом и его не закрывают
            return glass(ch, CGPoint(x: 960 + 1010 * sin(a), y: 560 + 325 * cos(a)), s, .pearl, rx: -0.10, ry: a, wide: 118, light: 0.5 * t + a, z: 50 + cos(a))
        }
        return [Births.rays(mid, 1, t), pane(Births.things(210..<290, t, inner: 0.72, outer: 1.15, size: 60).filter { !(abs($0.at.x - 960) < 860 && $0.at.y > 600 && $0.at.y < 1010) }, halo: 0.4, unit: 400),
                Orb(tilt: 0.42 + 0.06 * (t - 2), roll: -0.20 + 0.66 * (t - 2), moons: 0.5 + 0.5 * t + 1.1 * (t - 2)).layer(CGPoint(x: 960, y: 358), radius: 284), pane(letters, halo: 0.45, unit: 900),
                pane(cursor(1462, 415, 150, press: 1), halo: 0.4, unit: 400)]
    }

    // В. Карусель из фигур: одна подлетает, потом курсор раскручивает весь барабан.
    struct Row { var y: Double, text: String?, shift: Double, size: Double, seed: Int }
    static func drum(_ rows: [Row], radius: Double, _ t: Double, step: Double = 0.235, hole: Double = 0) -> [Slab] {
        rows.flatMap { r -> [Slab] in
            let chars = r.text.map(Array.init), n = chars?.count ?? 13
            return (0..<n).flatMap { i -> [Slab] in
                let a = (Double(i) - Double(n - 1) / 2) * step + r.shift, c = cos(a); guard c > 0.12 else { return [] }
                let deep = 0.50 + 0.50 * c, at = CGPoint(x: 960 + radius * sin(a) * (0.86 + 0.14 * c), y: 540 + r.y * deep), k = Double(i + r.seed)
                if abs(at.x - 960) < hole { return [] }
                if let chars { return chars[i] == " " ? [] : [glass(chars[i], at, r.size * deep, .pearl, ry: a, wide: 116, light: 0.5 * t + a, z: 40 + c)] }
                return put(Chaos.kit[((i + r.seed) * 89 + 7) % Chaos.kit.count], at.x, at.y, r.size * deep, turn: i + r.seed, rx: 0.12 * sin(k + t), ry: a + 0.25 * sin(k * 1.7 + t), rz: 0.12 * sin(k + 1.3 * t), z: 10 + c)
            }
        }
    }
    static func carousel(_ t: Double) -> [Layer] {
        if t < 1 {
            return [Births.rays(mid, 0.7, t), pane(drum([Row(y: -492, text: nil, shift: 0.06 * t, size: 74, seed: 0), Row(y: 0, text: nil, shift: -0.06 * t, size: 84, seed: 20), Row(y: 500, text: nil, shift: 0.06 * t, size: 74, seed: 40)], radius: 1010, t, hole: 0).filter { hypot($0.at.x - 960, $0.at.y - 540) > 190 }, halo: 0.45, unit: 450),
                    pane(drum([Row(y: -262, text: "TAP ANY", shift: 0, size: 100, seed: 0), Row(y: 282, text: "FIGURE", shift: 0, size: 100, seed: 0)], radius: 1010, t), halo: 0.45, unit: 700),
                    pane(planet(mid, 640, t), halo: 0.6, unit: 900), pane(cursor(1035, 565, 118, press: 0.6), halo: 0.4, unit: 400)]
        }
        if t < 2 {
            return [Births.rays(mid, 1.1, t), pane(drum([Row(y: -500, text: nil, shift: 0.1, size: 92, seed: 0), Row(y: -170, text: nil, shift: -0.05, size: 92, seed: 20), Row(y: 170, text: nil, shift: 0.1, size: 92, seed: 60), Row(y: 500, text: nil, shift: 0, size: 92, seed: 40)], radius: 1250, t, step: 0.25, hole: 400), halo: 0.45, unit: 450),
                    pane(drum([Row(y: -330, text: "IT COMES", shift: 0, size: 122, seed: 0)], radius: 1050, t, step: 0.25), halo: 0.45, unit: 800),
                    pane(planet(CGPoint(x: 960, y: 560), 1560, t), halo: 0.6, unit: 1100),
                    pane(drum([Row(y: 350, text: "CLOSER", shift: 0, size: 175, seed: 0)], radius: 1050, t, step: 0.31), halo: 0.45, unit: 800)]
        }
        let spin = 2.6 * (t - 2.5)
        return [Births.rays(mid, 1, t), pane(drum([Row(y: -480, text: nil, shift: spin, size: 96, seed: 0), Row(y: 0, text: nil, shift: -spin, size: 100, seed: 20), Row(y: 480, text: nil, shift: spin, size: 96, seed: 40)], radius: 1080, t).filter { hypot($0.at.x - 960, $0.at.y - 540) > 330 }, halo: 0.45, unit: 450),
                pane(planet(mid, 1080, t, yaw: -0.6), halo: 0.6, unit: 1000),
                pane(drum([Row(y: -262, text: "TURN IT", shift: -0.10, size: 128, seed: 0), Row(y: 262, text: "AROUND", shift: 0.10, size: 128, seed: 0)], radius: 1080, t, step: 0.26), halo: 0.45, unit: 800),
                pane(cursor(1395, 470, 140, press: 1), halo: 0.4, unit: 400)]
    }
}
