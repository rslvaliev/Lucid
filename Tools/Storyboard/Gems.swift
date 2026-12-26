// Сцена 9, три объёмные фигуры вместо планеты: гироскоп, кубик, глаз. Только раскадровка.
// Каждая фигура это набор стеклянных деталей. Лучи проходят их насквозь, поэтому видны дальние стенки и всё круглое по-настоящему круглое.
// Единица длины внутри это радиус фигуры. Камера смотрит вдоль -z, y вверх.
import SwiftUI
import simd
@testable import Engine

struct Hue3: Sendable {
    typealias V = SIMD3<Float>
    var low: V, high: V, edge: V
    static let magenta = Hue3(low: V(1, 0.20, 0.70), high: V(0.40, 0.02, 0.30), edge: V(1, 0.74, 0.93)), lime = Hue3(low: V(0.62, 1, 0.22), high: V(0.08, 0.36, 0.06), edge: V(0.92, 1, 0.72))
    static let cyan = Hue3(low: V(0.10, 0.86, 0.96), high: V(0.00, 0.26, 0.46), edge: V(0.76, 1, 1)), gold = Hue3(low: V(1, 0.70, 0.12), high: V(0.55, 0.20, 0.01), edge: V(1, 0.94, 0.66))
    static let violet = Hue3(low: V(0.62, 0.36, 1), high: V(0.20, 0.06, 0.55), edge: V(0.88, 0.78, 1)), red = Hue3(low: V(1, 0.24, 0.22), high: V(0.42, 0.02, 0.06), edge: V(1, 0.76, 0.70))
    static let blue = Hue3(low: V(0.20, 0.50, 1), high: V(0.03, 0.09, 0.52), edge: V(0.72, 0.88, 1)), pearl = Hue3(low: V(0.86, 0.82, 1), high: V(0.42, 0.34, 0.72), edge: V(1, 1, 1))
}

struct Gem: Sendable {
    typealias V = SIMD3<Float>
    typealias M = simd_float3x3
    /// Деталь: форма задана расстоянием до поверхности в своих осях. `paint` даёт цвет стекла и близость к ребру в точке.
    struct Part: Sendable {
        var at = V.zero, turn = matrix_identity_float3x3, bound: Float
        var shape: @Sendable (V) -> Float
        var paint: @Sendable (_ p: V, _ n: V) -> (hue: Hue3, rim: Float, solid: Float)
        var streak = true
    }
    var parts: [Part]
    static let eye: Float = 8

    static func rot(_ x: Double = 0, _ y: Double = 0, _ z: Double = 0) -> M {
        M(simd_quatf(angle: Float(z), axis: V(0, 0, 1))) * M(simd_quatf(angle: Float(x), axis: V(1, 0, 0))) * M(simd_quatf(angle: Float(y), axis: V(0, 1, 0)))
    }
    static func mix(_ a: V, _ b: V, _ k: Float) -> V { a + (b - a) * min(max(k, 0), 1) }
    static func step(_ a: Float, _ b: Float, _ x: Float) -> Float { let u = min(max((x - a) / (b - a), 0), 1); return u * u * (3 - 2 * u) }
    static func bump(_ x: Float, _ at: Float, _ w: Float) -> Float { let u = (x - at) / w; return exp(-u * u) }
    static func box(_ p: V, _ h: V, _ r: Float) -> Float { let q = simd_abs(p) - h + r; return simd_length(simd_max(q, .zero)) + min(max(q.x, max(q.y, q.z)), 0) - r }

