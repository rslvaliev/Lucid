// Настоящая объёмная планета: шар и цельное кольцо считаются лучами, по точке на каждый луч. Граней, швов и стыков нет.
// Единица длины внутри это радиус шара. Камера смотрит вдоль -z, y вверх.
import SwiftUI
import simd

struct Orb: Sendable {
    typealias V = SIMD3<Float>
    var tilt = 0.42         // наклон кольца к зрителю
    var roll = -0.20        // наклон оси вбок
    var moons = 0.0         // положение лун на орбите

    static let inner: Float = 1.38, outer: Float = 2.02, thick: Float = 0.075, reach: Float = 2.95, eye: Float = 8

    private static func mix(_ a: V, _ b: V, _ k: Float) -> V { a + (b - a) * min(max(k, 0), 1) }
    private static func step(_ a: Float, _ b: Float, _ x: Float) -> Float { let u = min(max((x - a) / (b - a), 0), 1); return u * u * (3 - 2 * u) }
    private static func ball(_ o: V, _ d: V, _ c: V, _ r: Float) -> Float? {
        let m = o - c, b = simd_dot(m, d), q = b * b - simd_dot(m, m) + r * r; guard q > 0 else { return nil }
        let t = -b - q.squareRoot(); return t > 0.001 ? t : nil
    }
    /// Расстояние до кольца: полоса со скруглёнными краями, свёрнутая в целый круг.
    private static func ring(_ p: V) -> Float {
        let r = (p.x * p.x + p.z * p.z).squareRoot(), round = thick * 0.22
        let a = abs(r - (inner + outer) / 2) - (outer - inner) / 2 + round, b = abs(p.y) - thick + round
        return simd_length(SIMD2(max(a, 0), max(b, 0))) + min(max(a, b), 0) - round
    }
    private static func ringHit(_ o: V, _ d: V, from: Float, to: Float) -> Float? {
        guard abs(d.y) > 1e-5 else { return nil }
        let t1 = (thick - o.y) / d.y, t2 = (-thick - o.y) / d.y; var t = max(min(t1, t2), from); let end = min(max(t1, t2), to)
        for _ in 0..<40 { if t > end { return nil }; let s = ring(o + d * t); if s < 0.0008 { return t }; t += s }
        return nil
    }

    private static func bump(_ x: Float, _ at: Float, _ w: Float) -> Float { let u = (x - at) / w; return exp(-u * u) }
    private static func over(_ a: SIMD4<Float>, _ b: SIMD4<Float>) -> SIMD4<Float> { a + b * (1 - min(a.w, 1)) }
    /// Стекло светится само: цвет уже умножен на прозрачность, а блик добавляет плотности.
    private static func glow(_ c: V, _ a: Float) -> SIMD4<Float> { SIMD4(c, min(max(a, max(c.x, max(c.y, c.z)) * 0.9), 1)) }

    /// Кольцо из бирюзового стекла: верхняя грань прозрачная, края светлые, сквозь неё видны дальние стенки.
    private static func band(_ o: V, _ d: V, from: Float, to: Float, _ view: simd_float3x3) -> SIMD4<Float> {
        guard let t = ringHit(o, d, from: from, to: to) else { return .zero }
        func normal(_ p: V) -> V { let e: Float = 0.002, b = ring(p); return simd_normalize(V(ring(p + V(e, 0, 0)) - b, ring(p + V(0, e, 0)) - b, ring(p + V(0, 0, e)) - b)) }
        let p = o + d * t, n = normal(p), r = (p.x * p.x + p.z * p.z).squareRoot(), u = (r - inner) / (outer - inner), q = view * p
        let wall = 1 - step(0.25, 0.75, abs(n.y)), a = atan2(q.y * 2.2, q.x)
        // вдоль круга цвет перетекает от глубокого к светлому и обратно, без начала и конца
        let flow = 0.5 + 0.5 * cos(a - 2.5)
        var c = mix(V(0.00, 0.30, 0.42), V(0.05, 0.72, 0.84), 0.25 + 0.55 * flow + 0.25 * (1 - u))
        c += V(0.55, 0.95, 1.0) * (0.34 * bump(sin(a - 1.95), 1, 0.05) + 0.26 * bump(sin(a + 0.75), 1, 0.035))
        c = mix(c, mix(V(0.12, 0.80, 0.92), V(0.78, 1.0, 1.0), 0.30 + 0.70 * flow), wall)
        c += V(0.70, 1.0, 1.0) * (0.50 * bump(u, 0.035, 0.022) + 0.62 * bump(u, 0.965, 0.022)) * (1 - wall)
        var x = t + 0.004; for _ in 0..<40 { let s = -ring(o + d * x); if s < 0.0008 { break }; x += s }
        let back = normal(o + d * x), far = 1 - step(0.25, 0.75, abs(back.y))
        c += V(0.10, 0.62, 0.74) * 0.55 * far * (1 - wall)
        return glow(c, 0.78 + 0.18 * wall)
    }

