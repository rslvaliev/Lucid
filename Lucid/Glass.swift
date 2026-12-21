import SwiftUI

/// Цвет стекла: тёмная глубина, основной тон и горящая кромка.
struct Tint {
    let deep: Color, main: Color, rim: Color
    private let walls: [Color]   // цвет борта по яркости, от основного тона к кромке
    static let grades = 24       // ступеней яркости у мелких плоских граней

    private let raw: [[Double]]  // те же три цвета числами, чтобы их можно было смешать

    private init(_ deep: UInt32, _ main: UInt32, _ rim: UInt32) {
        func part(_ h: UInt32, _ shift: UInt32) -> Double { Double(h >> shift & 255) / 255 }
        self.init([deep, main, rim].map { [part($0, 16), part($0, 8), part($0, 0)] })
    }

    /// Плавный переход из одного стекла в другое: `k` 0...1.
    static func mix(_ a: Tint, _ b: Tint, _ k: Double) -> Tint {
        k <= 0 ? a : k >= 1 ? b : Tint(zip(a.raw, b.raw).map { zip($0, $1).map { $0 + ($1 - $0) * k } })
    }

    private init(_ raw: [[Double]]) {
        self.raw = raw
        func mix(_ a: [Double], _ b: [Double], _ k: Double) -> Color {
            Color(red: a[0] + (b[0] - a[0]) * k, green: a[1] + (b[1] - a[1]) * k, blue: a[2] + (b[2] - a[2]) * k)
        }
        deep = mix(raw[0], raw[0], 0); main = mix(raw[1], raw[1], 0); rim = mix(raw[2], raw[2], 0)
        walls = (0...192).map { mix(raw[1], raw[2], pow(min(Double($0) / 168, 1), 1.6)) }
    }

    /// Борт пластины: `lit` 0...1 это яркость, `edge` 0 лицом к нам, 1 ребром.
    /// Прозрачность без округления: иначе при повороте борт светлеет рывками.
    func wall(_ lit: Double, edge: Double) -> Color {
        walls[Int(lit * 192 + 0.5)].opacity(min(1, 0.36 + 0.525 * min(lit * 8 / 7, 1) + 0.30 * edge))
    }

    static let yellow = Tint(0x6E2200, 0xFFA814, 0xFFF0B0)
    static let orange = Tint(0x5C1000, 0xFF6A1A, 0xFFD9A0)
    static let red = Tint(0x4C000E, 0xFF1F3D, 0xFFB59A)
    static let magenta = Tint(0x42004A, 0xFF2BB5, 0xFFC6F2)
    static let violet = Tint(0x1B0A66, 0x8F55FF, 0xE4D2FF)
    static let blue = Tint(0x00145C, 0x1F74FF, 0xA8E2FF)
    static let cyan = Tint(0x00343F, 0x1FC6E4, 0xCBFFFF)
    static let green = Tint(0x00300F, 0x1BD94A, 0xCDFFC2)
    static let pearl = Tint(0x3A1C9E, 0xC9B0FF, 0xFFFFFF)     // светлое стекло искры, как на иконке
    static let lime = Tint(0x1E3A00, 0xA4F01C, 0xF4FFC4)
}

/// Контуры фигур в единичном круге. Ось y смотрит вниз, как на экране.
enum Shape2D {
    typealias Contours = [[CGPoint]]

    static func polar(_ n: Int, _ r: (Double) -> Double) -> [CGPoint] {
        (0..<n).map { i in
            let a = Double(i) / Double(n) * 2 * .pi
            return CGPoint(x: r(a) * cos(a), y: r(a) * sin(a))
        }
    }

    /// Скругление углов: каждый проход срезает их всё мягче.
    static func soft(_ p: [CGPoint], _ passes: Int = 2) -> [CGPoint] {
        var pts = p
        for _ in 0..<passes {
            var next: [CGPoint] = []
            for i in pts.indices {
                let a = pts[i], b = pts[(i + 1) % pts.count]
                next.append(CGPoint(x: a.x * 0.8 + b.x * 0.2, y: a.y * 0.8 + b.y * 0.2))
                next.append(CGPoint(x: a.x * 0.2 + b.x * 0.8, y: a.y * 0.2 + b.y * 0.8))
            }
            pts = next
        }
        return pts
    }

