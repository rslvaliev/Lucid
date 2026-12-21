import SwiftUI

/// Как движется собранный экран. Ни один танец не останавливается и не отскакивает.
enum Dance: String, CaseIterable {
    case orbit, spin, carousel, parade, fall, rise, ring, pair, echo, layers, binary, mobile, grid, helix, eight, fan, wave, swirl

    /// Сколько раз на экране сам предмет и сколько раз его спутник.
    var cast: (things: Int, friends: Int) {
        switch self {
        case .orbit: (1, 2)
        case .spin: (1, 3)
        case .carousel: (3, 1)
        case .parade: (3, 2)
        case .fall: (3, 3)
        case .rise: (1, 5)
        case .ring: (1, 7)
        case .pair: (2, 1)
        case .echo: (1, 2)
        case .layers: (1, 1)
        case .binary: (1, 1)
        case .mobile: (1, 2)
        case .grid: (5, 1)
        case .helix: (3, 3)
        case .eight: (1, 5)
        case .fan: (5, 0)
        case .wave: (5, 0)
        case .swirl: (1, 6)
        }
    }
}

/// Собранный экран: предмет, его маленький спутник, танец и сдвиг цветов. Список строится из текста в Shelf.swift.
struct Built {
    let thing: String, friend: String, dance: Dance, turn: Int
    let quotes: [(String, String?)]

    /// Предел нагрузки на один экран: сложные предметы не танцуют толпой, чтобы часы держали 60 кадров.
    static let budget = 900

    static let all: [Built] = {
        var out: [Built] = [], used: [Dance: Int] = [:], known: [String: Set<Dance>] = [:]
        for shelf in Shelf.all {
            // Предмет может вернуться на полку ещё раз: его прежние танцы и цвета не повторяются.
            var mine = known[shelf.thing] ?? []
            let met = mine.count
            for j in 0..<shelf.quotes.count / 2 {
                let friend = shelf.friends[j % shelf.friends.count], a = Things.all[shelf.thing]!, b = Things.all[friend]!
                // Самый редкий из подходящих танцев, который этот предмет ещё не танцевал.
                let free = Dance.allCases.filter { d in
                    !mine.contains(d) && (d != .layers || a.parts.count > 2) && d.cast.things * a.cost + d.cast.friends * b.cost <= budget
                }
                let n = out.count, all = Dance.allCases.count
                let dance = free.min { x, y in
                    func rank(_ d: Dance) -> Int { used[d, default: 0] * all + (Dance.allCases.firstIndex(of: d)! + n * 7) % all }
                    return rank(x) < rank(y)
                }!
                mine.insert(dance); used[dance, default: 0] += 1
                out.append(Built(thing: shelf.thing, friend: friend, dance: dance, turn: [0, 3 + n % 3, 6 + n % 2, 2][j + met], quotes: Array(shelf.quotes[j * 2 ..< j * 2 + 2])))
            }
            known[shelf.thing] = mine
        }
        return out
    }()
}

extension Thing {
    var cost: Int { weight + 30 * parts.count }

    /// Предмет в нужном месте. `spread` раздвигает детали вдоль взгляда, как на чертеже в разобранном виде.
    func put(_ at: CGPoint, _ size: Double, turn: Int, rx: Double = 0, ry: Double = 0, rz: Double = 0, light: Double = 0, alpha: Double = 1, z: Double = 0, spread: Double = 0) -> [Slab] {
        parts.enumerated().map { i, p in
            let o = Worlds.turned(0, 0, spread * (Double(i) - Double(parts.count - 1) / 2) * size, rx, ry)
            return Slab(shape: p.shape, tint: Self.wheel[(p.tint + turn) % Self.wheel.count], at: CGPoint(x: at.x + o.x, y: at.y + o.y), size: size,
                        rx: rx, ry: ry, rz: rz, depth: 0.18 + 0.03 * Double(i), light: light + 0.3 * Double(i), alpha: alpha, z: z)
        }
    }

