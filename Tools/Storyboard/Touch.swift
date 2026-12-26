// Сцена 9: слово делает то, что говорит. TAP нажимается, CLOSER подлетает, TURN IT поворачивается. 3 секунды.
// Гироскоп ведёт Globe.path, он один на сцены 8, 9 и 10.
import SwiftUI
@testable import Engine

@MainActor enum Touch {
    static func crowd(_ t: Double) -> [Slab] {
        let p = Globe.path(t + 3.5), come = fly(0, 0.72, t), push = 1 + 0.10 * soft(0.7, 1.3, t) - 0.08 * soft(1.6, 2.2, t), out = exp(1.5 * pow(max(t - 2.45, 0) / 0.55, 2)), z = come * push * out
        let low = soft(1.75, 2.2, t)
        return Births.things(0..<104, t, inner: 0.74, outer: 1.18, size: 60).compactMap { s in
            var s = s; s.at = CGPoint(x: 960 + (s.at.x - 960) * z, y: 540 + (s.at.y - 540) * z)
            // Рядом с гироскопом и под буквами предметы уменьшаются, чтобы не мешать
            let near = min(max((hypot(s.at.x - p.at.x, (s.at.y - p.at.y) * 1.1) - 1.55 * p.r) / 150, 0), 1), text = 1 - low * exp(-pow(max(abs(s.at.x - 960) - 760, 0) / 90, 2)) * exp(-pow(max(abs(s.at.y - 800) - 150, 0) / 60, 2))
            let k = near * near * (3 - 2 * near) * text * (0.2 + 0.8 * come) * out; if k < 0.03 { return nil }; s.size *= k; return s
        }
    }
    static func tapWord(_ t: Double) -> [Slab] {
        let go = max(t - 0.68, 0), blow = exp(2.2 * pow(go / 0.5, 1.8)) - 1; guard t < 1.3 else { return [] }
        let p = Globe.path(t + 3.5).at, fade = 1 - soft(0.86, 1.22, t)
        return Births.row("TAP", x: 690, y: 520, width: 1140, wide: 128, t: t, mess: 0.45, from: 3).slabs.enumerated().map { i, s in
            var s = s; let a = fly(-0.02 + 0.06 * Double(i), 0.50 + 0.06 * Double(i), t)
            s.at = CGPoint(x: lerp(960, s.at.x, a), y: lerp(540, s.at.y, a)); s.at = CGPoint(x: s.at.x + (s.at.x - p.x) * blow * 0.55, y: s.at.y + (s.at.y - p.y) * blow * 0.55)
            s.size *= (0.05 + 0.95 * a) * (1 + 0.5 * blow); s.ry += 1.3 * (1 - a) - 0.35 * blow; s.rz += 0.4 * (1 - a); s.alpha = min(a * 3, 1) * fade; return s
        }
    }
    static func closer(_ t: Double) -> [Slab] {
        guard t > 0.8, t < 2.1 else { return [] }
        let list: [(Character, Double, Double, Double)] = [("C", 172, 195, -0.6), ("L", 476, 262, -0.4), ("S", 1390, 250, 0.35), ("E", 1656, 190, 0.5), ("R", 1840, 135, 0.7)], p = Globe.path(t + 3.5).at
        // Одна непрерывная дорога на камеру: быстро издалека, потом медленно, потом мимо
        let go = exp(1.9 * pow(max(t - 1.56, 0) / 0.40, 2)), fade = 1 - soft(1.70, 2.0, t)
        return list.enumerated().map { i, l in
            let d = abs(Double(i) - 1.6) * 0.035, a = fly(0.82 + d, 1.42 + d, t), k = a * go * (1 + 0.06 * (t - 1.4)), y = 26 * sin(2.4 * t + Double(i) * 1.8)
            return Grips.glass(l.0, CGPoint(x: p.x + (l.1 - 930) * k, y: p.y + y * k), l.2 * (0.05 + 0.95 * a) * go * (1 + 0.06 * (t - 1.4)), Births.hues[(i * 2 + 1) % 7], ry: l.3 + (l.1 < 930 ? -0.9 : 0.9) * (1 - a), rz: 0.06 * sin(2 * t + Double(i)), wide: 110, light: 0.6 * t + Double(i), z: l.2).seen(min(a * 3, 1) * fade)
        }
    }
    static func turnWord(_ t: Double) -> [Slab] {
        guard t > 1.55 else { return [] }
        let line = Array("TURN IT"), turn = track([(1.6, -2.7), (2.16, -0.14), (2.52, 0.10), (3.0, 2.7)], t)
        return line.enumerated().compactMap { i, ch -> Slab? in
            guard ch != " " else { return nil }
            let a = (Double(i) - 3) * 0.29 + turn, c = cos(a), seen = min(max((c - 0.02) / 0.35, 0), 1); guard abs(a) < 1.55, seen > 0 else { return nil }
            return Grips.glass(ch, CGPoint(x: 960 + 1010 * sin(a), y: 580 + 325 * c), 40 + 92 * c, .pearl, rx: -0.10, ry: a, wide: 118, light: 0.5 * t + a, z: 50 + c).seen(seen)
        }
    }
    /// Курсор: коснулся кольца, обогнул слово снизу, зашёл слева и одним взмахом провёл слева направо.
    static func hand(_ t: Double) -> (at: CGPoint, press: Double) {
        let x = track([(0.02, 2120), (0.55, 1618), (0.80, 1610), (1.25, 1060), (1.70, 520), (1.98, 740), (2.36, 1370), (3.0, 2200)], t), y = track([(0.02, 1240), (0.55, 700), (0.80, 716), (1.20, 930), (1.72, 470), (2.05, 372), (2.40, 330), (3.0, 60)], t)
        return (CGPoint(x: x, y: y), max(tap(0.66, t), soft(1.66, 1.84, t) * (1 - soft(2.3, 2.5, t))))
    }
    static func layers(_ t: Double) -> [Layer] {
        let p = Globe.path(t + 3.5).at, h = hand(t), quiet = 1 - soft(2.5, 2.98, t), u = (t - 0.66) / 0.62
        let shock = u > 0 && u < 1 ? [Slab(shape: Shape2D.ring(0.93), tint: .cyan, at: p, size: 170 + 900 * (1 - pow(1 - u, 2.4)), rx: 0.2, ry: 0.1, depth: 0.03, light: t, alpha: 0.8 * pow(1 - u, 1.6))] : []
        return [
            Globe.space(t, soft(2.2, 2.95, t)),
            pane([], rays: Rays(from: p, length: 1600, count: 14, tints: [.yellow, .magenta, .violet], t: 3 + 0.8 * t, strength: 0.8 * soft(0, 0.5, t)), alpha: quiet),
            pane(crowd(t), halo: 0.4, unit: 400, alpha: quiet),
            pane(shock, halo: 0.6, unit: 600),
            pane(tapWord(t) + closer(t), halo: 0.5, unit: 900),
            Globe.orb(t + 3.5),
            pane(turnWord(t), halo: 0.45, unit: 900),
            pane(cursor(h.at.x, h.at.y, 158, press: h.press), halo: 0.4, unit: 400)]
    }
}
extension Slab { func seen(_ a: Double) -> Slab { var s = self; s.alpha *= a; return s } }