    /// Взрыв с вогнутыми боками и лучами разной длины.
    static let star: Contours = {
        let lengths = [1.0, 0.74, 0.95, 0.68, 1.0, 0.8, 0.92, 0.7, 0.98, 0.78, 0.88]
        let n = lengths.count
        var p: [CGPoint] = []
        for i in 0..<n {
            let a = Double(i) / Double(n) * 2 * .pi, step = 2 * .pi / Double(n)
            p.append(CGPoint(x: lengths[i] * cos(a), y: lengths[i] * sin(a)))
            for (f, r) in [(0.28, 0.55), (0.5, 0.46), (0.72, 0.55)] {
                p.append(CGPoint(x: r * cos(a + step * f), y: r * sin(a + step * f)))
            }
        }
        return [p]
    }()

    static let disc: Contours = [polar(48) { _ in 1 }]
    static func flower(_ petals: Int) -> Contours { [polar(90) { 0.82 + 0.18 * cos($0 * Double(petals)) }] }
    static func ring(_ hole: Double) -> Contours { [polar(44) { _ in 1 }, polar(44) { _ in hole }] }
    static let flower4 = flower(4), flower5 = flower(5), flower6 = flower(6)
    static let iris = ring(0.46), orbits = (0..<4).map { ring(0.84 - 0.02 * Double($0)) }
    static let pin = bar(0.075), plank = bar(0.24)
    static let triangle: Contours = [[CGPoint(x: 0, y: -1), CGPoint(x: 0.95, y: 0.75), CGPoint(x: -0.95, y: 0.75)]]
    static let bolt: Contours = [soft([CGPoint(x: 0.25, y: -1), CGPoint(x: -0.65, y: 0.15), CGPoint(x: -0.08, y: 0.12),
                                       CGPoint(x: -0.3, y: 1), CGPoint(x: 0.65, y: -0.2), CGPoint(x: 0.08, y: -0.14)], 1)]
    static let half: Contours = [(0...22).map { i in
        let a = Double(i) / 22 * .pi
        return CGPoint(x: cos(a), y: sin(a) - 0.45)
    }]
    static let heart: Contours = [(0..<44).map { i in
        let a = Double(i) / 44 * 2 * .pi
        let y = 13 * cos(a) - 5 * cos(2 * a) - 2 * cos(3 * a) - cos(4 * a)
        return CGPoint(x: pow(sin(a), 3), y: -y / 16 - 0.1)
    }]
    static let arch: Contours = {
        let outer = (0...16).map { i -> CGPoint in let a = .pi + Double(i) / 16 * .pi; return CGPoint(x: 0.8 * cos(a), y: 0.8 * sin(a) - 0.15) }
        let inner = (0...16).map { i -> CGPoint in let a = 2 * .pi - Double(i) / 16 * .pi; return CGPoint(x: 0.3 * cos(a), y: 0.3 * sin(a) - 0.15) }
        return [outer + [CGPoint(x: 0.8, y: 0.9), CGPoint(x: 0.3, y: 0.9)] + inner + [CGPoint(x: -0.3, y: 0.9), CGPoint(x: -0.8, y: 0.9)]]
    }()
    static func bar(_ w: Double) -> Contours { [soft([CGPoint(x: -w, y: -1), CGPoint(x: w, y: -1), CGPoint(x: w, y: 1), CGPoint(x: -w, y: 1)], 0)] }

    /// Вертушка из четырёх четвертей круга.
    static let pinwheel: Contours = (0..<4).map { q in
        var p = [CGPoint(x: 0.95, y: 0.06)]
        p += (0...9).map { i in
            let a = .pi / 2 + Double(i) / 9 * .pi / 2
            return CGPoint(x: 0.95 + 0.88 * cos(a), y: 0.06 + 0.88 * sin(a))
        }
        let r = Double(q) * .pi / 2
        return p.map { CGPoint(x: $0.x * cos(r) - $0.y * sin(r), y: $0.x * sin(r) + $0.y * cos(r)) }
    }