    /// Самая большая деталь: её хватает, чтобы узнать предмет в отражении.
    var outline: Thing {
        var one = self
        one.parts = [parts.max { a, b in Self.area(a.shape) < Self.area(b.shape) }!]
        return one
    }
    private static func area(_ c: Shape2D.Contours) -> Double {
        let p = c.flatMap { $0 }
        return (p.map(\.x).max()! - p.map(\.x).min()!) * (p.map(\.y).max()! - p.map(\.y).min()!)
    }
}

extension Worlds {
    /// Один из восемнадцати танцев. Номер экрана сдвигает время и направление, чтобы одинаковые танцы не шли в ногу.
    static func dance(_ b: Built, _ number: Int, _ s: CGSize, _ time: Double) -> World {
        let a = Things.all[b.thing]!, f = Things.all[b.friend]!, w = s.width, turn = b.turn
        let way = number % 2 == 0 ? 1.0 : -1.0, t = time + Double(number % 23) * 1.7

        func big(_ x: Double, _ y: Double, _ size: Double, _ k: Double = 0, hue: Int = 0, rx: Double? = nil, ry: Double? = nil, rz: Double? = nil, alpha: Double = 1, z: Double = 0, spread: Double = 0) -> [Slab] {
            a.put(spot(s, x, y), w * size, turn: turn + hue, rx: rx ?? 0.20 * sin(t * 0.7 + k), ry: ry ?? 0.48 * sin(t * 0.6 + k * 1.3), rz: rz ?? 0.10 * sin(t * 0.5 + k), light: 0.8 * sin(t * 0.45 + k), alpha: alpha, z: z, spread: spread)
        }
        func small(_ x: Double, _ y: Double, _ size: Double, _ k: Double = 0, rz: Double? = nil, alpha: Double = 1, z: Double = 0) -> [Slab] {
            f.put(spot(s, x, y), w * size, turn: turn, rx: 0.30 * sin(t * 0.8 + k), ry: 0.60 * sin(t * 0.7 + k), rz: rz ?? 0.20 * sin(t * 0.6 + k * 1.7), light: 0.8 * sin(t * 0.5 + k), alpha: alpha, z: z)
        }

        switch b.dance {
        case .orbit:
            // Спутники облетают предмет по наклонной орбите: то спереди, то сзади.
            return World(big(0, 0, 0.235) + (0..<2).flatMap { i -> [Slab] in
                let u = way * t * 0.75 + Double(i) * .pi
                return small(0.36 * cos(u), 0.12 * sin(u) - 0.12 * cos(u), 0.066 * (1 + 0.25 * sin(u)), Double(i) * 2, z: sin(u))
            })
        case .spin:
            // Медленно вращается вокруг своей оси, спутники дрейфуют рядом.
            return World([(-0.34, -0.17), (0.35, -0.06), (-0.30, 0.19)].enumerated().flatMap { i, p in
                small(p.0 + 0.03 * sin(t * 0.6 + Double(i) * 2), p.1 + 0.035 * sin(t * 0.8 + Double(i)), 0.058, Double(i) * 1.4)
            } + big(0, 0, 0.25, rx: 0.16 * sin(t * 0.6), ry: way * t * 0.75, rz: 0.06 * sin(t * 0.5)))
        case .carousel:
            return World((0..<3).flatMap { i -> [Slab] in
                let u = way * t * 0.6 + Double(i) * 2 * .pi / 3
                return big(0.28 * cos(u), 0.06 + 0.085 * sin(u), 0.130 * (1 + 0.30 * sin(u)), Double(i), hue: i * 3, z: sin(u))
            } + small(0, -0.19 + 0.02 * sin(t * 0.9), 0.070))
        case .parade:
            return World((0..<5).flatMap { i -> [Slab] in
                let u = belt(t * 0.075 + Double(i) / 5), x = way * (u.u - 0.5) * 0.84, y = 0.075 * sin(t * 0.8 + Double(i) * 1.3)
                return i % 2 == 0 ? big(x, y, 0.118, Double(i), hue: i, alpha: u.alpha) : small(x, y, 0.070, Double(i), alpha: u.alpha)
            })
        case .fall:
            let lanes = [-0.31, 0.14, 0.34, -0.09, 0.24, -0.35]
            return World((0..<6).flatMap { i -> [Slab] in
                let k = Double(i), u = belt(t * 0.085 + k * 0.381), x = lanes[i] + 0.03 * sin(t * 0.7 + k), y = (u.u - 0.5) * 0.53
                return i % 2 == 0 ? big(x, y, 0.098, k, hue: i, rz: 0.4 * sin(t * 0.6 + k), alpha: u.alpha) : small(x, y, 0.058, k, rz: 0.6 * sin(t * 0.7 + k), alpha: u.alpha)
            })
        case .rise:
            let lanes = [-0.33, 0.30, -0.20, 0.36, 0.17]
            return World((0..<5).flatMap { i -> [Slab] in
                let k = Double(i), u = belt(t * 0.09 + k * 0.382)
                return small(lanes[i] + 0.035 * sin(t * 0.9 + k), 0.27 - 0.54 * u.u, 0.035 + 0.030 * u.u, k, alpha: u.alpha, z: -1)
            } + big(0.015 * sin(t * 0.5), 0.02 * sin(t * 0.8), 0.205))
        case .ring:
            return World((0..<7).flatMap { i -> [Slab] in
                let u = way * t * 0.4 + Double(i) * 2 * .pi / 7
                return small(0.33 * cos(u), 0.268 * sin(u), 0.050 + 0.006 * sin(t * 1.1 + Double(i) * 1.8), Double(i))
            } + big(0, 0, 0.172))
        case .pair:
            // Предмет и его отражение то сближаются, то расходятся.
            let gap = 0.205 + 0.035 * sin(t * 0.7), lean = 0.10 * sin(t * 0.8)
            return World(big(-gap, 0.05 + 0.03 * sin(t * 0.9), 0.168, ry: 0.42 + 0.25 * sin(t * 0.6), rz: lean) + big(gap, 0.05 - 0.03 * sin(t * 0.9), 0.168, 1, hue: 4, ry: .pi - 0.42 - 0.25 * sin(t * 0.6), rz: -lean)
                + small(0.03 * sin(t * 0.6), -0.20 + 0.025 * sin(t * 1.0), 0.072))
        case .echo:
            // Контур предмета расходится волнами, как круги по воде.
            let wave = a.outline, rx = 0.20 * sin(t * 0.7), ry = 0.48 * sin(t * 0.6), rz = 0.10 * sin(t * 0.5), glow = 0.8 * sin(t * 0.45)
            var slabs: [Slab] = []
            for i in 0..<3 {
                let u = belt(t * 0.13 + Double(i) / 3), size = w * (0.13 + 0.17 * u.u)
                slabs += wave.put(spot(s, 0, 0), size, turn: turn + 2 + i * 2, rx: rx, ry: ry, rz: rz, light: Double(i) + glow, alpha: 0.62 * u.alpha, z: -1 - u.u)
            }
            slabs += big(0, 0, 0.155)
            for side in [-1.0, 1.0] {
                let x = side * (0.35 + 0.015 * sin(t * 0.8)), y = -side * 0.17 + 0.03 * sin(t * 0.9 + side)
                slabs += small(x, y, 0.054, side)
            }
            return World(slabs)
        case .layers:
            // Предмет раскладывается на слои и собирается обратно.
            return World(big(0, 0, 0.215, rx: 0.34 + 0.12 * sin(t * 0.6), ry: way * (0.62 + 0.22 * sin(t * 0.5)), rz: 0.05 * sin(t * 0.7), spread: 0.95 / Double(a.parts.count) * (0.55 + 0.45 * sin(t * 0.8)))
                + small(-way * 0.34 + 0.02 * sin(t * 0.7), -0.18 + 0.03 * sin(t * 0.9), 0.062))
        case .binary:
            let u = way * t * 0.6
            return World(big(0.20 * cos(u), 0.075 * sin(u), 0.175 * (1 + 0.16 * sin(u)), z: sin(u)) + small(-0.21 * cos(u), -0.075 * sin(u), 0.135 * (1 - 0.16 * sin(u)), 1, z: -sin(u)))
        case .mobile:
            // Подвески качаются на нитях.
            let ropes: [(x: Double, long: Double)] = [(-0.29, 0.26), (0, 0.22), (0.29, 0.34)]
            return World(ropes.enumerated().flatMap { i, r -> [Slab] in
                let k = Double(i), swing = 0.17 * sin(t * 0.95 + k * 1.1), size = i == 1 ? 0.150 : 0.072, reach = r.long + size * 0.96
                let half = (r.long + 0.4) / 2, mid = r.long - half     // нить уходит далеко за верхний край: при подлёте не виден её конец
                let thread = Slab(shape: [Shape2D.rect(0.006 / half, 1)], tint: .violet, at: spot(s, r.x - sin(swing) * mid, -0.35 + cos(swing) * mid), size: w * half, rz: swing, depth: 0.03, light: 0.6 * sin(t * 0.5 + k))
                let x = r.x - sin(swing) * reach, y = -0.35 + cos(swing) * reach
                return [thread] + (i == 1 ? big(x, y, size, rx: 0, ry: 0.5 * sin(t * 0.6), rz: swing) : small(x, y, size, k, rz: swing))
            })
        case .grid:
            // Строй одинаковых, и один живёт по-своему.
            return World((0..<6).flatMap { i -> [Slab] in
                let c = Double(i % 3) - 1, r = Double(i / 3) - 0.5, k = -c * 0.7 - r * 0.9
                if i == number % 6 { return small(c * 0.28 + 0.035 * sin(t * 1.0), r * 0.275 + 0.03 * cos(t * 1.0), 0.112, 2, rz: 0.5 * sin(t * 0.8), z: 1) }
                return big(c * 0.28, r * 0.275 + 0.012 * sin(t * 0.8 + k), 0.094, k, rz: 0)
            })
        case .helix:
            return World((0..<6).flatMap { i -> [Slab] in
                let k = Double(i), u = way * t * 0.75 + k * 1.05, x = 0.27 * cos(u), y = (k / 5 - 0.5) * 0.46, z = sin(u)
                return i % 2 == 0 ? big(x, y, 0.092 * (1 + 0.24 * z), k, hue: i, z: z) : small(x, y, 0.066 * (1 + 0.24 * z), k, z: z)
            })
        case .eight:
            // Предмет ведёт за собой хвост из спутников по восьмёрке.
            return World((0..<6).reversed().flatMap { i -> [Slab] in
                let k = Double(i), u = way * t * 0.62 - k * 0.40 * way - (i == 0 ? 0 : 0.32 * way), x = 0.30 * sin(u), y = 0.155 * sin(2 * u)
                return i == 0 ? big(x, y, 0.140, z: 1) : small(x, y, 0.070 - 0.007 * k, k)
            })
        case .fan:
            return World((0..<5).flatMap { i -> [Slab] in
                let k = Double(i) - 2, angle = k * (0.40 + 0.09 * sin(t * 0.7)) + 0.06 * sin(t * 0.5)
                return big(0.34 * sin(angle), 0.22 - 0.36 * cos(angle), 0.104, k * 0.5, hue: i * 2, rz: angle)
            })
        case .wave:
            return World((0..<5).flatMap { i -> [Slab] in
                let k = Double(i) - 2
                return big(k * 0.188, 0.135 * sin(t * 0.95 - k * 0.85 * way), 0.092, k, hue: i * 2, rz: 0.16 * cos(t * 0.95 - k * 0.85 * way))
            })
        case .swirl:
            return World((0..<6).flatMap { i -> [Slab] in
                let k = Double(i), u = belt(t * 0.085 + k / 6), r = 0.35 - 0.19 * u.u, v = way * (u.u * 4.2 + k * 2 * .pi / 6 * 5)
                return small(r * cos(v), 0.82 * r * sin(v), 0.064 - 0.026 * u.u, k, alpha: u.alpha, z: -1)
            } + big(0, 0, 0.150))
        }
    }
}
