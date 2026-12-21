import SwiftUI

/// Миры с 61 по 90. Правила те же, что в MoreScenes.swift, помощники `body` и `turned` живут в NewScenesA.swift.
extension Worlds {
    /// Дерево со стеклянной кроной.
    static func tree(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, leaves: [(Double, Double, Double, Tint)] = [(-0.19, -0.02, 0.105, .cyan), (0.19, -0.02, 0.105, .green), (-0.10, -0.145, 0.115, .green), (0.11, -0.15, 0.11, .lime), (0, -0.05, 0.135, .lime)]
        var slabs = [Slab(shape: [Shape2D.poly([(-0.10, -0.6), (0.10, -0.6), (0.14, 0.5), (0.34, 1), (-0.34, 1), (-0.14, 0.5)])], tint: .orange, at: spot(s, 0, 0.145), size: w * 0.165, ry: 0.3 * sin(t * 0.5), depth: 0.2, light: 0.5 * sin(t * 0.5))]
        slabs += leaves.enumerated().map { i, l in
            let k = Double(i) * 1.3
            return Slab(shape: Shape2D.flower6, tint: l.3, at: spot(s, l.0 + 0.016 * sin(t * 0.9 - l.1 * 3), l.1 + 0.010 * sin(t * 0.7 + k)), size: w * l.2, rx: 0.35 * sin(t * 0.6 + k), ry: 0.40 * sin(t * 0.5 + k), rz: 0.3 * sin(t * 0.4 + k), depth: 0.26, light: t * 0.4 + k)
        }
        for (x, y, k) in [(-0.16, -0.04, 0.0), (0.15, -0.10, 2.0), (0.02, 0.0, 4.0)] {
            slabs.append(Slab(shape: Shape2D.heart, tint: .red, at: spot(s, x + 0.018 * sin(t * 0.9 - y * 3), y), size: w * 0.036, ry: 0.7 * sin(t * 0.8 + k), rz: 0.2 * sin(t * 0.9 + k), depth: 0.4, light: t + k))
        }
        return World(slabs)
    }

    /// Туча, из которой среди капель падают сердца.
    static func rain(_ s: CGSize, _ t: Double) -> World {
        let w = s.width
        let drops = (0..<12).map { i -> Slab in
            let k = Double(i), b = belt(k * 0.38 + t * 0.14), love = i % 4 == 1
            return Slab(shape: love ? Shape2D.heart : Shape2D.drop, tint: love ? .red : (i % 2 == 0 ? .cyan : .violet), at: spot(s, (k - 5.5) * 0.050, -0.09 + 0.41 * b.u), size: w * (love ? 0.036 : 0.028), ry: 0.5 * sin(t + k), depth: 0.4, light: t * 0.4, alpha: b.alpha, z: -1)
        }
        return World(drops + [
            Slab(shape: Shape2D.cloud, tint: .violet, at: spot(s, 0.12 + 0.02 * sin(t * 0.5), -0.185), size: w * 0.185, rx: 0.2 * sin(t * 0.6 + 2), ry: 0.3 * sin(t * 0.5 + 2), depth: 0.3, light: 0.6 * sin(t * 0.5 + 1)),
            Slab(shape: Shape2D.cloud, tint: .blue, at: spot(s, -0.04 + 0.02 * sin(t * 0.6 + 1), -0.12 + 0.008 * sin(t * 0.9)), size: w * 0.265, rx: 0.2 * sin(t * 0.6), ry: 0.3 * sin(t * 0.5), depth: 0.28, light: 0.6 * sin(t * 0.5)),
        ])
    }

    /// Лотос раскрывается и закрывается.
    static func lotus(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, open = 0.40 + 0.06 * sin(t * 0.8), tints: [Tint] = [.violet, .magenta, .red, .orange]
        func petal(_ i: Int) -> Slab {
            let k = Double(i)
            return Slab(shape: Shape2D.petal, tint: tints[3 - abs(i)], at: spot(s, 0, 0.215), size: w * (0.42 - 0.022 * abs(k)), rx: 0.18 * sin(t * 0.8 + k * 0.3), ry: 0.35 * sin(t * 0.5 + k * 0.4), rz: k * open + 0.03 * sin(t * 0.7 + k), depth: 0.10, light: t * 0.35 + k * 0.4)
        }
        let glow = spot(s, 0, -0.02)
        return World([-3, 3, -2, 2, -1, 1, 0].map(petal) + [Slab(shape: Shape2D.swell(t * 0.9, 0.045, 0.13), tint: .blue, at: spot(s, 0, 0.225), size: w * 0.43, depth: 0.08, light: 0.6 * sin(t * 0.5))],
                     rays: Rays(from: glow, length: w * 0.6, count: 11, tints: [.magenta, .orange, .violet], t: t, strength: 0.34))
    }

    /// Бабочка.
    static func butterfly(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, size = w * 0.31, flap = 0.62 + 0.42 * sin(t * 1.8), rz = 0.16 * sin(t * 0.7), o = spot(s, 0.03 * sin(t * 0.5), 0.005 + 0.016 * sin(t * 1.8 + 1.2))
        let wings = [-1.0, 1].flatMap { side -> [Slab] in
            func mine(_ c: Shape2D.Contours) -> Shape2D.Contours { side < 0 ? Shape2D.flipped(c) : c }
            func part(_ c: Shape2D.Contours, _ tint: Tint, _ depth: Double, _ lag: Double) -> Slab { Slab(shape: mine(c), tint: tint, at: o, size: size, rx: 0.10 * sin(t * 0.6), ry: side * (flap + lag), rz: rz, depth: depth, light: side * 0.6 * sin(t * 0.6)) }
            let lag = 0.12 * sin(t * 1.8 - 0.8)
            return [part(Shape2D.wingLow, .violet, 0.08, lag), part(Shape2D.wingTop, .magenta, 0.08, 0), part(Shape2D.moved(Shape2D.disc, 0.68, -0.56, 0.19), .orange, 0.12, 0), part(Shape2D.moved(Shape2D.disc, 0.46, 0.46, 0.14), .cyan, 0.12, lag)]
        }
        return World(wings + [Slab(shape: Shape2D.moved(Shape2D.lens, 0, 0.02, 0.62).map { $0.map { CGPoint(x: $0.x * 0.55, y: $0.y) } }, tint: .yellow, at: o, size: size, rx: 0.10 * sin(t * 0.6), rz: rz, depth: 0.20, light: t * 0.4)])
    }