    /// Миндаль глаза, `open` 0...1.
    static func almond(_ open: Double) -> Contours {
        let top = (0..<22).map { i -> CGPoint in let u = Double(i) / 22; return CGPoint(x: 2 * u - 1, y: -0.62 * open * sin(u * .pi)) }
        let bottom = (0..<22).map { i -> CGPoint in let u = Double(i) / 22; return CGPoint(x: 1 - 2 * u, y: 0.62 * open * sin(u * .pi)) }
        return [top + bottom]
    }

    /// Язык пламени: круглое основание, острый кончик, который водит из стороны в сторону.
    static func flame(_ sway: Double) -> Contours {
        [(0..<40).map { i in
            let a = Double(i) / 40 * 2 * .pi
            let up = (1 + cos(a)) / 2
            return CGPoint(x: 0.60 * sin(a) * pow(abs(sin(a / 2)), 1.9) + sway * (up * up - 0.55 * sin(up * .pi)), y: -cos(a))
        }]
    }
}

/// Кусок стекла в пространстве.
struct Slab {
    var shape: Shape2D.Contours
    var tint: Tint
    var at: CGPoint
    var size: Double
    var rx = 0.0, ry = 0.0, rz = 0.0   // повороты в радианах
    var depth = 0.16                   // толщина в долях размера
    var light = 0.0                    // куда сместился свет
    var alpha = 1.0                    // прозрачность всей пластины
    var z = 0.0                        // порядок: больше, значит ближе
    var fine = 20.0                    // с какого размера сглаживаем борт: мельче граней не видно. На телефоне 12
    var shades = 12                    // на сколько частей делим свет вдоль борта. На телефоне 24
    var tilt = 0.0                     // наклон всей сцены вперёд и назад, поверх собственных поворотов

    /// Гладкий кусок борта. Свет вдоль него меняется непрерывно, поэтому отдельных граней нет.
    fileprivate struct Band {
        var path = Path(), stops: [(at: Double, lit: Double)] = []
        var fan = false                     // образующие борта сходятся в точке `a`, иначе почти параллельны
        var a = CGPoint.zero, b = CGPoint.zero
        var open = false                    // борт смотрит на нас, а не виден сквозь стекло
        var z = 0.0                         // насколько кусок близко к нам

        func shade(_ color: (Double) -> Color) -> GraphicsContext.Shading {
            let g = Gradient(stops: stops.map { .init(color: color($0.lit), location: $0.at) })
            return fan ? .conicGradient(g, center: a, angle: .radians(b.x)) : .linearGradient(g, startPoint: a, endPoint: b)
        }
    }

    fileprivate struct Projected {
        var front = Path(), back = Path()
        var flats: [(lit: Double, path: Path)] = []   // плоские грани между настоящими углами, от тёмных к ярким
        var bands: [Band] = []
        var edge = 0.0   // 0 лицом к нам, 1 ребром

        /// Доля передней кромки в обводке. Ребром к нам стороны меняются местами, поэтому там свет делится поровну.
        var lead: Double { let k = min((max(1 - edge, 0)).squareRoot() / 0.16, 1); return 0.5 + 0.5 * k * k * (3 - 2 * k) }
    }

