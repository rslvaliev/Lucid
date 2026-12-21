import SwiftUI

/// Миры с 31 по 60: вещи, которые куда-то зовут. Правила те же, что в MoreScenes.swift.
extension Worlds {
    /// Жёсткое тело из нескольких пластин: у них общий центр и общие повороты.
    static func body(_ parts: [(Shape2D.Contours, Tint, Double)], _ at: CGPoint, _ size: Double, rx: Double = 0, ry: Double = 0, rz: Double = 0, light: Double = 0, z: Double = 0) -> [Slab] {
        parts.enumerated().map { i, p in Slab(shape: p.0, tint: p.1, at: at, size: size, rx: rx, ry: ry, rz: rz, depth: p.2, light: light + 0.4 * Double(i), z: z) }
    }

    /// Куда на экране попадёт точка, если повернуть её так же, как пластину (сначала rx, потом ry).
    static func turned(_ x: Double, _ y: Double, _ z: Double, _ rx: Double, _ ry: Double) -> (x: Double, y: Double, z: Double) {
        let y2 = y * cos(rx) - z * sin(rx), z2 = y * sin(rx) + z * cos(rx)
        return (x * cos(ry) + z2 * sin(ry), y2, -x * sin(ry) + z2 * cos(ry))
    }

    /// Веер карт, который складывается и раскрывается.
    static func cards(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, tints: [Tint] = [.blue, .violet, .magenta, .red], signs = [Shape2D.bolt, Shape2D.spark, Shape2D.flower5, Shape2D.heart], marks: [Tint] = [.cyan, .yellow, .orange, .yellow]
        return World((0..<4).flatMap { i -> [Slab] in
            let k = Double(i), a = (k - 1.5) * (0.36 + 0.09 * sin(t * 0.7)) + 0.05 * sin(t * 0.5), o = spot(s, 0.30 * sin(a), 0.27 - 0.30 * cos(a))
            let ry = 0.32 * sin(t * 0.6 + k * 0.5), rx = 0.18 * sin(t * 0.5 + k * 0.4)
            return [Slab(shape: Shape2D.card, tint: tints[i], at: o, size: w * 0.195, rx: rx, ry: ry, rz: a, depth: 0.09, light: t * 0.4 + k * 0.5),
                    Slab(shape: signs[i], tint: marks[i], at: o, size: w * 0.070, rx: rx, ry: ry, rz: a, depth: 0.34, light: t * 0.5 + k)]
        })
    }

    /// Воздушный змей тянет за собой хвост из бантов.
    static func kite(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, size = 0.215, rz = 0.50 + 0.16 * sin(t * 0.7), x = 0.09 + 0.03 * sin(t * 0.6), y = -0.105 + 0.02 * sin(t * 0.9), tints: [Tint] = [.magenta, .orange, .violet, .yellow]
        let tip = (x: x - sin(rz) * size, y: y + cos(rz) * size)
        var slabs = (0..<5).map { i -> Slab in
            let k = Double(i + 1)
            return Slab(shape: Shape2D.bow, tint: [Tint.cyan, .blue, .violet, .magenta, .red][i], at: spot(s, tip.x - 0.045 * k + 0.012 * k * sin(t * 1.4 - k * 0.8), tip.y + 0.030 * k + 0.010 * k * cos(t * 1.4 - k * 0.8)), size: w * (0.040 - 0.003 * k),
                        rx: 0.5 * sin(t + k), ry: 0.4 * sin(t * 0.9 + k), rz: 0.8 + 0.5 * sin(t * 1.4 - k * 0.8), depth: 0.3, light: t * 0.5 + k)
        }
        slabs += body(Shape2D.kite.enumerated().map { ($1, tints[$0], 0.12) }, spot(s, x, y), w * size, rx: 0.30 * sin(t * 0.8), ry: 0.45 * sin(t * 0.65), rz: rz, light: t * 0.4)
        return World(slabs)
    }

    /// Воздушный шар из долек над облаками.
    static func balloon(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, o = spot(s, 0.02 * sin(t * 0.5), -0.025 + 0.018 * sin(t * 0.8)), cuts = [-1, -0.62, -0.20, 0.20, 0.62, 1.0], tints: [Tint] = [.magenta, .red, .orange, .yellow, .orange]
        func cloud(_ x: Double, _ y: Double, _ r: Double, _ tint: Tint, _ k: Double) -> Slab {
            Slab(shape: Shape2D.cloud, tint: tint, at: spot(s, x + 0.05 * sin(t * 0.4 + k), y), size: w * r, rx: 0.2 * sin(t * 0.6 + k), ry: 0.35 * sin(t * 0.5 + k), depth: 0.3, light: 0.6 * sin(t * 0.5 + k))
        }
        let parts = (0..<5).map { (Shape2D.envelope(cuts[$0] + 0.015, cuts[$0 + 1] - 0.015), tints[$0], 0.22) }
            + [([Shape2D.poly([(-0.34, 0.60), (-0.30, 0.60), (-0.13, 0.80), (-0.17, 0.80)]), Shape2D.poly([(0.30, 0.60), (0.34, 0.60), (0.17, 0.80), (0.13, 0.80)])], Tint.cyan, 0.08), ([Shape2D.box(0, 0.93, 0.19, 0.13, 0.05)], Tint.violet, 0.26)]
        return World([cloud(-0.31, 0.02, 0.105, .blue, 0)] + body(parts, o, w * 0.265, rx: 0.10 * sin(t * 0.6), ry: 0.45 * sin(t * 0.55), rz: 0.07 * sin(t * 0.8), light: t * 0.3) + [cloud(0.28, 0.17, 0.135, .violet, 2.4)])
    }

