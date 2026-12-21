import SwiftUI

/// Ещё 21 мир. Правила те же: чистая функция от времени, всё движется непрерывно.
/// Координаты считаются от середины фигуры в долях ширины экрана: (0.1, -0.2) чуть правее и выше.
extension Worlds {
    static func spot(_ s: CGSize, _ x: Double, _ y: Double) -> CGPoint { CGPoint(x: s.width * (0.5 + x), y: s.height * 0.29 + s.width * y) }

    /// Бесконечная лента: `u` бежит от 0 до 1, у краёв предмет тает, поэтому возврат в начало не виден.
    static func belt(_ x: Double) -> (u: Double, alpha: Double) {
        let u = x - x.rounded(.down)
        func soft(_ v: Double) -> Double { let k = min(max(v, 0), 1); return k * k * (3 - 2 * k) }
        return (u, soft(u / 0.18) * soft((1 - u) / 0.18))
    }

    /// Две половины сердца дышат: то расходятся, то сходятся, между ними свет.
    static func heart(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, gap = 0.030 + 0.026 * sin(t * 1.1), o = spot(s, 0, 0)
        return World([
            Slab(shape: Shape2D.halfHearts[1], tint: .red, at: spot(s, -gap, 0.012 * sin(t * 0.8)), size: w * 0.285, rx: 0.2 * sin(t * 0.7), ry: 0.20 + 0.40 * sin(t * 0.6), rz: -1.6 * gap, depth: 0.22, light: t * 0.4),
            Slab(shape: Shape2D.halfHearts[0], tint: .magenta, at: spot(s, gap, -0.012 * sin(t * 0.8)), size: w * 0.285, rx: 0.2 * sin(t * 0.7 + 1), ry: -0.20 + 0.40 * sin(t * 0.6 + 0.5), rz: 1.6 * gap, depth: 0.22, light: t * 0.5 + 1),
            Slab(shape: Shape2D.star, tint: .yellow, at: o, size: w * (0.065 + 0.02 * sin(t * 1.1)), ry: 0.5 * sin(t), rz: t * 0.5, depth: 0.25, light: t),
        ], rays: Rays(from: o, length: w * 0.55, count: 10, tints: [.magenta, .red, .yellow], t: t, strength: 0.34))
    }

    /// Монеты поднимаются и переворачиваются в воздухе.
    static func coins(_ s: CGSize, _ t: Double) -> World {
        let w = s.width
        return World((0..<9).map { i in
            let k = Double(i), b = belt(k / 9 + t * 0.065)
            return Slab(shape: Shape2D.coin, tint: i % 3 == 1 ? .orange : .yellow, at: spot(s, 0.25 * sin(b.u * 5 + k * 2.4), 0.25 - 0.49 * b.u),
                        size: w * (0.088 + 0.022 * sin(k * 1.7)), rx: t * 0.9 + k, ry: 0.7 * sin(t * 0.8 + k), depth: 0.30, light: t * 0.5 + k, alpha: b.alpha, z: sin(k * 1.7))
        }, halo: 0.7)
    }

    /// Бриллиант из шести цветных граней, вокруг две искры.
    static func diamond(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, tints: [Tint] = [.cyan, .blue, .violet, .blue, .cyan, .magenta]
        var slabs = Shape2D.facets.enumerated().map { i, facet in
            Slab(shape: facet, tint: tints[i], at: spot(s, 0, -0.02), size: w * 0.285, rx: 0.22 * sin(t * 0.55), ry: 0.80 * sin(t * 0.7), rz: 0.10 * sin(t * 0.45), depth: 0.26, light: t * 0.5 + Double(i) * 0.5)
        }
        for k in [0.0, 3.4] {
            slabs.append(Slab(shape: Shape2D.star, tint: .yellow, at: spot(s, 0.33 * cos(t * 0.45 + k), 0.17 * sin(t * 0.45 + k) - 0.04), size: w * (0.036 + 0.012 * sin(t * 1.6 + k)), rz: t * 0.6, depth: 0.3, light: t))
        }
        return World(slabs)
    }