    /// Точки контура и отметка, где настоящий угол. У крупных фигур пологие места становятся кривой,
    /// точек ровно столько, чтобы отрезки не отличались от неё на глаз. Углы остаются острыми.
    private func curve(_ p: [CGPoint]) -> (points: [CGPoint], corner: [Bool]) {
        let n = p.count
        guard n > 4 else { return (p, [Bool](repeating: true, count: n)) }
        let side = p.indices.map { i -> (x: Double, y: Double, l: Double) in
            let a = p[i], b = p[(i + 1) % n], l = hypot(b.x - a.x, b.y - a.y)
            return l > 1e-6 ? ((b.x - a.x) / l, (b.y - a.y) / l, l) : (0, 0, 0)
        }
        let turn = p.indices.map { i -> Double in
            let u = side[(i + n - 1) % n], v = side[i]
            return atan2(u.x * v.y - u.y * v.x, u.x * v.x + u.y * v.y)
        }
        // Срезанный угол: короткая сторона между двумя длинными. Это скругление, а не грань.
        let cut = p.indices.map { i -> Bool in
            let j = (i + 1) % n, l = side[i].l
            return turn[i] * turn[j] > 0 && min(abs(turn[i]), abs(turn[j])) > 0.3 && max(abs(turn[i]), abs(turn[j])) < 1.4
                && 1.3 * l < min(side[(i + n - 1) % n].l, side[j].l)
        }
        let lean = p.indices.map { i -> CGVector? in
            let k = (i + n - 1) % n, u = side[k], v = side[i]
            guard u.l > 0, v.l > 0 else { return nil }
            if cut[i] { return CGVector(dx: u.x, dy: u.y) }
            if cut[k] { return CGVector(dx: v.x, dy: v.y) }
            guard abs(turn[i]) < 0.64 else { return nil }
            // Дуга переходит в прямую: прямая не гнётся, дуга подстраивается под неё.
            if u.l > 3 * v.l { return CGVector(dx: u.x, dy: u.y) }
            if v.l > 3 * u.l { return CGVector(dx: v.x, dy: v.y) }
            let x = u.x * v.l + v.x * u.l, y = u.y * v.l + v.y * u.l, l = hypot(x, y)
            return CGVector(dx: x / l, dy: y / l)
        }
        var out: [CGPoint] = [], corner: [Bool] = []
        out.reserveCapacity(n * 3); corner.reserveCapacity(n * 3)
        for i in 0..<n {
            let j = (i + 1) % n, a = p[i], b = p[j], l = side[i].l, flat = CGVector(dx: side[i].x, dy: side[i].y)
            out.append(a); corner.append(lean[i] == nil)
            let s = lean[i] ?? flat, e = lean[j] ?? flat
            let bend = abs(atan2(s.dx * flat.dy - s.dy * flat.dx, s.dx * flat.dx + s.dy * flat.dy)) + abs(atan2(flat.dx * e.dy - flat.dy * e.dx, flat.dx * e.dx + flat.dy * e.dy))
            let k = min(10, Int((l * size * bend).squareRoot() * 1.25) + 1)
            guard k > 1, bend > 0.01 else { continue }
            let h = l / 3 * (1 + 0.1 * bend)
            for m in 1..<k {
                let t = Double(m) / Double(k), q = 1 - t
                let w0 = q * q * q + 3 * q * q * t, w1 = t * t * t + 3 * q * t * t, w2 = 3 * q * q * t * h, w3 = 3 * q * t * t * h
                out.append(CGPoint(x: a.x * w0 + b.x * w1 + s.dx * w2 - e.dx * w3, y: a.y * w0 + b.y * w1 + s.dy * w2 - e.dy * w3))
                corner.append(false)
            }
        }
        return (out, corner)
    }

