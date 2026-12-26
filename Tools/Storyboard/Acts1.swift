// Сцены 1–3 и 5: кнопка, искра, ветер, стена с дверью.
import SwiftUI
@testable import Engine

/// Сцены 1–3 идут одним временем, без склеек: 0…7,5 секунды.
/// «One spark is enough. The wind will do the rest.» Искра и слова растут из одной точки, потом их подхватывает ветер.
@MainActor enum Opening {
    static let click = 1.62
    /// Одна кривая на искру и слова, поэтому они растут как один предмет.
    /// Вылет резкий, дальше долгое мягкое торможение: скорость падает по одной кривой и переходит в медленный дрейф.
    static func grow(_ t: Double) -> Double { let u = max(t - 1.74, 0); return (1 - exp(-pow(u / 0.33, 1.5) / (1 + 0.7 * u))) * (0.90 + 0.055 * u) }
    static func away(_ t: Double) -> Double { let g = max(t - 6.5, 0); return 1 / (1 + 4 * pow(g, 2.2) * exp(1.4 * g)) }
    static let hues: [Tint] = [.violet, .pearl, .magenta, .cyan, .yellow, .blue, .orange]

    /// Поток искр: шесть волн слева направо. Влетает порывом из-за левого края и в конце втягивается в центр.
    static func stream(_ t: Double, front: Bool) -> [Slab] {
        let k0 = away(t), gust = max(t - 4.05, 0); guard gust > 0 else { return [] }
        return (0..<230).compactMap { i in
            let k = Double(i), near = dice(i, 78) > 0.88; guard near == front else { return nil }
            let v = dice(i, 71) + (0.16 + 0.12 * dice(i, 74)) * gust - 1.25 * exp(-2.9 * gust); guard v > 0 else { return nil }      // ещё за левым краем
            let u = v - floor(v), x = -140 + 2200 * u, band = Double(i % 6) - 2.5
            let y = 540 + 165 * band + 95 * sin(x / 330 + band * 0.55 + 0.9 * t) + 50 * (dice(i, 72) - 0.5)
            let s = (near ? 34 + 44 * dice(i, 75) : 8 + 30 * pow(dice(i, 75), 2)) * k0
            return Slab(shape: Shape2D.glint, tint: hues[(i * 3 + i % 6) % 7], at: lerp(mid, CGPoint(x: x, y: y), k0), size: s, rx: 0.4 * sin(k + 1.6 * t), ry: 0.7 * sin(k * 1.7 + 1.9 * t), rz: 0.3 * sin(k + 0.7 * t),
                        depth: 0.28, light: k + t, alpha: min(u * 14, (1 - u) * 14, 1), z: k)
        }
    }
    static func layers(_ t: Double) -> [Layer] {
        let born = soft(1.74, 1.95, t), z = grow(t) * away(t), blow = soft(4.2, 5.2, t), rest = 1 - soft(7.25, 7.5, t)
        let flash = soft(click, 1.8, t), calm = soft(1.70, 2.15, t)
        let reach = (lerp(1500, 0, calm) + 1700 * z) * (0.2 + 0.8 * away(t))
        var spark = Worlds.spark(mid, size: max((270 - 60 * blow) * z * born, 0.7), reach: max(reach, 2), glow: lerp(0.95 * flash, 0.5, calm) + 0.35 * min(z, 1), 0.9 * t)
        let rays = spark.rays; spark.rays = nil
        // Мелкие искры летят от центра, пока не поднимется ветер
        let trip = 0.16 * (t - 1.9) + 0.30 * (1 - exp(-2.6 * max(t - 1.74, 0)))
        let motes = t > 1.74 && t < 5.4 ? (0..<90).map { i -> Slab in
            let k = Double(i), v = dice(i, 41) + trip, u = v - floor(v), a = k * 2.39996, r = 60 * exp(3.1 * u)
            return Slab(shape: Shape2D.glint, tint: i % 3 == 0 ? .pearl : .violet, at: CGPoint(x: 960 + r * cos(a) + 900 * pow(blow, 2), y: 540 + 0.7 * r * sin(a)), size: (3 + 9 * dice(i, 42)) * (0.3 + 1.2 * u),
                        rx: 0.5 * sin(k + 2 * t), ry: 0.9 * sin(k * 1.7 + 2.4 * t), rz: k + t, depth: 0.2, light: k, alpha: min(u * 5, (1 - u) * 6, 1) * soft(1.74, 2.1, t) * (1 - blow))
        } : []
        var out = [pane([], rays: t > click ? rays : nil, alpha: rest), pane(motes, halo: 0.5, unit: 300), pane(stream(t, front: false), halo: 0.5, unit: 420, alpha: rest)]
        out += t < 2.55 ? button(t) : [nothing, nothing, nothing]
        // Первая фраза уходит вправо вместе с порывом
        out.append(t > 1.74 && blow < 1 ? pen(alpha: born * (1 - blow), blur: 22 * blow) { c in
            var g = c.seen(mid, z); g.translateBy(x: 1700 * pow(blow, 1.5), y: 0)
            ink(g, "One spark", 960, 318, 286); ink(g, "is enough.", 960, 762, 286)
        } : nothing)
        // Вторая прилетает с тем же ветром и качается на волне
        let come = fly(4.4, 5.75, t)
        out.append(t > 4.4 ? pen(alpha: rest, blur: 8 * (1 - soft(4.5, 5.3, t))) { c in
            let g = c.seen(mid, away(t) * (1 + 0.03 * (t - 5)))
            for (line, y) in [("The wind will", 262.0), ("do the rest.", 818.0)] {
                var x = 960 - measure(line, 206) / 2 - 2250 * (1 - come) + 16 * (t - 6)
                for ch in line {
                    let w = measure(String(ch), 206), a = (x + w / 2) / 330 + 0.9 * t
                    ink(g, String(ch), x + w / 2, y + 40 * sin(a), 206, rot: 6 * cos(a), weight: .black); x += w
                }
            }
        } : nothing)
        out.append(pane(spark.slabs, halo: 0.6, unit: lerp(300, 900, min(z, 1)), alpha: rest * born))
        out.append(pane(stream(t, front: true), halo: 0.5, unit: 420, alpha: rest))
        return out
    }
    static func button(_ t: Double) -> [Layer] {
        let s = soft(-0.1, 1.4, t), rush = exp(-7 * t), roll = soft(click - 0.04, 2.3, t), shrink = 1 - soft(1.60, 2.02, t)
        let at = CGPoint(x: 960 - 110 * (1 - s) - 2900 * rush, y: 540 + 14 * (1 - s) + 240 * rush + 6 * sin(1.9 * t) * shrink)
        let size = (470 + 1020 * pow(1 - s, 1.3)) * (1 - 0.06 * tap(click - 0.03, t)) * shrink
        let rx = 0.40 * (1 - s) + 0.08 * sin(1.7 * t) + 2 * .pi * roll, ry = -1.28 * (1 - s) + 0.07 * sin(1.3 * t), rz = -0.17 * (1 - s)
        let plate = size > 4 ? pen { c in drawPlate(c, "Begin", at: at, size: size, rx: rx, ry: ry, rz: rz) } : nothing
        // Искры срываются с кромки и потом втягиваются в точку
        let e = t > click ? 1 - exp(-2.8 * (t - click)) : 0
        let bits = t > click ? (0..<40).map { i -> Slab in
            let k = Double(i), a = k * 2.39996, r = 0.55 + 0.75 * dice(i, 51)
            let x = cos(a) * (430 + 700 * r * e), y = sin(a) * (90 + 500 * r * e)
            return Slab(shape: Shape2D.glint, tint: i % 3 == 0 ? .pearl : .violet, at: CGPoint(x: 960 + x * shrink, y: 540 + y * shrink), size: (12 + 22 * dice(i, 52)) * min(e * 5, 1) * shrink,
                        rx: 0.5 * sin(k + 3 * t), ry: 0.9 * sin(k * 1.7 + 4 * t), rz: k + 1.5 * t, depth: 0.2, light: k)
        } : []
        let come = soft(0.72, 1.5, t), leave = soft(1.72, 2.35, t)
        let pointer = cursor(1180 + 900 * (1 - come) + 520 * leave, 590 + 700 * (1 - come) + 760 * leave, 128, press: tap(click - 0.03, t))
        return [plate, pane(bits, halo: 0.5, unit: 350), pane(come > 0 && leave < 1 ? pointer : [], halo: 0.4, unit: 400)]
    }
}