    /// Комета рисует след из бусин.
    static func comet(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, tints: [Tint] = [.yellow, .orange, .orange, .red, .red, .magenta, .magenta, .magenta, .violet, .violet, .violet, .blue, .blue, .blue, .cyan, .cyan]
        func path(_ t: Double) -> CGPoint { spot(s, 0.30 * sin(t * 0.8), 0.19 * sin(t * 1.15 + 0.7)) }
        let trail = (1...16).reversed().map { i -> Slab in
            let k = Double(i)
            return Slab(shape: Shape2D.bead, tint: tints[i - 1], at: path(t - 0.11 * k), size: w * (0.062 - 0.0030 * k), rx: 0.5 * sin(t + k * 0.3), ry: 0.5 * sin(t * 0.8 + k * 0.3), depth: 0.4, light: t * 0.4 + k * 0.2, alpha: 1 - 0.042 * k)
        }
        return World(trail + [Slab(shape: Shape2D.star, tint: .yellow, at: path(t), size: w * 0.105, rx: 0.4 * sin(t * 0.8), ry: 0.4 * sin(t * 0.7), rz: t * 0.7, depth: 0.24, light: t * 0.5)],
                     rays: Rays(from: path(t), length: w * 0.45, count: 10, tints: [.yellow, .orange], t: t, strength: 0.34))
    }

    /// Затмение: луна медленно проходит мимо солнца.
    static func eclipse(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, sun = spot(s, 0, 0)
        return World([
            Slab(shape: Shape2D.flower(12), tint: .orange, at: sun, size: w * 0.270, rx: 0.2 * sin(t * 0.6), ry: 0.3 * sin(t * 0.5), rz: t * 0.18, depth: 0.10, light: t * 0.4),
            Slab(shape: Shape2D.disc, tint: .yellow, at: sun, size: w * 0.195, rx: 0.2 * sin(t * 0.6), ry: 0.3 * sin(t * 0.5), depth: 0.20, light: t * 0.5),
            Slab(shape: Shape2D.disc, tint: .blue, at: spot(s, 0.165 * sin(t * 0.5), -0.075 * sin(t * 0.5)), size: w * 0.170, rx: 0.3 * sin(t * 0.5), ry: 0.4 * sin(t * 0.45 + 1), depth: 0.22, light: -t * 0.35),
        ], halo: 0.7, rays: Rays(from: sun, length: w * 0.85, count: 15, tints: [.yellow, .orange, .red], t: t, strength: 0.52))
    }

    /// Галактика с тремя рукавами.
    static func galaxy(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, rx = 0.95 + 0.14 * sin(t * 0.4), ry = 0.22 * sin(t * 0.45), tints: [Tint] = [.yellow, .orange, .magenta, .magenta, .violet, .blue, .blue, .cyan]
        let stars = (0..<24).map { i -> Slab in
            let j = Double(i / 3), a = Double(i % 3) * 2 * .pi / 3 + j * 0.46 + t * 0.42, r = 0.090 + 0.044 * j, p = turned(r * cos(a), r * sin(a), 0, rx, ry)
            return Slab(shape: i % 5 == 4 ? Shape2D.spark : Shape2D.bead, tint: tints[i / 3], at: spot(s, p.x, p.y), size: w * (0.032 - 0.0016 * j) * (1 + 0.9 * p.z) * (i % 5 == 4 ? 1.4 : 1), rx: 0.4 * sin(t + a), ry: 0.5 * sin(t * 0.8 + j), depth: 0.4, light: t * 0.4 + a, z: p.z)
        }
        return World(stars + [Slab(shape: Shape2D.star, tint: .yellow, at: spot(s, 0, 0), size: w * 0.085, rx: 0.4 * sin(t * 0.7), ry: 0.4 * sin(t * 0.6), rz: t * 0.4, depth: 0.24, light: t)],
                     rays: Rays(from: spot(s, 0, 0), length: w * 0.5, count: 10, tints: [.yellow, .magenta, .violet], t: t, strength: 0.34))
    }