    private func trace(_ x: Float, _ y: Float) -> SIMD4<Float> {
        let o = V(0, 0, Gem.eye), d = simd_normalize(V(x, y, -Gem.eye))
        var hits: [(t: Float, c: SIMD4<Float>)] = []
        for part in parts {
            let m = o - part.at, b = simd_dot(m, d), q = b * b - simd_dot(m, m) + part.bound * part.bound; guard q > 0 else { continue }
            let root = q.squareRoot(), end = -b + root, inv = part.turn.transpose, lo = inv * m, ld = inv * d
            var t = -b - root
            func normal(_ p: V) -> V { let e: Float = 0.002, s = part.shape(p); return simd_normalize(V(part.shape(p + V(e, 0, 0)) - s, part.shape(p + V(0, e, 0)) - s, part.shape(p + V(0, 0, e)) - s)) }
            for _ in 0..<3 {
                var found = false
                for _ in 0..<90 { if t > end { break }; let s = part.shape(lo + ld * t); if s < 0.0009 { found = true; break }; t += s }
                guard found else { break }
                let p = lo + ld * t, n = normal(p), v = part.turn * n, look = part.paint(p, n), facing = abs(simd_dot(v, d)), w = part.turn * p
                let body = Gem.step(-0.85, 0.95, simd_dot(v, simd_normalize(V(-0.42, -0.88, 0.10))) + 0.35 * (-w.y / part.bound))
                var c = Gem.mix(look.hue.high, look.hue.low, body * 0.92) + look.hue.low * 0.22 * Gem.step(0.25, 1, simd_dot(v, simd_normalize(V(0.22, -0.80, 0.42))))
                c += look.hue.edge * (0.80 * Gem.step(0.30, 0.05, facing) + 0.75 * look.rim)
                if part.streak { let s = (w.x - 0.62 * w.y) / part.bound; c += look.hue.edge * (0.24 * Gem.step(-0.46, -0.38, s) * Gem.step(-0.04, -0.14, s) + 0.14 * Gem.step(0.05, 0.09, s) * Gem.step(0.20, 0.16, s)) }
                c += V(1, 0.98, 0.96) * 0.75 * pow(max(simd_dot(v, simd_normalize(V(-0.45, 0.72, 0.53))), 0), 60)
                hits.append((t, SIMD4(c, min(max(look.solid, max(c.x, max(c.y, c.z)) * 0.88), 1))))
                t += 0.004
                for _ in 0..<60 { let s = -part.shape(lo + ld * t); if s < 0.0009 { break }; t += s }
                if look.solid < 0.95 {
                    let p = lo + ld * t, n = normal(p), look = part.paint(p, n), v = part.turn * n, c = look.hue.low * (0.16 + 0.22 * Gem.step(0.2, -0.9, v.y)) + look.hue.edge * 0.30 * look.rim
                    hits.append((t, SIMD4(c, 0.22)))
                }
                t += 0.006
            }
        }
        hits.sort { $0.t < $1.t }
        var out = SIMD4<Float>.zero
        for h in hits { out += h.c * (1 - min(out.w, 1)); if out.w > 0.995 { break } }
        return simd_clamp(out, .zero, SIMD4(repeating: 1))
    }
    func image(_ reach: Double, dense: Double) -> CGImage { Gem.image([self], CGRect(x: -reach, y: -reach, width: 2 * reach, height: 2 * reach), dense: dense) }
    /// Картинка в прямоугольнике `box` (в радиусах фигуры, y вниз). Не меньше четырёх лучей на точку, и по лучу на позу: каждый видит свой момент выдержки, и вращение смазывается само.
    static func image(_ poses: [Gem], _ box: CGRect, dense: Double) -> CGImage {
        let n = max(poses.count, 4), part = 255 / Float(n), spot = (0..<n).map { k -> (Double, Double) in
            if n == 4 { return (k & 1 == 0 ? 0.25 : 0.75, k < 2 ? 0.25 : 0.75) }
            let u = 0.5 + 0.7548777 * Double(k), v = 0.5 + 0.5698403 * Double(k); return (u - floor(u), v - floor(v)) }
        let wide = max(Int(box.width * dense), 2), high = max(Int(box.height * dense), 2); var px = [UInt8](repeating: 0, count: wide * high * 4)
        px.withUnsafeMutableBufferPointer { buffer in
            nonisolated(unsafe) let out = buffer.baseAddress!
            DispatchQueue.concurrentPerform(iterations: high) { j in
                for i in 0..<wide {
                    var sum = SIMD4<Float>.zero
                    for k in 0..<n {
                        let x = Double(box.minX) + (Double(i) + spot[k].0) / Double(wide) * Double(box.width), y = Double(box.minY) + (Double(j) + spot[k].1) / Double(high) * Double(box.height)
                        let c = poses[k % poses.count].trace(Float(x), -Float(y)); sum += simd_clamp(c, .zero, SIMD4(repeating: c.w))
                    }
                    let c = sum * part, q = (j * wide + i) * 4; out[q] = UInt8(c.x); out[q + 1] = UInt8(c.y); out[q + 2] = UInt8(c.z); out[q + 3] = UInt8(c.w)
                }
            }
        }
        return Orb.picture(px, wide, high)
    }
    @MainActor private static var last: (key: String, pic: Image, glow: Image, box: CGRect)?
    /// Фигура в движении. `still` место в середине кадра: картинка считается один раз на кадр, только видимая часть.
    @MainActor static func moving(_ poses: [Gem], frame: Double, _ at: CGPoint, radius: Double, still s: (CGPoint, Double), reach r: Double) -> Layer {
        let key = "\(frame) \(s)"
        if last?.key != key {
            let m = 40 / s.1, all = CGRect(x: -r, y: -r, width: 2 * r, height: 2 * r), seen = CGRect(x: -s.0.x / s.1 - m, y: -s.0.y / s.1 - m, width: W / s.1 + 2 * m, height: H / s.1 + 2 * m).intersection(all)
            guard !seen.isNull, seen.width > 0.001, seen.height > 0.001 else { return nothing }
            last = (key, Image(decorative: image(poses, seen, dense: s.1 * Orb.density), scale: 1), Image(decorative: Orb.soft(image(poses, all, dense: 150 / (2 * r) + 1e-6), reach: r), scale: 1), seen)
        }
        let (_, pic, glow, box) = last!
        return pen { c in
            var g = c; g.blendMode = .plusLighter; g.draw(glow, in: CGRect(x: at.x - r * radius, y: at.y - r * radius, width: 2 * r * radius, height: 2 * r * radius))
            c.draw(pic, in: CGRect(x: at.x + box.minX * radius, y: at.y + box.minY * radius, width: box.width * radius, height: box.height * radius))
        }
    }
    /// Гироскоп во времени сцен 8–10. Кольца крутятся без остановок, но к чтению каждого слова подходят раскрытыми, чтобы была видна середина.
    static func gyro(at t: Double) -> Gem {
        let yaw = track([(1.8, 0.10), (4.1, 0.50), (5.3, -0.55), (6.05, 0.85), (7.4, 0.20), (9, 0)], t), lean = track([(1.8, 0.05), (4.1, 0.26), (5.3, -0.24), (6.05, 0.36), (7.4, 0.12), (9, 0)], t)
        let open = track([(1.0, -5.9), (2.75, -3.42), (4.1, -0.33), (5.3, 3.46), (6.1, 6.00), (7.4, 9.60), (9.4, 13.2)], t), b = track([(1.0, 4.6), (2.75, 3.70), (4.1, 0.72), (5.3, -2.44), (6.1, -5.28), (7.4, -8.70), (9.4, -12.6)], t)
        // Взмах курсора слева направо закручивает всё целиком: быстро разгоняется и долго успокаивается. Обороты целые, поэтому поза в конце та же
        let x = 5.2 * max(t - 5.28, 0), whirl = 2 * .pi * (1 - (1 + x + x * x / 2) * exp(-x))
        return gyro(open - yaw - 0.42, b + whirl, 3 * t + 5 * soft(4.05, 5.5, t) + 2 * whirl, lean: lean, yaw: yaw + 2 * whirl)
    }
    @MainActor private static var ready: [String: Image] = [:]
    /// `key` общее имя кадра: выдержка рисует одну и ту же картинку.
    @MainActor func layer(_ key: String, _ at: CGPoint, radius: Double, reach: Double = 1.75) -> Layer {
        let pic = Gem.ready[key] ?? Image(decorative: image(reach, dense: radius), scale: 1); Gem.ready[key] = pic
        let r = CGRect(x: at.x - reach * radius, y: at.y - reach * radius, width: 2 * reach * radius, height: 2 * reach * radius)
        return pen { c in
            var g = c; g.blendMode = .plusLighter; g.opacity = 0.55; g.addFilter(.blur(radius: 0.22 * radius)); g.draw(pic, in: r)
            c.draw(pic, in: r)
        }
    }

