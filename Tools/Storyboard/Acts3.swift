// Сцены 10–13: три цитаты, выбор разделов, секции, финал.
import SwiftUI
@testable import Engine

@MainActor enum Quotes {
    static let masks: [(x: Double, y: Double, blue: Bool, k: Double)] = {
        var out: [(x: Double, y: Double, blue: Bool, k: Double)] = []
        for r in 0..<5 { for q in 0..<9 { let x = 960 + (Double(q) - 4) * 236, y = 540 + Double(r - 2) * 262; if hypot(x - 960, y - 540) > 60 { out.append((x, y, (r + q) % 3 == 0, Double(r * 9 + q))) } } }
        return out
    }()
    static let near: [(Double, Double, Double, Double)] = [(112, 408, 118, -0.2), (585, 118, 92, 0.25), (1392, 395, 104, 0.3), (1815, 128, 122, 0.2), (300, 720, 112, 0.35), (520, 1020, 100, -0.3), (1300, 975, 96, 0.4), (1700, 730, 126, -0.25)]
    static let hung: [(name: String, x: Double, y: Double, size: Double, rot: Double)] = [
        ("star", 110, 250, 70, 0.1), ("heart", 985, 455, 92, -0.1), ("key", 1785, 420, 96, 0.12), ("fish", 150, 720, 100, 0.08), ("diamond", 850, 700, 66, -0.05), ("bell", 1690, 690, 92, -0.12),
        ("butterfly", 190, 480, 62, 0.1), ("planet", 1090, 960, 88, 0.1), ("cup", 1830, 960, 82, 0.06), ("feather", 700, 130, 60, 0.3), ("cherry", 1620, 120, 60, 0), ("leaf", 330, 985, 72, 0.4), ("lamp", 1010, 170, 64, 0)]
    static let words: [(text: String, x: Double, y: Double, size: Double, rot: Double)] = [
        ("Everything", 560, 330, 160, -3), ("hangs", 1470, 290, 160, 3.5), ("by thin", 500, 590, 150, 2.5), ("threads.", 1300, 590, 150, -2.5), ("And yet", 540, 862, 158, -2), ("it holds.", 1390, 850, 158, 2)]

