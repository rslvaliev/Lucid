import SwiftUI

/// Девяносто миров из светящегося стекла: девять здесь, остальные в MoreScenes.swift, NewScenesA.swift и NewScenesB.swift. Каждый мир: чистая функция от времени, отдаёт только геометрию.
/// `t` секунды. Про колёсико миры не знают: переход у всех один, его делает Page.
enum Worlds {
    static func make(_ picture: Picture, _ s: CGSize, _ t: Double) -> World {
        switch picture {
        case .drawn(let kind): make(kind, s, t)
        case .built(let i): dance(Built.all[i], i, s, t)
        case .lesson(let kind): make(kind, s, t)
        }
    }

    static func make(_ kind: SceneKind, _ s: CGSize, _ t: Double) -> World {
        switch kind {
        case .grid: grid(s, t)
        case .rings: rings(s, t)
        case .eye: eye(s, t)
        case .opart: opart(s, t)
        case .collage: collage(s, t)
        case .fire: fire(s, t)
        case .harmonograph: orbits(s, t)
        case .metronomes: metronomes(s, t)
        case .star: star(s, t)
        case .heart: heart(s, t)
        case .coins: coins(s, t)
        case .diamond: diamond(s, t)
        case .crown: crown(s, t)
        case .key: key(s, t)
        case .door: door(s, t)
        case .wings: wings(s, t)
        case .helix: helix(s, t)
        case .equalizer: equalizer(s, t)
        case .moon: moon(s, t)
        case .mountains: mountains(s, t)
        case .tunnel: tunnel(s, t)
        case .tower: tower(s, t)
        case .chain: chain(s, t)
        case .bolt: bolt(s, t)
        case .hourglass: hourglass(s, t)
        case .glasses: glasses(s, t)
        case .smile: smile(s, t)
        case .infinity: infinity(s, t)
        case .planet: planet(s, t)
        case .flock: flock(s, t)
        case .cards: cards(s, t)
        case .kite: kite(s, t)
        case .balloon: balloon(s, t)
        case .sailboat: sailboat(s, t)
        case .anchor: anchor(s, t)
        case .rocket: rocket(s, t)
        case .umbrella: umbrella(s, t)
        case .plane: plane(s, t)
        case .snow: snow(s, t)
        case .cubes: cubes(s, t)
        case .gears: gears(s, t)
        case .pawn: pawn(s, t)
        case .puzzle: puzzle(s, t)
        case .magnet: magnet(s, t)
        case .bulb: bulb(s, t)
        case .bell: bell(s, t)
        case .hat: hat(s, t)
        case .mask: mask(s, t)
        case .cat: cat(s, t)
        case .clock: clock(s, t)
        case .ladder: ladder(s, t)
        case .lighthouse: lighthouse(s, t)
        case .house: house(s, t)
        case .windmill: windmill(s, t)
        case .ferris: ferris(s, t)
        case .pendulum: pendulum(s, t)
        case .waves: waves(s, t)
        case .fish: fish(s, t)
        case .jellyfish: jellyfish(s, t)
        case .candle: candle(s, t)
        case .tree: tree(s, t)
        case .rain: rain(s, t)
        case .lotus: lotus(s, t)
        case .butterfly: butterfly(s, t)
        case .comet: comet(s, t)
        case .eclipse: eclipse(s, t)
        case .galaxy: galaxy(s, t)
        case .scales: scales(s, t)
        case .target: target(s, t)
        case .compass: compass(s, t)
        case .cup: cup(s, t)
        case .book: book(s, t)
        case .letter: letter(s, t)
        case .quotes: quotes(s, t)
        case .vinyl: vinyl(s, t)
        case .melody: melody(s, t)
        case .domino: domino(s, t)
        case .stairs: stairs(s, t)
        case .volcano: volcano(s, t)
        case .sprout: sprout(s, t)
        case .linked: linked(s, t)
        case .stones: stones(s, t)
        case .mirror: mirror(s, t)
        case .quill: quill(s, t)
        case .flag: flag(s, t)
        case .helm: helm(s, t)
        case .dandelion: dandelion(s, t)
        case .pyramid: pyramid(s, t)
        case .yinyang: yinyang(s, t)
        case .pulse: pulse(s, t)
        }
    }
}