    /// Парусник на волнах.
    static func sailboat(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, roll = 0.13 * sin(t * 0.9)
        func wave(_ y: Double, _ tint: Tint, _ k: Double) -> Slab {
            Slab(shape: Shape2D.swell(t * 1.1 + k, 0.065, 0.24), tint: tint, at: spot(s, 0, y + 0.006 * sin(t * 0.8 + k)), size: w * 0.45, rx: 0.1 * sin(t * 0.5 + k), depth: 0.08, light: 0.6 * sin(t * 0.5 + k))
        }
        return World([Slab(shape: Shape2D.disc, tint: .orange, at: spot(s, 0.25 + 0.01 * sin(t * 0.5), -0.15), size: w * 0.085, rx: 0.4 * sin(t * 0.7), ry: 0.4 * sin(t * 0.6), depth: 0.25, light: t * 0.5), wave(0.125, .violet, 2)]
                     + body([(Shape2D.sailSmall, .yellow, 0.10), (Shape2D.sailBig, .magenta, 0.10), (Shape2D.hull, .red, 0.26)], spot(s, 0.02 * sin(t * 0.5), 0.03 + 0.012 * sin(t * 0.9 + 1)), w * 0.27, ry: 0.35 * sin(t * 0.6), rz: roll, light: t * 0.35)
                     + [wave(0.185, .blue, 0)])
    }

    /// Якорь и пузырьки.
    static func anchor(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, tints: [Tint] = [.blue, .violet, .yellow, .blue, .cyan]
        let bubbles = (0..<7).map { i -> Slab in
            let k = Double(i), b = belt(k / 7 + t * 0.07)
            return Slab(shape: Shape2D.bead, tint: i % 2 == 0 ? .cyan : .magenta, at: spot(s, 0.34 * sin(k * 2.4 + 0.5) + 0.02 * sin(t + k), 0.30 - 0.58 * b.u), size: w * (0.020 + 0.010 * sin(k * 1.9)), rx: 0.5 * sin(t + k), ry: 0.5 * sin(t * 0.8 + k), depth: 0.4, light: t * 0.5 + k, alpha: b.alpha)
        }
        return World(bubbles + body(Shape2D.anchor.enumerated().map { ($1, tints[$0], 0.20) }, spot(s, 0, 0.01 + 0.012 * sin(t * 0.8)), w * 0.275, rx: 0.15 * sin(t * 0.6), ry: 0.70 * sin(t * 0.6), rz: 0.16 * sin(t * 0.75), light: t * 0.4))
    }

    /// Ракета летит сквозь искры.
    static func rocket(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, rz = 0.48 + 0.09 * sin(t * 0.7), size = 0.235, x = 0.045 + 0.012 * sin(t * 0.9), y = -0.065 + 0.014 * sin(t * 1.1), dir = (x: sin(rz), y: -cos(rz))
        var slabs = (0..<8).map { i -> Slab in
            let k = Double(i), b = belt(k / 8 + t * 0.10), side = 0.25 * sin(k * 2.4 + 0.4), along = 0.26 - 0.55 * b.u
            return Slab(shape: Shape2D.spark, tint: i % 2 == 0 ? .cyan : .violet, at: spot(s, dir.x * along - dir.y * side, dir.y * along * 0.95 + dir.x * side * 0.5), size: w * 0.030, rz: t * 0.4 + k, depth: 0.3, light: t, alpha: b.alpha)
        }
        func fire(_ far: Double, _ r: Double, _ tint: Tint, _ k: Double) -> Slab {
            Slab(shape: Shape2D.flame(0.22 * sin(t * 2.2 + k)), tint: tint, at: spot(s, x - dir.x * far * size, y - dir.y * far * size), size: w * r * (1 + 0.10 * sin(t * 2.6 + k)), ry: 0.4 * sin(t), rz: rz + .pi, depth: 0.25, light: t * 0.5)
        }
        slabs += [fire(0.98, 0.098, .red, 0), fire(0.86, 0.062, .yellow, 1)]
        slabs += body([(Shape2D.rocketFins, .magenta, 0.12), (Shape2D.rocket, .violet, 0.34), (Shape2D.moved(Shape2D.disc, 0, -0.26, 0.15), .yellow, 0.44)], spot(s, x, y), w * size, ry: 0.45 * sin(t * 0.7), rz: rz, light: t * 0.4)
        return World(slabs)
    }

    /// Зонт, вокруг которого идёт дождь.
    static func umbrella(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, cuts = [-1, -0.64, -0.22, 0.22, 0.64, 1.0], tints: [Tint] = [.violet, .magenta, .red, .orange, .yellow]
        let drops = (0..<9).map { i -> Slab in
            let k = Double(i), b = belt(k * 0.37 + t * 0.13)
            return Slab(shape: Shape2D.drop, tint: i % 2 == 0 ? .cyan : .blue, at: spot(s, (k - 4) * 0.098, -0.30 + 0.60 * b.u), size: w * 0.026, ry: 0.5 * sin(t + k), depth: 0.4, light: t * 0.4, alpha: b.alpha)
        }
        let parts = [(Shape2D.crook, Tint.cyan, 0.08)] + (0..<5).map { (Shape2D.canopy(cuts[$0] + 0.012, cuts[$0 + 1] - 0.012), tints[$0], 0.20) }
        return World(drops + body(parts, spot(s, 0, -0.01 + 0.012 * sin(t * 0.9)), w * 0.275, rx: 0.15 * sin(t * 0.6), ry: 0.45 * sin(t * 0.55), rz: 0.16 * sin(t * 0.7), light: t * 0.35))
    }

