// Сцены 7–9: числа, цитаты лучами, планета.
import SwiftUI
@testable import Engine

@MainActor enum Numbers {
    static let kit = Chaos.kit
    static func pick(_ i: Int) -> String { kit[(i * 89 + 7) % kit.count] }
    /// Только собственные фразы приложения: в стене текста нет чужих авторов.
    static let own: [String] = english.filter { $0.author == nil && (18...52).contains($0.text.count) }.map(\.text)
    static let rows: [String] = (0..<27).map { r in (0..<6).map { own[(r * 17 + $0 * 5) % own.count] }.joined(separator: "   ") }
    static let heart = CGPoint(x: 958, y: 478)         // отверстие шестёрки, в нём остаётся звезда

    /// Ровно 560 точек внутри числа 560.
    static let dots: [CGPoint] = {
        let r = ImageRenderer(content: ZStack { Color.black; Canvas { c, _ in word(c, "560", 960, 420, 760, weight: .black, glow: false) } }.frame(width: W, height: H))
        var p = [UInt8](repeating: 0, count: Int(W * H))
        CGContext(data: &p, width: Int(W), height: Int(H), bitsPerComponent: 8, bytesPerRow: Int(W), space: CGColorSpaceCreateDeviceGray(), bitmapInfo: 0)!.draw(r.cgImage!, in: CGRect(x: 0, y: 0, width: W, height: H))
        func grid(_ step: Double) -> [CGPoint] {
            var out: [CGPoint] = [], row = 0, y = 4.0
            while y < H { var x = row % 2 == 0 ? 4.0 : 4 + step / 2; while x < W { if p[Int(y) * Int(W) + Int(x)] > 128 { out.append(CGPoint(x: x, y: y)) }; x += step }; y += step * 0.866; row += 1 }
            return out
        }
        var step = 60.0; while grid(step).count < 560 { step -= 0.25 }
        return Array(grid(step).prefix(560))
    }()
    /// Один непрерывный отъезд: от толпы вокруг звезды до целого числа.
    static func zoom(_ t: Double) -> Double { exp(1.55 * exp(-2.7 * t)) * (1 - 0.012 * t) }