    /// Корона с тремя камнями.
    static func crown(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, o = spot(s, 0, 0.03 + 0.012 * sin(t * 0.9))
        func part(_ shape: Shape2D.Contours, _ tint: Tint, _ k: Double) -> Slab {
            Slab(shape: shape, tint: tint, at: o, size: w * 0.265, rx: 0.16 * sin(t * 0.6), ry: 0.75 * sin(t * 0.65), rz: 0.09 * sin(t * 0.5 + 1), depth: 0.22, light: t * 0.4 + k)
        }
        return World([
            part(Shape2D.crown, .yellow, 0), part(Shape2D.moved([Shape2D.rect(0.80, 0.11)], 0, 0.70), .orange, 1),
            part(Shape2D.moved(Shape2D.disc, -0.98, -0.58, 0.13), .magenta, 2), part(Shape2D.moved(Shape2D.disc, 0, -0.98, 0.15), .cyan, 3), part(Shape2D.moved(Shape2D.disc, 0.98, -0.58, 0.13), .magenta, 4),
        ], rays: Rays(from: spot(s, 0, 0), length: w * 0.62, count: 12, tints: [.yellow, .orange], t: t, strength: 0.32))
    }

    /// Ключ парит перед замочной скважиной.
    static func key(_ s: CGSize, _ t: Double) -> World {
        let w = s.width
        return World([
            Slab(shape: Shape2D.keyhole, tint: .violet, at: spot(s, 0, 0), size: w * 0.275, rx: 0.30 * sin(t * 0.5 + 1), ry: 0.40 * sin(t * 0.45), depth: 0.16, light: t * 0.35),
            Slab(shape: Shape2D.key, tint: .yellow, at: spot(s, 0.05 * sin(t * 0.7), 0.02 * sin(t * 0.9 + 1)), size: w * 0.24, rx: 0.25 * sin(t * 0.6), ry: 0.85 * sin(t * 0.75), rz: 0.55 + 0.22 * sin(t * 0.5), depth: 0.22, light: t * 0.5),
        ])
    }

    /// Дверь открывается, за ней свет, и в проёме танцует звезда.
    static func door(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, size = w * 0.285, open = 0.95 + 0.38 * sin(t * 0.7), yaw = 0.16 * sin(t * 0.45)
        let panel = spot(s, (-0.48 + 0.47 * cos(open)) * 0.285, 0)
        return World([
            Slab(shape: Shape2D.doorFrame, tint: .violet, at: spot(s, 0, 0), size: size, ry: yaw, depth: 0.16, light: t * 0.35),
            Slab(shape: Shape2D.star, tint: .yellow, at: spot(s, 0.045 + 0.02 * sin(t * 0.8), 0.06 * sin(t * 0.6)), size: w * 0.085, rx: 0.4 * sin(t * 0.8), ry: 0.5 * sin(t * 0.7), rz: t * 0.5, depth: 0.22, light: t),
            Slab(shape: Shape2D.doorPanel, tint: .blue, at: panel, size: size, ry: -open, depth: 0.10, light: t * 0.4 + 1),
            Slab(shape: Shape2D.moved(Shape2D.disc, 0.32, 0.06, 0.08), tint: .orange, at: panel, size: size, ry: -open, depth: 0.12, light: t),
        ], rays: Rays(from: spot(s, 0.03, 0), length: w * 0.62, count: 13, tints: [.yellow, .orange, .magenta], t: t, strength: 0.50))
    }

    /// Крылья из стеклянных перьев плавно машут, волна идёт от верхних к нижним.
    static func wings(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, lift = -0.018 * sin(t * 1.4 + 0.6), tints: [Tint] = [.cyan, .blue, .violet, .magenta, .orange]
        var slabs: [Slab] = []
        for i in (0..<5).reversed() {
            let k = Double(i), a = -1.02 + 0.36 * k + 0.30 * sin(t * 1.4 - 0.30 * k), len = 0.375 - 0.045 * k
            for side in [-1.0, 1.0] {
                let dx = side * cos(a), dy = sin(a)
                slabs.append(Slab(shape: Shape2D.feather, tint: tints[i], at: spot(s, side * 0.025 + dx * len / 2, 0.095 + lift + dy * len / 2), size: w * len / 2,
                                  ry: side * 0.35 * sin(t * 1.4 - 0.3 * k + 1), rz: side * (a - .pi / 2), depth: 0.14, light: side * 0.6 * sin(t * 0.7) + k * 0.3))
            }
        }
        slabs.append(Slab(shape: Shape2D.heart, tint: .red, at: spot(s, 0, 0.10 + lift), size: w * 0.062, ry: 0.6 * sin(t * 0.8), depth: 0.3, light: t))
        return World(slabs)
    }