    fileprivate func project() -> Projected {
        let sz = sin(rz), cz = cos(rz), sx = sin(rx), cx = cos(rx), sy = sin(ry), cy = cos(ry), st = sin(tilt), ct = cos(tilt)
        func p(_ q: CGPoint, _ z: Double) -> CGPoint {
            let x1 = q.x * cz - q.y * sz, y1 = q.x * sz + q.y * cz
            let y2 = y1 * cx - z * sx, z2 = y1 * sx + z * cx
            let x3 = x1 * cy + z2 * sy, z3 = -x1 * sy + z2 * cy
            let y4 = y2 * ct - z3 * st, z4 = y2 * st + z3 * ct
            let s = size * 3.6 / (3.6 - z4)
            return CGPoint(x: at.x + x3 * s, y: at.y + y4 * s)
        }
        let facing = cx * cy * ct - sx * st
        let near = facing >= 0 ? depth / 2 : -depth / 2
        var out = Projected()
        out.edge = 1 - facing * facing
        let lx = cos(-2.2 + light), ly = sin(-2.2 + light)
        // Куда уходит толщина пластины. Все образующие борта сходятся в одной точке `vanish`.
        let dx = cx * sy, dy = -sx * ct - cx * cy * st, slant = hypot(dx, dy)
        // Почти ребром к нам эта точка уходит в бесконечность, там образующие считаем параллельными.
        let fan = 0.09 * slant < abs(facing)
        var small = [Path](repeating: Path(), count: Tint.grades + 1)
        let vanish = fan ? CGPoint(x: at.x - size * 3.6 * dx / facing, y: at.y - size * 3.6 * dy / facing) : .zero
        for contour in shape where contour.count > 1 {
            guard size > fine else {
                // Мелкая деталь: плоские грани в восемь ступеней яркости, на таком размере их не различить.
                let f = contour.map { p($0, near) }, b = contour.map { p($0, -near) }
                out.front.addLines(f); out.front.closeSubpath()
                out.back.addLines(b); out.back.closeSubpath()
                for i in f.indices {
                    let j = (i + 1) % f.count, ex = f[j].x - f[i].x, ey = f[j].y - f[i].y
                    let l = abs((-ey * lx + ex * ly) / max(hypot(ex, ey), 0.0001))
                    var quad = [f[i], f[j], b[j], b[i]]
                    if (quad[2].x - quad[0].x) * (quad[3].y - quad[1].y) - (quad[3].x - quad[1].x) * (quad[2].y - quad[0].y) < 0 { quad.reverse() }
                    let g = 3 * (size < 20 ? min(3, Int(l * 4)) * 2 + 1 : min(7, Int(l * 8)))
                    small[g].addLines(quad); small[g].closeSubpath()
                }
                continue
            }
            let (points, corner) = curve(contour), n = points.count
            let f = points.map { p($0, near) }, b = points.map { p($0, -near) }
            out.front.addLines(f); out.front.closeSubpath()
            out.back.addLines(b); out.back.closeSubpath()

            // Обход контура на самой пластине: по экрану его не узнать, когда она почти ребром.
            let turned = points.indices.reduce(0.0) { let q = points[$1], w = points[($1 + 1) % n]; return $0 + q.x * w.y - w.x * q.y }
            let area = f.indices.map { i -> Double in
                let j = (i + 1) % n
                return (b[j].x - f[i].x) * (b[i].y - f[j].y) - (b[i].x - f[j].x) * (b[j].y - f[i].y)
            }
            func lit(_ i: Int, _ j: Int) -> Double {
                // Кромка, уходящая вглубь, на экране сжимается в точку, и её направление там случайно.
                // Поэтому делим и на настоящую длину тоже: свет на таком месте плавно гаснет, а не вспыхивает.
                let ex = f[j].x - f[i].x, ey = f[j].y - f[i].y
                let deep = 0.15 * size * hypot(points[j].x - points[i].x, points[j].y - points[i].y)
                return min(1, 1.011 * abs(-ey * lx + ex * ly) / max((ex * ex + ey * ey + deep * deep).squareRoot(), 0.0001))
            }
            // Борт рвётся там, где угол, и там, где он поворачивается к нам другой стороной.
            let rips = f.indices.filter { corner[$0] || (area[$0] < 0) != (area[($0 + n - 1) % n] < 0) }
            for r in 0..<max(rips.count, 1) {
                let first = rips.isEmpty ? 0 : rips[r]
                let last = rips.isEmpty ? n : (r + 1 < rips.count ? rips[r + 1] : rips[0] + n)
                // Один обход у всех кусков, иначе наложения вырезают дыры.
                let back = area[first] < 0
                var line = (first...last).map { f[$0 % n] } + (first...last).reversed().map { b[$0 % n] }
                if back { line.reverse() }
                if last - first == 1 {
                    // Мелкие грани складываем по ступеням яркости, у крупных ступенька была бы видна при повороте.
                    let l = lit(first, last % n)
                    if abs(area[first]) < 160 {
                        let g = Int(l * Double(Tint.grades) + 0.5)
                        small[g].addLines(line); small[g].closeSubpath()
                    } else {
                        var one = Path()
                        one.addLines(line); one.closeSubpath()
                        out.flats.append((l, one))
                    }
                    continue
                }
                var band = Band()
                band.path.addLines(line); band.path.closeSubpath()
                band.open = back != ((turned < 0) != (near < 0))
                band.fan = fan
                band.z = (first...last).reduce(0.0) { sum, i in
                    let q = points[i % n], x = q.x * cz - q.y * sz, y = (q.x * sz + q.y * cz)
                    return sum + y * cx * st + (y * sx * cy - x * sy) * ct
                } / Double(last - first + 1)
                var along: [Double] = [], prior = 0.0
                for i in first...last {
                    let q = i % n, x = (f[q].x + b[q].x) / 2, y = (f[q].y + b[q].y) / 2
                    if fan {
                        var a = atan2(y - vanish.y, x - vanish.x)
                        if i > first { a = prior + remainder(a - prior, 2 * .pi) }
                        prior = a; along.append(a)
                    } else { along.append((y * dx - x * dy) / slant) }
                }
                let low = along.min()!, high = max(along.max()!, low + 1e-6), down = along[along.count - 1] < along[0]
                // Веер начинается чуть раньше куска: около нуля у градиента самая высокая точность.
                let margin = min((high - low) / 4, max(0, .pi - (high - low) / 2))
                if fan {
                    band.a = vanish; band.b.x = low - margin
                } else {
                    band.a = CGPoint(x: -dy / slant * low, y: dx / slant * low)
                    band.b = CGPoint(x: -dy / slant * high, y: dx / slant * high)
                }
                // В вершине свет берём по касательной, так соседние отрезки встречаются без ступеньки.
                var light = (first...last).map { i -> Double in
                    if rips.isEmpty || (i > first && i < last) { return lit((i + n - 1) % n, (i + 1) % n) }
                    return i == first ? lit(i % n, (i + 1) % n) : lit((i + n - 1) % n, i % n)
                }
                if down { along.reverse(); light.reverse() }
                // Цвета стоят через равные промежутки: вплотную друг к другу система рисует их неточно, и борт мигает.
                var k = 0
                for m in 0...shades {
                    let u = Double(m) / Double(shades), a = low + (high - low) * u
                    while k < along.count - 2, along[k + 1] < a { k += 1 }
                    let part = min(max((a - along[k]) / max(along[k + 1] - along[k], 1e-9), 0), 1)
                    band.stops.append((fan ? (a - low + margin) / (2 * .pi) : u, light[k] + (light[k + 1] - light[k]) * part))
                }
                out.bands.append(band)
            }
        }
        for (i, f) in small.enumerated() where !f.isEmpty { out.flats.append((Double(i) / Double(Tint.grades), f)) }
        out.flats.sort { $0.lit < $1.lit }
        // Порядок по глубине, а не по началу контура: иначе куски меняются местами посреди поворота.
        out.bands.sort { $0.z < $1.z }
        return out
    }
}