    /// Ряд букв среди масок: волна от середины расталкивает его на `push`.
    static func letters(_ c: GraphicsContext, _ line: String, y: Double, width: Double, push: Double, mess: Double, _ t: Double) {
        let k = width / measure(line, 200, weight: .heavy, width: .compressed); var x = 960 - width / 2
        for (n, ch) in line.enumerated() {
            let w = measure(String(ch), 200, weight: .heavy, width: .compressed) * k, at = x + w / 2, m = Double(n); x += w
            let near = exp(-pow((at - 960) / 420, 2)) * push, up = y < 540 ? -1.0 : 1.0
            word(c, String(ch), at, y + up * 46 * near + mess * 34 * sin(m * 2.3) * near + 5 * sin(2 * t + m * 0.7), 200 * k,
                 rot: (at - 960) / 420 * near * 9 * -up + mess * 20 * sin(m * 1.9 + 0.5 * t) * (0.25 * push + near), weight: .heavy, wide: .compressed, glow: false)
        }
    }
    static func axis(_ t: Double) -> [Layer] {
        guard t < 2.25 else { return [nothing, nothing, nothing, nothing, nothing] }
        let c0 = CGPoint(x: 960, y: 560), z = dive(1.65, 2.2, 10, t), alive = 1 - soft(1.95, 2.22, t), k = fly(0, 0.75, t), turn = -9 + 9 * t, r = 0.5 + 0.5 * k
        let far = [(150.0, 170.0, 74.0, 1), (1790, 200, 104, 3), (1700, 930, 66, 5), (70, 1010, 84, 6), (520, 70, 34, 2), (1330, 1010, 40, 4)].enumerated().flatMap { i, p in
            put("planet", 960 + (p.0 - 960) * (1.25 - 0.25 * k) - 10 * t, 560 + (p.1 - 560) * (1.25 - 0.25 * k) + 6 * sin(t + Double(i)), p.2, turn: p.3, rx: 0.2, ry: 0.4 + 0.3 * t, rz: -0.2, z: -5) }
        func arc(_ line: String, _ rx: Double, _ ry: Double, _ a: Double, _ b: Double) -> Layer {
            pen(alpha: min(k * 1.8, 1) * alive) { c in drawArc(c.seen(c0, z, to: c0), line, c0, rx: rx * r, ry: ry * r, tilt: -0.1 + 0.02 * sin(t), from: a + turn, to: b + turn) }
        }
        return [Globe.space(t + 3, alive), pane(seen(far, c0, z, to: c0), alpha: min(k * 1.5, 1) * alive), arc("IF YOU WANT TO SPIN,", 800, 400, 197, 343),
                Globe.orb(t + 6.5, focus: c0, zoom: { dive(1.65, 2.2, 10, $0 - 6.5) }, to: c0, alpha: alive), arc("YOU NEED AN AXIS OF YOUR OWN.", 840, 420, 168, 12)]
    }
    static func system(_ t: Double) -> [Layer] {
        guard t > 1.9, t < 4.2 else { return [nothing, nothing, nothing, nothing] }
        let a = fly(1.95, 2.65, t), z = (0.2 + 0.8 * a) * (1 + 0.015 * (t - 2)) * dive(3.7, 4.15, 11, t), alive = min(a * 1.6, 1) * (1 - soft(3.92, 4.15, t)), push = soft(2.3, 3.15, t), grin = fly(2.35, 3.0, t)
        let crowd = masks.flatMap { m -> [Slab] in
            let d = hypot(m.x - 960, m.y - 540), p = exp(-d / 330) * push, g = atan2(m.y - 540, m.x - 960)
            return put("sadmask", m.x + cos(g) * p * 230, m.y + sin(g) * p * 170 + 5 * sin(1.7 * t + m.k), 98, rx: 0.1 + 0.9 * p * sin(g), ry: 0.12 * sin(m.k + t) - 1.2 * p * cos(g), rz: 1.3 * p * sin(m.k * 2.2), z: -1, alpha: 0.5, paint: m.blue ? .blue : .violet)
        }
        let front = near.enumerated().flatMap { i, m in
            put("sadmask", m.0 + (i % 2 == 0 ? 26 : -26) * (t - 3), m.1 + 10 * sin(1.3 * t + Double(i)), m.2, rx: 0.1, ry: 0.35 * sin(Double(i) * 2 + t), rz: m.3 + 0.08 * sin(t + Double(i)), z: 1, paint: i % 3 == 1 ? .blue : .violet) }
        return [pane(seen(crowd, mid, z), halo: 0.12, unit: 300, rays: Rays(from: mid, length: 1000 * max(grin, 0.01), count: 12, tints: [.yellow, .orange], t: 4 + 0.7 * t, strength: 0.6), alpha: alive),
                pen(alpha: alive) { c in let g = c.seen(mid, z); letters(g, "SMILE AT THE SYSTEM.", y: 245, width: 1800, push: push, mess: 0, t); letters(g, "IT THROWS IT OFF.", y: 835, width: 1640, push: push, mess: soft(2.7, 3.5, t), t) },
                pane(seen(front, mid, z), halo: 0.3, unit: 400, alpha: alive),
                pane(grin > 0 ? seen(put("mask", 960, 540, 250 * grin, rx: 0.08 * sin(1.5 * t), ry: 0.25 + 0.25 * sin(1.8 * (t - 2.6)), rz: 0.06 * sin(1.3 * t)), mid, z) : [], halo: 0.5, unit: 700, alpha: alive)]
    }
    static func threads(_ t: Double) -> [Layer] {
        guard t > 3.8 else { return [nothing, nothing, nothing, nothing] }
        func drop(_ i: Int) -> Double { let late = i >= 20 && i < 26 ? 0.05 * Double(i % 2) : 0.4 * dice(i, 71); return -1300 * (1 - fly(3.78 + late, 4.6 + late, t)) }
        func fall(_ i: Int) -> Double { 1700 * pow(max(t - 5.42 - 0.12 * dice(i, 72), 0) / 0.58, 2.2) }
        func sway(_ i: Int) -> Double { (12 + 8 * dice(i, 73)) * sin(1.5 * t + 6 * dice(i, 74)) }
        let cut = 1 - soft(5.4, 5.65, t), glowing = Color(red: 0.79, green: 0.69, blue: 1)
        func string(_ c: GraphicsContext, _ x: Double, _ y: Double, _ lean: Double, _ a: Double) {
            guard y > -10 else { return }
            var p = Path(); p.move(to: CGPoint(x: x - lean * y, y: -20)); p.addLine(to: CGPoint(x: x, y: y))
            c.stroke(p, with: .linearGradient(Gradient(colors: [.white.opacity(0.3), glowing.opacity(a)]), startPoint: .zero, endPoint: CGPoint(x: 0, y: y)), lineWidth: 3.2)
        }
        let small = (0..<26).map { i in (x: dice(i, 5) * W + sway(i), y: 90 + dice(i, 6) * 940 + drop(i + 40) + fall(i + 40), size: 16 + 20 * dice(i, 7), i: i) }
        return [
            pen(alpha: cut) { c in for s in small { string(c, s.x, s.y - s.size, 0.01, 0.25) } },
            pane(small.flatMap { s in put(swarm[(s.i * 5) % swarm.count], s.x, s.y, s.size, turn: s.i, ry: 0.5 * sin(Double(s.i) + t), alpha: 0.6) }, halo: 0.4, unit: 300),
            pen { c in
                for (i, h) in hung.enumerated() { string(c.faded(cut), h.x + sway(i), h.y - h.size * 0.8 + drop(i) + fall(i), 0.02 * sin(1.5 * t + h.x), 0.8) }
                for (i, w) in words.enumerated() {
                    let x = w.x + sway(i + 20), y = w.y + drop(i + 20) + fall(i + 20), rot = w.rot + 1.3 * sin(1.5 * t + 6 * dice(i + 20, 74)) + 14 * (w.rot > 0 ? 1 : -1) * pow(max(t - 5.42, 0) / 0.58, 2)
                    for d in [-1.0, 1.0] { let e = d * w.size * Double(w.text.count) * 0.24; string(c.faded(cut), x + e, y - w.size * 0.34 + sin(rot * .pi / 180) * e, 0.02 * d, 1) }
                    word(c, w.text, x, y, w.size, rot: rot)
                }
            },
            pane(hung.enumerated().flatMap { i, h in put(h.name, h.x + sway(i), h.y + drop(i) + fall(i), h.size, turn: i, ry: 0.4 * sin(Double(i) * 1.7 + 1.2 * t), rz: h.rot + 0.05 * sin(1.5 * t + Double(i)), z: 1) }, halo: 0.5, unit: 500)]
    }
    static func layers(_ t: Double) -> [Layer] { axis(t) + system(t) + threads(t) }
}