    /// Двойная спираль: перекладины вращаются волной.
    static func helix(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, r = 0.21
        return World((0..<8).flatMap { i -> [Slab] in
            let a = t * 0.9 + Double(i) * 0.52, y = -0.245 + 0.07 * Double(i), near = sin(a)
            func ball(_ side: Double, _ tint: Tint) -> Slab {
                Slab(shape: Shape2D.disc, tint: tint, at: spot(s, side * r * cos(a), y), size: w * 0.037 * (1 - 0.28 * side * near), rx: 0.4, ry: a, depth: 0.5, light: t * 0.5, z: -side * near)
            }
            return [Slab(shape: Shape2D.rung, tint: i % 2 == 0 ? .violet : .blue, at: spot(s, 0, y), size: w * r, ry: a, depth: 0.10, light: t * 0.4 + a), ball(-1, .magenta), ball(1, .cyan)]
        })
    }

    /// Музыка: столбики бегут волной через всю радугу.
    static func equalizer(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, tints: [Tint] = [.violet, .blue, .cyan, .green, .lime, .yellow, .orange, .red, .magenta]
        return World((0..<9).map { i in
            let k = Double(i), tall = 0.20 + 0.78 * (0.5 + 0.5 * sin(t * 1.7 - k * 0.62 + 0.7 * sin(t * 0.5 + k * 0.4)))
            return Slab(shape: [Shape2D.rect(0.115, tall)], tint: tints[i], at: spot(s, (k - 4) * 0.083, 0), size: w * 0.245, ry: 0.55 * sin(t * 0.7 + k * 0.25), depth: 0.16, light: 0.6 * sin(t * 0.6 + k * 0.3))
        })
    }

    /// Месяц качается над облаками, рядом мерцают звёзды.
    static func moon(_ s: CGSize, _ t: Double) -> World {
        let w = s.width
        var slabs = [Slab(shape: Shape2D.crescent, tint: .yellow, at: spot(s, -0.02, -0.03), size: w * 0.235, rx: 0.2 * sin(t * 0.6), ry: 0.45 * sin(t * 0.5), rz: -0.45 + 0.16 * sin(t * 0.6), depth: 0.2, light: t * 0.3)]
        for (x, y, k) in [(0.10, -0.06, 0.0), (0.30, -0.17, 2.0), (0.27, 0.05, 4.0), (-0.32, -0.14, 5.2)] {
            slabs.append(Slab(shape: Shape2D.star, tint: .cyan, at: spot(s, x + 0.012 * sin(t * 0.7 + k), y + 0.012 * cos(t * 0.8 + k)), size: w * (0.040 + 0.015 * sin(t * 1.3 + k)), ry: 0.5 * sin(t + k), rz: t * 0.4 + k, depth: 0.3, light: t))
        }
        for (x, y, r, tint, k) in [(-0.17, 0.175, 0.125, Tint.violet, 0.0), (0.15, 0.195, 0.105, Tint.blue, 2.2)] {
            slabs.append(Slab(shape: Shape2D.half, tint: tint, at: spot(s, x + 0.045 * sin(t * 0.45 + k), y), size: w * r, rx: 0.3 * sin(t * 0.6 + k), ry: 0.4 * sin(t * 0.5 + k), rz: .pi, depth: 0.3, light: 0.5 * sin(t * 0.5) + k))
        }
        return World(slabs, rays: Rays(from: spot(s, -0.05, -0.03), length: w * 0.55, count: 9, tints: [.blue, .cyan], t: t, strength: 0.26))
    }

    /// Горы, за которыми по кругу ходит солнце.
    static func mountains(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, sun = spot(s, 0.20 * sin(t * 0.45), -0.07 - 0.115 * cos(t * 0.45))
        func peak(_ x: Double, _ y: Double, _ r: Double, _ tint: Tint, _ k: Double) -> Slab {
            Slab(shape: Shape2D.triangle, tint: tint, at: spot(s, x, y + 0.008 * sin(t * 0.8 + k)), size: w * r, rx: 0.14 * sin(t * 0.6 + k), ry: 0.50 * sin(t * 0.55 + k), depth: 0.20, light: 0.8 * sin(t * 0.45) + k * 0.2)
        }
        return World([
            Slab(shape: Shape2D.disc, tint: .orange, at: sun, size: w * 0.105, rx: 0.4 * sin(t * 0.7), ry: 0.4 * sin(t * 0.6), depth: 0.25, light: t * 0.5),
            peak(-0.20, 0.07, 0.185, .violet, 0), peak(0.20, 0.055, 0.205, .blue, 1.5), peak(0.01, 0.115, 0.165, .magenta, 3),
        ], rays: Rays(from: sun, length: w * 0.60, count: 13, tints: [.yellow, .orange, .red], t: t, strength: 0.42))
    }