/// Объёмные лучи из точки.
struct Rays {
    var from: CGPoint, length: Double, count: Int, tints: [Tint], t: Double, strength: Double
}

/// Снимок мира в один момент времени: только геометрия, без рисования.
struct World {
    var slabs: [Slab], halo: Double, rays: Rays?

    init(_ slabs: [Slab], halo: Double = 0.6, rays: Rays? = nil) { self.slabs = slabs; self.halo = halo; self.rays = rays }

    /// Сдвиг в кадр и увеличение вокруг `anchor`.
    mutating func place(dx: Double, dy: Double, anchor: CGPoint, zoom: Double) {
        func move(_ p: CGPoint) -> CGPoint { CGPoint(x: anchor.x + (p.x + dx - anchor.x) * zoom, y: anchor.y + dy + (p.y - anchor.y) * zoom) }
        for i in slabs.indices { slabs[i].at = move(slabs[i].at); slabs[i].size *= zoom }
        if let r = rays { rays!.from = move(r.from); rays!.length = r.length * zoom }
    }

    /// Поворачивает всю сцену вокруг `centre`, как предмет в руке. `reach`: половина ширины фигуры.
    /// Детали стоят на разной глубине, поэтому при наклоне ближние уходят дальше, чем дальние.
    mutating func turn(yaw: Double, tilt: Double, centre: CGPoint, reach: Double) {
        guard yaw != 0 || tilt != 0 else { return }
        let sy = sin(yaw), cy = cos(yaw), st = sin(tilt), ct = cos(tilt), n = Double(max(slabs.count - 1, 1))
        func move(_ p: CGPoint, _ z: Double) -> (CGPoint, Double) {
            let x = p.x - centre.x, y = p.y - centre.y
            let x1 = x * cy + z * sy, z1 = -x * sy + z * cy
            let y2 = y * ct - z1 * st, z2 = y * st + z1 * ct
            // Делим на перспективу покоя: без поворота всё стоит ровно на своих местах, и первый миг поворота без скачка.
            let s = (5 * reach - z) / (5 * reach - z2)
            return (CGPoint(x: centre.x + x1 * s, y: centre.y + y2 * s), s)
        }
        for i in slabs.indices {
            let (at, s) = move(slabs[i].at, reach * (0.16 * tanh(slabs[i].z) + 0.20 * (Double(i) / n - 0.5)))
            slabs[i].at = at; slabs[i].size *= s
            slabs[i].ry += yaw; slabs[i].tilt += tilt
            slabs[i].light += 1.4 * yaw - 0.9 * tilt      // блик скользит по стеклу
        }
        if let r = rays { rays!.from = move(r.from, 0).0 }
    }