@MainActor enum Choose {
    static let topics: [[(name: String, icon: String)]] = [
        [("Love", "heart"), ("Heartbreak", "sadmask"), ("Irony", "mask")], [("Friendship", "link"), ("Positivity", "sunflower")], [("Peace of mind", "lotus"), ("Nietzsche", "bolt")], [("Self-worth", "diamond"), ("Affirmations", "speech")],
        [("Money", "coin"), ("Faith", "candle"), ("Before sleep", "crescent")], [("Creativity", "palette"), ("Motivation", "rocket")], [("Courage", "shield"), ("Freedom", "butterfly"), ("Stoics", "temple")], [("Success", "trophy"), ("Meaning", "compass"), ("Unfiltered", "flame")]]
    struct Slot { var name: String, icon: String, x: Double, y: Double, size: Double, wide: Double, row: Int }
    static let slots: [Slot] = {
        var out: [Slot] = []
        let sizes = topics.map { line -> Double in 1840 / (line.reduce(0.0) { $0 + measure($1.name, 1, weight: .bold) + 1.24 } + 0.36 * Double(line.count - 1)) }
        var y = (H - sizes.reduce(0, +) * 1.2) / 2
        for (r, line) in topics.enumerated() { let size = sizes[r]; var x = 40.0; y += size * 0.6
            for t in line { let w = measure(t.name, size, weight: .bold); out.append(Slot(name: t.name, icon: t.icon, x: x, y: y, size: size, wide: w, row: r)); x += size * 1.6 + w }
            y += size * 0.6 }
        return out
    }()
    static let picks: [(name: String, at: Double)] = [("Love", 2.35), ("Money", 2.9), ("Freedom", 3.4)]
    static func lit(_ name: String, _ t: Double) -> Double { picks.first { $0.name == name }.map { soft($0.at - 0.04, $0.at + 0.22, t) } ?? 0 }
    static func drift(_ row: Int, _ t: Double) -> Double { (row % 2 == 0 ? 24.0 : -24.0) * (t - 2.6) }
    static func layers(_ t: Double) -> [Layer] {
        let love = slots[0], home = CGPoint(x: love.x + love.size * 0.5, y: love.y), e = soft(3.55, 4.0, t), hero = Sections.spot(0), come = fly(-0.35, 0.45, t)
        func away(_ x: Double, _ y: Double) -> CGPoint { let c = CGPoint(x: hero.x, y: 540), f = lerp(home, c, e); return CGPoint(x: f.x + (x - home.x) * (1 + 2.6 * e), y: f.y + (y - home.y) * (1 + 2.6 * e)) }
        var back: [Slab] = [], front: [Slab] = []
        for (i, s) in slots.enumerated() {
            let k = Double(i), a = (k + 0.5) / 20 * 2 * .pi + 0.42 * t - 1.1 * (1 - come), d = sin(a), far = 1 + 1.5 * (1 - come), m = soft(1.2 + 0.018 * k, 1.95 + 0.018 * k, t), on = lit(s.name, t)
            let ring = CGPoint(x: 960 + 850 * far * cos(a), y: 555 + 430 * far * d - 40 * cos(a)), place = CGPoint(x: s.x + s.size * 0.5 + drift(s.row, t), y: s.y)
            var p = lerp(ring, place, m), size = lerp(88 + 26 * d, s.size * (0.44 + 0.14 * on), m), alpha = lerp(1, 0.75 + 0.25 * on - 0.28 * soft(2.35, 2.8, t) * (1 - on), m)
            if e > 0 { p = away(p.x, p.y); if i == 0 { p = lerp(home, CGPoint(x: hero.x, y: 540), e); size = lerp(s.size * 0.58, hero.size, e) } else { alpha *= 1 - e; size *= 1 + 1.6 * e } }
            let made = put(s.icon, p.x, p.y, size, rx: 0.1, ry: lerp(0.5 * sin(k * 1.7 + 0.9 * t), 0.4 * sin(k + 1.1 * t), m) * (i == 0 ? 1 - e : 1) + (i == 0 ? 0.42 * e : 0), rz: lerp(0.15 * sin(k * 2.3 + t), 0.1 * sin(k * 1.3 + t), m) * (i == 0 ? 1 - e : 1) - (i == 0 ? 0.06 * e : 0), z: i == 0 ? 5 : d, alpha: alpha)
            if d > 0 || m > 0.5 { front += made } else { back += made }
        }
        let title = fly(-0.1, 0.5, t), gone = soft(1.15, 1.6, t), z = (0.3 + 0.7 * title) * (1 + 0.02 * t) * (1 + 0.9 * gone)
        // Курсор обходит три раздела одной плавной дорогой
        func spot(_ i: Int) -> CGPoint { let s = slots.first { $0.name == picks[i].name }!; return CGPoint(x: s.x + s.size * 1.24 + s.wide * 0.72 + drift(s.row, t), y: s.y + s.size * 0.12) }
        var hand = lerp(CGPoint(x: 1500, y: 1240), spot(0), soft(1.65, 2.3, t)); hand = lerp(hand, spot(1), soft(2.4, 2.86, t)); hand = lerp(hand, spot(2), soft(2.95, 3.36, t)); hand = lerp(hand, Sections.hand(0), soft(3.5, 4.0, t))
        let press = picks.map { tap($0.at, t) }.max()!
        // Яркость меняется у готового слоя: внутри выдержки она округляется в каждом моменте одинаково и идёт ступенями
        func names(_ own: String, _ alpha: Double) -> Layer {
            let on = lit(own, t), rest = 0.62 - 0.30 * soft(2.35, 2.8, t)
            return pen(alpha: alpha * (rest + (1 - rest) * on)) { c in for (i, s) in slots.enumerated() where own.isEmpty ? !picks.contains { $0.name == s.name } : s.name == own {
                let a = fly(1.5 + 0.035 * Double(s.row) + 0.05 * Double(i % 3), 2.05 + 0.035 * Double(s.row) + 0.05 * Double(i % 3), t); if a <= 0 { continue }
                let p = away(s.x + s.size * 1.24 + drift(s.row, t) + 240 * (1 - a), s.y)
                var g = c.faded(a); g.translateBy(x: p.x, y: p.y); g.scaleBy(x: 1 + 1.6 * e, y: 1 + 1.6 * e); g.translateBy(x: s.wide / 2, y: 0)
                g.fill(outline(s.name, s.size), with: .color(Color(red: 0.72 + 0.28 * on, green: 0.62 + 0.38 * on, blue: 1)))      // контуром: обычный текст на медленном ходу прыгает по пикселям
            } }
        }
        return [
            Globe.space(t + 7, 0.9 * soft(-0.35, 0.2, t) * (1 - soft(1.4, 2.0, t))),
            pane([], rays: Rays(from: mid, length: 1500, count: 14, tints: [.violet, .magenta], t: 5 + 0.8 * t, strength: 0.6), alpha: soft(-0.3, 0.3, t) * (1 - 0.7 * soft(1.3, 2.0, t)) * (1 - e)),
            pane(back, halo: 0.5, unit: 420),
            pen(alpha: min(title * 1.8, 1) * (1 - gone)) { c in let g = c.seen(mid, z); word(g, "20", 960, 375, 560, weight: .black, glow: false); word(g, "sections", 960, 710, 225, weight: .black, glow: false) },
            names("", 1 - e), names("Love", 1 - e), names("Money", 1 - e), names("Freedom", 1 - e),
            pane(front, halo: 0.5, unit: 420),
            pane(t > 1.6 ? cursor(hand.x, hand.y, lerp(92, 104, soft(3.5, 4, t)), press: press) : [], halo: 0.5, unit: 300)]
    }
}

