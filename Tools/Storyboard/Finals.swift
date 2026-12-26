// Сцена 13, четыре варианта финала. Только раскадровка: три кадра на вариант, время 0…1, 1…2, 2…3.
// Во всех вариантах искра встаёт точкой над i, имя занимает весь экран.
import SwiftUI
@testable import Engine

@MainActor enum Finals {
    static let bare = "Lucıd"        // i без точки: точка это искра
    /// Имя шириной `width` серединой в `at`: размер букв и место точки над i.
    static func name(_ width: Double, _ at: CGPoint) -> (size: Double, dot: CGPoint) {
        let s = width / measure(bare, 1), x = at.x - width / 2 + measure("Luc", s) + measure("ı", s) / 2
        return (s, CGPoint(x: x, y: at.y - 0.375 * s))
    }
    static func spark(_ at: CGPoint, _ size: Double, reach: Double, glow: Double, _ t: Double) -> [Layer] { let s = Starts.spark(at, size, reach: reach, glow: glow, 2 + t); return [s.0, s.1] }

    // Б. Все фигуры ролика слетаются и складываются в имя.
    static let spots: (points: [CGPoint], step: Double) = {
        let at = CGPoint(x: 960, y: 585), n = name(1720, at)
        let r = ImageRenderer(content: ZStack { Color.black; Canvas { c, _ in ink(c, bare, at.x, at.y, n.size, weight: .black) } }.frame(width: W, height: H))
        var p = [UInt8](repeating: 0, count: Int(W * H))
        CGContext(data: &p, width: Int(W), height: Int(H), bitsPerComponent: 8, bytesPerRow: Int(W), space: CGColorSpaceCreateDeviceGray(), bitmapInfo: 0)!.draw(r.cgImage!, in: CGRect(x: 0, y: 0, width: W, height: H))
        func grid(_ step: Double) -> [CGPoint] {
            var out: [CGPoint] = [], row = 0, y = 6.0
            while y < H { var x = row % 2 == 0 ? 6.0 : 6 + step / 2; while x < W { if p[Int(y) * Int(W) + Int(x)] > 128 { out.append(CGPoint(x: x, y: y)) }; x += step }; y += step * 0.866; row += 1 }
            return out
        }
        var step = 60.0; while grid(step).count < 560 { step -= 0.25 }       // ровно столько фигур, сколько в приложении
        let out = Array(grid(step).prefix(560))
        return (out, step)
    }()
    static func crowd(_ t: Double) -> [Layer] {
        let n = name(1720, CGPoint(x: 960, y: 585)), k = t < 1 ? 0.20 : t < 2 ? 0.72 : 1, all = spots.points
        let slabs = all.enumerated().flatMap { i, p -> [Slab] in
            let q = Double(i), own = min(max((k * 1.35 - 0.35 * dice(i, 151)), 0), 1), a = own * own * (3 - 2 * own)
            let w = q * 2.39996 + 2.2 * a, r = 0.30 + 0.95 * dice(i, 152).squareRoot(), far = CGPoint(x: 960 + 1060 * r * cos(w), y: 540 + 640 * r * sin(w))
            let size = lerp(30 + 46 * pow(dice(i, 153), 2), spots.step * 0.62, a)
            return put(Chaos.kit[(i * 89 + 7) % Chaos.kit.count], lerp(far.x, p.x, a), lerp(far.y, p.y, a), size, turn: i, rx: 0.5 * sin(q + t) * (1.15 - a), ry: 0.8 * sin(q * 1.7 + t) * (1.15 - a), rz: 1.2 * sin(q * 2.1 + t) * (1.1 - a), z: dice(i, 154))
        }
        let at = t < 1 ? mid : t < 2 ? CGPoint(x: 1090, y: 330) : n.dot, s = spark(at, t < 1 ? 150 : t < 2 ? 130 : 0.135 * n.size, reach: t < 1 ? 900 : 1300, glow: 0.85, t)
        return [s[0], pen(alpha: t < 2 ? 0 : 0.22) { ink($0, bare, 960, 585, n.size, weight: .black) }, pane(slabs.filter { t > 1 || hypot($0.at.x - 960, $0.at.y - 540) > 190 }, halo: 0.45, unit: 300), s[1]]
    }

    // В. Огромные стеклянные буквы пролетают мимо камеры и встают в имя.
    static func glass(_ t: Double) -> [Layer] {
        let w = Births.row(bare, x: 960, y: 590, width: 1560, wide: 128, t: t, mess: t < 2 ? 0.5 : 0.16, from: 3), size = w.slabs[0].size, dot = CGPoint(x: w.spots[3].x, y: 590 - 1.13 * size)
        let far = t < 1 ? 2.35 : t < 2 ? 1.28 : 1, turn = t < 1 ? 0.5 : t < 2 ? 0.16 : 0
        let hues: [Tint] = [.violet, .cyan, .magenta, .yellow, .blue]
        let slabs = w.slabs.enumerated().map { i, s in
            var s = s; let d = CGPoint(x: s.at.x - 960, y: s.at.y - 540), m = Double(i) - 2
            s.tint = hues[i]; s.at = CGPoint(x: 960 + (d.x * cos(turn) - d.y * sin(turn)) * far * (t < 1 ? 0.92 : 1), y: 540 + (d.x * sin(turn) + d.y * cos(turn)) * far + (t < 2 ? 70 * sin(m * 2.2) * far : 0))
            s.size *= far * (t < 1 ? 0.92 : 1); s.ry += t < 2 ? 0.55 * m * turn : 0; s.rz += turn * 0.8 + (t < 2 ? 0.25 * sin(m * 3) * turn : 0); s.light = 0.6 * t + 0.5 * Double(i); return s
        }
        let sp = t < 1 ? mid : t < 2 ? CGPoint(x: 1120, y: 285) : dot, s = spark(sp, t < 1 ? 95 : t < 2 ? 120 : 0.40 * size, reach: 1500, glow: 0.95, t)
        let ring = Births.things(300..<(t < 2 ? 350 : 380), t, inner: t < 1 ? 0.30 : 0.78, outer: t < 1 ? 1.1 : 1.16, size: t < 1 ? 44 : 60).filter { t < 2 || abs($0.at.y - 560) > 330 || abs($0.at.x - 960) > 860 }
        return [Births.rays(sp, 1, t), s[0], pane(ring, halo: 0.4, unit: 400), pane(slabs, halo: 0.55, unit: 1000), s[1]]
    }