    /// Весы: на одной чаше сердце, на другой монеты.
    static func scales(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, a = 0.17 * sin(t * 0.8), arm = 0.25, top = -0.195
        var slabs = [Slab(shape: [Shape2D.poly([(-0.035, -0.94), (0.035, -0.94), (0.055, 0.82), (0.36, 0.98), (-0.36, 0.98), (-0.055, 0.82)])], tint: .violet, at: spot(s, 0, 0.055), size: w * 0.255, ry: 0.3 * sin(t * 0.5), depth: 0.12, light: t * 0.3),
                     Slab(shape: [Shape2D.poly([(-1, -0.04), (0, -0.09), (1, -0.04), (1, 0.04), (0, 0.09), (-1, 0.04)])], tint: .orange, at: spot(s, 0, top), size: w * arm, rz: a, depth: 0.14, light: t * 0.4)]
        for side in [-1.0, 1] {
            let x = side * arm * cos(a), y = top + side * arm * sin(a), swing = 0.07 * sin(t * 0.8 + 1)
            func down(_ r: Double) -> CGPoint { spot(s, x - sin(swing) * r, y + cos(swing) * r) }
            slabs.append(Slab(shape: [Shape2D.poly([(0, 0), (0.62, 1), (-0.62, 1)]), Shape2D.poly([(0, 0.14), (0.50, 0.94), (-0.50, 0.94)])], tint: .cyan, at: spot(s, x, y), size: w * 0.195, rz: swing, depth: 0.05, light: t * 0.4))
            slabs.append(side < 0 ? Slab(shape: Shape2D.heart, tint: .red, at: down(0.150), size: w * 0.060, ry: 0.5 * sin(t * 0.9), rz: swing, depth: 0.34, light: t)
                         : Slab(shape: Shape2D.coin, tint: .yellow, at: down(0.145), size: w * 0.055, ry: 0.6 * sin(t * 0.8), rz: swing, depth: 0.34, light: t))
            slabs.append(Slab(shape: Shape2D.moved(Shape2D.half, 0, 0.45), tint: .magenta, at: down(0.195), size: w * 0.120, rx: 0.2, ry: 0.2 * sin(t * 0.6), rz: swing, depth: 0.30, light: 0.5 * sin(t * 0.5) + side))
        }
        for i in slabs.indices where slabs[i].shape.count == 1 && slabs[i].tint.main == Tint.magenta.main { slabs[i].shape = slabs[i].shape.map { $0.map { CGPoint(x: $0.x, y: $0.y * 0.55) } } }
        return World(slabs)
    }

    /// Мишень и стрела, которая уже знает куда.
    static func target(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, rx = 0.35 * sin(t * 0.5), ry = 0.50 * sin(t * 0.45), tints: [Tint] = [.violet, .magenta, .orange], far = 0.195 + 0.040 * sin(t * 0.9), a = -0.80
        let rings = (0..<3).map { i -> Slab in
            let k = Double(i), p = turned(0, 0, 0.055 * k, rx, ry)
            return Slab(shape: Shape2D.ring(0.80 - 0.05 * k), tint: tints[i], at: spot(s, p.x - 0.03, p.y + 0.02), size: w * (0.270 - 0.078 * k), rx: rx, ry: ry, depth: 0.14, light: t * 0.4 + k)
        }
        let p = turned(0, 0, 0.165, rx, ry), hit = (x: p.x - 0.03, y: p.y + 0.02)
        return World(rings + [Slab(shape: Shape2D.heart, tint: .red, at: spot(s, hit.x, hit.y), size: w * 0.050 * (1 + 0.07 * sin(t * 1.8)), rx: rx, ry: ry, depth: 0.4, light: t),
                              Slab(shape: [Shape2D.poly([(0, 1), (0.16, 0.66), (0.05, 0.70), (0.05, -0.62), (0.20, -0.74), (0.20, -1), (0, -0.86), (-0.20, -1), (-0.20, -0.74), (-0.05, -0.62), (-0.05, 0.70), (-0.16, 0.66)])], tint: .cyan, at: spot(s, hit.x + far * cos(a), hit.y + far * sin(a)), size: w * 0.135, ry: 0.15 * sin(t * 0.7), rz: 0.77, depth: 0.14, light: t * 0.5)])
    }

    /// Компас ищет свой север.
    static func compass(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, rx = 0.32 * sin(t * 0.5), ry = 0.45 * sin(t * 0.45 + 1), a = 0.55 + 0.75 * sin(t * 0.6) + 0.18 * sin(t * 1.5), o = spot(s, 0, 0)
        func part(_ shape: Shape2D.Contours, _ tint: Tint, _ rz: Double, _ depth: Double) -> Slab { Slab(shape: shape, tint: tint, at: o, size: w * 0.285, rx: rx, ry: ry, rz: rz, depth: depth, light: t * 0.4 + rz * 0.3) }
        return World([part(Shape2D.ring(0.86), .blue, 0, 0.24), part(Shape2D.moved(Shape2D.spark, 0, 0, 0.70, turn: .pi / 4), .violet, 0, 0.06),
                      part([Shape2D.poly([(0, -0.82), (0.17, 0), (-0.17, 0)])], .red, a, 0.16), part([Shape2D.poly([(0, 0.82), (0.17, 0.02), (-0.17, 0.02)])], .cyan, a, 0.16), part(Shape2D.moved(Shape2D.disc, 0, 0, 0.09), .yellow, a, 0.30)])
    }

    /// Чашка, над которой вьётся пар.
    static func cup(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, ry = 0.35 * sin(t * 0.55), rz = 0.05 * sin(t * 0.7)
        let steam = (0..<3).map { i -> Slab in
            let k = Double(i)
            return Slab(shape: Shape2D.ribbon(-t * 1.3 + k * 1.6, 0.30, 0.12), tint: [Tint.violet, .cyan, .blue][i], at: spot(s, (k - 1) * 0.085, 0.015), size: w * (0.27 + 0.02 * sin(t * 0.8 + k)), ry: 0.3 * sin(t * 0.6 + k), rz: .pi, depth: 0.06, light: t * 0.4 + k, alpha: 0.85)
        }
        return World(steam + body([(Shape2D.moved(Shape2D.ring(0.60), 0.66, -0.06, 0.30), .orange, 0.14), ([Shape2D.oval(0, 0.66, 0.92, 0.11)], .violet, 0.12), (Shape2D.cup, .magenta, 0.30), (Shape2D.moved(Shape2D.heart, 0, 0.06, 0.22), .yellow, 0.38)],
                                  spot(s, -0.015, 0.125), w * 0.265, rx: 0.08 * sin(t * 0.6), ry: ry, rz: rz, light: t * 0.35))
    }

