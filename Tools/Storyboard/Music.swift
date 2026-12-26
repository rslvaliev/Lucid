// Сцена 6: «Without music, life would be a mistake.» Ницше. 4 секунды одним движением:
// нотный стан → сворачивается в пластинку → пластинка пролетает мимо камеры → всё спуталось → звезда в центр.
import SwiftUI
@testable import Engine

@MainActor enum Music {
    static let violet = Color(red: 0.55, green: 0.32, blue: 1), sea = Color(red: 0.15, green: 0.75, blue: 1)
    static func curl(_ t: Double) -> Double { soft(1.12, 1.92, t) }
    static func leave(_ t: Double) -> Double { exp(1.9 * pow(max(t - 3.4, 0) / 0.6, 2.4)) }
    /// Насколько стан ещё не доехал: влетает из-за левого края и мягко тормозит, до конца не останавливаясь.
    static func late(_ t: Double, _ own: Double = 0) -> Double { 2700 * exp(-(4.2 - own) * (t + 0.1)) }
    /// Точка стана: `s` вдоль строки от середины, `up` поперёк. При `curl` = 1 строка замкнута в круг вокруг центра.
    static func bend(_ s: Double, _ up: Double, _ t: Double) -> (at: CGPoint, turn: Double) {
        let c = curl(t), round = 395.0, wave = 95 * sin(s / 330 + 2.9 + 2.2 * t) * (1 - c), lean = 0.29 * cos(s / 330 + 2.9 + 2.2 * t) * (1 - c)
        if c < 0.0005 { return (CGPoint(x: 960 + s, y: 540 + up + wave), lean) }
        let long = 2 * .pi * round / 2700, k = c / round, x = s * lerp(1, long, c), a = k * x, r = 1 / k        // строка сгибается вверх в кольцо
        let base = 540 + round * c, turn = 1.5 * pow(c, 2) + 1.1 * max(t - 1.92, 0)
        let p = CGPoint(x: (r + up) * sin(a), y: base - 540 - r + (r + up) * cos(a) + wave), q = turn * c
        return (CGPoint(x: 960 + p.x * cos(q) - p.y * sin(q), y: 540 + p.x * sin(q) + p.y * cos(q)), lean - a + q)
    }
    static func staff(_ c: GraphicsContext, _ t: Double) {
        let fade = 1 - soft(1.95, 2.3, t); guard fade > 0 else { return }
        for j in 0..<5 { let k = Double(j) - 2
            Louder.cord(c.faded(fade), { u in bend((u - 0.5) * 2700 - late(t, 0.28 * abs(k + 0.6)), k * lerp(92, 34, curl(t)), t).at }, 0, 1, width: lerp(11, 6, curl(t)), violet, sea) }
    }
    static func tangle(_ c: GraphicsContext, _ t: Double) {
        let g = fly(2.25, 3.0, t), fade = soft(2.25, 2.6, t) * (1 - soft(3.5, 3.9, t)); guard fade > 0 else { return }
        for j in 0..<5 { let k = Double(j) - 2
            Louder.cord(c.faded(fade), { u in let x = (-120 + 2160 * u - 960) * g + 960; return CGPoint(x: x, y: 540 + (60 + 155 * sin(x / 330 + 2.2 * t) + k * 110 * (1 - 0.75 * sin(x / 260 + k + 0.5 * t))) * g * leave(t)) }, 0, 1, width: 11, violet, sea) }
    }
    static func record(_ t: Double) -> Double { fly(1.45, 2.1, t) * (1 + 0.05 * max(t - 1.9, 0)) * exp(1.75 * pow(max(t - 2.18, 0) / 0.5, 2)) }