    /// На сколько точек сдвинулась самая быстрая деталь.
    func travel(to other: World) -> Double {
        zip(slabs, other.slabs).map { a, b in
            // Растаявшая пластина может спокойно вернуться в начало ленты.
            if min(a.alpha, b.alpha) < 0.02 { return 0 }
            return hypot(a.at.x - b.at.x, a.at.y - b.at.y) + abs(a.size - b.size) + a.size * (abs(a.rx - b.rx) + abs(a.ry - b.ry) + abs(a.rz - b.rz) + abs(a.tilt - b.tilt))
        }.max() ?? 0
    }

    /// Порядок рисования: дальние раньше.
    var ordered: [Slab] {
        slabs.contains { $0.z != 0 } ? slabs.enumerated().sorted { ($0.element.z, $0.offset) < ($1.element.z, $1.offset) }.map(\.element) : slabs
    }

    /// Прямоугольник, который занимает стекло без ореола.
    var extent: CGRect { slabs.filter { $0.alpha > 0.15 }.reduce(CGRect.null) { $0.union($1.project().front.boundingRect) } }
}

/// Рисует мир с настоящим motion blur: тело складывается из промежуточных положений за время «выдержки».
/// Ореол и лучи и так размыты, их хватает одного раза.
func drawWorld(_ c: GraphicsContext, middle: World, samples: [World], unit: Double) {
    if let r = middle.rays { drawRays(c, r) }
    let parts = middle.slabs.map { $0.project() }
    let solid = FillStyle(eoFill: true)

    var aura = c
    aura.addFilter(.blur(radius: unit * 0.08))
    aura.opacity = middle.halo
    aura.drawLayer { g in
        for (s, p) in zip(middle.slabs, parts) {
            var side = g
            side.opacity = s.alpha
            side.translateBy(x: cos(-2.2 + s.light) * s.size * 0.22, y: sin(-2.2 + s.light) * s.size * 0.22)
            side.fill(p.front, with: .color(s.tint.main), style: solid)
        }
    }

    c.drawLayer { sum in
        for sample in samples {
            var g = sum
            g.blendMode = .plusLighter
            g.opacity = 1 / Double(samples.count)
            g.drawLayer { layer in for s in sample.ordered { drawBody(layer, s) } }
        }
    }

    var bloom = c
    bloom.blendMode = .plusLighter
    bloom.addFilter(.blur(radius: unit * 0.016))
    bloom.opacity = 0.42
    bloom.drawLayer { g in
        for (s, p) in zip(middle.slabs, parts) {
            var g = g
            g.opacity = s.alpha
            let lead = p.lead
            g.stroke(p.front, with: .color(s.tint.main.opacity(lead)), lineWidth: 1.4)
            if lead < 1 { g.stroke(p.back, with: .color(s.tint.main.opacity(1 - lead)), lineWidth: 1.4) }
            func glow(_ lit: Double) -> Color {
                let k = min(max(lit * 2 - 1, 0), 1)
                return s.tint.main.opacity(0.75 * k + 0.25 * p.edge * min(1, 3 * k))
            }
            for f in p.flats where f.lit > 0.5 { g.fill(f.path, with: .color(glow(f.lit))) }
            for b in p.bands where b.stops.contains(where: { $0.lit > 0.5 }) { g.fill(b.path, with: b.shade(glow)) }
        }
    }
}