    /// Туннель из рамок летит навстречу.
    static func tunnel(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, tints: [Tint] = [.violet, .blue, .cyan, .magenta, .orange, .red, .magenta]
        func bend(_ u: Double) -> CGPoint { spot(s, 0.07 * sin(t * 0.5) * (1 - u), 0.04 * cos(t * 0.6) * (1 - u)) }
        var slabs = (0..<7).map { i -> Slab in
            let b = belt(Double(i) / 7 + t * 0.075)
            return Slab(shape: Shape2D.squareFrame, tint: tints[i], at: bend(b.u), size: w * 0.050 * exp(1.95 * b.u), rx: 0.15 * sin(t * 0.5), ry: 0.2 * sin(t * 0.6), rz: 0.2 + 0.9 * b.u + t * 0.08, depth: 0.25, light: t * 0.4 + b.u, alpha: b.alpha, z: b.u)
        }
        slabs.append(Slab(shape: Shape2D.star, tint: .yellow, at: bend(0), size: w * 0.042, rz: t * 0.6, depth: 0.3, light: t, z: -1))
        return World(slabs, rays: Rays(from: bend(0), length: w * 0.5, count: 9, tints: [.yellow, .magenta], t: t, strength: 0.26))
    }

    /// Башня из плит: этажи закручиваются и дышат.
    static func tower(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, step = 0.060 + 0.010 * sin(t * 0.8), tints: [Tint] = [.blue, .violet, .magenta, .red, .orange, .yellow]
        return World((0..<6).map { i in
            let k = Double(i)
            return Slab(shape: Shape2D.square, tint: tints[i], at: spot(s, 0, (2.5 - k) * step - 0.025), size: w * (0.225 - 0.015 * k), rx: 1.02 + 0.10 * sin(t * 0.5), ry: 0.10 * sin(t * 0.6), rz: t * 0.40 + k * 0.34 * sin(t * 0.35), depth: 0.13, light: t * 0.3 + k * 0.3)
        }, halo: 0.5)
    }

    /// Цепь, в которой одно место разошлось, и там искра.
    static func chain(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, tilt = -0.42 + 0.10 * sin(t * 0.5), gap = 0.036 + 0.022 * sin(t * 0.9)
        func along(_ d: Double) -> CGPoint { spot(s, d * cos(tilt), d * sin(tilt)) }
        var slabs = (0..<4).map { i -> Slab in
            let side = i < 2 ? -1.0 : 1.0, k = Double(i)
            return Slab(shape: Shape2D.link, tint: i % 2 == 0 ? .violet : .blue, at: along((k - 1.5) * 0.172 + side * gap), size: w * 0.118, rx: 0.25 * sin(t * 0.7 + k), ry: 0.45 * sin(t * 0.65 + k * 1.3),
                        rz: tilt + .pi / 2 + side * (0.5 * gap + 0.07 * sin(t * 0.8 + k)), depth: 0.24, light: t * 0.4 + k)
        }
        slabs.append(Slab(shape: Shape2D.star, tint: .yellow, at: along(0), size: w * (0.062 + 0.45 * gap), rx: 0.3 * sin(t), ry: 0.4 * sin(t * 0.8), rz: t * 0.7, depth: 0.22, light: t))
        return World(slabs, rays: Rays(from: along(0), length: w * 0.55, count: 11, tints: [.yellow, .orange], t: t, strength: 0.45))
    }

    /// Большая молния и две её тени.
    static func bolt(_ s: CGSize, _ t: Double) -> World {
        let w = s.width
        func one(_ x: Double, _ y: Double, _ r: Double, _ tint: Tint, _ k: Double) -> Slab {
            Slab(shape: Shape2D.bolt, tint: tint, at: spot(s, x + 0.015 * sin(t * 0.9 + k), y + 0.015 * cos(t * 0.7 + k)), size: w * r, rx: 0.3 * sin(t * 0.6 + k), ry: 0.7 * sin(t * 0.7 + k), rz: 0.14 * sin(t * 0.5 + k), depth: 0.24, light: t * 0.5 + k)
        }
        return World([one(-0.21, 0.02, 0.165, .violet, 2), one(0.21, -0.01, 0.185, .magenta, 4), one(0, 0, 0.265, .yellow, 0)],
                     rays: Rays(from: spot(s, 0, 0), length: w * 0.7, count: 12, tints: [.yellow, .violet, .magenta], t: t, strength: 0.42))
    }

