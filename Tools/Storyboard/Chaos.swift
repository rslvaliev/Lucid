// Сцена 6: «One must have chaos within to give birth to a dancing star.»
// Весь кадр зависит только от времени, поэтому из одной функции выходят и кадры раскадровки, и ролик.
import SwiftUI
@testable import Engine

@MainActor enum Chaos {
    static let length = 4.0
    static func soft(_ a: Double, _ b: Double, _ t: Double) -> Double { let x = min(max((t - a) / (b - a), 0), 1); return x * x * x * (x * (6 * x - 15) + 10) }
    static func fly(_ a: Double, _ b: Double, _ t: Double) -> Double { let x = min(max((t - a) / (b - a), 0), 1); return 1 - pow(1 - x, 3) }

    /// Вылет из двери: камера догоняет кадр и дальше продолжает чуть ехать.
    static func camera(_ t: Double) -> Double { exp(-2.6 * exp(-6 * t)) * (1 + 0.09 * t) }
    /// Насколько хаос стянулся в центр.
    static func pull(_ t: Double) -> Double { soft(1.15, 2.15, t) }
    static func swirl(_ t: Double) -> Double { 0.75 * t + 3.2 * pow(pull(t), 1.4) }
    /// Конец сцены: слова уходят мимо камеры.
    static func leave(_ t: Double) -> Double { exp(1.9 * pow(max(t - 3.45, 0) / 0.55, 2.4)) }

    /// Все предметы приложения. Телефона и часов в ролике нет, их места занимают другие фигуры.
    static let kit = Things.all.keys.sorted().map { ["phone": "sunflower", "watch": "butterfly"][$0] ?? $0 }
    static func debris(_ t: Double, front: Bool) -> [Slab] {
        let reach = camera(t) * (1 - pull(t)) + (t > 1.8 ? 1 - exp(-1.9 * pow(t - 1.8, 1.4)) : 0)
        guard reach > 0.01 else { return [] }
        return (0..<96).flatMap { i -> [Slab] in
            let k = Double(i), r = 0.34 + 0.86 * ((k + 0.5) / 96).squareRoot(), near = dice(i, 31) > 0.7 && r > 0.86
            guard near == front else { return [] }
            let a = k * 2.39996 + swirl(t) * (1.25 - 0.35 * r), x = 960 + 1010 * r * reach * leave(t) * cos(a), y = 540 + 590 * r * reach * leave(t) * sin(a)
            let size = (near ? 96 : 44 + 46 * dice(i, 32)) * (0.25 + 0.75 * reach) * leave(t), spin = 0.5 + dice(i, 33)
            let rx = 0.5 * sin(k + spin * t), ry = 0.8 * sin(k * 1.7 + spin * 1.4 * t), rz = k + (dice(i, 34) - 0.5) * 2.4 * t
            if i % 3 == 0 {     // осколки стены из прошлой сцены
                let shard: Shape2D.Contours = [[CGPoint(x: -1, y: -0.5 - 0.3 * dice(i, 35)), CGPoint(x: 0.9, y: -0.62), CGPoint(x: 0.55 + 0.4 * dice(i, 36), y: 0.6), CGPoint(x: -0.7, y: 0.35 + 0.4 * dice(i, 37))]]
                return [Slab(shape: shard, tint: i % 2 == 0 ? .violet : .blue, at: CGPoint(x: x, y: y), size: size * 0.85, rx: rx, ry: ry, rz: rz, depth: 0.3, light: k + t, alpha: 0.85, z: r)]
            }
            return put(kit[(i * 89 + 7) % kit.count], x, y, size, turn: i, rx: rx, ry: ry, rz: 0.5 * sin(rz), z: r)
        }
    }