    /// Бумажный самолёт и облака.
    static func plane(_ s: CGSize, _ t: Double) -> World {
        let w = s.width
        func cloud(_ k: Double, _ y: Double, _ r: Double, _ tint: Tint) -> Slab {
            let b = belt(k + t * 0.045)
            return Slab(shape: Shape2D.cloud, tint: tint, at: spot(s, 0.36 - 0.72 * b.u, y), size: w * r, rx: 0.2 * sin(t * 0.6 + k), ry: 0.3 * sin(t * 0.5 + k), depth: 0.3, light: 0.5 * sin(t * 0.5 + k), alpha: b.alpha)
        }
        return World([cloud(0, -0.15, 0.10, .blue), cloud(0.36, 0.16, 0.13, .violet), cloud(0.70, 0.02, 0.085, .cyan)]
                     + body([(Shape2D.dart[0], .yellow, 0.05), (Shape2D.dart[1], .orange, 0.05)], spot(s, 0.03 * sin(t * 0.6), 0.035 * sin(t * 0.8)), w * 0.275, rx: 0.45 * sin(t * 0.6), ry: 0.30 * sin(t * 0.5), rz: -0.32 + 0.16 * sin(t * 0.8 + 1), light: t * 0.4))
    }

    /// Большая снежинка и тихий снег.
    static func snow(_ s: CGSize, _ t: Double) -> World {
        let w = s.width
        let fall = (0..<9).map { i -> Slab in
            let k = Double(i), b = belt(k * 0.37 + t * 0.055)
            return Slab(shape: Shape2D.bead, tint: i % 3 == 0 ? .magenta : .violet, at: spot(s, (k - 4) * 0.10 + 0.02 * sin(t * 0.9 + k), -0.31 + 0.61 * b.u), size: w * (0.015 + 0.006 * sin(k * 2)), ry: 0.5 * sin(t + k), depth: 0.4, light: t, alpha: b.alpha)
        }
        return World(fall + [Slab(shape: Shape2D.flake, tint: .cyan, at: spot(s, 0, 0), size: w * 0.275, rx: 0.45 * sin(t * 0.6), ry: 0.55 * sin(t * 0.5 + 1), rz: t * 0.2, depth: 0.12, light: t * 0.4),
                             Slab(shape: Shape2D.flower6, tint: .blue, at: spot(s, 0, 0), size: w * 0.080, rx: 0.45 * sin(t * 0.6), ry: 0.55 * sin(t * 0.5 + 1), rz: -t * 0.3, depth: 0.5, light: t * 0.5)],
                     rays: Rays(from: spot(s, 0, 0), length: w * 0.5, count: 9, tints: [.cyan, .blue], t: t, strength: 0.22))
    }

    /// Куб из восьми кубиков дышит и поворачивается. Грани считаем сами: у каждой свой цвет и свой свет.
    static func cubes(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, rx = -0.55 + 0.14 * sin(t * 0.5), ry = 0.68 + 0.42 * sin(t * 0.45), far = 0.100 + 0.018 * sin(t * 0.8), half = 0.086
        let tints: [Tint] = [.violet, .magenta, .blue, .orange, .cyan, .red, .violet, .yellow]
        let sides: [((Double, Double) -> (Double, Double, Double), Double)] = [({ ($0, $1, 1) }, 0), ({ (1, $0, $1) }, 1.4), ({ (-1, $0, $1) }, 1.4), ({ ($0, -1, $1) }, -1.1), ({ ($0, 1, $1) }, -1.1)]
        return World((0..<8).flatMap { i -> [Slab] in
            let c = (x: i & 1 == 0 ? -far : far, y: i & 2 == 0 ? -far : far, z: i & 4 == 0 ? -far : far), p = turned(c.x, c.y, c.z, rx, ry)
            return sides.compactMap { side, light in
                let n = side(0, 0)
                guard turned(n.0, n.1, n.2, rx, ry).z > 0 else { return nil }
                let face = [(-1.0, -1.0), (1, -1), (1, 1), (-1, 1)].map { a, b -> CGPoint in let q = side(a, b), r = turned(q.0, q.1, q.2, rx, ry), k = 1 + 0.12 * r.z + 0.5 * p.z; return CGPoint(x: r.x * k, y: r.y * k) }
                return Slab(shape: [face], tint: tints[i], at: spot(s, p.x * (1 + 0.5 * p.z), p.y * (1 + 0.5 * p.z)), size: w * half, depth: 0.02, light: light + 0.5 * sin(t * 0.5 + Double(i) * 0.4), z: p.z)
            }
        })
    }