    static func figures(_ t: Double) -> [Slab] {
        let z = zoom(t), at = lerp(mid, heart, 1 - exp(-3.2 * max(t, 0)))
        var out: [Slab] = []
        for (i, p) in dots.enumerated() {
            let k = Double(i), late = 0.28 * dice(i, 61), b = soft(1.45 + late, 2.15 + late, t), rim = i % 17 == 0
            if b >= 1, !rim { continue }
            var x = at.x + (p.x - heart.x) * z, y = at.y + (p.y - heart.y) * z, size = 22 * z
            let edge = 2 * size + 60       // запас по размеру самой фигуры, иначе крупные возникают в кадре целиком
            if x < -edge || x > W + edge || y < -edge || y > H + edge { if b <= 0 { continue } }
            if b > 0 {
                let a = atan2(y - 540, x - 960) + 0.7 * b
                if rim {
                    let q = k * 2.39996, r = 1.0 + 0.14 * dice(i, 62), side = CGPoint(x: 960 + 985 * r * cos(q + 0.05 * t), y: 540 + 565 * r * sin(q + 0.05 * t))
                    x = lerp(x, side.x, b); y = lerp(y, side.y, b); size = lerp(size, 44 + 40 * dice(i, 63), b)
                } else { let far = hypot(x - 960, y - 540) + 1500 * pow(b, 1.4); x = 960 + far * cos(a); y = 540 + far * 0.8 * sin(a); size *= 1 + 2.2 * b }
            }
            out += put(pick(i), x, y, size, turn: i, rx: 0.25 * sin(k + t), ry: 0.35 * sin(k * 1.7 + 1.3 * t), rz: 0.25 * sin(k * 2.3 + 0.9 * t) + 1.5 * b)
        }
        return out
    }
    static func wall(_ c: GraphicsContext, _ t: Double, _ color: Color) {
        for (r, line) in rows.enumerated() {
            let way = r % 2 == 0 ? -1.0 : 1.0, x = -500 - Double((r * 137) % 420) + way * 46 * t
            c.draw(Text(line).font(.system(size: 33, weight: .bold).width(.expanded)).foregroundStyle(color), at: CGPoint(x: x, y: 8 + Double(r) * 41), anchor: .leading)
        }
    }
    static func layers(_ t: Double) -> [Layer] {
        let z = zoom(t), at = lerp(mid, heart, 1 - exp(-3.2 * max(t, 0))), show = soft(1.45, 2.05, t), come = fly(1.6, 2.2, t)
        let zero = CGPoint(x: 960 + measure("1120", 600) / 2 - measure("0", 600) / 2, y: 415), into = dive(2.5, 3.0, 17, t)
        func view(_ c: GraphicsContext) -> GraphicsContext { c.seen(lerp(mid, zero, soft(2.3, 2.85, t)), into) }
        var star = Chaos.star(4 + max(t, -4)).suffix(1).map { $0 }
        for i in star.indices { star[i].at = at; star[i].size = 340 * z / exp(1.55) * (1 - soft(1.5, 2.0, t)) }
        let name = fly(0.7, 1.3, t), off = soft(1.45, 1.95, t), end = 1 - soft(2.85, 3.13, t)
        return [
            pane([], rays: Rays(from: mid, length: 1500, count: 14, tints: [.violet, .magenta, .blue], t: 5 + 0.8 * t, strength: 0.6), alpha: soft(-0.4, 0.2, t) * (1 - show)),
            pen(alpha: show * end) { c in wall(view(c), t, Color(red: 0.56, green: 0.33, blue: 1).opacity(0.34)) },
            pen(alpha: min(come * 2, 1) * end) { c in
                var g = view(c); let s = 0.55 + 0.45 * come
                g = g.seen(mid, s * (1 + 0.02 * max(t - 1.6, 0)))
                g.clipToLayer { m in word(m, "1120", 960, 400, 600, weight: .black, glow: false); word(m, "quotes", 960, 850, 330, weight: .black, glow: false) }
                g.fill(Path(CGRect(x: -400, y: -300, width: W + 800, height: H + 600)), with: .color(Color(red: 0.36, green: 0.16, blue: 0.86))); wall(g, t, .white)
            },
            pane(seen(figures(t), lerp(mid, zero, soft(2.3, 2.85, t)), into), halo: 0.45, unit: 300),
            t < 0 || t > 2 ? nothing : pane(star, halo: 0.6, unit: 800),
            pen(alpha: min(name * 2, 1) * (1 - off)) { c in word(c, "figures", 960, 900 + 260 * (1 - name) + 420 * off - 8 * t, 230, weight: .black, glow: false) }]
    }
}

@MainActor enum Burst {
    static let color: [Color] = [.white, Color(red: 0.79, green: 0.69, blue: 1), Color(red: 0.62, green: 0.42, blue: 1)]
    /// Лучи: строка и место каждой буквы в логарифме расстояния. Буквы растут к краям, поэтому полёт это простой сдвиг.
    static let rays: [(chars: [Character], at: [Double], long: Double)] = (0..<34).map { i in
        let a = Double(i) / 34 * 2 * .pi, text = Array(Numbers.own[(i * 23 + 4) % Numbers.own.count] + "   "), chars = cos(a + 0.1) < 0 ? Array(text.reversed()) : text
        var at: [Double] = [], x = 0.0
        for ch in chars { let d = log(1 + 0.105 * measure(String(ch), 100, weight: .bold) / 100); at.append(x + d / 2); x += d }
        return (chars, at, x)
    }
    /// Сколько пролетели к моменту `t`: сначала быстро, потом ровно, без остановки.
    static func flow(_ t: Double) -> Double { 0.40 * t + 1.25 * (1 - exp(-1.7 * (t + 0.35))) }
    static func turn(_ t: Double) -> Double { 0.05 + 0.045 * t }