    // Гироскоп: маховик на оси внутри трёх колец, каждое кольцо качается на штырях следующего.
    static func gyro(_ a: Double, _ b: Double, _ c: Double, lean: Double, yaw: Double) -> Gem {
        func hoop(_ r: Float, _ wide: Float, _ thick: Float, _ turn: M, _ hue: Hue3) -> Part {
            Part(turn: turn, bound: r + 0.14, shape: { p in let q = SIMD2(abs((p.x * p.x + p.z * p.z).squareRoot() - r) - thick + 0.02, abs(p.y) - wide + 0.02); return simd_length(simd_max(q, .zero)) + min(max(q.x, q.y), 0) - 0.02 },
                 paint: { p, _ in (hue, step(wide - 0.040, wide - 0.012, abs(p.y)), 0.66) }, streak: false)
        }
        func rod(_ half: Float, _ r: Float, _ turn: M, _ hue: Hue3, gap: Float = 0) -> Part {
            Part(turn: turn, bound: half + 0.05, shape: { p in let y = abs(p.x); let q = SIMD2((p.y * p.y + p.z * p.z).squareRoot() - r, max(y - half, gap - y)); return simd_length(simd_max(q, .zero)) + min(max(q.x, q.y), 0) },
                 paint: { _, _ in (hue, 0.25, 0.85) }, streak: false)
        }
        // Кольца стоят торцом вдоль своей оси y, поворот каждого добавляется к предыдущему
        let up = rot(.pi / 2), all = rot(0.30, yaw, lean), one = all * rot(0, 0.42 + a), two = one * rot(b), three = two * rot(0, c)
        let side = rot(0, 0, .pi / 2)
        let wheel = Part(turn: three * rot(0.0), bound: 0.52, shape: { p in
            let r = (p.x * p.x + p.z * p.z).squareRoot(), q = SIMD2(abs(r - 0.36) - 0.085, abs(p.y) - 0.085), tire = simd_length(simd_max(q, .zero)) + min(max(q.x, q.y), 0) - 0.025
            let s = SIMD2(r - 0.30, abs(p.y) - 0.022); return min(tire, simd_length(simd_max(s, .zero)) + min(max(s.x, s.y), 0))
        }, paint: { p, n in let r = (p.x * p.x + p.z * p.z).squareRoot(); let w = cos(6 * atan2(p.z, p.x)); return r > 0.265 ? (.gold, step(0.055, 0.09, abs(p.y)) * 0.5 + 0.8 * step(0.90, 0.97, w), 0.80) : (w > 0 && r > 0.07 ? .magenta : .red, 0.35 * bump(r, 0.14, 0.02), 0.80) }, streak: false)
        return Gem(parts: [
            hoop(1.36, 0.175, 0.050, all * up, .cyan), rod(1.34, 0.032, all * side, .pearl, gap: 1.12),
            hoop(1.08, 0.150, 0.046, one * up, .violet), rod(1.08, 0.030, one, .pearl, gap: 0.84),
            hoop(0.80, 0.130, 0.044, two * up, .magenta), rod(0.80, 0.030, two * side, .pearl),
            wheel])
    }