    // Г. Имя стоит в темноте. Искра пролетает за буквами, и сквозь них бьёт свет.
    static func light(_ t: Double) -> [Layer] {
        let at = CGPoint(x: 960, y: 590), n = name(1700, at), from = t < 1 ? CGPoint(x: 330, y: 470) : t < 2 ? CGPoint(x: 900, y: 640) : n.dot, path = outline(bare, n.size, weight: .black)
        let place = CGAffineTransform(translationX: at.x, y: at.y), shape = path.applying(place), wide = t < 1 ? 620.0 : t < 2 ? 900 : 2600
        let violet = Color(red: 0.42, green: 0.20, blue: 1), pink = Color(red: 0.95, green: 0.35, blue: 0.95)
        let s = spark(from, t < 2 ? 100 : 0.135 * n.size, reach: 1500, glow: t < 2 ? 1 : 0.9, t)
        return [
            pen { c in      // лучи: имя, растянутое от искры много раз
                var g = c; g.blendMode = .plusLighter
                for k in 0..<180 {
                    let u = Double(k) / 180, z = 1 + 0.9 * u + 1.7 * u * u; var h = g; h.opacity = (t < 1 ? 0.022 : t < 2 ? 0.017 : 0.013) * pow(1 - u, 1.2)
                    h.translateBy(x: from.x, y: from.y); h.scaleBy(x: z, y: z); h.translateBy(x: -from.x, y: -from.y)
                    h.fill(shape, with: .radialGradient(Gradient(colors: [pink, violet, violet.opacity(0.7), violet.opacity(0)]), center: from, startRadius: 0, endRadius: wide))
                }
            },
            pen { c in
                c.fill(shape, with: .color(.black))
                c.stroke(shape, with: .radialGradient(Gradient(colors: [.white, violet, violet.opacity(0.28)]), center: from, startRadius: 0, endRadius: wide * 1.3), lineWidth: 2.5)
                c.fill(shape, with: .radialGradient(Gradient(stops: [.init(color: .white, location: 0), .init(color: Color(red: 0.96, green: 0.92, blue: 1), location: t < 2 ? 0.34 : 0.62), .init(color: violet.opacity(t < 2 ? 0.75 : 1), location: t < 2 ? 0.66 : 1.0), .init(color: Color(red: 0.10, green: 0.05, blue: 0.22), location: 1)]), center: from, startRadius: 0, endRadius: wide))
            }] + s
    }

    // Д. Имя и кнопка из начала. Курсор тянется к ней, и ролик замыкается.
    static func again(_ t: Double) -> [Layer] {
        let y = t < 1 ? 560.0 : 440, wide = t < 1 ? 1240.0 : 1500, n = name(wide, CGPoint(x: 960, y: y)), press = t > 2 ? 0.8 : 0
        let s = spark(t < 1 ? CGPoint(x: n.dot.x, y: n.dot.y - 10) : n.dot, 0.15 * n.size, reach: 1500, glow: 0.9, t)
        let bits = (0..<150).map { i -> Slab in
            let k = Double(i), a = k * 2.39996 + 0.1 * t, r = 0.42 + 0.75 * dice(i, 161).squareRoot()
            return Slab(shape: Shape2D.glint, tint: Opening.hues[i % 7], at: CGPoint(x: 960 + 1060 * r * cos(a), y: 540 + 620 * r * sin(a)), size: 8 + 34 * pow(dice(i, 162), 2.5), rx: 0.4 * sin(k + t), ry: 0.7 * sin(k * 1.7 + t), rz: 0.4 * sin(k), depth: 0.25, light: k + t, z: -1)
        }.filter { abs($0.at.x - 960) > 800 || abs($0.at.y - 500) > 360 }
        let size = t < 2 ? 300.0 : 372, at = t < 2 ? CGPoint(x: 1190, y: 900) : CGPoint(x: 960, y: 838)
        return [s[0], pane(bits, halo: 0.5, unit: 350), pen { ink($0, bare, 960, y, n.size, weight: .black) }, s[1],
                t < 1 ? nothing : pen { c in drawPlate(c, "Begin", at: at, size: size * (1 - 0.05 * press), rx: t < 2 ? 0.45 : 0.06, ry: t < 2 ? -0.95 : 0.05, rz: t < 2 ? -0.22 : 0) },
                pane(t < 1 ? [] : t < 2 ? cursor(1660, 960, 120) : cursor(1140, 868, 120, press: press), halo: 0.4, unit: 400)]
    }
    static func layers(_ kind: String, _ t: Double) -> [Layer] { kind == "fb" ? crowd(t) : kind == "fc" ? glass(t) : kind == "fd" ? light(t) : again(t) }
}