@MainActor enum Sections {
    struct Word { var head: String, tail: String, hero: String, size: Double, scale: Double, tints: [Tint], kin: [String] }
    static let words = [Word(head: "L", tail: "VE", hero: "heart", size: 560, scale: 1.08, tints: [.red, .magenta], kin: ["heart"]),
                        Word(head: "M", tail: "NEY", hero: "coin", size: 386, scale: 1, tints: [.yellow, .orange], kin: ["coin", "coin", "diamond", "coin", "crown"]),
                        Word(head: "FREED", tail: "M", hero: "butterfly", size: 292, scale: 1.25, tints: [.magenta, .cyan], kin: ["butterfly", "dove", "balloon", "butterfly", "kite", "feather"])]
    static let names = ["HEARTBREAK", "COURAGE", "NIETZSCHE", "FAITH", "CREATIVITY", "IRONY", "SUCCESS", "STOICS", "FRIENDSHIP", "MEANING", "MOTIVATION", "PEACE OF MIND"]
    static let rows: [String] = (0..<6).map { r in (0..<9).map { names[(r * 5 + $0) % names.count] }.joined(separator: "   ") }
    /// Где в слове стоит предмет вместо буквы O.
    static func spot(_ i: Int) -> (x: Double, size: Double) {
        let w = words[i], a = measure(w.head, w.size), b = measure(w.tail, w.size), o = w.size * 0.86
        return (960 - (a + o + b) / 2 + a + o / 2, w.size * 0.44 * w.scale)
    }
    static func hand(_ i: Int) -> CGPoint { CGPoint(x: spot(i).x + 34, y: 600) }