    /// Шар из цветного стекла. Внизу он светится изнутри, сверху темнее, по краю светлая кромка, как у букв.
    private static func glass(_ n: V, _ facing: Float, _ low: V, _ high: V, _ edge: V, small: Bool) -> SIMD4<Float> {
        let rad = (n.x * n.x + n.y * n.y).squareRoot(), a = atan2(n.y, n.x), body = step(-0.85, 0.95, simd_dot(n, simd_normalize(V(-0.42, -0.88, 0.10))))
        var c = mix(high, low, body) + low * 0.42 * step(0.25, 1.0, simd_dot(n, simd_normalize(V(0.22, -0.80, 0.42))))      // снизу свет собирается внутри стекла
        c += edge * (0.95 * step(0.24, 0.05, facing) + 0.34 * step(0.60, 0.15, facing) * (0.35 + 0.65 * body))
        if !small { c += edge * 0.20 * bump(facing, 0.42, 0.028) }                                              // вторая линия: толщина стекла
        let s = (n.x - 0.62 * n.y) / (0.72 + 0.55 * n.z), top = step(-0.55, 0.65, n.y)
        c += edge * top * (0.30 * step(-0.42, -0.34, s) * step(0.02, -0.10, s) + 0.17 * step(0.07, 0.10, s) * step(0.19, 0.16, s))   // косые полосы света, как на буквах
        c += V(1, 0.98, 0.94) * 0.85 * bump(rad, 0.83, 0.035) * step(0.62, 0.20, abs(a - 2.35))                 // блик-дуга сверху слева
        c += edge * 0.55 * bump(rad, 0.86, 0.03) * step(0.85, 0.25, abs(a + 0.80))                              // отражение снизу справа
        return glow(c, small ? 0.70 : 0.78)
    }

    /// Цвет луча с прозрачностью (уже умноженный на неё).
    private func trace(_ x: Float, _ y: Float, _ turn: simd_float3x3, _ view: simd_float3x3, _ moon: [(V, Float, V, V, V)]) -> SIMD4<Float> {
        typealias O = Orb
        let o = turn * V(0, 0, O.eye), d = turn * simd_normalize(V(x, y, -O.eye))
        let hit = O.ball(o, d, .zero, 1), end = Float(100)
        var out: SIMD4<Float>
        if let t = hit {
            let n = o + d * t, exit = n - d * 2 * simd_dot(n, d)      // без преломления: дальняя часть кольца за шаром точно продолжает видимую
            var behind = O.band(exit, d, from: 0.01, to: end, view)
            behind = SIMD4(behind.x * 0.95 + 0.25 * behind.y, behind.y * 0.80, behind.z * 0.62, behind.w)          // сквозь оранжевое стекло кольцо теплеет
            let ball = O.glass(view * n, -simd_dot(n, d), V(1.0, 0.43, 0.06), V(0.34, 0.05, 0.03), V(1.0, 0.80, 0.52), small: false)
            out = O.over(O.band(o, d, from: 0, to: t, view), O.over(ball, behind))
        } else { out = O.band(o, d, from: 0, to: end, view) }
        for m in moon { if let t = O.ball(o, d, m.0, m.1), t < (hit ?? end) {
            let p = o + d * t, n = (p - m.0) / m.1, g = O.glass(view * n, -simd_dot(n, d), m.2, m.3, m.4, small: true)
            let front = O.band(o, d, from: 0, to: t, view); out = O.over(front, O.over(g, front.w > 0 ? .zero : out))
        } }
        return out
    }