    /// Книга листает сама себя.
    static func book(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, size = w * 0.335, o = spot(s, 0, 0.045), rz = 0.04 * sin(t * 0.6), tints: [Tint] = [.yellow, .orange, .magenta]
        func leaf(_ shape: Shape2D.Contours, _ tint: Tint, _ ry: Double, _ depth: Double, _ alpha: Double = 1, _ z: Double = 0) -> Slab {
            Slab(shape: shape, tint: tint, at: o, size: size, ry: ry, rz: rz, depth: depth, light: 0.4 * sin(t * 0.5) + ry * 0.3, alpha: alpha, z: z)
        }
        let cover: Shape2D.Contours = [Shape2D.poly([(0.01, -0.66), (0.96, -0.66), (0.96, 0.66), (0.01, 0.66)])], rest = 0.26 + 0.05 * sin(t * 0.7)
        let pages = (0..<3).map { i -> Slab in
            let b = belt(Double(i) / 3 + t * 0.10), a = -(rest + 0.10) - (.pi - 2 * rest - 0.20) * b.u
            return leaf(Shape2D.page, tints[i], a, 0.02, b.alpha, 1 + sin(-a))
        }
        let sparks = (0..<4).map { i -> Slab in
            let k = Double(i), b = belt(k / 4 + t * 0.08)
            return Slab(shape: Shape2D.spark, tint: i % 2 == 0 ? .cyan : .yellow, at: spot(s, 0.16 * sin(k * 2.4 + t * 0.3), -0.10 - 0.18 * b.u), size: w * 0.030, rz: t * 0.4 + k, depth: 0.3, light: t, alpha: b.alpha, z: 3)
        }
        return World([leaf(cover, .violet, -rest, 0.07), leaf(cover, .violet, rest - .pi, 0.07), leaf(Shape2D.page, .blue, -rest, 0.14), leaf(Shape2D.page, .blue, rest - .pi, 0.14)] + pages + sparks)
    }

    /// Письмо, из которого поднимается сердце.
    static func letter(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, size = w * 0.285, rz = 0.08 * sin(t * 0.7), ry = 0.32 * sin(t * 0.5), y = 0.115, top = 0.56 * 0.285
        let hinge = spot(s, top * sin(rz), y - top * cos(rz)), rise = -0.085 + 0.040 * sin(t * 0.9)
        func front(_ p: [(Double, Double)], _ tint: Tint, _ depth: Double) -> Slab { Slab(shape: [Shape2D.poly(p)], tint: tint, at: spot(s, 0, y), size: size, ry: ry, rz: rz, depth: depth, light: t * 0.35) }
        return World([
            Slab(shape: [Shape2D.poly([(-0.92, 0), (0.92, 0), (0, -0.66)])], tint: .violet, at: hinge, size: size, rx: 0.40 + 0.18 * sin(t * 0.7), ry: ry, rz: rz, depth: 0.06, light: t * 0.3),
            front([(-0.92, -0.56), (0.92, -0.56), (0.92, 0.56), (-0.92, 0.56)], .blue, 0.06),
            Slab(shape: Shape2D.heart, tint: .red, at: spot(s, 0, rise), size: w * 0.125, rx: 0.2 * sin(t * 0.6), ry: 0.5 * sin(t * 0.7), rz: 0.10 * sin(t * 0.8), depth: 0.28, light: t * 0.5),
            front([(-0.92, -0.54), (-0.92, 0.54), (0, -0.02)], .magenta, 0.12), front([(0.92, -0.54), (0.92, 0.54), (0, -0.02)], .magenta, 0.12), front([(-0.90, 0.58), (0.90, 0.58), (0, 0.04)], .orange, 0.18),
        ], rays: Rays(from: spot(s, 0, rise), length: w * 0.5, count: 10, tints: [.magenta, .red, .yellow], t: t, strength: 0.34))
    }

    /// Две большие кавычки.
    static func quotes(_ s: CGSize, _ t: Double) -> World {
        let w = s.width
        func mark(_ x: Double, _ tint: Tint, _ k: Double) -> Slab {
            Slab(shape: Shape2D.comma, tint: tint, at: spot(s, x, 0.018 * sin(t * 0.9 + k)), size: w * 0.235, rx: 0.25 * sin(t * 0.6 + k), ry: 0.55 * sin(t * 0.55 + k), rz: 0.12 * sin(t * 0.7 + k), depth: 0.30, light: t * 0.4 + k)
        }
        let dust = (0..<5).map { i -> Slab in
            let k = Double(i) * 2 * .pi / 5, a = t * 0.3 + k
            return Slab(shape: Shape2D.spark, tint: i % 2 == 0 ? .yellow : .violet, at: spot(s, 0.385 * cos(a), 0.235 * sin(a)), size: w * (0.030 + 0.009 * sin(t * 1.2 + k)), rz: t * 0.5 + k, depth: 0.3, light: t)
        }
        return World(dust + [mark(-0.145, .magenta, 0), mark(0.145, .cyan, 1.2)])
    }