    // Каждый раздел живёт по-своему: сердце бьётся, монеты падают, бабочки летят.
    // Между ними предмет раскручивается, старые буквы уносит по спирали мимо камеры, новые вылетают из него же.
    static func spin(_ i: Int, _ t: Double) -> Double { let k = Double(i); return soft(k + 0.60, k + 1.36, t) }
    static func hero(_ t: Double) -> (at: CGPoint, size: Double) {
        let s = (0..<3).map(spot), a = spin(0, t), b = spin(1, t), end = soft(2.44, 3.0, t), rise = soft(2.2, 2.6, t) * (1 - end)
        let x = lerp(lerp(s[0].x, s[1].x, a), s[2].x, b), size = lerp(lerp(s[0].size, s[1].size, a), s[2].size, b)
        return (CGPoint(x: lerp(x, 960, end) + 190 * sin(.pi * end), y: 540 - 60 * rise - 210 * sin(.pi * end)), size * (1 + 0.09 * beat(t)) * pow(0.07, end) * (1 - soft(2.88, 3.0, t)))
    }
    /// Сердце: два удара подряд. `late` это запаздывание волны от него.
    static func beat(_ t: Double, late: Double = 0) -> Double { exp(-pow((t - 0.26 - late) / 0.085, 2)) + 0.65 * exp(-pow((t - 0.50 - late) / 0.085, 2)) }
    static func gone(_ i: Int, _ t: Double, late: Double = 0) -> Double { max(t - Double(i) - 0.70 - late, 0) / 0.42 }

