// Сцена 5: буквы стоят в кладке вместо кирпичей, как слова среди масок в сцене 10.
// Кирпичи и буквы расталкивает одна и та же волна от середины.
import SwiftUI
@testable import Engine

@MainActor enum Mural {
    struct Block { var x: Double, y: Double, w: Double, h: Double }
    struct Letter { var text: String, x: Double, y: Double, size: Double }
    static let seam = 14.0

    /// Ряд из целых кирпичей шириной `w` на высоте `y`.
    static func course(_ y: Double, _ h: Double, from: Double, to: Double, width: Double, shift: Double) -> [Block] {
        var out: [Block] = [], x = from - width * shift
        while x < to { let a = max(x, from), b = min(x + width, to); if b - a > 46 { out.append(Block(x: (a + b) / 2, y: y, w: b - a - seam, h: h)) }; x += width }
        return out
    }
    static func layout(_ c: GraphicsContext) -> (blocks: [Block], letters: [Letter]) {
        let thin = 146.0
        var blocks = course(67, thin, from: -60, to: 1980, width: 252, shift: 0.3) + course(521, thin, from: -60, to: 1980, width: 252, shift: 0.75) + course(1003, thin, from: -60, to: 1980, width: 252, shift: 0.1)
        var letters: [Letter] = []
        let rows: [(words: [String], y: Double, gap: Double, tall: Double)] = [(["DON’T", "BREAK"], 294, 140, 280), (["THE", "WALL."], 762, 250, 308)]
        func wide(_ t: String, _ size: Double) -> Double { c.resolve(Text(t).font(.system(size: size, weight: .heavy).width(.compressed))).measure(in: CGSize(width: 99999, height: 9999)).width }
        func pair(_ y: Double, _ a: Double, _ b: Double, _ k: Double, _ tall: Double) -> [Block] {     // два ряда кирпичей высотой с букву
            let h = (tall - seam) / 2
            return course(y - tall / 4 - seam / 4, h, from: a, to: b, width: 252, shift: k) + course(y + tall / 4 + seam / 4, h, from: a, to: b, width: 252, shift: 1 - k)
        }
        for (words, y, gap, tall) in rows {
            let size = tall / 0.706
            let track = 10.0, widths = words.map { w in w.map { wide(String($0), size) + track } }
            var x = 960 - (widths.flatMap { $0 }.reduce(0, +) + gap * Double(words.count - 1)) / 2
            blocks += pair(y, -60, x - 4, 0.4, tall)
            for (n, w) in words.enumerated() {
                for (i, ch) in w.enumerated() { letters.append(Letter(text: String(ch), x: x + widths[n][i] / 2, y: y, size: size)); x += widths[n][i] }
                if n < words.count - 1 { blocks += pair(y, x + 4, x + gap - 4, 0, tall); x += gap }
            }
            blocks += pair(y, x + 4, 1980, 0.7, tall)
        }
        return (blocks, letters)
    }
    /// Куда волна сдвинула предмет, стоявший в точке.
    static func wave(_ x: Double, _ y: Double, _ gap: Double) -> (x: Double, y: Double, push: Double, angle: Double) {
        let push = gap * exp(-hypot(x - 960, y - 540) / 420), a = atan2(y - 540, x - 960)
        return (x + cos(a) * push * 330, y + sin(a) * push * 260, push, a)
    }

    static func draw(_ c: GraphicsContext, gap: Double, light: Double, ahead: Double = 1) {
        let (blocks, letters) = layout(c)
        func glass(_ list: [Slab], _ halo: Double) { let w = World(list, halo: halo); drawWorld(c, middle: w, samples: [w], unit: 700) }
        func slab(_ b: Block, _ i: Int, out: Double = 0) -> Slab {
            let p = wave(b.x, b.y, gap), n = Double(i)
            var s = Slab(shape: [Shape2D.rect(1, b.h / b.w)], tint: i % 5 == 2 ? .blue : .violet, at: CGPoint(x: p.x, y: p.y), size: b.w / 2)
            s.rx = 0.09 * sin(n) + p.push * 0.7 * sin(p.angle); s.ry = 0.13 * sin(n * 1.7) - p.push * 0.9 * cos(p.angle); s.rz = p.push * 0.5 * sin(n)
            s.depth = 60 / b.w; s.light = light + n * 0.12; s.alpha = 0.78; s.fine = 14; s.shades = 24
            return s
        }
        glass(blocks.enumerated().map { slab($1, $0) }, 0.3)
        for (i, l) in letters.enumerated() {
            let p = wave(l.x, l.y, gap), n = Double(i)
            var g = c; g.translateBy(x: p.x, y: p.y); g.rotate(by: .radians(0.022 * sin(n * 2.3) + p.push * 0.45 * sin(n * 1.9 + 1))); g.scaleBy(x: max(cos(p.push * 0.8 * cos(p.angle)), 0.35), y: max(cos(p.push * 0.6 * sin(p.angle)), 0.35))
            word(g, l.text, 0, 0, l.size, weight: .heavy, wide: .compressed)
        }
        // Эти кирпичи выступили из стены и заходят на буквы
        let loose: [(Double, Double, Double, Double, Double, Double)] = [(66, 446, 200, 0.5, 0.55, -0.22), (880, 126, 176, -0.45, 0.6, 0.20), (1268, 470, 196, 0.5, -0.5, 0.16), (1850, 138, 190, -0.4, -0.6, -0.24), (560, 948, 214, 0.45, 0.5, 0.18), (800, 575, 160, -0.5, 0.45, -0.18), (1880, 790, 180, 0.4, -0.6, 0.22), (120, 640, 150, 0.4, 0.5, 0.25)]
        glass(loose.enumerated().map { i, v in
            var s = slab(Block(x: v.0, y: v.1, w: v.2, h: v.2 * 0.6), i * 3 + 2); s.tint = i % 3 == 1 ? .blue : .violet
            s.rx += v.3 * ahead; s.ry += v.4 * ahead; s.rz += v.5 * ahead; s.depth = 0.32; s.alpha = 0.92; return s
        }, 0.4)
    }
}