    static func text(_ c: GraphicsContext, _ t: Double, calm: Double) {
        let font = Font.system(size: 100, weight: .bold).width(.expanded), low = log(58.0), high = log(1280.0)
        var ready: [String: GraphicsContext.ResolvedText] = [:]
        for (i, ray) in rays.enumerated() {
            let a = Double(i) / 34 * 2 * .pi + turn(t), left = cos(Double(i) / 34 * 2 * .pi + 0.1) < 0
            let shift = (dice(i, 4) * ray.long + flow(t)).truncatingRemainder(dividingBy: ray.long)
            var base = low + shift - ray.long
            while base < high {
                for (j, d) in ray.at.enumerated() {
                    let p = base + d; if p < low || p > high || ray.chars[j] == " " { continue }
                    let r = exp(p), x = 960 + r * cos(a), y = 540 + r * sin(a), k = r * 0.105 / 100
                    if x < -90 || x > W + 90 || y < -90 || y > H + 90 { continue }
                    let key = "\(i % 3)\(ray.chars[j])", glyph = ready[key] ?? c.resolve(Text(String(ray.chars[j])).font(font).foregroundStyle(color[i % 3])); ready[key] = glyph
                    // Вокруг главной строки лучи тише
                    let quiet = 1 - calm * exp(-pow((y - 560) / 120, 2)) * 0.95
                    var g = c; g.opacity = min((r - 58) / 420, 1) * quiet; g.translateBy(x: x, y: y); g.rotate(by: .radians(left ? a + .pi : a)); g.scaleBy(x: k, y: k); g.draw(glyph, at: .zero)
                }
                base += ray.long
            }
        }
    }
    static func objects(_ t: Double, calm: Double) -> [Slab] {
        (0..<64).flatMap { i -> [Slab] in
            let a = (Double(i * 7 % 34) + 0.5) / 34 * 2 * .pi + turn(t), span = 2.1, u = (dice(i, 12) * span + flow(t)).truncatingRemainder(dividingBy: span), r = 150 * exp(u), k = Double(i)
            let y = 540 + r * sin(a), quiet = 1 - calm * exp(-pow((y - 520) / 170, 2))
            return put(Numbers.pick(i * 5), 960 + r * cos(a), y, r * 0.078, turn: i, rx: 0.4 * sin(k + t), ry: 0.6 * sin(k * 1.7 + 1.4 * t), rz: 0.4 * sin(k * 2.3 + t), alpha: min(u * 3, 1) * quiet)
        }
    }
    static func layers(_ t: Double) -> [Layer] {
        let show = soft(-0.3, 0.2, t), dim = 1 - 0.45 * soft(0.45, 1.1, t) - 0.33 * soft(1.8, 2.4, t) - 0.22 * soft(2.95, 3.45, t)
        let calm = soft(0.5, 1.0, t) * (1 - soft(1.75, 2.1, t))
        let a = fly(0.5, 1.15, t), out = soft(1.6, 2.1, t), z = (0.25 + 0.75 * a) * (1 + 0.03 * (t - 0.5)) * exp(1.3 * out), line = CGPoint(x: 960, y: 540)
        let b = fly(1.85, 2.5, t), go = soft(2.95, 3.5, t), wide = b * (1 + 2.6 * go) * (1 + 0.02 * max(t - 2, 0))
        return [
            pen(alpha: show * dim) { text($0, t, calm: calm) },
            pane(objects(t, calm: calm), halo: 0.45, unit: 350, alpha: show * min(dim + 0.35, 1) * (1 - soft(2.9, 3.4, t))),
            pen(alpha: min(a * 2, 1) * (1 - out)) { c in word(c.seen(line, z), "Slow is a speed, too.", 960, 565, 160, glow: false) },
            t < 2.2 ? pane(seen(put("snail", 1120 + 95 * (t - 0.5), 395 + 3 * sin(7 * t), 165, ry: 0.35 + 0.1 * sin(2 * t), rz: 0.02 * sin(7 * t)), line, z), halo: 0.7, unit: 500, alpha: min(a * 2, 1) * (1 - out)) : nothing,
            pen(alpha: min(b * 2, 1) * (1 - go)) { c in
                let s = 0.3 + 0.7 * min(wide, 1) + max(wide - 1, 0) * 0.4
                word(c, "NE", 960 + 280 * wide, 540 - 170 * wide, 620 * s, weight: .black, glow: false); word(c, "FOR YOU", 960, 540 + 290 * wide, 330 * s, weight: .black, glow: false)
            },
            t > 1.85 ? Globe.orb(t, alpha: min(b * 2, 1)) : nothing]
    }
}