    /// Пластинка.
    static func vinyl(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, rx = 0.62 + 0.10 * sin(t * 0.5), ry = 0.22 * sin(t * 0.45), o = spot(s, -0.03, 0.02), size = w * 0.315, tints: [Tint] = [.violet, .blue, .violet, .magenta]
        let grooves = (0..<4).map { i -> Slab in
            let r = 1 - 0.16 * Double(i)
            return Slab(shape: [Shape2D.polar(44) { _ in r }, Shape2D.polar(44) { _ in r - 0.135 }], tint: tints[i], at: o, size: size, rx: rx, ry: ry, depth: 0.05, light: t * (0.7 - 0.08 * Double(i)) + Double(i) * 0.7)
        }
        let arm = -0.46 + 0.07 * sin(t * 0.5)
        return World(grooves + [Slab(shape: Shape2D.moved(Shape2D.flower(5), 0, 0, 0.33), tint: .orange, at: o, size: size, rx: rx, ry: ry, rz: t * 0.8, depth: 0.09, light: t * 0.5), Slab(shape: Shape2D.moved(Shape2D.star, 0, 0, 0.15), tint: .yellow, at: o, size: size, rx: rx, ry: ry, rz: t * 0.8, depth: 0.16, light: t),
                                Slab(shape: [Shape2D.poly([(-0.035, 0), (0.035, 0), (0.03, 1), (0.10, 1.02), (0.06, 1.24), (-0.06, 1.24), (-0.03, 1)])] + Shape2D.moved(Shape2D.bead, 0, -0.08, 0.11), tint: .cyan, at: spot(s, 0.345, -0.145), size: w * 0.21, rx: 0.3, rz: -arm, depth: 0.14, light: t * 0.4)])
    }

    /// Ноты плывут по струнам.
    static func melody(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, tints: [Tint] = [.violet, .blue, .cyan, .blue, .violet]
        let strings = (0..<5).map { i -> Slab in
            let k = Double(i)
            return Slab(shape: Shape2D.thread(-t * 1.1 + k * 0.12, 0.10), tint: tints[i], at: spot(s, 0, (k - 2) * 0.070), size: w * 0.47, depth: 0.04, light: t * 0.3 + k)
        }
        let notes = (0..<3).flatMap { i -> [Slab] in
            let k = Double(i), b = belt(k / 3 + t * 0.055), x = -0.42 + 0.84 * b.u, o = spot(s, x, 0.047 * sin(x / 0.47 * 4 - t * 1.1) + [-0.05, 0.06, 0.0][i]), tint: Tint = [.yellow, .magenta, .orange][i]
            return [Shape2D.noteStem, Shape2D.notes].map { Slab(shape: $0, tint: tint, at: o, size: w * 0.130, rx: 0.2 * sin(t * 0.7 + k), ry: 0.40 * sin(t * 0.6 + k), rz: 0.14 * sin(t * 0.9 + k), depth: 0.20, light: t * 0.4 + k, alpha: b.alpha) }
        }
        return World(strings + notes)
    }

    /// Домино: волна наклона бежит по ряду.
    static func domino(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, tints: [Tint] = [.violet, .blue, .cyan, .green, .yellow, .orange, .red, .magenta]
        return World((0..<8).map { i in
            let k = Double(i), a = 0.16 + 0.50 * sin(t * 1.1 - k * 0.55), r = 0.185, x = (k - 3.5) * 0.084 - 0.05
            return Slab(shape: [Shape2D.box(0, 0, 0.17, 1, 0.10)], tint: tints[i], at: spot(s, x + sin(a) * r, 0.22 - cos(a) * r), size: w * r, ry: 0.45 + 0.15 * sin(t * 0.5), rz: a, depth: 0.60, light: 0.5 * sin(t * 0.6 + k * 0.4))
        })
    }

    /// Винтовая лестница к искре.
    static func stairs(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, tints: [Tint] = [.violet, .violet, .blue, .blue, .cyan, .cyan, .lime, .yellow, .orange, .red]
        var slabs = (0..<10).map { i -> Slab in
            let k = Double(i), a = t * 0.45 - k * 0.52
            return Slab(shape: [Shape2D.rect(0.5, 0.11).map { CGPoint(x: $0.x + 0.56, y: $0.y) }], tint: tints[i], at: spot(s, 0, 0.275 - 0.050 * k), size: w * (0.245 - 0.006 * k), rx: 0.10, ry: a, depth: 0.34, light: t * 0.3 + a, z: -sin(a))
        }
        let goal = spot(s, 0, -0.235 + 0.010 * sin(t * 0.9))
        slabs.append(Slab(shape: Shape2D.bar(0.05), tint: .magenta, at: spot(s, 0, 0.045), size: w * 0.245, depth: 0.10, light: t * 0.3))
        slabs.append(Slab(shape: Shape2D.star, tint: .yellow, at: goal, size: w * 0.072, ry: 0.5 * sin(t * 0.8), rz: t * 0.5, depth: 0.26, light: t, z: 2))
        return World(slabs, rays: Rays(from: goal, length: w * 0.5, count: 10, tints: [.yellow, .orange], t: t, strength: 0.32))
    }