    /// Песочные часы медленно переворачиваются, бусины текут внутри.
    static func hourglass(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, turn = t * 0.28, size = 0.235, sway = 0.35 * sin(t * 0.5)
        func inside(_ x: Double, _ y: Double) -> CGPoint { spot(s, (x * cos(turn) - y * sin(turn)) * cos(sway), x * sin(turn) + y * cos(turn)) }
        var slabs = [
            Slab(shape: Shape2D.hourglass, tint: .blue, at: spot(s, 0, 0), size: w * size, ry: sway, rz: turn, depth: 0.24, light: t * 0.3),
            Slab(shape: Shape2D.hourglassCaps, tint: .magenta, at: spot(s, 0, 0), size: w * size, ry: sway, rz: turn, depth: 0.34, light: t * 0.4),
        ]
        for i in 0..<10 {
            let k = Double(i), b = belt(k / 10 + t * 0.09), y = 2 * b.u - 1
            slabs.append(Slab(shape: Shape2D.disc, tint: i % 2 == 0 ? .yellow : .orange, at: inside(0.085 * sin(k * 2.4) * y * y, y * size * 0.74), size: w * 0.019, rx: t + k, ry: t * 0.8, depth: 0.5, light: t, alpha: b.alpha))
        }
        return World(slabs)
    }

    /// Круглые очки, в стёклах отражаются цветок и сердце.
    static func glasses(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, yaw = 0.55 * sin(t * 0.6), roll = 0.12 * sin(t * 0.75), size = 0.40, o = spot(s, 0, 0.01 * sin(t * 0.9))
        func part(_ shape: Shape2D.Contours, _ tint: Tint, _ depth: Double, _ alpha: Double = 1) -> Slab {
            Slab(shape: shape, tint: tint, at: o, size: w * size, rx: 0.2 * sin(t * 0.5), ry: yaw, rz: roll, depth: depth, light: t * 0.4, alpha: alpha)
        }
        func lens(_ side: Double) -> CGPoint { spot(s, side * 0.52 * size * cos(roll) * cos(yaw), side * 0.52 * size * sin(roll) + 0.01 * sin(t * 0.9)) }
        return World([
            part(Shape2D.lenses, .violet, 0.03, 0.75),
            Slab(shape: Shape2D.flower5, tint: .magenta, at: lens(-1), size: w * 0.082, rx: 0.4 * sin(t * 0.8), ry: yaw, rz: t * 0.5, depth: 0.2, light: t),
            Slab(shape: Shape2D.heart, tint: .red, at: lens(1), size: w * (0.072 + 0.006 * sin(t * 2)), rx: 0.3 * sin(t * 0.7), ry: t * 0.8, depth: 0.25, light: t),
            part(Shape2D.bridge, .orange, 0.10), part(Shape2D.rims, .yellow, 0.10),
        ], rays: Rays(from: o, length: w * 0.6, count: 10, tints: [.magenta, .violet, .yellow], t: t, strength: 0.26))
    }

    /// Улыбка: один глаз кольцо, другой звезда.
    static func smile(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, nod = 0.02 * sin(t * 0.8)
        return World([
            Slab(shape: Shape2D.mouth, tint: .magenta, at: spot(s, 0, -0.025 + nod), size: w * (0.265 + 0.008 * sin(t * 1.2)), rx: 0.35 * sin(t * 0.7), ry: 0.45 * sin(t * 0.6), rz: 0.14 * sin(t * 0.9), depth: 0.22, light: 0.8 * sin(t * 0.5)),
            Slab(shape: Shape2D.iris, tint: .cyan, at: spot(s, -0.145, -0.125 - nod), size: w * 0.088, rx: 0.6 * sin(t * 0.9), ry: 0.7 * sin(t * 0.7), depth: 0.3, light: t * 0.6),
            Slab(shape: Shape2D.star, tint: .yellow, at: spot(s, 0.145, -0.125 + nod), size: w * 0.112, rx: 0.3 * sin(t * 0.8), ry: 0.4 * sin(t * 0.6), rz: t * 0.6, depth: 0.22, light: t * 0.5),
        ])
    }