    /// Три шестерни в зацеплении.
    static func gears(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, a = t * 0.32, rx = 0.22 * sin(t * 0.5), ry = 0.25 * sin(t * 0.45)
        /// Зуб ведомой шестерни всегда попадает во впадину ведущей.
        func mesh(_ n: Double, _ dir: Double) -> Double { -(12 / n) * (a - dir) + dir + .pi + .pi / n }
        return World([
            Slab(shape: Shape2D.gear(12), tint: .violet, at: spot(s, -0.13, 0.025), size: w * 0.200, rx: rx, ry: ry, rz: a, depth: 0.22, light: t * 0.4),
            Slab(shape: Shape2D.gear(8), tint: .orange, at: spot(s, 0.135, -0.11), size: w * 0.133, rx: rx, ry: ry, rz: mesh(8, atan2(-0.135, 0.265)), depth: 0.32, light: t * 0.4 + 1),
            Slab(shape: Shape2D.gear(6), tint: .cyan, at: spot(s, 0.115, 0.145), size: w * 0.104, rx: rx, ry: ry, rz: mesh(6, atan2(0.12, 0.245)), depth: 0.40, light: t * 0.4 + 2),
            Slab(shape: Shape2D.heart, tint: .red, at: spot(s, -0.13, 0.025), size: w * 0.050 * (1 + 0.07 * sin(t * 2)), rx: rx, ry: 0.5 * sin(t * 0.8), depth: 0.4, light: t),
        ])
    }

    /// Пешка, над которой уже парит корона.
    static func pawn(_ s: CGSize, _ t: Double) -> World {
        let w = s.width
        func piece(_ x: Double, _ y: Double, _ r: Double, _ tint: Tint, _ k: Double) -> Slab {
            Slab(shape: Shape2D.pawn, tint: tint, at: spot(s, x, y), size: w * r, rx: 0.08 * sin(t * 0.6 + k), ry: 0.50 * sin(t * 0.6 + k), depth: 0.24, light: t * 0.4 + k)
        }
        return World([piece(-0.27, 0.12, 0.15, .blue, 2), piece(0.27, 0.12, 0.15, .violet, 4), piece(0, 0.085, 0.215, .magenta, 0),
                      Slab(shape: Shape2D.crown, tint: .yellow, at: spot(s, 0, -0.215 + 0.014 * sin(t * 1.1)), size: w * 0.092, rx: 0.2 * sin(t * 0.7), ry: 0.6 * sin(t * 0.8), depth: 0.3, light: t * 0.5)],
                     rays: Rays(from: spot(s, 0, -0.20), length: w * 0.55, count: 11, tints: [.yellow, .orange], t: t, strength: 0.34))
    }

    /// Четыре куска пазла сходятся в одно целое.
    static func puzzle(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, unit = 0.235, gap = 0.022 + 0.020 * sin(t * 0.9), far = unit / 2 + gap
        let pieces: [(Double, Double, [Double], Tint)] = [(-1, -1, [0, 1, 1, 0], .magenta), (1, -1, [0, 0, -1, -1], .orange), (-1, 1, [-1, -1, 0, 0], .violet), (1, 1, [1, 0, 0, 1], .cyan)]
        return World(pieces.enumerated().map { i, p in
            let k = Double(i)
            return Slab(shape: Shape2D.puzzle(p.2), tint: p.3, at: spot(s, p.0 * far, p.1 * far), size: w * unit, rx: 0.16 * sin(t * 0.6) + p.1 * gap * 3, ry: 0.22 * sin(t * 0.5) - p.0 * gap * 3, rz: gap * 2.2 * sin(k * 2.1 + 0.6), depth: 0.22, light: t * 0.4 + k * 0.6)
        })
    }

    /// Магнит притягивает сердца и искры.
    static func magnet(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, rz = 0.10 * sin(t * 0.7), shapes = [Shape2D.heart, Shape2D.coin, Shape2D.spark], tints: [Tint] = [.magenta, .yellow, .cyan]
        let caught = (0..<7).map { i -> Slab in
            let k = Double(i), b = belt(k / 7 + t * 0.08), side = i % 2 == 0 ? -1.0 : 1.0, x = side * (0.095 + 0.20 * abs(sin(k * 1.7)) * (1 - b.u) * (1 - b.u))
            return Slab(shape: shapes[i % 3], tint: tints[i % 3], at: spot(s, x, -0.30 + 0.25 * b.u), size: w * 0.044, rx: 0.6 * sin(t + k), ry: 0.7 * sin(t * 0.9 + k), rz: 0.5 * sin(t * 0.7 + k), depth: 0.3, light: t + k, alpha: b.alpha)
        }
        return World(caught + body([(Shape2D.horseshoe, .red, 0.30), (Shape2D.horseshoeTips, .cyan, 0.30)], spot(s, 0, 0.115), w * 0.215, rx: 0.15 * sin(t * 0.6), ry: 0.40 * sin(t * 0.55), rz: rz, light: t * 0.4),
                     rays: Rays(from: spot(s, 0, -0.06), length: w * 0.42, count: 9, tints: [.cyan, .magenta], t: t, strength: 0.26))
    }