/// Одна пластина: дальняя сторона, грани, лицо с мягким светом, кромка.
private func drawBody(_ c: GraphicsContext, _ s: Slab) {
    var c = c
    c.opacity = s.alpha
    let p = s.project(), solid = FillStyle(eoFill: true)
    let a = -2.2 + s.light, dx = cos(a) * s.size, dy = sin(a) * s.size
    // Почти ребром лицо гаснет и становится таким же, как изнанка: стороны меняются местами незаметно.
    let lead = p.lead, shown = 2 * lead - 1
    c.fill(p.back, with: .color(s.tint.deep.opacity(0.55)), style: solid)
    if shown < 1 { c.fill(p.front, with: .color(s.tint.deep.opacity(0.55 * (1 - shown))), style: solid) }
    // Сначала борт, который виден сквозь стекло, потом плоские грани и борт, который смотрит на нас.
    func wall(_ lit: Double) -> Color { s.tint.wall(lit, edge: p.edge) }
    for b in p.bands where !b.open { c.fill(b.path, with: b.shade(wall)) }
    for f in p.flats { c.fill(f.path, with: .color(wall(f.lit))) }
    for b in p.bands where b.open { c.fill(b.path, with: b.shade(wall)) }
    var face = c
    face.opacity = s.alpha * shown
    face.fill(p.front, with: .linearGradient(
        Gradient(stops: [.init(color: s.tint.rim.opacity(0.95), location: 0), .init(color: s.tint.main.opacity(0.95), location: 0.30),
                         .init(color: s.tint.main.opacity(0.62), location: 0.58), .init(color: s.tint.deep.opacity(0.60), location: 0.95)]),
        startPoint: CGPoint(x: s.at.x + dx, y: s.at.y + dy), endPoint: CGPoint(x: s.at.x - dx, y: s.at.y - dy)), style: solid)
    // Мягкая полоса света, которая медленно проходит по пластине.
    let band = 0.5 + 0.32 * sin(s.light * 1.3 + s.ry)
    face.fill(p.front, with: .linearGradient(
        Gradient(stops: [.init(color: s.tint.rim.opacity(0), location: band - 0.18), .init(color: s.tint.rim.opacity(0.38), location: band),
                         .init(color: s.tint.rim.opacity(0), location: band + 0.14)]),
        startPoint: CGPoint(x: s.at.x - dy, y: s.at.y + dx), endPoint: CGPoint(x: s.at.x + dy, y: s.at.y - dx)), style: solid)
    c.stroke(p.back, with: .color(s.tint.rim.opacity(0.75 - 0.47 * lead)), lineWidth: 0.6 - 0.1 * lead)
    c.stroke(p.front, with: .color(s.tint.rim.opacity(0.28 + 0.47 * lead)), lineWidth: 0.5 + 0.1 * lead)
}

/// Ширина и яркость каждого луча медленно дышат.
private func drawRays(_ c: GraphicsContext, _ r: Rays) {
    var g = c
    g.blendMode = .plusLighter
    g.addFilter(.blur(radius: max(1, r.length * 0.014)))
    g.drawLayer { l in
        for i in 0..<r.count {
            let k = Double(i)
            let a = k / Double(r.count) * 2 * .pi + 0.35 * sin(k * 2.4) + 0.06 * r.t + 0.10 * sin(r.t * 0.5 + k)
            let w = 0.035 + 0.055 * (0.5 + 0.5 * sin(r.t * 0.7 + k * 1.9))
            let power = min(1, r.strength * (0.35 + 0.65 * (0.5 + 0.5 * sin(r.t * 0.9 + k * 2.7))))
            var ray = Path()
            ray.move(to: r.from)
            ray.addLine(to: CGPoint(x: r.from.x + r.length * cos(a - w), y: r.from.y + r.length * sin(a - w)))
            ray.addLine(to: CGPoint(x: r.from.x + r.length * cos(a + w), y: r.from.y + r.length * sin(a + w)))
            ray.closeSubpath()
            let color = r.tints[i % r.tints.count].main
            l.fill(ray, with: .radialGradient(Gradient(colors: [color.opacity(power), color.opacity(power * 0.35), color.opacity(0)]),
                                              center: r.from, startRadius: 0, endRadius: r.length))
        }
    }
}