    /// Звезда рождается в центре и описывает восьмёрку. Скорость нигде не падает рывком.
    static func path(_ t: Double) -> CGPoint {
        let a = 2 * .pi * round(t)
        return CGPoint(x: 960 + 640 * sin(a), y: 540 + 235 * sin(2 * a))
    }
    static func round(_ t: Double) -> Double { let x = min(max((t - 2.35) / 1.65, 0), 1); return x * x * (3 - 2 * x) }
    static func star(_ t: Double) -> [Slab] {
        let born = soft(1.3, 2.2, t); guard born > 0.01 else { return [] }
        let size = born * (250 - 70 * sin(.pi * round(t)) + 90 * soft(3.5, 4, t)), here = path(t)
        func one(_ at: CGPoint, _ s: Double, _ tint: Tint, _ alpha: Double, _ z: Double, _ t: Double) -> Slab {
            Slab(shape: Shape2D.star, tint: tint, at: at, size: s, rx: 0.25 * sin(1.9 * t), ry: 0.6 * sin(2.6 * t), rz: 1.5 * t, depth: 0.3, light: 0.4 + 0.5 * t, alpha: alpha, z: z)
        }
        let hues: [Tint] = [.orange, .red, .magenta, .violet, .blue, .cyan]
        let trail = (1...20).reversed().map { k -> Slab in
            let n = Double(k), at = path(t - n * 0.027), far = hypot(at.x - here.x, at.y - here.y), left = 1 - n / 21
            return one(at, size * (0.25 + 0.6 * left), hues[min((k - 1) * 6 / 20, 5)], 0.75 * left * min(far / 150, 1) * (1 - soft(3.55, 3.93, t)), 5 - n, t - n * 0.027)
        }
        return trail + [one(here, size, .yellow, 1, 9, t)]
    }
    static func sparks(_ t: Double) -> [Slab] {
        guard t > 1.6 else { return [] }
        return (0..<90).map { i in
            let k = Double(i), a = k * 2.39996 + 0.15 * t, r = (0.2 + 1.0 * dice(i, 41)) * (1 - exp(-2.2 * (t - 1.6))) + 0.05 * (t - 1.6)
            return Slab(shape: Shape2D.glint, tint: [.yellow, .pearl, .magenta, .cyan, .violet][i % 5], at: CGPoint(x: 960 + 1050 * r * cos(a), y: 540 + 640 * r * sin(a)), size: 7 + 24 * pow(dice(i, 42), 3),
                        ry: 0.8 * sin(k + 2 * t), rz: 0.4 * sin(k), depth: 0.2, light: k + t, z: -9)
        }
    }