    /// Лампа, внутри которой живёт молния.
    static func bulb(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, o = spot(s, 0, 0.005 + 0.012 * sin(t * 0.8)), rz = 0.14 * sin(t * 0.7), ry = 0.5 * sin(t * 0.6)
        return World(body([(Shape2D.bulb, .yellow, 0.26), (Shape2D.screw, .violet, 0.36)], o, w * 0.285, rx: 0.12 * sin(t * 0.5), ry: ry, rz: rz, light: t * 0.4)
                     + [Slab(shape: Shape2D.bolt, tint: .red, at: spot(s, 0.08 * sin(rz), -0.075 + 0.012 * sin(t * 0.8)), size: w * 0.090, ry: 0.7 * sin(t * 0.9), rz: rz, depth: 0.34, light: t)],
                     halo: 0.75, rays: Rays(from: spot(s, 0, -0.07), length: w * 0.70, count: 13, tints: [.yellow, .orange, .magenta], t: t, strength: 0.46))
    }

    /// Колокол качается, от него расходятся кольца звука.
    static func bell(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, hook = spot(s, 0, -0.235), swing = 0.34 * sin(t * 1.4)
        let sound = (0..<4).flatMap { i -> [Slab] in
            let b = belt(Double(i) / 4 + t * 0.16)
            return [0.0, .pi].map { side in Slab(shape: Shape2D.band(-0.55 + side, 0.55 + side, 1, 0.90, 14), tint: i % 2 == 0 ? .violet : .cyan, at: spot(s, 0, 0.01), size: w * (0.20 + 0.23 * b.u), ry: 0.15 * sin(t * 0.6), depth: 0.05, light: t * 0.4, alpha: b.alpha) }
        }
        return World(sound + [Slab(shape: Shape2D.moved(Shape2D.bead, 0, 1.24, 0.17), tint: .magenta, at: hook, size: w * 0.335, rz: 0.40 * sin(t * 1.4 - 0.7), depth: 0.3, light: t),
                              Slab(shape: Shape2D.bell, tint: .yellow, at: hook, size: w * 0.335, ry: 0.35 * sin(t * 0.6), rz: swing, depth: 0.34, light: 0.6 * sin(t * 0.5)),
                              Slab(shape: Shape2D.iris, tint: .orange, at: hook, size: w * 0.040, ry: 0.35 * sin(t * 0.6), depth: 0.4, light: t)])
    }

    /// Шляпа фокусника, из которой вылетает всё, кроме кролика.
    static func hat(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, shapes = [Shape2D.heart, Shape2D.spark, Shape2D.flower5, Shape2D.bolt, Shape2D.disc], tints: [Tint] = [.red, .yellow, .magenta, .orange, .cyan]
        let tricks = (0..<6).map { i -> Slab in
            let k = Double(i), b = belt(k / 6 + t * 0.075)
            return Slab(shape: shapes[i % 5], tint: tints[i % 5], at: spot(s, 0.30 * sin(k * 2.4 + 0.3) * b.u, 0.06 - 0.33 * b.u), size: w * (0.030 + 0.022 * b.u), rx: 0.6 * sin(t + k), ry: 0.6 * sin(t * 0.9 + k), rz: t * 0.5 + k, depth: 0.3, light: t + k, alpha: b.alpha, z: -1)
        }
        return World(tricks + body([(Shape2D.hat, .violet, 0.26), (Shape2D.hatBand, .magenta, 0.30), (Shape2D.brim, .blue, 0.16)], spot(s, 0, 0.135), w * 0.225, ry: 0.40 * sin(t * 0.6), rz: .pi + 0.14 * sin(t * 0.8), light: t * 0.4),
                     rays: Rays(from: spot(s, 0, 0.03), length: w * 0.5, count: 9, tints: [.magenta, .yellow], t: t, strength: 0.30))
    }

    /// Две маски медленно меняются настроением.
    static func mask(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, mood = sin(t * 0.6)
        func face(_ side: Double, _ mood: Double, _ tint: Tint, _ k: Double) -> Slab {
            Slab(shape: Shape2D.mask(mood), tint: tint, at: spot(s, side * 0.135, 0.035 * side + 0.014 * sin(t * 0.8 + k)), size: w * 0.215, rx: 0.15 * sin(t * 0.6 + k), ry: 0.45 * sin(t * 0.55 + k), rz: side * 0.16 + 0.07 * sin(t * 0.7 + k), depth: 0.18, light: t * 0.35 + k)
        }
        return World([face(-1, -mood, .blue, 2), face(1, mood, .yellow, 0)])
    }

    /// Кот смотрит и иногда моргает.
    static func cat(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, open = 1 - 0.9 * pow(max(0, sin(t * 0.8)), 24), gaze = 0.07 * sin(t * 0.7)
        func pair(_ shape: Shape2D.Contours, _ x: Double, _ y: Double, _ k: Double) -> Shape2D.Contours { Shape2D.moved(shape, -x, y, k) + Shape2D.moved(shape, x, y, k) }
        let pupil = Shape2D.bead.map { $0.map { CGPoint(x: $0.x, y: $0.y * open) } }
        let hairs: Shape2D.Contours = [-1.0, 1].flatMap { side in [-0.22, 0.0, 0.22].map { a in Shape2D.moved([Shape2D.rect(0.24, 0.014)], side * 0.86, 0.26 + a * 0.6, 1, turn: side * a)[0] } }
        return World(body([(Shape2D.cat, .violet, 0.22), (pair(Shape2D.almond(1.1 * open), 0.36, -0.04, 0.27), .lime, 0.28), (Shape2D.moved(pupil, -0.36 + gaze, -0.04, 0.11) + Shape2D.moved(pupil, 0.36 + gaze, -0.04, 0.11), .blue, 0.34), (Shape2D.moved(Shape2D.heart, 0, 0.24, 0.10), .magenta, 0.34), (hairs, .cyan, 0.04)],
                          spot(s, 0, 0.02), w * 0.305, rx: 0.14 * sin(t * 0.6), ry: 0.40 * sin(t * 0.5), rz: 0.13 * sin(t * 0.7), light: t * 0.3))
    }