@MainActor enum Door {
    /// Стена вырастает из отверстия шестерни: рядом с нулём её размер совпадает с наездом сцены 4.
    static func grow(_ t: Double) -> Double { exp(-0.45 * exp(-5.2 * t)) * (1 + 0.012 * max(t, 0)) }
    static func door(_ t: Double) -> (slabs: [Slab], star: Slab) {
        let up = soft(1.05, 2.0, t), size = 300 * (0.45 + 0.55 * up) * (1 + 0.03 * max(t - 1.6, 0)), open = 0.12 + 0.62 * soft(1.35, 2.2, t) + 0.85 * soft(2.05, 2.95, t), yaw = 0.12 * sin(1.1 * t + 0.4)
        let panel = CGPoint(x: 960 + (-0.48 + 0.47 * cos(open)) * size, y: 540)
        return ([Slab(shape: Shape2D.doorFrame, tint: .violet, at: mid, size: size, ry: yaw, depth: 0.16, light: 0.7 * t),
                 Slab(shape: Shape2D.doorPanel, tint: .blue, at: panel, size: size, ry: -open, depth: 0.10, light: 0.8 * t + 1, z: 1),
                 Slab(shape: Shape2D.moved(Shape2D.disc, 0.32, 0.06, 0.08), tint: .orange, at: panel, size: size, ry: -open, depth: 0.12, light: t, z: 2)],
                Slab(shape: Shape2D.star, tint: .yellow, at: mid, size: size * 0.30, rx: 0.3 * sin(1.6 * t), ry: 0.5 * sin(1.9 * t), rz: 1.1 * t, depth: 0.25, light: t))
    }
    static func layers(_ t: Double) -> [Layer] {
        let zoom = dive(2.3, 3.0, 34, t), g = grow(t), gap = 0.05 + 0.04 * sin(2.2 * t) + 3.7 * soft(1.1, 2.1, t) + 0.5 * max(t - 2.0, 0)
        let show = soft(1.05, 1.5, t), (parts, star) = door(t)
        var inner = star; inner.size = star.size * pow(zoom, 0.42) * (1 - soft(2.75, 3.08, t))
        let words = fly(1.55, 2.15, t)
        return [
            pane([], rays: Rays(from: mid, length: 1500 * min(g, 1), count: 15, tints: [.yellow, .magenta, .orange], t: 4 + 0.9 * t, strength: 0.75), alpha: soft(-0.3, 0, t) * (1 - soft(2.6, 3.0, t))),
            pen(alpha: soft(-0.35, -0.12, t)) { c in Mural.draw(c.seen(mid, g * zoom), gap: gap, light: 0.2 + 0.4 * t) },
            pen(alpha: min(words * 2, 1)) { c in
                let v = c.seen(mid, zoom), out = 0.2 + 0.8 * words, d = 10 * max(t - 1.6, 0)
                word(v, "Draw a", 960 - 548 * out - d, 533, 148, glow: false); word(v, "on it.", 960 + 470 * out + d, 533, 148, glow: false)
            },
            pane([inner], halo: 0.7, unit: 600, alpha: show),
            pane(seen(parts, mid, zoom), halo: 0.45, unit: 900, alpha: show)]
    }
}