    static func letters(_ c: GraphicsContext, _ t: Double) {
        let h = hero(t).at
        for i in 0..<3 {
            let k = Double(i), w = words[i], home = spot(i).x, o = w.size * 0.86
            func run(_ line: String, from: Double, first: Int) {
                var p = from
                for (n, ch) in line.enumerated() {
                    let step = measure(String(ch), w.size), dx = p + step / 2 - home; p += step
                    let late = abs(dx) / (i == 2 ? 9000 : 6500), start = i == 0 ? 0 : k - 0.02 - (i == 2 ? 0.08 : 0), a = fly(start + late, start + 0.50 + late, t); guard a > 0 else { continue }
                    let j = Double(first + n), side = dx < 0 ? -1.0 : 1.0
                    var x = dx, y = 0.0, rot = 0.0, size = 0.10 + 0.90 * a, alpha = min(a * 2.4, 1), turn = -1.5 * pow(1 - a, 1.6), far = a
                    if i == 0 { x += side * 26 * beat(t, late: 0.05 + abs(dx) / 3600); y = 5 * sin(2 * t + j) }
                    if i == 1 { y = 15 * sin(4.2 * t - 0.9 * j); rot = 0.05 * cos(4.2 * t - 0.9 * j) }
                    if i == 2 { y = 13 * sin(3.1 * t + 0.8 * j) - 26 * soft(2.1, 2.6, t); rot = 0.035 * sin(2.6 * t + 1.1 * j) }
                    if i < 2 {
                        let g = gone(i, t, late: abs(dx) / 9000), q = g * g; if g > 1.25 { continue }
                        far *= exp(1.5 * q); turn += 0.95 * q; size *= exp(0.95 * q); alpha *= 1 - soft(0.45, 1.05, g)
                    } else {        // буквы отпускает по одной, и они улетают вверх вслед за бабочками
                        let g = max(t - 2.42 - 0.022 * Double((first + n) * 3 % 7), 0) / 0.46
                        y -= 1000 * pow(g, 2.3); x += 90 * sin(2.2 * g + j) * g; rot += (dice(first + n, 92) - 0.5) * 1.7 * g * g; alpha *= 1 - soft(0.7, 1.1, g)
                    }
                    guard alpha > 0.005 else { continue }
                    var g = c.faded(alpha); let here = i == 2 ? CGPoint(x: lerp(h.x, home, soft(2.0, 2.3, t)), y: 540) : CGPoint(x: h.x, y: 540)
                    g.translateBy(x: here.x + far * (x * cos(turn) - y * sin(turn)), y: here.y + far * (x * sin(turn) + y * cos(turn))); g.rotate(by: .radians(rot + turn * 0.8)); g.scaleBy(x: size, y: size)
                    ink(g, String(ch), 0, 0, w.size, weight: .black)
                }
            }
            run(w.head, from: home - o / 2 - measure(w.head, w.size), first: 0); run(w.tail, from: home + o / 2, first: w.head.count)
        }
    }
    static func field(_ i: Int, _ t: Double, front: Bool) -> [Slab] {
        let k = Double(i), start = i == 0 ? 0.0 : k - 0.06, come = fly(start, start + 0.75, t), g = i < 2 ? gone(i, t) : max(t - 2.45, 0) / 0.42
        guard come > 0, g < 1.3 else { return [] }
        let h = hero(t).at, z = come * exp(1.25 * g * g), show = min(come * 2, 1) * (1 - soft(0.5, 1.2, g)), kin = words[i].kin
        return (0..<(front ? 20 : 50)).flatMap { n -> [Slab] in
            let seed = Double(i * 10) + (front ? 5 : 0), m = Double(n) + seed, deep = front ? 1.0 : 0.45 + 0.4 * dice(n, 83 + seed), d1 = dice(n, 81 + seed), d2 = dice(n, 82 + seed)
            func loop(_ speed: Double) -> Double { let v = d1 + speed * deep * t; return v - floor(v) }
            var p: CGPoint, rx = 0.3 * sin(m * 1.3 + 1.5 * t), ry: Double, rz = 0.35 * sin(m * 1.7 + 1.2 * t), size = front ? 72 + 56 * dice(n, 84 + seed) : 20 + 44 * deep * dice(n, 84 + seed) + 14
            switch i {
            case 0:     // сердца всплывают, на каждый удар их толкает от центра
                p = CGPoint(x: -60 + 2040 * d2 + 46 * sin(1.8 * t + m), y: 1230 - 1380 * loop(0.42)); ry = 0.7 * sin(m * 2.1 + 1.6 * t)
                let a = atan2(p.y - h.y, p.x - h.x), far = hypot(p.x - h.x, p.y - h.y), push = 52 * beat(t, late: far / 3600); p.x += push * cos(a); p.y += push * sin(a); size *= 1 + 0.22 * beat(t, late: far / 3600)
            case 1:     // дождь из монет
                p = CGPoint(x: -60 + 2040 * d2 + 14 * sin(2 * t + m), y: -170 + 1420 * loop(0.95)); ry = m + (3.4 + 2 * d1) * t; ry = atan2(sin(ry), cos(ry)); rx = 0.45 * sin(m + 2.2 * t)
            default:    // бабочки летят снизу слева вверх направо и машут крыльями
                let u = loop(0.40), bow = 170 * sin(2.4 * u * .pi + m)
                p = CGPoint(x: -160 + 2240 * u, y: 1180 - 1240 * u + (d2 - 0.5) * 1500 + bow); ry = 0.95 * sin((9 + 3 * d1) * t + m); rz = 0.45 + 0.25 * cos(2.4 * u * .pi + m)
            }
            let q = CGPoint(x: h.x + (p.x - h.x) * z, y: h.y + (p.y - h.y) * z), edge = min((p.y + 170) / 160, (1230 - p.y) / 160, 1)
            // Ближние не закрывают слово
            let room = front ? min(max((abs(q.y - 540) - words[i].size * 0.40 - 40) / 130, 0), 1) : 1, alpha = show * max(edge, 0) * room * (front ? 1 : 0.45 + 0.5 * deep)
            return alpha < 0.02 ? [] : put(kin[n % kin.count], q.x, q.y, size * (0.25 + 0.75 * come) * exp(0.6 * g * g), turn: kin.count > 1 ? n : 0, rx: rx, ry: ry, rz: rz, z: deep, alpha: alpha)
        }
    }
    static func layers(_ t: Double) -> [Layer] {
        let a = spin(0, t), b = spin(1, t), end = soft(2.55, 2.95, t), h = hero(t)
        // Предмет делает полтора оборота и меняется в тот миг, когда стоит ребром
        let flap = 0.62 * sin(11 * t) * soft(2.0, 2.3, t), turn = 0.42 + 0.12 * sin(1.4 * t) + 3 * .pi * (a + b), half = Int(floor((turn + .pi / 2) / .pi)), ry = turn - Double(half) * .pi
        let thing = put(words[half < 2 ? 0 : half < 5 ? 1 : 2].hero, h.at.x, h.at.y, h.size, rx: 0.1, ry: ry * (1 - 0.6 * soft(2.0, 2.3, t)) + flap, rz: -0.06 + 0.04 * sin(1.7 * t) + 0.5 * sin(.pi * soft(2.42, 2.95, t)))
        let click = max(tap(0.8, t), tap(1.8, t)), leave = soft(2.2, 2.8, t), slide = lerp(lerp(hand(0), hand(1), a), hand(2), b), dodge = 60 * (sin(.pi * a) + sin(.pi * b))
        let rush = 120 * t + 520 * (soft(0.68, 1.5, t) + soft(1.68, 2.5, t))
        let paint = Color(red: lerp(lerp(0.92, 0.95, a), 0.30, b), green: lerp(lerp(0.18, 0.55, a), 0.52, b), blue: lerp(lerp(0.50, 0.10, a), 1, b)).opacity(0.17)
        let shock = [(0.8, Tint.red), (1.8, .yellow)].compactMap { at, tint -> Slab? in
            let u = (t - at) / 0.7; guard u > 0, u < 1 else { return nil }
            return Slab(shape: Shape2D.ring(0.93), tint: tint, at: CGPoint(x: h.at.x, y: 540), size: 200 + 1250 * (1 - pow(1 - u, 2.4)), rx: 0.15, ry: 0.1, depth: 0.03, light: t, alpha: 0.75 * pow(1 - u, 1.6)) }
        func rays(_ i: Int, _ power: Double) -> Layer { pane([], rays: Rays(from: h.at, length: 1400, count: 14, tints: words[i].tints, t: 5 + t, strength: 0.55 * (i == 0 ? 1 + 0.5 * beat(t) : 1)), alpha: power) }
        return [
            pen(alpha: soft(0, 0.4, t) * (1 - end)) { c in for (r, line) in rows.enumerated() {
                c.draw(Text(line).font(.system(size: 150, weight: .black).width(.expanded)).foregroundStyle(paint), at: CGPoint(x: -1900 - Double(r) * 210 + (r % 2 == 0 ? -1.0 : 1.0) * rush, y: 90 + Double(r) * 180), anchor: .leading)
            } },
            rays(0, soft(0, 0.3, t) * (1 - a)), rays(1, a * (1 - b)), rays(2, b * (1 - end)),
            pane((0..<3).flatMap { field($0, t, front: false) }, halo: 0.4, unit: 300),
            pane(shock, halo: 0.6, unit: 600),
            pen { c in letters(c, t) },
            pane(thing, halo: 0.6, unit: 700),
            pane((0..<3).flatMap { field($0, t, front: true) }, halo: 0.45, unit: 500),
            pane(leave < 1 ? cursor(slide.x + dodge + 420 * leave, slide.y + dodge + 700 * leave, 104, press: click) : [], halo: 0.5, unit: 300)]
    }
}