    /// Часы, у которых стрелки идут, как им хочется.
    static func clock(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, rx = 0.30 * sin(t * 0.5), ry = 0.45 * sin(t * 0.45 + 1), o = spot(s, 0, 0)
        func part(_ shape: Shape2D.Contours, _ tint: Tint, _ rz: Double, _ depth: Double) -> Slab { Slab(shape: shape, tint: tint, at: o, size: w * 0.285, rx: rx, ry: ry, rz: rz, depth: depth, light: t * 0.4) }
        return World([part(Shape2D.ring(0.88), .violet, 0, 0.22), part(Shape2D.ticks, .cyan, 0, 0.10), part([Shape2D.box(0, -0.24, 0.055, 0.30, 0.05)], .magenta, -t * 0.22, 0.12),
                      part([Shape2D.box(0, -0.32, 0.038, 0.40, 0.035)], .orange, t * 0.75, 0.18), part(Shape2D.moved(Shape2D.star, 0, 0, 0.15), .yellow, t * 0.4, 0.28)])
    }

    /// Лестница к звезде.
    static func ladder(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, rz = 0.22 + 0.04 * sin(t * 0.7), goal = spot(s, 0.085 + 0.01 * sin(t * 0.7), -0.195 + 0.012 * sin(t * 0.9))
        func cloud(_ x: Double, _ y: Double, _ r: Double, _ tint: Tint, _ k: Double) -> Slab {
            Slab(shape: Shape2D.cloud, tint: tint, at: spot(s, x + 0.04 * sin(t * 0.45 + k), y), size: w * r, rx: 0.2 * sin(t * 0.6 + k), ry: 0.3 * sin(t * 0.5 + k), depth: 0.3, light: 0.5 * sin(t * 0.5 + k))
        }
        return World([Slab(shape: Shape2D.star, tint: .yellow, at: goal, size: w * 0.100, rx: 0.3 * sin(t * 0.8), ry: 0.4 * sin(t * 0.7), rz: t * 0.4, depth: 0.24, light: t * 0.5),
                      Slab(shape: Shape2D.ladder, tint: .orange, at: spot(s, 0, 0.085), size: w * 0.225, ry: 0.35 * sin(t * 0.6), rz: rz, depth: 0.12, light: t * 0.4),
                      cloud(-0.17, 0.235, 0.125, .violet, 0), cloud(0.16, 0.245, 0.11, .blue, 2.2)],
                     rays: Rays(from: goal, length: w * 0.6, count: 12, tints: [.yellow, .orange, .magenta], t: t, strength: 0.40))
    }

    /// Маяк: два луча ходят по кругу.
    static func lighthouse(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, size = 0.275, lamp = spot(s, 0, 0.02 - 0.66 * size)
        func level(_ a: Double, _ b: Double, _ y: Double, _ y2: Double) -> Shape2D.Contours { [Shape2D.poly([(-a, y), (a, y), (b, y2), (-b, y2)])] }
        let beams = [0.0, .pi].map { k -> Slab in
            let a = t * 0.55 + k
            return Slab(shape: Shape2D.beam, tint: .yellow, at: lamp, size: w * 0.40, ry: a, rz: 0.03 * sin(t * 0.6), depth: 0.06, light: 0.4 * sin(t * 0.5), alpha: 0.72, z: -sin(a))
        }
        return World(beams + body([(level(0.17, 0.215, -0.46, -0.04), .red, 0.34), (level(0.22, 0.265, 0, 0.42), .violet, 0.42), (level(0.27, 0.315, 0.46, 0.88), .red, 0.50), ([Shape2D.box(0, -0.66, 0.12, 0.15, 0.04)], .yellow, 0.26), ([Shape2D.poly([(0, -1.02), (0.21, -0.83), (-0.21, -0.83)])], .magenta, 0.30)],
                                  spot(s, 0, 0.02), w * size, ry: 0.35 * sin(t * 0.5), light: t * 0.3)
                     + [Slab(shape: Shape2D.swell(t, 0.05, 0.16), tint: .blue, at: spot(s, 0, 0.245), size: w * 0.43, depth: 0.08, light: 0.6 * sin(t * 0.5), z: 2)],
                     rays: Rays(from: lamp, length: w * 0.5, count: 9, tints: [.yellow, .orange], t: t, strength: 0.34))
    }