    static func letters(_ c: GraphicsContext, _ line: String, _ size: Double, _ at: (Int, Double) -> (x: Double, y: Double, rot: Double, scale: Double, alpha: Double)) {
        let font = Font.system(size: size, weight: .black).width(.expanded)
        func wide(_ t: String) -> Double { c.resolve(Text(t).font(font)).measure(in: CGSize(width: 99999, height: 9999)).width }
        let all = wide(line)
        for (n, i) in line.indices.enumerated() where line[i] != " " {
            let x = (wide(String(line[..<i])) + wide(String(line[...i]))) / 2 - all / 2, p = at(n, x)
            guard p.alpha > 0.01, p.scale > 0.01 else { continue }
            var g = c; g.opacity *= p.alpha; g.translateBy(x: p.x, y: p.y); g.rotate(by: .radians(p.rot)); g.scaleBy(x: p.scale, y: p.scale)
            g.draw(Text(String(line[i])).font(font).foregroundStyle(.white), at: .zero)
        }
    }
    static func text(_ c: GraphicsContext, _ t: Double, ring: Bool) {
        if !ring, t < 2.2 {
            let cam = camera(t), c1 = pull(t), turn = 2.6 * pow(c1, 1.4)
            func sink(_ x: Double, _ y: Double, _ rot: Double) -> (x: Double, y: Double, rot: Double, scale: Double, alpha: Double) {
                let r = hypot(x, y) * cam * (1 - c1), a = atan2(y, x) + turn
                return (960 + r * cos(a), 540 + r * sin(a), rot + turn, cam * (1 - 0.92 * c1), 1 - soft(1.9, 2.15, t))
            }
            letters(c, "CHAOS", 376) { n, x in
                let k = Double(n); return sink(x * 1.01, 8 + [-34, 30, -22, 38, -26][n] + 34 * sin(3.4 * t + k * 1.9), [-0.13, 0.10, -0.07, 0.12, -0.11][n] + 0.10 * sin(3 * t + k * 2.3)) }
            letters(c, "One must have", 118) { _, x in sink(x, -355, 0) }
            letters(c, "within", 150) { _, x in sink(x, 372, 0) }
        }
        if ring, t > 1.65, t < 2.85 {     // строка кольцом вокруг новорождённой звезды
            let u = t - 1.7, r = 310 * exp(0.45 * u + 1.9 * pow(max(u, 0), 5)), spin = 0.5 * u
            letters(c, "to give birth to a", 100) { _, x in
                let k = r / 300, a = -.pi / 2 + spin - 0.25 + x / 300
                return (960 + r * cos(a), 540 + r * sin(a), a + .pi / 2, k, soft(1.65, 1.9, t) * (1 - soft(2.45, 2.75, t))) }
        }
        if !ring, t > 2.45 {
            let out = leave(t)
            func rise(_ n: Int, _ x: Double, _ y: Double) -> (x: Double, y: Double, rot: Double, scale: Double, alpha: Double) {
                let k = Double(n), a = fly(2.45 + 0.03 * k, 3.05 + 0.03 * k, t), wave = 24 * sin(5 * t - 0.8 * k)
                return (960 + x * a * out, 540 + (y + wave) * a * out, 0.07 * cos(5 * t - 0.8 * k), (0.15 + 0.85 * a) * out, min(a * 3, 1))
            }
            letters(c, "DANCING", 318) { n, x in rise(n, x, -235) }
            letters(c, "STAR.", 440) { n, x in rise(n + 3, x, 225) }
        }
    }

    /// Кадр в момент `t`. Выдержка полкадра при 60 кадрах в секунду, `n` промежуточных положений.
    static func frame(_ t: Double, n: Int = 7) -> some View {
        let times = (0..<n).map { t + (Double($0) / Double(max(n - 1, 1)) - 0.5) / 110 }
        func world(_ make: (Double) -> [Slab], _ halo: Double, _ unit: Double, rays: Rays? = nil) -> some View {
            func ready(_ t: Double) -> World { var s = make(t); for i in s.indices { s[i].fine = 14; s[i].shades = 24 }; return World(s, halo: halo, rays: rays) }
            let middle = ready(t), all = times.map(ready)
            return Canvas { c, _ in drawWorld(c, middle: middle, samples: all, unit: unit) }
        }
        func words(_ ring: Bool) -> some View {
            Canvas { c, _ in c.drawLayer { sum in for s in times { var g = sum; g.blendMode = .plusLighter; g.opacity = 1 / Double(n); g.drawLayer { text($0, s, ring: ring) } } } }
        }
        let power = 0.25 + 0.75 * soft(1.5, 2.3, t)
        let last = 1 - soft(3.68, 3.99, t)          // к стыку остаётся одна звезда, её подхватывает сцена 7
        return ZStack {
            Color.black
            Group {
            world({ sparks($0) }, 0.5, 300, rays: Rays(from: path(t), length: 1500, count: 14, tints: [.yellow, .magenta, .violet], t: 3 + 0.8 * t, strength: 0.75 * power))
            world({ debris($0, front: false) }, 0.35, 400)
            words(false)
            world({ debris($0, front: true) }, 0.35, 400)
            words(true)
            }.opacity(last)
            world({ star($0) }, 0.6, 800)
        }.frame(width: W, height: H)
    }
}