    /// Вулкан выдыхает цветные искры.
    static func volcano(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, tints: [Tint] = [.yellow, .orange, .red, .magenta]
        let sparks = (0..<14).map { i -> Slab in
            let k = Double(i), b = belt(k * 0.357 + t * 0.15), side = 0.34 * sin(k * 2.4 + 0.5)
            return Slab(shape: i % 4 == 0 ? Shape2D.spark : Shape2D.bead, tint: tints[i % 4], at: spot(s, side * b.u, 0.04 - 0.98 * b.u * (1 - 0.72 * b.u) * (0.80 + 0.12 * sin(k * 1.3))), size: w * (i % 4 == 0 ? 0.040 : 0.026), rx: 0.5 * sin(t + k), ry: 0.5 * sin(t * 0.8 + k), rz: t * 0.5 + k, depth: 0.4, light: t, alpha: b.alpha)
        }
        let cone = body([([Shape2D.soft(Shape2D.poly([(-0.26, -0.62), (0.26, -0.62), (1, 0.62), (-1, 0.62)]), 1)], .violet, 0.24), ([Shape2D.soft(Shape2D.poly([(-0.24, -0.62), (0.24, -0.62), (0.34, -0.34), (0.20, -0.06), (0.10, -0.30), (-0.02, 0.22), (-0.16, -0.22), (-0.28, -0.10), (-0.36, -0.36)]), 1)], .orange, 0.32)],
                        spot(s, 0, 0.170), w * 0.265, ry: 0.35 * sin(t * 0.5), light: 0.5 * sin(t * 0.5))
        return World(sparks + cone, halo: 0.7, rays: Rays(from: spot(s, 0, 0), length: w * 0.5, count: 11, tints: [.orange, .red, .yellow], t: t, strength: 0.40))
    }

    /// Росток из монеты.
    static func sprout(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, lean = 0.05 * sin(t * 0.8)
        func leaf(_ y: Double, _ side: Double, _ r: Double, _ tint: Tint, _ k: Double) -> Slab {
            let up = 0.62 + 0.14 * sin(t * 1.0 + k), high = 0.20 - y
            return Slab(shape: side < 0 ? Shape2D.flipped(Shape2D.leaf) : Shape2D.leaf, tint: tint, at: spot(s, sin(lean) * high, y), size: w * r, rx: 0.25 * sin(t * 0.7 + k), ry: side * 0.30 * sin(t * 0.6 + k), rz: -side * up, depth: 0.14, light: t * 0.4 + k)
        }
        return World([Slab(shape: [Shape2D.poly([(-0.045, 0), (0.045, 0), (0.025, -1), (-0.025, -1)])], tint: .lime, at: spot(s, 0, 0.185), size: w * 0.345, rz: lean, depth: 0.08, light: t * 0.3),
                      leaf(0.10, 1, 0.20, .green, 0), leaf(0.05, -1, 0.215, .cyan, 1.2), leaf(-0.04, 1, 0.185, .lime, 2.2), leaf(-0.09, -1, 0.170, .green, 3.1),
                      Slab(shape: Shape2D.flower5, tint: .magenta, at: spot(s, sin(lean) * 0.38, -0.185), size: w * 0.080, rx: 0.3 * sin(t * 0.7), ry: 0.45 * sin(t * 0.6), rz: t * 0.35, depth: 0.26, light: t * 0.5),
                      Slab(shape: Shape2D.coin, tint: .yellow, at: spot(s, 0, 0.205), size: w * 0.205, rx: 1.16 + 0.06 * sin(t * 0.6), ry: 0.10 * sin(t * 0.5), depth: 0.22, light: t * 0.4)])
    }

    /// Два сцепленных кольца.
    static func linked(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, far = 0.118 + 0.016 * sin(t * 0.9), o = spot(s, 0, 0)
        func part(_ side: Double, _ shape: Shape2D.Contours, _ tint: Tint, _ z: Double) -> Slab {
            Slab(shape: shape, tint: tint, at: spot(s, side * far, side * 0.018 * sin(t * 0.7)), size: w * 0.215, rx: 0.22 * sin(t * 0.6), ry: 0.30 * sin(t * 0.5), depth: 0.20, light: t * 0.45 + side, z: z)
        }
        return World([part(-1, Shape2D.band(0.25, 2 * .pi - 1.75, 1, 0.76, 34), .orange, -1), part(1, Shape2D.ring(0.76), .magenta, 0), part(-1, Shape2D.band(-1.75, 0.25, 1, 0.76, 16), .orange, 1),
                      Slab(shape: Shape2D.spark, tint: .yellow, at: spot(s, -far, -0.205 - 0.018 * sin(t * 0.7)), size: w * (0.062 + 0.012 * sin(t * 1.3)), rz: 0.4 * sin(t * 0.6), depth: 0.3, light: t, z: 2)],
                     rays: Rays(from: o, length: w * 0.6, count: 11, tints: [.magenta, .orange, .yellow], t: t, strength: 0.32))
    }

    /// Камни в равновесии.
    static func stones(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, rows: [(Double, Double, Double, Tint)] = [(0.245, 0.230, 0.060, .violet), (0.140, 0.175, 0.052, .blue), (0.045, 0.130, 0.047, .cyan), (-0.038, 0.088, 0.040, .magenta)]
        var x = 0.0
        var slabs = rows.enumerated().map { i, r -> Slab in
            let k = Double(i)
            x += k * 0.010 * sin(t * 0.7 - k * 0.5)
            return Slab(shape: [Shape2D.oval(0, 0, 1, r.2 / r.1 * 0.96, 36)], tint: r.3, at: spot(s, x, r.0), size: w * r.1, ry: 0.35 * sin(t * 0.5 + k), rz: 0.06 * sin(t * 0.7 - k * 0.5) * (k + 0.4), depth: 0.5 * r.2 / r.1 + 0.2, light: t * 0.4 + k)
        }
        slabs.append(Slab(shape: Shape2D.heart, tint: .red, at: spot(s, x + 0.012 * sin(t * 0.7 - 2), -0.160 + 0.006 * sin(t * 0.9)), size: w * 0.085, ry: 0.6 * sin(t * 0.7), rz: 0.14 * sin(t * 0.7 - 2), depth: 0.28, light: t * 0.5))
        return World(slabs)
    }