    /// Дом, из трубы которого поднимаются сердца.
    static func house(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, size = 0.265, ry = 0.40 * sin(t * 0.55)
        let hearts = (0..<5).map { i -> Slab in
            let k = Double(i), b = belt(k / 5 + t * 0.085)
            return Slab(shape: Shape2D.heart, tint: i % 2 == 0 ? .red : .magenta, at: spot(s, 0.13 * cos(ry) + 0.035 * sin(b.u * 6 + k) + 0.05 * b.u, -0.10 - 0.19 * b.u), size: w * (0.018 + 0.024 * b.u), ry: 0.6 * sin(t + k), rz: 0.3 * sin(t * 0.8 + k), depth: 0.3, light: t, alpha: b.alpha)
        }
        return World(hearts + body([([Shape2D.box(0.49, -0.50, 0.10, 0.24, 0.03)], .magenta, 0.22), ([Shape2D.box(0, 0.38, 0.74, 0.46, 0.06)], .violet, 0.26), (Shape2D.roof, .orange, 0.36), ([Shape2D.box(-0.30, 0.50, 0.18, 0.32, 0.05)], .yellow, 0.34), ([Shape2D.box(0.30, 0.30, 0.20, 0.17, 0.04)], .cyan, 0.34)],
                                   spot(s, 0, 0.055), w * size, rx: 0.10 * sin(t * 0.6), ry: ry, rz: 0.04 * sin(t * 0.7), light: t * 0.35))
    }

    /// Мельница.
    static func windmill(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, hub = spot(s, 0, -0.065), ry = 0.35 * sin(t * 0.5), tints: [Tint] = [.yellow, .orange, .magenta, .cyan]
        let mill = body([([Shape2D.poly([(-0.22, 0.12), (0.22, 0.12), (0.44, 1.30), (-0.44, 1.30)])], .violet, 0.36), ([Shape2D.box(0, 1.08, 0.12, 0.22, 0.05)], .blue, 0.44)], hub, w * 0.265, ry: ry, light: 0.6 * sin(t * 0.5))
        return World(mill + (0..<4).map { i in Slab(shape: Shape2D.blade, tint: tints[i], at: hub, size: w * 0.240, rx: 0.12 * sin(t * 0.6), ry: ry, rz: t * 0.55 + Double(i) * .pi / 2, depth: 0.10, light: t * 0.3 + Double(i)) }
                     + [Slab(shape: Shape2D.disc, tint: .red, at: hub, size: w * 0.034, ry: ry, depth: 0.7, light: t)])
    }

    /// Колесо обозрения.
    static func ferris(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, a = t * 0.26, ry = 0.28 * sin(t * 0.45), o = spot(s, 0, -0.035), tints: [Tint] = [.red, .orange, .yellow, .lime, .cyan, .blue, .violet, .magenta]
        var slabs = [Slab(shape: [Shape2D.poly([(-0.05, 0), (0.05, 0), (0.62, 1.24), (0.50, 1.24)]), Shape2D.poly([(0.05, 0), (-0.05, 0), (-0.62, 1.24), (-0.50, 1.24)])], tint: .blue, at: o, size: w * 0.245, ry: ry, depth: 0.14, light: 0.5 * sin(t * 0.5)),
                     Slab(shape: Shape2D.spokes, tint: .violet, at: o, size: w * 0.235, ry: ry, rz: a, depth: 0.06, light: t * 0.4), Slab(shape: Shape2D.ring(0.93), tint: .violet, at: o, size: w * 0.235, ry: ry, rz: a, depth: 0.14, light: t * 0.4)]
        slabs += (0..<8).map { i in
            let k = a + Double(i) * .pi / 4
            return Slab(shape: Shape2D.half, tint: tints[i], at: spot(s, 0.235 * cos(k) * cos(ry), -0.018 + 0.235 * sin(k)), size: w * 0.047, rx: 0.2, ry: ry, rz: 0.18 * sin(t * 1.1 + Double(i)), depth: 0.6, light: t * 0.4 + k)
        }
        return World(slabs + [Slab(shape: Shape2D.star, tint: .yellow, at: o, size: w * 0.055, ry: ry, rz: -a, depth: 0.3, light: t)])
    }

    /// Маятники разной длины то расходятся в веер, то снова идут вместе.
    static func pendulum(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, tints: [Tint] = [.yellow, .orange, .red, .magenta, .violet, .blue, .cyan, .green]
        var strings: [Slab] = [], balls: [Slab] = []
        for i in 0..<8 {
            let k = Double(i), len = 0.17 + 0.047 * k, a = 0.66 * sin(t * (1.72 - 0.075 * k) + 0.2 * k)
            func at(_ r: Double) -> CGPoint { spot(s, sin(a) * r, -0.29 + cos(a) * r) }
            strings.append(Slab(shape: Shape2D.bar(0.012), tint: tints[i], at: at(len / 2), size: w * len / 2, rz: -a, depth: 0.02, light: t * 0.3, alpha: 0.6))
            balls.append(Slab(shape: Shape2D.disc, tint: tints[i], at: at(len), size: w * (0.032 + 0.002 * k), rx: 0.4 * sin(t * 0.7 + k), ry: 0.5 * sin(t * 0.6 + k), depth: 0.5, light: t * 0.4 + k))
        }
        return World(strings + balls)
    }

    /// Солнце садится в цветные волны.
    static func waves(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, sun = spot(s, 0.03 * sin(t * 0.4), -0.085 + 0.02 * sin(t * 0.5)), tints: [Tint] = [.magenta, .violet, .blue, .cyan]
        return World([Slab(shape: Shape2D.disc, tint: .orange, at: sun, size: w * 0.175, rx: 0.3 * sin(t * 0.6), ry: 0.4 * sin(t * 0.5), depth: 0.2, light: t * 0.4)] + (0..<4).map { i in
            let k = Double(i)
            return Slab(shape: Shape2D.swell(t * (0.8 + 0.14 * k) * (i % 2 == 0 ? 1 : -1) + k * 1.7, 0.085, 0.27, 1.7), tint: tints[i], at: spot(s, 0, 0.005 + 0.062 * k), size: w * 0.455, rx: 0.10 * sin(t * 0.5 + k), ry: 0.06 * sin(t * 0.6 + k), depth: 0.08, light: 0.7 * sin(t * 0.45 + k))
        }, rays: Rays(from: sun, length: w * 0.6, count: 13, tints: [.yellow, .orange, .red], t: t, strength: 0.42))
    }