    // Кубик 3×3×3 из цветного стекла. `slab` поворот верхнего слоя, `out` на сколько выдвинут угловой кубик.
    static func cube(_ x: Double, _ y: Double, slab: Double, out: Double = 0) -> Gem {
        let hues: [Hue3] = [.magenta, .cyan, .gold, .violet, .lime, .red, .blue], view = rot(x, y), half: Float = 0.262, gap: Float = 0.555
        var list: [Part] = []
        for i in -1...1 { for j in -1...1 { for k in -1...1 {
            if i == 0, j == 0, k == 0 { continue }
            let turn = view * (j == 1 ? rot(0, slab) : matrix_identity_float3x3), push: Float = i == 1 && j == 0 && k == 1 ? Float(out) : 0
            let at = V(Float(i) * gap, Float(j) * gap, Float(k) * gap + push), seed = (i + 1) * 9 + (j + 1) * 3 + k + 1
            list.append(Part(at: turn * at, turn: turn, bound: half * 1.74, shape: { box($0, V(repeating: half), 0.055) }, paint: { p, n in
                let a = simd_abs(n), f = a.x > a.y && a.x > a.z ? 0 : a.y > a.z ? 1 : 2, u = simd_abs(p), e = f == 0 ? max(u.y, u.z) : f == 1 ? max(u.x, u.z) : max(u.x, u.y)
                let h = hues[Int(dice(seed * 3 + f, 141) * 6.999)]
                return (h, 0.62 * step(half - 0.060, half - 0.030, e), 0.60)
            }))
        } } }
        return Gem(parts: list)
    }