    /// Картинка планеты в прямоугольнике `box` (в радиусах шара, y вниз), `dense` точек на радиус.
    func image(_ box: CGRect, dense: Double) -> CGImage {
        let ry = simd_float3x3(simd_quatf(angle: Float(tilt), axis: V(1, 0, 0))), rz = simd_float3x3(simd_quatf(angle: Float(roll), axis: V(0, 0, 1)))
        let turn = (rz * ry).transpose, view = rz * ry
        func moon(_ r: Float, _ a: Double, _ size: Float, _ c: V, _ dark: V, _ edge: V) -> (V, Float, V, V, V) { (V(r * Float(cos(a)), 0.10 * Float(sin(2 * a)), r * Float(sin(a))), size, c, dark, edge) }
        let sky = [moon(2.34, moons, 0.155, V(1, 0.22, 0.72), V(0.36, 0.02, 0.26), V(1, 0.72, 0.92)), moon(1.20, moons * 1.6 + 2.4, 0.085, V(0.72, 1, 0.25), V(0.10, 0.34, 0.05), V(0.92, 1, 0.70))]
        let wide = max(Int(box.width * dense), 2), high = max(Int(box.height * dense), 2), x0 = Float(box.minX), y0 = Float(box.minY), sx = Float(box.width) / Float(wide), sy = Float(box.height) / Float(high)
        var px = [UInt8](repeating: 0, count: wide * high * 4)
        px.withUnsafeMutableBufferPointer { buffer in
            nonisolated(unsafe) let out = buffer.baseAddress!
            DispatchQueue.concurrentPerform(iterations: high) { j in
                for i in 0..<wide {
                    var sum = SIMD4<Float>.zero
                    for k in 0..<4 {
                        let x = x0 + (Float(i) + (k & 1 == 0 ? 0.25 : 0.75)) * sx, y = -(y0 + (Float(j) + (k < 2 ? 0.25 : 0.75)) * sy)
                        if abs(y) < 2.3 { let c = trace(x, y, turn, view, sky); sum += simd_clamp(c, .zero, SIMD4(repeating: c.w)) }
                    }
                    let c = sum * 63.75, q = (j * wide + i) * 4
                    out[q] = UInt8(c.x); out[q + 1] = UInt8(c.y); out[q + 2] = UInt8(c.z); out[q + 3] = UInt8(c.w)
                }
            }
        }
        return Orb.picture(px, wide, high)
    }
    static func picture(_ px: [UInt8], _ wide: Int, _ high: Int) -> CGImage {
        CGImage(width: wide, height: high, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: wide * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                provider: CGDataProvider(data: Data(px) as CFData)!, decode: nil, shouldInterpolate: true, intent: .defaultIntent)!
    }
    /// Свечение: та же планета, маленькая и размытая. Растянутая, она мягкая и почти ничего не стоит.
    private func halo() -> CGImage { let r = Double(Orb.reach); return Orb.soft(image(CGRect(x: -r, y: -r, width: 2 * r, height: 2 * r), dense: 150 / (2 * r) + 1e-6), reach: r) }
    /// Размытая копия картинки шириной `2 * reach` радиусов.
    static func soft(_ small: CGImage, reach r: Double) -> CGImage {
        let w = small.width, h = small.height, raw = small.dataProvider!.data! as Data; var a = raw.map { Float($0) }
        let sigma = 0.27 * Double(w) / (2 * r), far = Int(sigma * 3), k = (-far...far).map { Float(exp(-Double($0 * $0) / (2 * sigma * sigma))) }, all = k.reduce(0, +)
        for flat in [true, false] {
            var b = a
            for y in 0..<h { for x in 0..<w { for c in 0..<4 { var s: Float = 0
                for d in -far...far { let xx = flat ? x + d : x, yy = flat ? y : y + d; if xx >= 0, xx < w, yy >= 0, yy < h { s += a[(yy * w + xx) * 4 + c] * k[d + far] } }
                b[(y * w + x) * 4 + c] = s / all } } }
            a = b
        }
        return Orb.picture(a.map { UInt8(min($0 * 0.55, 255)) }, w, h)
    }

    /// Точек на единицу сцены: 2 для 4K, 1 для проб.
    @MainActor static var density = 2.0
    @MainActor private static var ready: (key: String, pic: Image, glow: Image, box: CGRect)?
    /// Планета на сцене: `radius` это радиус шара в точках. `still` это положение в середине выдержки: картинка считается для него, рисуется в каждом промежуточном.
    @MainActor func layer(_ at: CGPoint, radius: Double, still: (CGPoint, Double)? = nil) -> Layer {
        let s = still ?? (at, radius), r = Double(Orb.reach), key = "\(tilt) \(roll) \(moons) \(s)"
        if Orb.ready?.key != key {
            let m = 40 / s.1, seen = CGRect(x: (0 - s.0.x) / s.1 - m, y: (0 - s.0.y) / s.1 - m, width: W / s.1 + 2 * m, height: H / s.1 + 2 * m).intersection(CGRect(x: -r, y: -2.3, width: 2 * r, height: 4.6))
            guard !seen.isNull, seen.width > 0.001, seen.height > 0.001 else { return nothing }
            Orb.ready = (key, Image(decorative: image(seen, dense: s.1 * Orb.density), scale: 1), Image(decorative: halo(), scale: 1), seen)
        }
        let (_, pic, glow, box) = Orb.ready!
        return pen { c in
            var g = c; g.blendMode = .plusLighter; g.draw(glow, in: CGRect(x: at.x - r * radius, y: at.y - r * radius, width: 2 * r * radius, height: 2 * r * radius))
            c.draw(pic, in: CGRect(x: at.x + box.minX * radius, y: at.y + box.minY * radius, width: box.width * radius, height: box.height * radius))
        }
    }
}
