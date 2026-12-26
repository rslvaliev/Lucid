// Плитки для вариантов кейса 4 (фиолетовый), 5 (тёмный) и 6 (холодный светлый).
import SwiftUI
@testable import Engine

/// Перекраска: одинаковые цвета предмета получают одинаковую замену, по порядку появления.
func recolour(_ s: [Slab], _ tints: [Tint]) -> [Slab] {
    guard !tints.isEmpty else { return s }
    var seen: [String: Tint] = [:]
    return s.map { var x = $0; let k = "\($0.tint.main)"; if seen[k] == nil { seen[k] = tints[seen.count % tints.count] }; x.tint = seen[k]!; return x }
}

@MainActor func tiles() {
    func put(_ name: String, _ x: Double, _ y: Double, _ size: Double, _ rx: Double, _ ry: Double, _ rz: Double = 0, light: Double = 0.35, _ tints: [Tint] = []) -> [Slab] {
        guard let t = Things.all[name] else { print("НЕТ ПРЕДМЕТА", name); return [] }
        return recolour(smooth(t.put(CGPoint(x: x, y: y), size, turn: 0, rx: rx, ry: ry, rz: rz, light: light, spread: 0.06)), tints)
    }
    func ink(_ c: GraphicsContext, _ s: [Slab], _ halo: Double, _ unit: Double) { let w = World(s, halo: halo); drawWorld(c, middle: w, samples: [w], unit: unit) }
    /// Стекло без фона, для цветных плиток.
    func cut(_ name: String, _ w: Double, _ h: Double, _ groups: [[Slab]], unit: Double = 600) {
        guard wanted.isEmpty || wanted.contains(where: name.hasPrefix) else { return }
        let r = ImageRenderer(content: Canvas { c, _ in for g in groups { ink(c, g, 0, unit) } }.frame(width: w, height: h)); r.scale = 2; r.isOpaque = false
        try! NSBitmapImageRep(cgImage: r.cgImage!).representation(using: .png, properties: [:])!.write(to: out.appendingPathComponent(name + ".png")); print(name)
    }
    /// Стекло со свечением на своём тёмном фоне.
    func deep(_ name: String, _ w: Double, _ h: Double, _ back: UInt32, _ groups: [[Slab]], halo: Double = 0.45, unit: Double = 600, rays: Rays? = nil) {
        let b = Color(red: Double(back >> 16 & 255) / 255, green: Double(back >> 8 & 255) / 255, blue: Double(back & 255) / 255)
        save(ZStack { b; Canvas { c, _ in
            if let rays { drawWorld(c, middle: World([], rays: rays), samples: [World([])], unit: unit) }
            for g in groups { ink(c, g, halo, unit) }
        } }, w, h, name, clear: false)
    }
    func beam(_ x: Double, _ y: Double, _ length: Double, _ tints: [Tint], _ power: Double) -> Rays { Rays(from: CGPoint(x: x, y: y), length: length, count: 14, tints: tints, t: 5.3, strength: power) }
    let W = 1400.0, w = 698.0, h = 787.0, H = 815.0
    let vio: [Tint] = [.violet, .pearl, .blue], pale: [Tint] = [.pearl, .violet, .blue], ice: [Tint] = [.blue, .cyan, .pearl, .violet], sky: [Tint] = [.cyan, .pearl, .blue]
    func drawing(_ name: String, _ base: [Slab], _ split: Double) {       // слева чертёж, справа стекло
        save(Canvas { c, _ in
            var g = c; g.clip(to: Path(CGRect(x: 0, y: 0, width: split, height: H)))
            for s in base {
                let a = outline(s, 1), b = outline(s, -1)
                for (p, q) in zip(a, b) { for i in p.indices { var e = Path(); e.move(to: p[i]); e.addLine(to: q[i]); g.stroke(e, with: .color(.white.opacity(0.5)), lineWidth: 1) } }
                g.stroke(line(b), with: .color(.white.opacity(0.7)), lineWidth: 1.4); g.stroke(line(a), with: .color(.white), lineWidth: 2.2)
            }
            var r = c; r.clip(to: Path(CGRect(x: split, y: 0, width: W - split, height: H))); ink(r, base, 0.2, 800)
        }, W, H, name, clear: false)
    }
    func swarm(_ tints: [Tint], _ columns: Int, _ rows: Int) -> [[Slab]] {
        let names = Things.all.keys.sorted(), cell = W / Double(columns)
        var out: [[Slab]] = []
        for i in 0..<columns * rows {
            let x = (Double(i % columns) + 0.5) * cell, row = Double(i / columns) - Double(rows - 1) / 2, ry = i % 2 == 0 ? 0.4 : -0.4
            out.append(put(names[i * 7 % names.count], x, H / 2 + row * cell, cell * 0.33, 0.16, ry, 0, tints))
        }
        return out
    }
    func marks(_ y: Double, _ size: Double, _ tint: Tint) -> [[Slab]] { [put("comma", 225, y, size, 0.16, -0.42, 0, [tint]), put("comma", 473, y, size, 0.16, -0.42, 0, [tint])] }
    func ring(_ names: [String], _ tints: [Tint]) -> [[Slab]] { names.enumerated().map { i, n in let a = Double(i) / Double(names.count) * 2 * .pi - .pi / 2
        return put(n, w / 2 + 250 * cos(a), h / 2 + 250 * sin(a), 42, 0.14, 0.4 * sin(Double(i)), a + .pi / 2, tints) } }
    func screen(_ start: String, _ name: String, phone: Bool) {
        let q = QuoteBook.tell(QuoteBook.all, in: .en).first { $0.text.replacingOccurrences(of: "*", with: "").hasPrefix(start) }
        guard let q else { print("НЕТ ЦИТАТЫ", start); return }
        if phone { save(Stage(quotes: [q], time: 6, phone: true), 402, 874, name, scale: 3, clear: false) } else { save(Stage(quotes: [q], time: 6), 208, 248, name, scale: 6, clear: false) }
    }
    screen("The eternal was", "s-pyramid", phone: false); screen("I am not late", "s-turtle-w", phone: false); screen("I am not late", "s-turtle", phone: true); screen("The eternal was", "s-pyramid-p", phone: true)
    screen("Strangeness is", "s-strange", phone: false); screen("The sun doesn", "s-sun", phone: false); screen("The night hurries", "s-night", phone: true)

    // 4. Фиолетовый
    var pawns: [[Slab]] = [], keys: [[Slab]] = [], robots: [[Slab]] = []
    for i in 0..<6 { let k = Double(i), t: [Tint] = i == 5 ? [.pearl, .violet, .blue] : [.violet, .blue, .pearl]; pawns.append(put("pawn", 145 + 222 * k, 300, 118 + 14 * k, 0.10, -1.0 + 0.32 * k, 0, t)) }
    for i in 0..<5 { let k = Double(i); keys.append(put("key", 150 + 275 * k, 470, 175, 0.12, -1.2 + 0.6 * k)) }
    for i in 0..<10 { let k = Double(i), x = 160 + 270 * Double(i % 5), y = 215 + 385 * Double(i / 5); robots.append(put("robot", x, y, 120, 0.14, -1.25 + 0.278 * k, 0, [.cyan, .blue, .pearl, .violet])) }
    cut("v4-pawns", W, 560, pawns, unit: 240)
    cut("v4-window", w, w, [put("window", 349, 349, 250, 0.18, 0.52, 0.04, [.violet, .blue, .pearl])]); cut("v4-bell", w, w, [put("bell", 349, 349, 290, 0.20, 0.45, 1.75, [.violet, .blue])]); cut("v4-pencil", w, w, [put("pencil", 349, 349, 300, 0.24, 0.5, 0.5, pale)])
    cut("v4-quote", w, w, marks(349, 225, .violet))
    deep("v4-m-gear", w, h, 0x0B0430, [put("gear", 420, 470, 440, 0.42, -0.62, 0.2, vio)], halo: 0.9, rays: beam(420, 470, 900, [.violet, .blue], 0.7)); deep("v4-m-diamond", W, H, 0x0B0430, [put("diamond", 700, 440, 560, 0.34, 0.62, -0.30, pale)], halo: 1, unit: 900, rays: beam(700, 420, 1300, [.violet, .blue], 0.8))
    deep("v4-m-rook", w, 1578, 0x0B0430, [put("rook", 430, 950, 900, 0.20, 0.62, 0.22, vio)], halo: 0.7, unit: 800)
    drawing("v4-cut", put("butterfly", 700, 405, 400, 0.14, 0.30, 0, vio), 700); deep("v4-swarm", W, H, 0x000000, swarm(vio, 14, 8), halo: 0.2, unit: 100)
    deep("v4-ring", w, h, 0x000000, ring(["heart", "comma", "planet", "bolt", "mask", "key", "flower", "drop", "coin", "rocket", "cat", "star", "gear", "bell", "cherry", "crown", "lotus", "fish"], vio), halo: 0.2, unit: 100)

    // 5. Тёмный: фон это глубокий оттенок самой фигуры
    deep("v5-sun", w, h, 0x1C0D00, [put("sunrise", 349, 500, 250, 0.16, 0.36)], halo: 1, rays: beam(349, 480, 760, [.yellow, .orange], 0.8)); deep("v5-cream", W, H, 0x22000F, [put("icecream", 990, 430, 400, 0.20, -0.5, 0.5)], halo: 1, unit: 700)
    for (n, t, b, x, y, s, r) in [("rose", "rose", 0x24000A, 250.0, 420.0, 420.0, 0.2), ("leaf", "leaf", 0x001A08, 230, 420, 430, -0.5), ("shell", "shell", 0x1D001E, 240, 430, 430, 0.3)] as [(String, String, UInt32, Double, Double, Double, Double)] { deep("v5-" + n, 464, 787, b, [put(t, x, y, s, 0.30, 0.5, r)], halo: 0.9) }
    deep("v5-swing", w, h, 0x001A08, [put("swing", 349, 500, 250, 0.14, 0.45)], halo: 1); deep("v5-key", W, H, 0x1C0D00, keys, halo: 1, unit: 300, rays: beam(700, 470, 1100, [.yellow, .orange], 0.5))
    deep("v5-plug", w, h, 0x001820, [put("plug", 349, 500, 250, 0.18, 0.5, 0.3)], halo: 1, rays: beam(349, 500, 760, [.cyan, .yellow], 0.55)); deep("v5-planet", W, 1180, 0x0D0430, [put("planet", 760, 640, 560, 0.38, 0.42, -0.3)], halo: 1, unit: 900, rays: beam(760, 640, 1500, [.violet, .magenta, .orange], 0.8))
    deep("v5-lips", w, h, 0x24000A, [put("lips", 390, 420, 420, 0.24, -0.5, 0.2)], halo: 1); deep("v5-quote", w, h, 0x0D0430, marks(393, 215, .violet), halo: 1, rays: beam(349, 393, 760, [.violet], 0.7)); deep("v5-shark", w, h, 0x00142E, [put("shark", 400, 440, 470, 0.20, 0.6, -0.1)], halo: 0.9)

    // 6. Холодный светлый
    cut("v6-turtle", 900, 700, [put("turtle", 450, 350, 330, 0.18, 0.42, 0, [.cyan, .pearl, .violet])]); cut("v6-drop", w, w, [put("drop", 349, 349, 270, 0.16, 0.5, 0.1, [.blue, .cyan])])
    cut("v6-flake", 464, 464, [put("flake", 232, 232, 160, 0.24, 0.5, 0.1, [.blue, .violet])]); cut("v6-cloud", 464, 464, [put("cloud", 232, 232, 165, 0.16, 0.5, 0, [.pearl, .cyan])]); cut("v6-wave", 464, 464, [put("wave", 232, 232, 165, 0.16, -0.45, 0, [.blue, .cyan, .violet])])
    cut("v6-bell", w, w, [put("bell", 349, 349, 290, 0.20, 0.45, 1.75, [.blue, .cyan])]); deep("v6-m-peak", w, h, 0x00093A, [put("diamond", 300, 380, 640, 0.34, 0.62, -0.30, [.blue, .cyan, .pearl])])
    cut("v6-robots", W, H, robots, unit: 250)
    cut("v6-swarm", W, H, swarm([.blue, .violet, .cyan], 14, 8), unit: 100); cut("v6-fly", w, w, [put("dragonfly", 349, 349, 290, 0.24, 0.42, 0.3, [.pearl, .cyan, .blue])])
    deep("v6-m-wave", w, h, 0x00093A, [put("whale", 400, 440, 470, 0.22, -0.55, 0.1, ice)]); cut("v6-quote", w, w, marks(349, 225, .blue)); drawing("v6-cut", put("butterfly", 700, 405, 400, 0.14, 0.30, 0, sky), 700)

    // 7. По третьему варианту, но без розового и оранжевого: фиолетовый, синий, сиреневый
    let cool: [Tint] = [.violet, .blue, .pearl]
    cut("v7-snail", w, w, [put("snail", 349, 349, 300, 0.16, 0.42, 0, [.blue, .violet, .pearl])]); cut("v7-pawn", w, w, [put("pawn", 349, 349, 290, 0.12, 0.55, 0.1, [.violet, .blue])]); cut("v7-bear", w, w, [put("bear", 349, 349, 310, 0.10, -0.36, 0, [.blue, .cyan, .pearl])])
    deep("v7-m-heart", w, h, 0x000A30, [put("heart", 410, 450, 500, 0.36, -0.72, 0.24, [.blue])], halo: 0.9); deep("v7-m-key", w, h, 0x0B0430, [put("key", 330, 470, 640, 0.30, 0.66, 0.72, [.violet])], halo: 0.9)
    deep("v7-moon", w, h, 0x0B0430, [put("crescent", 480, 600, 165, 0.16, 0.45, -0.2, [.pearl])], halo: 1, rays: beam(480, 600, 950, [.violet, .blue], 0.7))
    deep("v7-m-wing", W, 1580, 0x000000, [put("butterfly", 1500, 1500, 2500, 0.22, -0.50, 0.30, [.violet, .blue, .pearl])], halo: 0.25, unit: 2500)
    cut("v7-gears", w, w, [put("gear", 270, 360, 200, 0.16, 0.38, 0, [.violet]), put("gear", 520, 235, 115, 0.16, 0.38, 0.2, [.blue]), put("gear", 500, 480, 95, 0.16, 0.38, 0.1, [.cyan])])
    for n in ["ghost", "teapot", "cat"] {
        var nine: [[Slab]] = []
        for i in 0..<9 { let x = 129 + 220 * Double(i % 3), y = 153 + 240 * Double(i / 3); nine.append(put(n, x, y, 92, 0.14, -1.2 + 0.3 * Double(i), 0, cool)) }
        deep("v7-turn-" + n, w, h, 0x000000, nine, halo: 0.3, unit: 190); cut("v7-one-" + n, w, w, [put(n, 349, 349, 300, 0.16, 0.55, 0, [.pearl, .blue, .cyan])])
    }

    // 8. Фоны без розового и оранжевого, а стекло в настоящих цветах приложения
    cut("v8-pencil", w, w, [put("pencil", 349, 349, 300, 0.24, 0.5, 0.5)]); cut("v8-pawn", w, w, [put("pawn", 349, 349, 290, 0.12, 0.55, 0.1)]); cut("v8-cat", w, w, [put("cat", 349, 349, 300, 0.16, 0.55)])
    deep("v8-m-heart", w, h, 0x07060F, [put("heart", 410, 450, 500, 0.36, -0.72, 0.24)], halo: 0.8); deep("v8-m-key", w, h, 0x07060F, [put("key", 330, 470, 640, 0.30, 0.66, 0.72)], halo: 0.8)
    deep("v8-moon", w, h, 0x0B0430, [put("crescent", 480, 600, 165, 0.16, 0.45, -0.2)], halo: 1, rays: beam(480, 600, 950, [.violet, .blue], 0.7))
    deep("v8-m-leaf", W, 1580, 0x000A08, [put("leaf", 640, 760, 1150, 0.24, 0.50, -0.35)], halo: 0.5, unit: 1500); deep("v8-m-whale", W, 1580, 0x07060F, [put("whale", 700, 900, 980, 0.20, -0.45, 0.1)], halo: 0.5, unit: 1500)
    var cats: [[Slab]] = []
    for i in 0..<9 { let x = 129 + 220 * Double(i % 3), y = 153 + 240 * Double(i / 3); cats.append(put("cat", x, y, 92, 0.14, -1.2 + 0.3 * Double(i))) }
    deep("v8-turn", w, h, 0x000000, cats, halo: 0.3, unit: 190)
    screen("Some pleasures", "v8-s-cream", phone: true); screen("Every pawn", "v8-s-pawn", phone: true); screen("Plug into", "v8-s-plug", phone: true)
    // Лицо с экрана «Smile at the system», крупно
    if let q = QuoteBook.tell(QuoteBook.all, in: .en).first(where: { $0.text.contains("at the system") }) {
        let side = 860.0, at = CGPoint(x: w / 2, y: h / 2)
        var face = Worlds.make(q.scene, CGSize(width: side, height: side * 248 / 208), 6)
        let box = face.extent
        face.place(dx: at.x - box.midX, dy: at.y - box.midY, anchor: at, zoom: 1); face.place(dx: 0, dy: 0, anchor: at, zoom: 560 / max(box.width, box.height)); face.rays = nil; face.halo = 0.7; face.slabs = smooth(face.slabs)
        let ready = face
        save(Canvas { c, _ in drawWorld(c, middle: ready, samples: [ready], unit: 620) }, w, h, "v8-smile", clear: false)
    }
    cut("v8-cream", w, w, [put("icecream", 349, 349, 310, 0.14, 0.45, 0.25)])
    for (n, turn) in [("turtle", 0.45), ("whale", -0.45), ("dragonfly", 0.4), ("flower", 0.45), ("rocket", 0.45), ("cherry", 0.4)] {
        deep("v8-pick-" + n, w, h, 0x0B0430, [put(n, 349, 393, 290, 0.24, turn, 0.15)], halo: 1, rays: beam(349, 393, 950, [.violet, .blue], 0.7))
    }
    // Экран часов для третьего слайда: качели в разные моменты
    if let q = QuoteBook.tell(QuoteBook.all, in: .en).first(where: { $0.text.replacingOccurrences(of: "*", with: "").hasPrefix("To swing") }) {
        for t in [4.0, 4.7, 5.4, 6.7, 7.4, 8.1, 8.8, 9.5] { save(Stage(quotes: [q], time: t), 208, 248, "v8-swing-\(Int(t * 10))", scale: 6, clear: false) }
    }

    // 9. Восьмой вариант на чёрном: те же фигуры в родных цветах, но со свечением
    let coal: UInt32 = 0x0B0814
    deep("v9-cream", w, h, coal, [put("icecream", 349, 473, 253, 0.14, 0.45, 0.25)], halo: 0.8)
    deep("v9-bell", w, h, coal, [put("bell", 350, 505, 249, 0.20, 0.45, 1.75)], halo: 0.8)
    deep("v9-pencil", W, H, 0x000000, [put("pencil", 1230, 150, 258, 0.24, 0.5, 0.5)], halo: 0.9)
    deep("v9-cat", w, h, coal, [put("cat", 350, 490, 270, 0.16, 0.55)], halo: 0.8)
    deep("v9-pawn", w, h, coal, [put("pawn", 430, 550, 233, 0.12, 0.55, 0.1)], halo: 0.9)
    var gears: [[Slab]] = [put("gear", 285, 592, 150, 0.16, 0.38, 0, [.violet]), put("gear", 475, 505, 85, 0.16, 0.38, 0.2, [.orange])]
    gears.append(put("gear", 465, 668, 71, 0.16, 0.38, 0.1, [.cyan])); gears.append(put("heart", 285, 592, 38, 0.16, 0.38))
    deep("v9-gears", w, h, coal, gears, halo: 0.7)
    deep("v9-bear", w, h, coal, [put("bear", 350, 540, 300, 0.10, -0.36)], halo: 0.8)
    deep("v9-quote", w, h, 0x000000, marks(393, 215, .violet), halo: 1, rays: beam(349, 393, 760, [.violet, .blue], 0.6))

    // Замены в варианте 8: крупная фигура над телефоном и ракета вместо часов
    cut("v8b-rocket", w, w, [put("rocket", 349, 349, 300, 0.20, 0.5, 0.55)])
    for (n, x, y, size, rx, ry, rz) in [("mushroom", 380.0, 430.0, 430.0, 0.30, -0.55, 0.2), ("dragonfly", 360.0, 470.0, 470.0, 0.30, 0.55, 0.35), ("rose", 370.0, 420.0, 430.0, 0.34, 0.5, 0.2), ("lamp", 360.0, 420.0, 430.0, 0.28, 0.55, 0.25), ("bulb", 360.0, 400.0, 430.0, 0.28, 0.55, 0.3), ("shark", 400.0, 440.0, 470.0, 0.20, 0.6, -0.1), ("lotus", 350.0, 420.0, 440.0, 0.34, 0.45, 0.1), ("cactus", 360.0, 430.0, 430.0, 0.26, 0.55, 0.15)] {
        deep("v8b-pick-" + n, w, h, 0x07060F, [put(n, x, y, size, rx, ry, rz)], halo: 0.8)
    }

    // Экран часов, пока телефон не настроен
    // Лучи гаснут у самого края экрана, слова остаются яркими
    func soft(_ a: Double, _ b: Double) -> [Gradient.Stop] { [.init(color: .clear, location: 0), .init(color: .black, location: a), .init(color: .black, location: b), .init(color: .clear, location: 1)] }
    let gate = Gate(language: .en, time: 7).mask { LinearGradient(stops: soft(0.14, 0.86), startPoint: .leading, endPoint: .trailing) }.mask { LinearGradient(stops: soft(0.14, 0.91), startPoint: .top, endPoint: .bottom) }
    save(gate, 208, 248, "v8b-gate", scale: 6, clear: false)

    // Последняя плитка: фигура к цитате «Loosen the knot. The day is over.»
    for n in ["tie", "knot", "bow", "candle", "pillow", "bed", "lantern", "lamp"] where Things.all[n] != nil {
        cut("v8b-end-" + n, w, w, [put(n, 349, 349, 300, 0.18, 0.5, 0.2)])
    }

    // Кактус без ореола, только лучи: зелёные и фиолетовые, как у искры
    let cactus = put("cactus", 360, 430, 430, 0.26, 0.55, 0.15)
    deep("v8d-cactus-a", w, h, 0x000000, [cactus], halo: 0, rays: beam(360, 380, 1100, [.green, .lime], 1))
    deep("v8d-cactus-b", w, h, 0x000000, [cactus], halo: 0, rays: beam(360, 380, 1100, [.violet, .blue], 1))

    // Замена кактуса и медведя: слева фигура с лучами без ореола, справа фигура к цитате
    for n in ["mushroom", "lollipop", "octopus", "lotus", "balloon"] { deep("v8e-l-" + n, w, h, 0x000000, [put(n, 349, 400, 330, 0.24, 0.5, 0.18)], halo: 0, rays: beam(349, 393, 1100, [.violet, .blue], 1)) }
    for n in ["penguin", "umbrella", "ufo", "yoyo", "axe"] { cut("v8e-r-" + n, w, w, [put(n, 349, 349, 300, 0.16, 0.5, 0.1)]) }

    // Лучи в цвет самих фигур
    deep("v8f-mushroom", w, h, 0x000000, [put("mushroom", 349, 400, 300, 0.24, 0.5, 0.18)], halo: 0, rays: beam(349, 380, 1100, [.red, .yellow], 1))
    deep("v8f-cherry", w, h, 0x000000, [put("cherry", 349, 393, 290, 0.24, 0.4, 0.15)], halo: 0, rays: beam(349, 393, 1100, [.red, .green, .magenta], 1))
    deep("v8f-moon", w, h, 0x0B0430, [put("crescent", 480, 600, 165, 0.16, 0.45, -0.2)], halo: 0, rays: beam(480, 600, 1100, [.yellow, .orange], 0.8))

    // Жёлтая звезда вместо гриба, лучи в её цвет
    for n in ["star"] { deep("v8g-" + n, w, h, 0x000000, [put(n, 349, 393, 290, 0.24, 0.5, 0.18, [.yellow])], halo: 0, rays: beam(349, 393, 1100, [.yellow], 1)) }

    // Вместо стрекозы под пешкой: тарелка или пингвин, лучи в их цвета
    deep("v8h-ufo", w, h, 0x000000, [put("ufo", 349, 400, 300, 0.22, 0.45, 0.16)], halo: 0, rays: beam(349, 380, 1100, [.cyan, .violet, .lime], 1))
    deep("v8h-penguin", w, h, 0x000000, [put("penguin", 349, 400, 300, 0.18, 0.5, 0.12)], halo: 0, rays: beam(349, 393, 1100, [.blue, .cyan], 1))

    // Вместо тарелки: простые предметы, лучи в их цвета
    for (n, tints) in [("magnet", [Tint.red, .cyan]), ("headphones", [.violet, .cyan]), ("hourglass", [.cyan, .orange]), ("record", [.violet, .magenta]), ("guitar", [.orange, .red]), ("lock", [.blue, .cyan]), ("balloon", [.red, .yellow]), ("glasses", [.magenta, .cyan])] as [(String, [Tint])] {
        deep("v8i-" + n, w, h, 0x000000, [put(n, 349, 393, 300, 0.24, 0.5, 0.2)], halo: 0, rays: beam(349, 393, 1100, tints, 1))
    }

    // Пластинка под пешкой
    deep("v8j-record", w, h, 0x000000, [put("record", 349, 393, 262, 0.24, 0.5, 0.2)], halo: 0, rays: beam(349, 393, 1100, [.violet, .blue, .orange], 1))

    // Подборка для плитки под пешкой, лучи в цвета фигур
    for (n, tints) in [("crown", [Tint.yellow, .red]), ("eye", [.blue, .violet]), ("infinity", [.magenta, .cyan]), ("rainbow", [.red, .yellow, .cyan]), ("shell", [.magenta, .violet]), ("wave", [.blue, .cyan]), ("puzzle", [.green, .blue]), ("sunflower", [.yellow, .green])] as [(String, [Tint])] {
        deep("v8k-" + n, w, h, 0x000000, [put(n, 349, 393, 270, 0.24, 0.5, 0.2)], halo: 0, rays: beam(349, 393, 1100, tints, 1))
    }
}