    /// Бусины бегут по знаку бесконечности, среди них одно сердце.
    static func infinity(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, tints: [Tint] = [.magenta, .violet, .blue, .cyan]
        return World((0..<24).map { i in
            let a = t * 0.50 + Double(i) / 24 * 2 * .pi, near = sin(a), k = 0.37 / (1 + near * near)
            return Slab(shape: i == 0 ? Shape2D.heart : Shape2D.disc, tint: i == 0 ? .red : tints[(i / 3) % 4], at: spot(s, k * cos(a), 1.15 * k * near * cos(a)),
                        size: w * (i == 0 ? 0.084 : 0.037) * (1 + 0.25 * near), rx: 0.5 * sin(t + a), ry: i == 0 ? 0.6 * sin(t * 0.9) : 0.6 * sin(t * 0.8 + a), depth: 0.4, light: t * 0.5 + a, z: i == 0 ? near + 0.2 : near)
        })
    }

    /// Планета с кольцом и двумя лунами.
    static func planet(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, rx = 1.18 + 0.10 * sin(t * 0.5), ry = 0.50 + 0.28 * sin(t * 0.4)
        func moon(_ r: Double, _ a: Double, _ size: Double, _ tint: Tint) -> Slab {
            Slab(shape: Shape2D.disc, tint: tint, at: spot(s, r * (cos(a) * cos(ry) + sin(a) * sin(rx) * sin(ry)), r * sin(a) * cos(rx)), size: w * size * (1 + 0.25 * sin(a)), rx: 0.4, ry: a, depth: 0.5, light: t, z: 2 * sin(a))
        }
        return World([
            Slab(shape: Shape2D.ringBack, tint: .cyan, at: spot(s, 0, 0), size: w * 0.345, rx: rx, ry: ry, depth: 0.05, light: t * 0.4, z: -1),
            Slab(shape: Shape2D.disc, tint: .orange, at: spot(s, 0, 0), size: w * 0.185, rx: 0.3 * sin(t * 0.6), ry: 0.4 * sin(t * 0.5), depth: 0.30, light: t * 0.45),
            Slab(shape: Shape2D.ringFront, tint: .cyan, at: spot(s, 0, 0), size: w * 0.345, rx: rx, ry: ry, depth: 0.05, light: t * 0.4, z: 1),
            moon(0.40, t * 0.6, 0.040, .magenta), moon(0.27, -t * 0.8 + 2, 0.028, .lime),
        ], rays: Rays(from: spot(s, 0, 0), length: w * 0.55, count: 9, tints: [.orange, .violet], t: t, strength: 0.24))
    }

    /// Стая летит в одну сторону, а одна стрела в другую, и поток её обтекает.
    static func flock(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, rebel = (x: 0.10 * sin(t * 0.5), y: 0.05 * sin(t * 0.7)), tints: [Tint] = [.blue, .cyan, .violet]
        var slabs = (0..<15).map { i -> Slab in
            let row = Double(i % 5), k = Double(i), b = belt(Double(i / 5) / 3 + row * 0.13 + t * 0.06), x = -0.43 + 0.86 * b.u, y0 = (row - 2) * 0.105
            let dx = x - rebel.x, dy = y0 - rebel.y, push = exp(-(dx * dx + dy * dy) / 0.022) * 0.075 * dy / sqrt(dy * dy + 0.0012)
            return Slab(shape: Shape2D.arrow, tint: tints[(i + i / 5) % 3], at: spot(s, x, y0 + push + 0.008 * sin(t + k)), size: w * 0.052, rx: 0.3 * sin(t * 0.8 + k), ry: 0.4 * sin(t * 0.9 + k), rz: .pi / 2 + push * 3 + 0.08 * sin(t * 0.7 + k), depth: 0.3, light: t * 0.4, alpha: b.alpha)
        }
        slabs.append(Slab(shape: Shape2D.arrow, tint: .orange, at: spot(s, rebel.x, rebel.y), size: w * 0.135, rx: 0.5 * sin(t * 0.7), ry: 0.35 * sin(t * 0.6), rz: -.pi / 2 + 0.15 * sin(t * 0.7), depth: 0.24, light: t * 0.5))
        return World(slabs)
    }
}