private extension Worlds {
    static func middle(_ s: CGSize) -> CGPoint { CGPoint(x: s.width * 0.5, y: s.height * 0.29) }

    /// Строй стеклянных знаков, в котором бродит одна звезда и расталкивает порядок.
    static func grid(_ s: CGSize, _ t: Double) -> World {
        let w = s.width
        let shapes = [Shape2D.disc, Shape2D.triangle, Shape2D.flower4, Shape2D.half, Shape2D.bolt, Shape2D.arch, Shape2D.heart]
        let tints: [Tint] = [.violet, .cyan, .magenta, .green, .blue, .orange, .red]
        let rebel = CGPoint(x: w * (0.5 + 0.27 * sin(t * 0.55)), y: s.height * (0.29 + 0.10 * sin(t * 0.83 + 1)))
        var slabs: [Slab] = []
        for row in 0..<4 {
            for col in 0..<6 {
                let home = CGPoint(x: w * (0.10 + 0.16 * Double(col)), y: s.height * 0.065 + w * 0.165 * Double(row))
                let dx = home.x - rebel.x, dy = home.y - rebel.y, d = hypot(dx, dy), soft = sqrt(d * d + w * w * 0.004)
                let push = pow(max(0, 1 - d / (w * 0.34)), 1.5)
                let away = push * w * 0.17
                let k = row * 6 + col
                slabs.append(Slab(shape: shapes[(k * 3 + row) % shapes.count], tint: tints[(k * 2 + row) % tints.count],
                                  at: CGPoint(x: home.x + dx / soft * away, y: home.y + dy / soft * away),
                                  size: w * 0.064 * (1 - 0.25 * push),
                                  rx: push * 1.6, ry: t * 0.8 + Double(col + row) * 0.45, rz: push * 2, depth: 0.28))
            }
        }
        slabs.append(Slab(shape: Shape2D.star, tint: .yellow, at: rebel, size: w * 0.155, rx: 0.4 * sin(t * 0.9), ry: 0.6 * sin(t * 0.7),
                          rz: t * 0.5, depth: 0.2, light: t * 0.3))
        let rays = Rays(from: rebel, length: w * 0.5, count: 9, tints: [.yellow, .orange], t: t, strength: 0.30)
        return World(slabs, rays: rays)
    }

    /// Вложенные цветы вращаются навстречу друг другу, внутри сердце.
    static func rings(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, o = middle(s)
        return World([
            Slab(shape: Shape2D.flower6, tint: .violet, at: o, size: w * 0.33, rx: 0.55 * sin(t * 0.6), ry: 0.6 * sin(t * 0.47 + 1), rz: t * 0.22, depth: 0.14, light: t * 0.4),
            Slab(shape: Shape2D.flower5, tint: .magenta, at: o, size: w * 0.245, rx: 0.6 * sin(t * 0.7 + 2), ry: 0.65 * sin(t * 0.55), rz: -t * 0.3, depth: 0.16, light: t * 0.5 + 1),
            Slab(shape: Shape2D.flower4, tint: .orange, at: o, size: w * 0.165, rx: 0.6 * sin(t * 0.8 + 4), ry: 0.7 * sin(t * 0.6 + 3), rz: t * 0.42, depth: 0.18, light: t * 0.6 + 2),
            Slab(shape: Shape2D.heart, tint: .red, at: o, size: w * 0.085 * (1 + 0.08 * sin(t * 2.2)), rx: 0.3 * sin(t), ry: t * 0.9, depth: 0.3, light: t * 0.5),
        ])
    }

    /// Стеклянный глаз с лучами-ресницами. Взгляд всё время плывёт.
    static func eye(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, o = middle(s)
        let blink = pow(max(0, sin(t * 0.95)), 24)
        let open = (1 - 0.92 * blink)
        let tilt = 0.22 * sin(t * 0.6), yaw = 0.32 * sin(t * 0.8)
        let gaze = CGPoint(x: o.x + w * 0.10 * sin(t * 0.8), y: o.y + w * 0.035 * sin(t * 1.3 + 1))
        func squash(_ shape: Shape2D.Contours) -> Shape2D.Contours { shape.map { $0.map { CGPoint(x: $0.x, y: $0.y * min(1, open)) } } }
        let rays = Rays(from: o, length: w * 0.62, count: 16, tints: [.cyan, .blue, .violet], t: t, strength: 0.42)
        return World([
            Slab(shape: Shape2D.almond(open), tint: .blue, at: o, size: w * 0.385, rx: tilt, ry: yaw, rz: 0.05 * sin(t * 0.5), depth: 0.12, light: t * 0.35),
            Slab(shape: squash(Shape2D.iris), tint: .magenta, at: gaze, size: w * 0.155, rx: tilt, ry: yaw * 1.3, depth: 0.22, light: -t * 0.5),
            Slab(shape: squash(Shape2D.star), tint: .yellow, at: gaze, size: w * 0.07, rx: tilt, ry: yaw, rz: t * 0.4, depth: 0.2, light: t),
        ], rays: rays)
    }