    // Глаз: стеклянный шар с радужкой, в зрачке звезда. Веки это две половинки оболочки, взгляд идёт за курсором.
    static func gaze(_ x: Double, _ y: Double, open: Double, pupil: Double) -> Gem {
        let turn = rot(-y, x), hole = Float(pupil), gap = Float(open)
        let ball = Part(turn: turn, bound: 1.03, shape: { p in
            let base = simd_length(p) - 0.94, lens = simd_length(p - V(0, 0, 0.42)) - 0.575; let h = max(0.10 - abs(base - lens), 0) / 0.10; return min(base, lens) - h * h * 0.025
        }, paint: { p, n in
            let d = simd_normalize(p), a = acos(min(max(d.z, -1), 1)), w = atan2(d.y, d.x), big: Float = 0.60
            if a > big + 0.03 || d.z < 0 { return (Hue3(low: V(0.70, 0.60, 1), high: V(0.26, 0.16, 0.62), edge: V(0.94, 0.90, 1)), 0.45 * bump(a, big + 0.09, 0.035), 0.84) }
            // звезда в зрачке: четыре луча
            let s = SIMD2(d.x, d.y) / hole, star = pow(abs(s.x), 0.55) + pow(abs(s.y), 0.55)
            if star < 0.80 { let c = V(0.86, 0.74, 1); return (Hue3(low: c, high: c, edge: V(1, 1, 1)), step(0.80, 0.55, star), 1) }
            if a < hole { return (Hue3(low: V(0.05, 0.01, 0.12), high: V(0.01, 0, 0.03), edge: V(0.40, 0.25, 0.8)), 0.6 * bump(a, hole, 0.02), 1) }
            let u = (a - hole) / (big - hole), ray = 0.5 + 0.5 * sin(w * 46 + 3 * sin(w * 7)) , soft = 0.5 + 0.5 * sin(w * 19 + 2)
            var c = mix(V(1, 0.72, 0.12), V(0.05, 0.86, 0.92), step(0.05, 0.42, u)); c = mix(c, V(0.10, 0.30, 0.98), step(0.45, 1, u))
            c *= 0.62 + 0.38 * ray * step(0, 0.2, u) + 0.22 * soft
            let dark = 1 - 0.75 * step(0.88, 1.02, u)
            return (Hue3(low: c * dark, high: c * dark * 0.72, edge: V(0.80, 1, 1)), 0.45 * bump(u, 0.02, 0.05), 0.96)
        }, streak: false)
        func lid(_ up: Float) -> Part {
            Part(turn: rot(0.0, x * 0.25), bound: 1.24, shape: { p in
                let shell = abs(simd_length(p) - 1.11) - 0.055, a = up * p.y - gap * max(p.z, 0) * (up > 0 ? 1 : 0.86) + 0.10 * abs(p.x) * abs(p.x), cut = -a * 0.72
                return max(max(shell, cut), -p.z - 0.55)
            }, paint: { p, _ in let e = up * p.y - gap * max(p.z, 0) * (up > 0 ? 1 : 0.86) + 0.10 * abs(p.x) * abs(p.x); return (up > 0 ? .magenta : .violet, step(0.10, 0.02, e), 0.80) })
        }
        return Gem(parts: [ball, lid(1), lid(-1)])
    }
}