    /// Рыба плывёт против пузырьков.
    static func fish(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, ry = 0.28 * sin(t * 0.6), rz = 0.10 * sin(t * 0.8), size = 0.265, x = -0.045 + 0.03 * sin(t * 0.5), y = 0.025 * sin(t * 0.9)
        let air = (0..<7).map { i -> Slab in
            let k = Double(i), b = belt(k / 7 + t * 0.075)
            return Slab(shape: Shape2D.bead, tint: i % 2 == 0 ? .cyan : .violet, at: spot(s, -0.36 + 0.74 * b.u, 0.23 * sin(k * 2.4 + 0.8) - 0.04 * b.u), size: w * (0.022 + 0.009 * sin(k * 1.7)), ry: 0.5 * sin(t + k), depth: 0.4, light: t, alpha: b.alpha)
        }
        let tail = Slab(shape: Shape2D.tail, tint: .magenta, at: spot(s, x + 0.86 * size * cos(rz) * cos(ry), y + 0.86 * size * sin(rz)), size: w * 0.185, ry: ry + 0.55 * sin(t * 1.9), rz: rz, depth: 0.14, light: t * 0.4)
        return World(air + [tail] + body([(Shape2D.fin, .magenta, 0.14), (Shape2D.almond(1), .orange, 0.26), (Shape2D.band(-0.75, 0.75, 0.42, 0.34, 12).map { $0.map { CGPoint(x: $0.x - 0.72, y: $0.y) } }, .yellow, 0.32), (Shape2D.moved(Shape2D.iris, -0.60, -0.10, 0.11), .yellow, 0.40)],
                                         spot(s, x, y), w * size, rx: 0.12 * sin(t * 0.7), ry: ry, rz: rz, light: t * 0.35))
    }

    /// Медуза.
    static func jellyfish(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, beat = sin(t * 1.3), y = -0.075 - 0.018 * sin(t * 1.3 - 0.8), tints: [Tint] = [.blue, .magenta, .cyan, .magenta, .blue]
        let dome = Shape2D.dome.map { $0.map { CGPoint(x: $0.x * (1 + 0.07 * beat), y: $0.y * (1 - 0.07 * beat)) } }
        return World((0..<5).map { i in
            let k = Double(i)
            return Slab(shape: Shape2D.ribbon(-t * 1.6 + k * 0.8, 0.24, 0.085), tint: tints[i], at: spot(s, (k - 2) * 0.070 * (1 + 0.07 * beat), y), size: w * (0.32 - 0.03 * abs(k - 2)), ry: 0.3 * sin(t * 0.6 + k), rz: -(k - 2) * 0.07, depth: 0.06, light: t * 0.3 + k)
        } + [Slab(shape: dome, tint: .violet, at: spot(s, 0, y), size: w * 0.215, rx: 0.10 * sin(t * 0.7), ry: 0.30 * sin(t * 0.5), depth: 0.30, light: t * 0.4),
             Slab(shape: Shape2D.flower4, tint: .orange, at: spot(s, 0, y - 0.095), size: w * 0.070, rx: 0.3 * sin(t * 0.8), ry: 0.4 * sin(t * 0.6), rz: t * 0.3, depth: 0.3, light: t)])
    }

    /// Три свечи.
    static func candle(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, rows: [(x: Double, tall: Double, tint: Tint, k: Double)] = [(-0.19, 0.115, .blue, 2), (0.19, 0.085, .magenta, 4), (0, 0.155, .violet, 0)]
        return World(rows.flatMap { c -> [Slab] in
            let top = 0.30 - 2 * c.tall, sway = 0.30 * sin(t * 1.2 + c.k), r = 0.092 * (1 + 0.09 * sin(t * 1.7 + c.k))
            return [Slab(shape: [Shape2D.box(0, 0, 0.065 / c.tall, 1, 0.02 / c.tall)], tint: c.tint, at: spot(s, c.x, 0.30 - c.tall), size: w * c.tall, ry: 0.35 * sin(t * 0.5 + c.k), depth: 0.065 / c.tall, light: 0.5 * sin(t * 0.6 + c.k)),
                    Slab(shape: Shape2D.flame(sway), tint: .orange, at: spot(s, c.x, top - r - 0.004), size: w * r, ry: 0.4 * sin(t * 0.8 + c.k), depth: 0.2, light: 0.5 * sin(t + c.k)),
                    Slab(shape: Shape2D.flame(sway), tint: .yellow, at: spot(s, c.x, top - r * 0.62), size: w * r * 0.52, ry: 0.4 * sin(t * 0.9 + c.k), depth: 0.3, light: t)]
        }, halo: 0.75, rays: Rays(from: spot(s, 0, -0.08), length: w * 0.55, count: 10, tints: [.orange, .yellow], t: t, strength: 0.34))
    }
}