    static func words(_ c: GraphicsContext, _ t: Double) {
        // «Without music,» едет по стану и вместе с ним сворачивается
        let gone = soft(1.35, 1.8, t)
        if gone < 1 {
            let up = [-1, 1, 0, -2, 1, -1, 0.5, 0, 1, -1, 1.5, 0, -1, 1]
            for (line, y, size) in [("Without", -150.0, 262.0), ("music,", 150, 300)] {
                var x = -measure(line, size) / 2
                for (n, ch) in line.enumerated() {
                    let w = measure(String(ch), size), m = n + (y > 0 ? 7 : 0), s = x + w / 2; x += w
                    let p = bend(s - late(t, 0.10 * Double(line.count - n) + (y > 0 ? 0.25 : 0)), (y + 24 * up[m]) * (1 - 0.55 * curl(t)), t)
                    let k = (1 + 0.025 * t) * (1 - 0.6 * curl(t))
                    var g = c.faded(1 - gone); g.translateBy(x: p.at.x, y: p.at.y); g.rotate(by: .radians(p.turn * 0.85)); g.scaleBy(x: k, y: k); ink(g, String(ch), 0, 0, size, weight: .black)
                }
            }
        }
    }
    static func ring(_ c: GraphicsContext, _ t: Double) {
        let z = record(t), alive = soft(1.55, 1.8, t) * (1 - soft(2.35, 2.62, t)); guard alive > 0 else { return }
        for k in 0..<9 { let q = (250 + Double(k) * 31) * z; c.faded(alive).stroke(Path(ellipseIn: CGRect(x: 960 - q, y: 540 - 0.985 * q, width: 2 * q, height: 1.97 * q)), with: .color(.white.opacity(0.10)), lineWidth: 2.5 * z) }
        let r = 392.0, line = "life would be", total = measure(line, 158); var x = -total / 2
        for (n, ch) in line.enumerated() { let w = measure(String(ch), 158), a0 = fly(1.55 + 0.022 * Double(n), 2.05 + 0.022 * Double(n), t), a = -.pi / 2 + 1.05 * (t - 2.12) - 1.5 * (1 - a0) + (x + w / 2) / r * 1.02; x += w
            if ch == " " { continue }
            var g = c.faded(alive * min(a0 * 1.6, 1)); g.translateBy(x: 960 + r * z * cos(a), y: 540 + r * z * sin(a)); g.rotate(by: .radians(a + .pi / 2)); g.scaleBy(x: z, y: z); ink(g, String(ch), 0, 0, 158, weight: .black) }
    }
    /// Точка вблизи `spot` отходит от него так, что вокруг остаётся свободный круг. Вдали сдвиг сходит на нет.
    static func aside(_ p: CGPoint, _ spot: CGPoint, _ wide: Double) -> CGPoint {
        let x = p.x - spot.x, y = p.y - spot.y, d = max(hypot(x, y), 1), k = pow(pow(d, 3) + pow(wide, 3), 1 / 3) / d
        return CGPoint(x: spot.x + x * k, y: spot.y + y * k)
    }
    static func band(_ t: Double, front: Bool) -> [Slab] {
        let mess = soft(2.2, 2.9, t), out = leave(t), sweep = exp(0.55 * sin(.pi * soft(2.05, 3.0, t))), kit = ["note", "bell", "note", "guitar", "drum", "mic", "note", "headphones", "piano", "note", "record"]
        let spin = 0.30 * t + 1.0 * soft(1.1, 2.2, t) + 0.5 * mess
        return (0..<44).flatMap { i -> [Slab] in
            guard (dice(i, 49) > 0.8) == front else { return [] }
            let k = Double(i), a = k * 2.39996 + spin, q = (front ? 0.92 : 0.74) + 0.34 * dice(i, 44), r = q * sweep
            var p = CGPoint(x: 960 + 1010 * r * cos(a) - 1.1 * late(t, 1.1 * dice(i, 50)), y: 540 + 610 * r * sin(a))
            // Предметы уступают место букве «a»: отплывают в сторону, размер не меняют
            p = aside(p, CGPoint(x: 300, y: 235), 235 * mess)
            p = CGPoint(x: 960 + (p.x - 960) * out, y: 540 + (p.y - 540) * out)
            return put(kit[i % 11], p.x, p.y, (front ? 98 : 46 + 44 * dice(i, 45)) * out, turn: i, rx: 0.3 * sin(k + t), ry: 0.6 * sin(k * 1.3 + 1.3 * t), rz: (0.3 + 1.0 * mess) * sin(k * 2 + t), z: k)
        }
    }
    static func dot(_ t: Double) -> CGPoint {
        CGPoint(x: track([(2.2, 960), (2.95, 1806), (3.35, 1816), (3.98, 960)], t), y: track([(2.2, 540), (2.95, 838), (3.35, 852), (3.98, 540)], t) - 150 * sin(.pi * soft(2.2, 3.0, t)))
    }
    static func star(_ t: Double) -> [Slab] {
        let size = track([(1.42, 0), (1.95, 116), (2.25, 126), (2.95, 104), (3.35, 112), (4.0, 340)], t); guard size > 0.7 else { return [] }
        // Поза та же, что у звезды в начале сцены 7
        return [Slab(shape: Shape2D.star, tint: .yellow, at: dot(t), size: size, rx: 0.25 * sin(1.9 * t), ry: 0.6 * sin(2.6 * t), rz: 1.5 * t, depth: 0.3, light: 0.4 + 0.5 * t, z: 90)]
    }
    static func mistake(_ t: Double) -> [Slab] {
        guard t > 2.3 else { return [] }
        var word = Births.row("MISTAKE", x: 930, y: 650, width: 1600, wide: 88, t: t, mess: 0.7, from: 0).slabs
        word[2].rz += .pi * 0.93; word[2].at.y -= 60; word[4].rz += .pi; word[5].rz -= 0.42; word[5].at.y += 50
        let out = leave(t)
        return word.enumerated().map { i, s in
            var s = s; let a = fly(2.38 + 0.045 * Double((i * 3) % 7), 3.0 + 0.045 * Double((i * 3) % 7), t), k = a * out
            s.at = CGPoint(x: 960 + (s.at.x - 960) * k + 90 * (1 - a) * sin(3 * a + Double(i)), y: 540 + (s.at.y - 540) * k); s.size *= (0.06 + 0.94 * a) * out; s.rz += (1 - a) * (i % 2 == 0 ? 2.4 : -2.4); s.ry += (1 - a) * 1.2; s.alpha = min(a * 3, 1); return s
        }
    }
    /// Начало сцены 7 рисуется здесь же, под звездой: при сложении двух клипов её предметы светили бы сквозь звезду.
    static func next(_ t: Double) -> [Layer] { t > 4 - 0.41 ? Numbers.layers(t - 4) : Array(repeating: nothing, count: 6) }
    static func layers(_ t: Double) -> [Layer] {
        let last = 1 - soft(3.68, 3.99, t), z = record(t), disc = soft(1.45, 1.6, t) * (1 - soft(2.38, 2.66, t)), a = fly(2.35, 2.95, t), out = leave(t)
        return [
            pane([], rays: Rays(from: t < 2.2 ? mid : dot(t), length: 1600, count: 14, tints: [.yellow, .magenta, .violet], t: 3 + 0.8 * t, strength: 0.72 * soft(-0.1, 0.4, t)), alpha: last),
            pen(alpha: last) { c in staff(c, t); tangle(c, t) },
            pane(band(t, front: false), halo: 0.45, unit: 400, alpha: last),
            pane(disc > 0 ? [Slab(shape: Shape2D.ring(0.10), tint: .violet, at: mid, size: 520 * z, rx: 0.16, ry: 0.12 * sin(t), depth: 0.07, light: 1.4 * t, z: 0),
                             Slab(shape: Shape2D.ring(0.25), tint: .magenta, at: mid, size: 215 * z, rx: 0.16, ry: 0.12 * sin(t), depth: 0.10, light: t, z: 1)] : [], halo: 0.5, unit: 1000, alpha: disc),
            pen { c in words(c, t); ring(c, t) },
            pen(alpha: min(a * 2.5, 1) * last) { c in guard a > 0 else { return }; var g = c; g.translateBy(x: 960 - 660 * a * out, y: 540 - 305 * a * out); g.rotate(by: .degrees(-9 + 40 * (1 - a) + 2 * sin(2 * t))); let k = (0.1 + 0.9 * a) * out; g.scaleBy(x: k, y: k); ink(g, "a", 0, 0, 330, weight: .black) },
            pane(mistake(t), halo: 0.55, unit: 900, alpha: last),
            pane(band(t, front: true), halo: 0.45, unit: 500, alpha: last)
        ] + next(t) + [pane(star(t), halo: 0.7, unit: 800)]
    }
}