    /// Две вертушки крутятся навстречу и собираются в новый узор.
    static func opart(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, o = middle(s)
        return World([
            Slab(shape: Shape2D.pinwheel, tint: .blue, at: o, size: w * 0.215, rx: 0.45 * sin(t * 0.6 + 1), ry: 0.55 * sin(t * 0.5), rz: t * 0.35, depth: 0.18, light: t * 0.4),
            Slab(shape: Shape2D.pinwheel, tint: .violet, at: o, size: w * 0.157, rx: 0.5 * sin(t * 0.7), ry: 0.6 * sin(t * 0.62 + 2), rz: -t * 0.5, depth: 0.2, light: t * 0.5 + 2),
            Slab(shape: Shape2D.disc, tint: .cyan, at: o, size: w * 0.055, rx: t * 0.9, ry: t * 0.6, depth: 0.4, light: t),
        ])
    }

    /// Коллаж: простые формы парят, кувыркаются и просвечивают друг через друга.
    static func collage(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, h = s.height
        func spot(_ x: Double, _ y: Double, _ k: Double) -> CGPoint {
            return CGPoint(x: w * x + w * 0.025 * sin(t * 0.8 + k), y: h * y + w * 0.025 * cos(t * 0.65 + k * 2))
        }
        return World([
            Slab(shape: Shape2D.disc, tint: .red, at: spot(0.39, 0.27, 0), size: w * 0.215, rx: 0.5 * sin(t * 0.6), ry: 0.6 * sin(t * 0.5 + 1), depth: 0.16, light: t * 0.4),
            Slab(shape: Shape2D.triangle, tint: .blue, at: spot(0.61, 0.33, 2), size: w * 0.235, rx: 0.5 * sin(t * 0.55 + 2), ry: 0.65 * sin(t * 0.6), rz: 0.35 * sin(t * 0.4), depth: 0.16, light: t * 0.5 + 1),
            Slab(shape: Shape2D.half, tint: .yellow, at: spot(0.59, 0.17, 4), size: w * 0.175, rx: 0.6 * sin(t * 0.7 + 1), ry: 0.5 * sin(t * 0.8), rz: t * 0.45, depth: 0.2, light: t * 0.4 + 2),
            Slab(shape: Shape2D.plank, tint: .magenta, at: spot(0.36, 0.42, 5), size: w * 0.20, rx: 0.7 * sin(t * 0.5 + 3), ry: 0.8 * sin(t * 0.65 + 1), rz: 1.25 + 0.3 * sin(t * 0.5), depth: 0.22, light: t * 0.6),
        ])
    }

    /// Пламя из стеклянных языков.
    static func fire(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, floorY = s.height * 0.535
        let tongues: [(x: Double, r: Double, tint: Tint, k: Double)] = [
            (0.28, 0.165, .magenta, 0), (0.72, 0.17, .red, 2.1), (0.40, 0.235, .red, 4.0), (0.61, 0.225, .orange, 5.2), (0.50, 0.185, .orange, 1.2), (0.50, 0.115, .yellow, 3.1),
        ]
        return World(tongues.map { f in
            let lift = 1 + 0.12 * sin(t * 1.7 + f.k) + 0.06 * sin(t * 2.9 + f.k * 2)
            let r = w * f.r * lift
            return Slab(shape: Shape2D.flame(0.42 * sin(t * 1.3 + f.k)), tint: f.tint, at: CGPoint(x: w * f.x, y: floorY - r),
                        size: r, rx: 0.12 * sin(t + f.k), ry: 0.55 * sin(t * 0.9 + f.k), depth: 0.16, light: 0.5 * sin(t * 0.8 + f.k))
        }, halo: 0.7)
    }