    /// Сердце и его отражение в воде.
    static func mirror(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, y = -0.115 + 0.014 * sin(t * 0.9), ry = 0.50 * sin(t * 0.6), rz = 0.10 * sin(t * 0.7)
        let wet = Shape2D.heart.map { $0.map { CGPoint(x: $0.x + 0.09 * sin($0.y * 5 + t * 1.5), y: -$0.y * 0.92) } }
        return World([
            Slab(shape: wet, tint: .violet, at: spot(s, 0, 0.180 - 0.35 * y), size: w * 0.135, ry: ry, rz: -rz, depth: 0.14, light: -t * 0.4, alpha: 0.62),
            Slab(shape: Shape2D.thread(t * 1.2, 0.030), tint: .cyan, at: spot(s, 0, 0.062), size: w * 0.44, depth: 0.05, light: t * 0.3), Slab(shape: Shape2D.thread(-t * 0.9 + 1, 0.030), tint: .blue, at: spot(s, 0, 0.098), size: w * 0.36, depth: 0.05, light: t * 0.3),
            Slab(shape: Shape2D.heart, tint: .red, at: spot(s, 0, y), size: w * 0.175, rx: 0.2 * sin(t * 0.5), ry: ry, rz: rz, depth: 0.26, light: t * 0.4),
        ], rays: Rays(from: spot(s, 0, y), length: w * 0.5, count: 10, tints: [.red, .magenta], t: t, strength: 0.32))
    }

    /// Перо пишет светящуюся строку.
    static func quill(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, tints: [Tint] = [.yellow, .orange, .red, .magenta, .magenta, .violet, .violet, .blue, .blue, .cyan]
        func nib(_ t: Double) -> (x: Double, y: Double) { (-0.06 + 0.24 * sin(t * 0.55), 0.205 + 0.045 * sin(t * 2.0)) }
        let ink = (0..<20).reversed().map { i -> Slab in
            let k = Double(i), p = nib(t - 0.075 * k)
            return Slab(shape: Shape2D.bead, tint: tints[i / 2], at: spot(s, p.x, p.y), size: w * (0.021 - 0.0006 * k), depth: 0.4, light: t * 0.4 + k * 0.1, alpha: 1 - 0.046 * k)
        }
        let p = nib(t), rz = 0.52 + 0.08 * sin(t * 0.9), size = 0.265
        return World(ink + body([(Shape2D.vane(-1), .violet, 0.08), (Shape2D.vane(1), .magenta, 0.08), (Shape2D.quill, .yellow, 0.12)], spot(s, p.x + sin(rz) * 0.98 * size, p.y - cos(rz) * 0.98 * size), w * size, ry: 0.10 * sin(t * 0.7), rz: rz, light: t * 0.4))
    }

    /// Флаг на ветру.
    static func flag(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, size = w * 0.285, phase = t * 2.0, tints: [Tint] = [.red, .magenta, .violet], o = spot(s, -0.215, -0.20)
        return World([Slab(shape: [Shape2D.rect(0.028, 1)], tint: .cyan, at: spot(s, -0.225, 0.045), size: w * 0.265, ry: 0.2 * sin(t * 0.5), depth: 0.06, light: t * 0.3)]
                     + (0..<3).map { i in let k = Double(i); return Slab(shape: Shape2D.banner(phase, k * 0.31, (k + 1) * 0.31 - 0.015), tint: tints[i], at: o, size: size, ry: 0.22 * sin(t * 0.6), rz: 0.03 * sin(t * 0.7), depth: 0.09, light: 0.8 * sin(t * 0.6) + k * 0.4) }
                     + [Slab(shape: Shape2D.star, tint: .yellow, at: spot(s, 0.0, -0.068 + 0.0228 * sin(2.5 - phase)), size: w * 0.092, ry: 0.22 * sin(t * 0.6), rz: t * 0.3, depth: 0.28, light: t * 0.5),
                        Slab(shape: Shape2D.disc, tint: .orange, at: spot(s, -0.225, -0.245), size: w * 0.030, ry: 0.5 * sin(t * 0.8), depth: 0.5, light: t)])
    }

    /// Штурвал.
    static func helm(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, rz = 1.1 * sin(t * 0.45) + 0.25 * sin(t * 1.1), rx = 0.28 * sin(t * 0.5), ry = 0.40 * sin(t * 0.4 + 1), o = spot(s, 0, 0)
        func part(_ shape: Shape2D.Contours, _ tint: Tint, _ depth: Double) -> Slab { Slab(shape: shape, tint: tint, at: o, size: w * 0.295, rx: rx, ry: ry, rz: rz, depth: depth, light: t * 0.4) }
        let grips = (0..<8).map { i in Shape2D.moved([Shape2D.box(0, -0.86, 0.055, 0.13, 0.05)], 0, 0, 1, turn: Double(i) * .pi / 4)[0] }, bars = (0..<8).map { i in Shape2D.moved([Shape2D.box(0, -0.40, 0.035, 0.22, 0.02)], 0, 0, 1, turn: Double(i) * .pi / 4)[0] }
        return World([part(bars, .orange, 0.10), part(grips, .yellow, 0.16), part([Shape2D.polar(48) { _ in 0.74 }, Shape2D.polar(48) { _ in 0.58 }], .magenta, 0.20), part([Shape2D.polar(28) { _ in 0.21 }, Shape2D.polar(28) { _ in 0.09 }], .cyan, 0.26)])
    }