/// Финал: искра вырастает из точки, огромные стеклянные буквы одна за другой пролетают мимо камеры и встают в имя,
/// искра садится точкой над i. Весь приход это один отъезд с мягким торможением, ширину буквы не меняют.
@MainActor enum Ending {
    static let hues: [Tint] = [.violet, .cyan, .magenta, .yellow, .blue]
    /// Насколько камера ближе, чем в конце.
    static func near(_ t: Double) -> Double { 1.16 * exp(-1.42 * (t - 0.55)) + 3 * exp(-7 * (t + 0.35)) }
    static func layers(_ t: Double) -> [Layer] {
        let n = near(t), far = (1 + n) * (1 - 0.010 * t), turn = 0.5 * exp(-1.15 * (t - 0.55)), leave = soft(2.72, 3.36, t), home = soft(2.55, 3.46, t)
        let word = Births.row(Finals.bare, x: 960, y: 590, width: 1560, wide: 128, t: t, mess: 0.16 + 0.3 * min(n, 1.2), from: 3)
        func fly(_ p: CGPoint, _ m: Double) -> CGPoint {
            let x = p.x - 960, y = p.y - 540
            return CGPoint(x: 960 + (x * cos(turn) - y * sin(turn)) * far, y: 540 + (x * sin(turn) + y * cos(turn)) * far + 60 * sin(m * 2.2) * n + (m == 0 ? 110 * pow(n, 1.7) : 0))
        }
        let slabs = word.slabs.enumerated().map { i, s -> Slab in
            var s = s; let m = Double(i) - 2
            s.tint = hues[i]; s.at = fly(s.at, m); s.size *= far; s.ry += 0.55 * m * turn; s.rz += turn * 0.8 + 0.25 * sin(m * 3) * turn; s.light = 0.6 * t + 0.5 * Double(i); s.alpha = 1 - leave; return s
        }
        // Искра ведёт буквы из центра и садится над i
        let size = word.slabs[0].size, dot = fly(CGPoint(x: word.spots[3].x, y: word.spots[3].y - 1.13 * size), 1)
        let at = lerp(lerp(CGPoint(x: 960, y: 540), dot, soft(0.35, 2.05, t)), mid, home)
        let big = track([(-0.35, 6), (0.35, 118), (1.3, 122), (2.2, 0.40 * size), (2.6, 0.40 * size)], t) * (1 - home) + 12 * home, power = soft(-0.35, 0.4, t) * (1 - home)
        var spark = Worlds.spark(at, size: big, reach: lerp(150, 1500, power), glow: lerp(0.5, 0.95, power), 2 + 0.95 * t); let rays = spark.rays; spark.rays = nil
        let ring = Births.things(300..<384, t, inner: 0.78, outer: 1.18, size: 62).compactMap { s -> Slab? in
            var s = s; let z = 1 + 0.55 * n + 0.25 * home; s.at = CGPoint(x: 960 + (s.at.x - 960) * z, y: 540 + (s.at.y - 540) * z)
            // Рядом с именем предметы уменьшаются, чтобы не мешать
            let k = min(max(max((abs(s.at.y - 570) - 270) / 110, (abs(s.at.x - 960) - 830) / 90), 0), 1), room = k * k * (3 - 2 * k)
            if room < 0.04 { return nil }; s.size *= room; s.alpha *= 1 - leave; return s
        }
        return [
            Births.rays(at, power, t),
            pane([], rays: rays),
            pane(ring, halo: 0.4, unit: 400),
            pane(slabs, halo: 0.55, unit: 1000),
            pane(spark.slabs, halo: 0.6, unit: lerp(300, 900, power))]
    }
}