    /// Орбиты: кольца вращаются вокруг разных осей, как гироскоп.
    static func orbits(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, o = middle(s)
        let tints: [Tint] = [.cyan, .violet, .magenta, .orange]
        var slabs = (0..<4).map { i -> Slab in
            let k = Double(i)
            return Slab(shape: Shape2D.orbits[i], tint: tints[i], at: o, size: w * (0.335 - 0.065 * k),
                        rx: t * (0.42 + 0.08 * k) + k * 0.8, ry: t * (0.34 - 0.05 * k) + k * 1.1, depth: 0.10 + 0.04 * k, light: t * 0.5 + k)
        }
        slabs.append(Slab(shape: Shape2D.star, tint: .yellow, at: o, size: w * 0.075, ry: 0.6 * sin(t * 0.8), rz: t * 0.6, depth: 0.25, light: t))
        let rays = Rays(from: o, length: w * 0.45, count: 8, tints: [.yellow, .magenta], t: t, strength: 0.25)
        return World(slabs, rays: rays)
    }

    /// Строй метрономов в унисон и один жёлтый со своим ритмом.
    static func metronomes(_ s: CGSize, _ t: Double) -> World {
        let w = s.width, baseY = s.height * 0.53, len = s.height * 0.43
        func pair(_ i: Int, _ rebel: Bool) -> [Slab] {
            let a = rebel ? 0.46 * sin(t * 2.3 + 1) + 0.12 * sin(t * 3.7) : 0.24 * sin(t * 1.5)
            let foot = CGPoint(x: w * (0.5 + (Double(i) - 2) * 0.165), y: baseY)
            func up(_ k: Double) -> CGPoint { CGPoint(x: foot.x + sin(a) * len * k, y: foot.y - cos(a) * len * k) }
            let yaw = 0.5 * sin(t * 0.7 + (rebel ? 2 : 0))
            let tint: Tint = rebel ? .yellow : (i % 2 == 0 ? .violet : .blue)
            return [
                Slab(shape: Shape2D.pin, tint: tint, at: up(0.5), size: len * 0.5, ry: yaw, rz: a, depth: 0.09, light: 0.4 * sin(t * 0.6)),
                Slab(shape: rebel ? Shape2D.star : Shape2D.disc, tint: rebel ? .orange : .cyan, at: up(0.68), size: w * (rebel ? 0.12 : 0.058),
                     rx: rebel ? 0.4 * sin(t) : 0, ry: yaw, rz: rebel ? t * 0.7 : a, depth: 0.25, light: t * 0.4),
            ]
        }
        let calm = [0, 1, 2, 4].flatMap { pair($0, false) }
        return World(calm + pair(3, true))
    }

    /// Танцующая звезда с объёмными лучами.
    static func star(_ s: CGSize, _ t: Double) -> World {
        let w = s.width
        let o = CGPoint(x: w * (0.5 + 0.02 * sin(t * 1.1)), y: s.height * 0.29 + w * 0.02 * sin(t * 1.7))
        let rays = Rays(from: o, length: w * 0.95, count: 15, tints: [.yellow, .yellow, .orange, .red], t: t, strength: 0.62)
        let bits: [(Shape2D.Contours, Tint, Double)] = [(Shape2D.heart, .magenta, 0), (Shape2D.bolt, .cyan, 2.1), (Shape2D.triangle, .violet, 4.2)]
        var slabs = bits.map { shape, tint, k -> Slab in
            let a = t * 0.35 + k, far = w * 0.385
            return Slab(shape: shape, tint: tint, at: CGPoint(x: o.x + far * cos(a), y: o.y + far * 0.62 * sin(a)), size: w * 0.05,
                        rx: t * 0.7 + k, ry: t * 0.9 + k, depth: 0.3, light: t)
        }
        slabs.append(Slab(shape: Shape2D.star, tint: .yellow, at: o, size: w * 0.305, rx: 0.5 * sin(t * 0.7), ry: 0.6 * sin(t * 0.55 + 1),
                          rz: t * 0.16, depth: 0.15, light: t * 0.3))
        return World(slabs, halo: 0.75, rays: rays)
    }
}