    /// Одуванчик отпускает семена.
    static func dandelion(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, cx = -0.075 + 0.010 * sin(t * 0.7), cy = -0.075, tints: [Tint] = [.cyan, .violet, .magenta]
        var slabs = [Slab(shape: [Shape2D.poly([(-0.025, -1), (0.025, -1), (0.035, 1), (-0.035, 1)])], tint: .green, at: spot(s, cx + 0.004, 0.11), size: w * 0.195, rz: 0.04 * sin(t * 0.7), depth: 0.06, light: t * 0.3)]
        func seed(_ x: Double, _ y: Double, _ a: Double, _ len: Double, _ i: Int, _ alpha: Double) -> [Slab] {
            [Slab(shape: Shape2D.bar(0.035), tint: .blue, at: spot(s, x + cos(a) * len / 2, y + sin(a) * len / 2), size: w * len / 2, rz: a + .pi / 2, depth: 0.05, light: t * 0.3, alpha: alpha),
             Slab(shape: Shape2D.spark, tint: tints[i % 3], at: spot(s, x + cos(a) * len, y + sin(a) * len), size: w * 0.036, rz: a + 0.3 * sin(t * 0.8 + Double(i)), depth: 0.3, light: t * 0.5, alpha: alpha)]
        }
        for i in 0..<13 { let k = Double(i); slabs += seed(cx, cy, k * 2 * .pi / 13 + 0.06 * sin(t * 0.8 + k), 0.150 + 0.026 * sin(k * 2.6 + t * 0.6), i, 1) }
        for i in 0..<3 {
            let k = Double(i), b = belt(k / 3 + t * 0.065)
            slabs += seed(0.08 + 0.27 * b.u, -0.03 - 0.20 * b.u + 0.05 * sin(b.u * 5 + k * 2), -0.6 + 0.4 * sin(t * 0.8 + k), 0.075, i + 1, b.alpha)
        }
        return World(slabs + [Slab(shape: Shape2D.disc, tint: .yellow, at: spot(s, cx, cy), size: w * 0.046, rx: 0.4 * sin(t * 0.7), ry: 0.5 * sin(t * 0.6), depth: 0.5, light: t * 0.5)])
    }

    /// Пирамида, у которой парит вершина.
    static func pyramid(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, gap = 0.014 + 0.010 * sin(t * 0.9), ry = 0.50 * sin(t * 0.5), tints: [Tint] = [.violet, .blue, .magenta]
        let floors = (0..<3).map { i -> Slab in
            let k = Double(i), low = 0.265 - 0.088 * k, high = low - 0.080, shift = -gap * k
            func wide(_ y: Double) -> Double { (y + 0.10) * 0.82 + 0.03 }
            return Slab(shape: [Shape2D.poly([(-wide(high), -0.040), (wide(high), -0.040), (wide(low), 0.040), (-wide(low), 0.040)]).map { CGPoint(x: $0.x / 0.30, y: $0.y / 0.30) }], tint: tints[i], at: spot(s, 0, (low + high) / 2 + shift), size: w * 0.30, rx: 0.08 * sin(t * 0.6), ry: ry + 0.10 * sin(t * 0.6 + k), depth: 0.42 - 0.07 * k, light: 0.7 * sin(t * 0.45) + k * 0.3)
        }
        let eye = spot(s, 0, -0.125 - 3 * gap)
        return World(floors + [Slab(shape: Shape2D.triangle, tint: .yellow, at: eye, size: w * 0.112, rx: 0.15 * sin(t * 0.6), ry: 0.7 * sin(t * 0.6), depth: 0.30, light: t * 0.5),
                               Slab(shape: Shape2D.moved(Shape2D.almond(1.2), 0, 0.22, 0.42), tint: .red, at: eye, size: w * 0.112, rx: 0.15 * sin(t * 0.6), ry: 0.7 * sin(t * 0.6), depth: 0.42, light: t)],
                     rays: Rays(from: eye, length: w * 0.65, count: 14, tints: [.yellow, .orange, .magenta], t: t, strength: 0.44))
    }

    /// Две половины одного круга.
    static func yinyang(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, a = t * 0.35, gap = 0.016 + 0.012 * sin(t * 0.9), rx = 0.35 * sin(t * 0.5), ry = 0.40 * sin(t * 0.45 + 1)
        func half(_ side: Double, _ tint: Tint, _ dot: Tint) -> [Slab] {
            let rz = a + (side < 0 ? .pi : 0), p = turned(cos(rz) * gap, sin(rz) * gap, 0, rx, ry)
            return body([(Shape2D.yin, tint, 0.20), (Shape2D.moved(Shape2D.disc, 0, -0.5, 0.17), dot, 0.36)], spot(s, p.x, p.y), w * 0.280, rx: rx, ry: ry, rz: rz, light: side * 0.8 + t * 0.35)
        }
        return World(half(1, .magenta, .yellow) + half(-1, .blue, .cyan))
    }

    /// От сердца расходятся волны.
    static func pulse(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, o = spot(s, 0, 0.01), tints: [Tint] = [.magenta, .violet, .orange, .violet], rx = 0.18 * sin(t * 0.5), ry = 0.30 * sin(t * 0.45)
        let echo = (0..<4).map { i -> Slab in
            let b = belt(Double(i) / 4 + t * 0.10)
            return Slab(shape: Shape2D.heartFrame, tint: tints[i], at: o, size: w * (0.10 + 0.235 * b.u), rx: rx, ry: ry, rz: 0.05 * sin(t * 0.6 + b.u * 2), depth: 0.12, light: t * 0.4 + b.u, alpha: b.alpha, z: -b.u)
        }
        return World(echo + [Slab(shape: Shape2D.heart, tint: .red, at: o, size: w * 0.105 * (1 + 0.07 * sin(t * 1.9)), rx: rx, ry: 0.5 * sin(t * 0.7), depth: 0.36, light: t * 0.5, z: 1)],
                     rays: Rays(from: o, length: w * 0.5, count: 10, tints: [.magenta, .red], t: t, strength: 0.30))
    }
}