@MainActor enum Globe {
    /// Один стеклянный гироскоп на сцены 8, 9 и 10. `t` считается от начала сцены 8, сцена 9 начинается в 3,5, сцена 10 в 6,5.
    /// Буква O в ONE → рядом с TAP → буква O в CLOSER → большой над TURN IT → центр сцены 10.
    static func path(_ t: Double) -> (at: CGPoint, r: Double) {
        let x = track([(2.0, 462), (3.0, 468), (3.78, 1540), (4.22, 1551), (4.98, 936), (5.32, 930), (5.9, 957), (7.4, 960)], t)
        let y = track([(2.0, 374), (3.0, 372), (3.78, 596), (4.22, 606), (4.98, 546), (5.32, 537), (5.86, 376), (6.16, 370), (7.0, 556), (7.6, 560)], t)
        let r = exp(track([(2.0, log(212)), (3.0, log(220)), (3.8, log(200)), (4.2, log(207)), (4.95, log(262)), (5.35, log(275)), (5.85, log(249)), (6.2, log(254)), (7.0, log(200)), (8.6, log(210))], t))
        return (CGPoint(x: x, y: y), r * (0.02 + 0.98 * fly(1.85, 2.55, t)))
    }
    /// Моменты выдержки. Во время быстрого вращения их больше, иначе кольца двоятся.
    static func moments(_ t: Double) -> [Double] {
        guard t > 5.35, t < 6.9 else { return [-0.375, 0.125, 0.375, -0.125] }
        return (0..<16).map { (k: Int) -> Double in let place = Double((k * 7) % 16) + 0.5; return place / 16 - 0.5 }
    }
    static func orb(_ t: Double, focus: CGPoint = mid, zoom: (Double) -> Double = { _ in 1 }, to: CGPoint = mid, alpha: Double = 1) -> Layer {
        guard alpha > 0.004 else { return nothing }
        // Выдержка короче кадра, поэтому все её моменты делят один расчёт, на середине кадра
        let f = Pace.middle(t)
        func place(_ t: Double) -> (CGPoint, Double) { let p = path(t), z = zoom(t); return (CGPoint(x: to.x + (p.at.x - focus.x) * z, y: to.y + (p.at.y - focus.y) * z), p.r * z) }
        let (at, r) = place(t); guard r > 2 else { return nothing }
        var l = Gem.moving(moments(f).map { Gem.gyro(at: f + $0 / 110 * Pace.shutter) }, frame: f, at, radius: r, still: place(f), reach: 2.35); l.alpha = alpha; return l
    }
    static func space(_ t: Double, _ alpha: Double) -> Layer {
        var s = stars(120, seed: 3)
        for i in s.indices { let far = 0.3 + s[i].size / 26; s[i].at.x -= 14 * far * t; s[i].ry += 0.8 * t; s[i].alpha *= 0.75 + 0.25 * sin(2 * t + Double(i)) }
        return pane(s, halo: 0.5, unit: 350, alpha: alpha)
    }
}