@MainActor enum Gems {
    /// Та же игра слов, что в варианте Б: TAP нажимается, CLOSER подлетает, TURN IT поворачивается. Меняется только фигура.
    static func words(_ kind: String, _ t: Double) -> [Layer] {
        let stage = t < 1 ? 0 : t < 2 ? 1 : 2
        func figure(_ at: CGPoint, _ r: Double) -> Layer {
            let gem: Gem = switch kind {
            case "gyro": stage == 0 ? .gyro(-1.25, 0.72, 0.5, lean: 0.26, yaw: 0.50) : stage == 1 ? .gyro(0.45, 0.70, 0.6, lean: -0.24, yaw: -0.55) : .gyro(-1.55, 1.00, 0.4, lean: 0.36, yaw: 0.85)
            case "cube": stage == 0 ? .cube(0.50, -0.62, slab: 0, out: 0.24) : stage == 1 ? .cube(0.38, -0.50, slab: 0.16) : .cube(0.50, -0.78, slab: 0.44)
            default: stage == 0 ? .gaze(0.16, -0.13, open: 0.50, pupil: 0.20) : stage == 1 ? .gaze(0.0, 0.0, open: 0.66, pupil: 0.30) : .gaze(0.50, 0.06, open: 0.60, pupil: 0.24)
            }
            return gem.layer("\(kind)\(stage)", at, radius: r)
        }
        let big = kind == "gyro" ? 0.86 : kind == "cube" ? 0.98 : 1.04
        if stage == 0 {
            let w = Births.row("TAP", x: 690, y: 520, width: 1140, wide: 128, t: t, mess: 0.45, from: 3), dot = CGPoint(x: 1545, y: 600)
            return [Births.rays(dot, 0.9, t), pane(Births.things(0..<92, t, inner: 0.60, outer: 1.12, size: 56).filter { hypot($0.at.x - dot.x, ($0.at.y - dot.y) * 1.15) > 350 }, halo: 0.4, unit: 400),
                    pane(w.slabs, halo: 0.5, unit: 900), figure(dot, 236 * big), pane(cursor(1622, 700, 165, press: 0.7), halo: 0.4, unit: 400)]
        }
        if stage == 1 {
            let list: [(Character, Double, Double, Double)] = [("C", 170, 195, -0.6), ("L", 470, 262, -0.4), ("S", 1395, 250, 0.35), ("E", 1660, 190, 0.5), ("R", 1842, 135, 0.7)], at = CGPoint(x: 930, y: 540)
            return [Births.rays(at, 1.2, t), pane(Births.things(100..<164, t, inner: 0.80, outer: 1.15, size: 78), halo: 0.4, unit: 400),
                    pane(list.enumerated().map { i, l in Grips.glass(l.0, CGPoint(x: l.1, y: 540 + 26 * sin(2.4 * t + Double(i) * 1.8)), l.2, Births.hues[(i * 2 + 1) % 7], ry: l.3, rz: 0.06 * sin(2 * t + Double(i)), wide: 110, light: 0.6 * t + Double(i), z: l.2) }, halo: 0.5, unit: 900),
                    figure(at, 318 * big), pane(Births.things(190..<200, t, inner: 0.95, outer: 1.12, size: 130), halo: 0.4, unit: 500)]
        }
        let turn = -0.07 + 0.5 * (t - 2.5), at = CGPoint(x: 960, y: 372)
        let letters = Array("TURN IT").enumerated().compactMap { i, ch -> Slab? in
            guard ch != " " else { return nil }
            let a = (Double(i) - 3) * 0.29 + turn
            return Grips.glass(ch, CGPoint(x: 960 + 1010 * sin(a), y: 580 + 325 * cos(a)), 40 + 92 * cos(a), .pearl, rx: -0.10, ry: a, wide: 118, light: 0.5 * t + a, z: 50 + cos(a))
        }
        let hand = kind == "gyro" ? CGPoint(x: 1268, y: 420) : kind == "cube" ? CGPoint(x: 1195, y: 215) : CGPoint(x: 1330, y: 330)
        return [Births.rays(at, 1, t), pane(Births.things(210..<300, t, inner: 0.60, outer: 1.15, size: 62).filter { !(abs($0.at.x - 960) < 860 && $0.at.y > 620 && $0.at.y < 1010) && hypot($0.at.x - at.x, $0.at.y - at.y) > 450 }, halo: 0.4, unit: 400),
                figure(at, (kind == "cube" ? 270 : 292) * big), pane(letters, halo: 0.45, unit: 900), pane(cursor(hand.x, hand.y, 150, press: 1), halo: 0.4, unit: 400)]
    }
}
