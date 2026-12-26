// Картинки для кейса на Behance из движка приложения: ./Tools/case.sh <папка> [какие, например wall steps; без них все]
import SwiftUI
import AppKit
@testable import Engine
let out = URL(fileURLWithPath: CommandLine.arguments[1])
let wanted = CommandLine.arguments.dropFirst(2)

/// `clear`: чёрный фон становится прозрачным, на чёрной странице картинка выглядит точно так же.
@MainActor func save<V: View>(_ v: V, _ w: Double, _ h: Double, _ name: String, scale: Double = 2, clear: Bool = true) {
    guard wanted.isEmpty || wanted.contains(where: name.hasPrefix) else { return }
    let r = ImageRenderer(content: ZStack { Color.black; v }.frame(width: w, height: h)); r.scale = scale
    let pw = Int(w * scale), ph = Int(h * scale), space = CGColorSpace(name: CGColorSpace.sRGB)!
    var p = [UInt8](repeating: 0, count: pw * ph * 4)
    func context() -> CGContext { CGContext(data: &p, width: pw, height: ph, bitsPerComponent: 8, bytesPerRow: pw * 4, space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)! }
    context().draw(r.cgImage!, in: CGRect(x: 0, y: 0, width: pw, height: ph))
    if clear { for i in stride(from: 0, to: p.count, by: 4) { p[i + 3] = max(p[i], p[i + 1], p[i + 2]) } }
    try! NSBitmapImageRep(cgImage: context().makeImage()!).representation(using: .png, properties: [:])!.write(to: out.appendingPathComponent(name + ".png"))
    print(name)
}
func smooth(_ s: [Slab]) -> [Slab] { s.map { var s = $0; s.fine = 12; s.shades = 24; return s } }

/// Контур пластины в той же перспективе, что у движка. `side`: 1 лицо, -1 изнанка.
func outline(_ s: Slab, _ side: Double) -> [[CGPoint]] {
    s.shape.map { $0.map { p in
        let x = p.x * cos(s.rz) - p.y * sin(s.rz), y = p.x * sin(s.rz) + p.y * cos(s.rz), z = side * s.depth / 2
        let y2 = y * cos(s.rx) - z * sin(s.rx), z2 = y * sin(s.rx) + z * cos(s.rx), k = s.size * 3.6 / (3.6 - (z2 * cos(s.ry) - x * sin(s.ry)))
        return CGPoint(x: s.at.x + (x * cos(s.ry) + z2 * sin(s.ry)) * k, y: s.at.y + y2 * k)
    } }
}
/// Плавная линия через точки контура. Настоящие углы остаются острыми.
func line(_ rings: [[CGPoint]]) -> Path {
    var p = Path()
    for r in rings where r.count > 2 {
        let n = r.count
        func sharp(_ i: Int) -> Bool {
            let a = r[(i + n - 1) % n], b = r[i], c = r[(i + 1) % n], u = CGVector(dx: b.x - a.x, dy: b.y - a.y), v = CGVector(dx: c.x - b.x, dy: c.y - b.y)
            return n < 5 || abs(atan2(u.dx * v.dy - u.dy * v.dx, u.dx * v.dx + u.dy * v.dy)) > 0.9
        }
        func half(_ i: Int) -> CGPoint { let a = r[i % n], b = r[(i + 1) % n]; return CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2) }
        p.move(to: half(n - 1))
        for i in 0..<n { if sharp(i) { p.addLine(to: r[i]); p.addLine(to: half(i)) } else { p.addQuadCurve(to: half(i), control: r[i]) } }
        p.closeSubpath()
    }
    return p
}

/// Обложка: искра с иконки, те же числа, что у варианта «3-both solo» в Icons/Glass/main.swift. Лучи длиннее, чем на иконке: идут через всю обложку и уходят за её края. `reach` во сколько раз длиннее.
@MainActor func iconSpark() {
    let icon = 256.0, k0 = icon / 430      // искра на обложке крупностью 430
    save(Canvas { c, _ in iconLight(c, CGPoint(x: 349.875 * k0, y: 588.71 * k0), icon) }, 1400 * k0, 1180 * k0, "v3-cover", scale: 2800 / (1400 * k0), clear: false)
}
/// Искра и лучи с иконки в любом месте кадра. `icon`: сторона воображаемой иконки, искра занимает в ней 0,38 в каждую сторону.
@MainActor func iconLight(_ c: GraphicsContext, _ o: CGPoint, _ icon: Double, reach: Double = 3, star: Bool = true) {
        let rx = 0.10, ry = -0.36, rz = 0.03
        for (length, power) in [(0.80, 0.45), (0.80 * reach, 0.6)] { drawWorld(c, middle: World([], rays: Rays(from: o, length: icon * length, count: 12, tints: [.violet], t: 2, strength: power)), samples: [World([])], unit: icon) }
        let plates = (0..<4).map { k in
            let a = .pi / 4 + Double(k) * .pi / 2
            let wedge = [(0.10 / reach, -1.0), (1.0, -1.0), (1.0, 1.0), (0.10 / reach, 1.0)].map { (r, side) in CGPoint(x: r * cos(a + side * 0.18), y: r * sin(a + side * 0.18)) }
            return Slab(shape: [wedge], tint: .violet, at: o, size: icon * 0.95 * reach, rx: rx, ry: ry, rz: rz, depth: 0.05 / reach, light: 0.3 + Double(k) * 0.5, alpha: 1, z: -1, shades: 24)
        }
        var g = c
        g.clipToLayer { m in m.fill(Path(CGRect(x: o.x - 4.5 * icon, y: o.y - 4.5 * icon, width: 9 * icon, height: 9 * icon)), with: .radialGradient(Gradient(stops: (0...160).map { i in
            let t = Double(i) / 160, d = t * 0.74 * reach, rise = min(max((d - 0.105) / 0.075, 0), 1)
            return .init(color: .white.opacity(0.95 * rise * rise * (3 - 2 * rise) * pow(1 - max(0, d - 0.16) / (0.74 * reach - 0.16), 2.3)), location: t)
        }), center: o, startRadius: 0, endRadius: icon * 0.74 * reach)) }
        let beams = World(plates, halo: 0.35)
        g.drawLayer { drawWorld($0, middle: beams, samples: [beams], unit: icon) }
        guard star else { return }
        let body = World([iconStar(o, icon)], halo: 0.5)
        drawWorld(c, middle: body, samples: [body], unit: icon)
}
/// Сама искра с иконки, без лучей.
@MainActor func iconStar(_ o: CGPoint, _ icon: Double) -> Slab {
        let rx = 0.10, ry = -0.36, rz = 0.03
        var star: [CGPoint] = []
        for q in 0..<4 { for i in 0..<14 {
            let a = Double(q) * .pi / 2, t = Double(i) / 14, u = 1 - t, x = u * u + 0.26 * u * t, y = 0.26 * u * t + t * t
            star.append(CGPoint(x: x * cos(a) - y * sin(a), y: x * sin(a) + y * cos(a)))
        } }
        let near = icon * 0.055 * 0.4
        return Slab(shape: [star], tint: .pearl, at: CGPoint(x: o.x + sin(ry) * near, y: o.y - sin(rx) * near), size: icon * 0.38, rx: rx, ry: ry, rz: rz, depth: 0.19, light: 0.1, z: 1, shades: 24)
}

MainActor.assumeIsolated {
    let names = Things.all.keys.sorted()
    print("предметов \(names.count), движений \(Dance.allCases.count), нарисовано \(SceneKind.allCases.count), собрано \(Built.all.count), цитат \(QuoteBook.all.count), секций \(Section.allCases.count)")

    // Все предметы сеткой 19×11. Слева пустое место 8×3 под надпись.
    let cell = 1400.0 / 19, order = names.indices.map { names[$0 * 71 % names.count] }
    save(Canvas { c, _ in
        var n = 0
        for i in 0..<19 * 11 where !((4...6).contains(i / 19) && i % 19 < 8) {
            guard n < order.count else { break }
            let k = Double(n), at = CGPoint(x: (Double(i % 19) + 0.5) * cell, y: (Double(i / 19) + 0.5) * cell)
            let w = World(smooth(Things.all[order[n]]!.put(at, cell * 0.36, turn: 0, rx: 0.12, ry: 0.42 * sin(k * 1.9), light: 0.2 + k * 0.1)), halo: 0.35)
            drawWorld(c, middle: w, samples: [w], unit: cell); n += 1
        }
    }, 1400, cell * 11, "things")

    // Одна бабочка во всех восемнадцати движениях.
    let w = 1400.0 / 6
    save(Canvas { c, _ in
        for (i, d) in Dance.allCases.enumerated() {
            let size = CGSize(width: w, height: w * 248 / 208), at = CGPoint(x: (Double(i % 6) + 0.5) * w, y: Double(i / 6) * 280 + 118)
            var world = Worlds.dance(Built(thing: "butterfly", friend: "diamond", dance: d, turn: 0, quotes: []), i, size, 5.3)
            world.place(dx: at.x - w / 2, dy: at.y - size.height * 0.29, anchor: at, zoom: 1); world.place(dx: 0, dy: 0, anchor: at, zoom: 1.4); world.rays = nil; world.slabs = smooth(world.slabs)
            var g = c; g.clip(to: Path(CGRect(x: Double(i % 6) * w, y: Double(i / 6) * 280, width: w, height: 236)))     // под клеткой место для подписи
            drawWorld(g, middle: world, samples: [world], unit: w)
        }
    }, 1400, 840, "dances")

    // Стекло по шагам: контур, толщина, стекло, свет, движение.
    func fly(_ s: Double, _ at: CGPoint, ry: Double = 0.55) -> [Slab] { smooth(Things.all["butterfly"]!.put(at, s, turn: 0, rx: 0.16, ry: ry, rz: -0.12, light: 0.2)) }
    let m = CGPoint(x: 350, y: 350), base = fly(210, m)
    save(Canvas { c, _ in for s in base { c.stroke(line(outline(s, 1)), with: .color(.white), lineWidth: 4) } }, 700, 700, "step1")
    save(Canvas { c, _ in for s in base {
        let a = outline(s, 1), b = outline(s, -1)
        c.stroke(line(b), with: .color(.white.opacity(0.5)), lineWidth: 2.6)
        for (p, q) in zip(a, b) { for i in p.indices { var e = Path(); e.move(to: p[i]); e.addLine(to: q[i]); c.stroke(e, with: .color(.white.opacity(0.35)), lineWidth: 1.6) } }
        c.stroke(line(a), with: .color(.white), lineWidth: 4)
    } }, 700, 700, "step2")
    save(Canvas { c, _ in let w = World(base, halo: 0); drawWorld(c, middle: w, samples: [w], unit: 20) }, 700, 700, "step3")
    save(Canvas { c, _ in let w = World(base, halo: 0.6); drawWorld(c, middle: w, samples: [w], unit: 600) }, 700, 700, "step4")
    let o = CGPoint(x: 700, y: 480), rays = Rays(from: o, length: 1300, count: 14, tints: [.magenta, .violet, .blue], t: 5.3, strength: 0.5)
    let big = World(fly(330, o), halo: 0.55, rays: rays)
    save(Canvas { c, _ in drawWorld(c, middle: big, samples: [big], unit: 900) }, 1400, 960, "step5")

    // Настоящие экраны часов сплошным полем. Только строки, написанные для приложения: авторов проверять не нужно.
    let own = QuoteBook.all.filter { $0.passport?.rights == .own }.compactMap { $0.told(in: .en) }.filter { q in
        // Нитки подвесок ложатся на текст, а телефона и часов среди фигур не показываем
        if case .built(let i) = q.scene { let b = Built.all[i]; if b.dance == .mobile || [b.thing, b.friend].contains(where: { $0.contains("phone") || $0.contains("watch") }) { return false } }
        return q.text.count < 64 }
    var seen = Set<Engine.Picture>(), pick: [Quote] = []
    for i in own.indices { let q = own[i * 37 % own.count]; if seen.insert(q.scene).inserted { pick.append(q) } }
    print("своих коротких \(own.count), разных экранов \(pick.count)")
    let cw = 1400.0 / 6, ch = cw * 248 / 208
    save(VStack(spacing: 0) { ForEach(0..<5) { r in HStack(spacing: 0) { ForEach(0..<6) { c in
        Stage(quotes: [pick[r * 6 + c + 1]], time: 5.3 + Double(r * 6 + c) * 0.7).frame(width: 208, height: 248).scaleEffect(cw / 208).frame(width: cw, height: ch).clipped()
    } } } }, 1400, ch * 5, "wall", clear: false)

    // Переход пальцем: первая цитата подлетает и гаснет, вторая отдаляется на своё место.
    let en = QuoteBook.tell(QuoteBook.all, in: .en)
    func quote(_ s: String) -> Quote { en.first { $0.text.hasPrefix(s) }! }
    let pair = [quote("First it"), quote("Be the error")]
    for (i, s) in [(0.0, 10.0), (0.14, 10), (0.3, 10), (0.77, 0.05), (0.86, 0.45), (1, 10)].enumerated() {
        save(Stage(quotes: pair, position: s.0, age: s.1, time: 6 + Double(i) * 0.18, phone: true), 402, 874, "move\(i + 1)", scale: 1.5, clear: false)
    }

    // Крупные фигуры для заголовков: каждая в своём повороте, фон прозрачный.
    let poses: [(name: String, thing: String, rx: Double, ry: Double, rz: Double, light: Double)] = [
        ("heart", "heart", 0.30, -0.62, 0.16, 0.5), ("planet", "planet", 0.34, 0.50, -0.30, 0.2), ("key", "key", 0.22, 0.66, 0.62, 0.4),
        ("rocket", "rocket", 0.30, -0.55, 0.62, 0.3), ("camera", "camera", 0.24, -0.58, -0.14, 0.4),
        ("crown", "crown", 0.36, 0.56, 0.18, 0.3), ("butterfly", "butterfly", 0.34, -0.72, 0.30, 0.4), ("diamond", "diamond", 0.26, 0.64, -0.20, 0.3)]
    for p in poses {
        guard let thing = Things.all[p.thing] else { print("нет предмета \(p.thing)"); continue }
        // Детали разведены по глубине, поэтому сбоку видно, что фигура объёмная
        let w = World(smooth(thing.put(CGPoint(x: 400, y: 400), 235, turn: 0, rx: p.rx, ry: p.ry, rz: p.rz, light: p.light, spread: 0.10)), halo: 0.55)
        save(Canvas { c, _ in drawWorld(c, middle: w, samples: [w], unit: 700) }, 800, 800, "fig-" + p.name, scale: 1.5)
    }

    // Второй вариант кейса: одна крупная фигура на экран, без лучей.
    func glass(_ name: String, _ at: CGPoint, _ size: Double, rx: Double, ry: Double, rz: Double = 0, light: Double = 0.2, tint: Tint? = nil) -> [Slab] {
        smooth(Things.all[name]!.put(at, size, turn: 0, rx: rx, ry: ry, rz: rz, light: light, spread: 0.06)).map { var s = $0; if let tint { s.tint = tint }; return s }
    }
    func plain(_ c: GraphicsContext, _ s: [Slab], halo: Double, unit: Double) { let w = World(s, halo: halo); drawWorld(c, middle: w, samples: [w], unit: unit) }
    save(Canvas { c, _ in plain(c, glass("spark", CGPoint(x: 450, y: 450), 330, rx: 0.34, ry: 0.62, rz: 0.10, light: 0.5, tint: .violet), halo: 0.3, unit: 700) }, 900, 900, "v2-spark")
    save(Canvas { c, _ in plain(c, glass("butterfly", CGPoint(x: 860, y: 700), 860, rx: 0.30, ry: -0.60, rz: 0.34, light: 0.4), halo: 0.25, unit: 1200) }, 1400, 1750, "v2-poster", scale: 1.5)

    // Одна бабочка: слева чертёж, справа стекло.
    let cut = glass("butterfly", CGPoint(x: 700, y: 580), 560, rx: 0.14, ry: 0.30, rz: 0)
    save(Canvas { c, _ in
        var g = c; g.clip(to: Path(CGRect(x: 0, y: 0, width: 700, height: 1160)))
        for s in cut {
            let a = outline(s, 1), b = outline(s, -1)
            for (p, q) in zip(a, b) { for i in p.indices { var e = Path(); e.move(to: p[i]); e.addLine(to: q[i]); g.stroke(e, with: .color(.white.opacity(0.5)), lineWidth: 1) } }
            g.stroke(line(b), with: .color(.white.opacity(0.7)), lineWidth: 1.4); g.stroke(line(a), with: .color(.white), lineWidth: 2.2)
        }
        var r = c; r.clip(to: Path(CGRect(x: 700, y: 0, width: 700, height: 1160))); plain(r, cut, halo: 0.2, unit: 900)
    }, 1400, 1160, "v2-cut")

    // Переход между цитатами, развёрнутый сверху вниз: страницу листают, и фигура летит на зрителя.
    let gears = { (y: Double, k: Double) -> World in
        var w = Worlds.make(quote("Be the error").scene, CGSize(width: k, height: k * 248 / 208), 6)
        let at = CGPoint(x: 700, y: y); w.place(dx: 700 - k / 2, dy: y - k * 248 / 208 * 0.29, anchor: at, zoom: 1); w.rays = nil; w.slabs = smooth(w.slabs); return w }
    let wings = { (y: Double, k: Double) -> World in
        var w = Worlds.make(quote("First it").scene, CGSize(width: k, height: k * 248 / 208), 6)
        let at = CGPoint(x: 700, y: y); w.place(dx: 700 - k / 2, dy: y - k * 248 / 208 * 0.29, anchor: at, zoom: 1); w.rays = nil; w.slabs = smooth(w.slabs); return w }
    let steps: [(World, Double, Double, Double)] = [(wings(300, 420), 420, 0, 1), (wings(1130, 760), 760, 5, 0.95), (wings(1960, 1500), 1500, 34, 0.6), (gears(2900, 1500), 1500, 34, 0.5), (gears(3720, 760), 760, 5, 0.95), (gears(4380, 420), 420, 0, 1)]
    save(ZStack { ForEach(steps.indices, id: \.self) { i in let s = steps[i]
        Canvas { c, _ in drawWorld(c, middle: s.0, samples: [s.0], unit: s.1) }.blur(radius: s.2).opacity(s.3).blendMode(.plusLighter)
    } }, 1400, 4900, "v2-flight", scale: 1.6)
    if wanted.contains("names") { print("NAMES " + names.joined(separator: " ")) }

    // Третий вариант: плитки. Фигуры для цветных плиток идут с настоящей прозрачностью, без ореола; крупное стекло на тёмном фоне.
    @MainActor func cutout(_ name: String, _ side: Double, _ draw: @escaping (GraphicsContext) -> Void) {
        guard wanted.isEmpty || wanted.contains(where: ("v3-" + name).hasPrefix) else { return }
        let r = ImageRenderer(content: Canvas { c, _ in draw(c) }.frame(width: side, height: side)); r.scale = 2; r.isOpaque = false
        try! NSBitmapImageRep(cgImage: r.cgImage!).representation(using: .png, properties: [:])!.write(to: out.appendingPathComponent("v3-" + name + ".png")); print("v3-" + name)
    }
    @MainActor func single(_ name: String, _ file: String, _ size: Double, rx: Double, ry: Double, rz: Double = 0, light: Double = 0.3, tint: Tint? = nil) {
        cutout(file, 700) { c in plain(c, glass(name, CGPoint(x: 350, y: 350), size, rx: rx, ry: ry, rz: rz, light: light, tint: tint), halo: 0, unit: 600) }
    }
    single("spark", "spark", 300, rx: 0.30, ry: 0.55, rz: 0.08, light: 0.5, tint: .pearl)
    single("snail", "snail", 300, rx: 0.16, ry: 0.42); single("bear", "bear", 310, rx: 0.10, ry: -0.36)
    single("heart", "heart", 270, rx: 0.24, ry: -0.50, rz: 0.12); single("coin", "coin", 250, rx: 0.24, ry: 0.55); single("butterfly", "butterfly", 270, rx: 0.24, ry: -0.42, rz: 0.12)
    cutout("gears", 900) { c in var c = c; c.translateBy(x: -250, y: 0); plain(c, gears(450, 900).slabs, halo: 0, unit: 700) }

    @MainActor func macro(_ name: String, _ thing: String, _ w: Double, _ h: Double, _ back: Color, _ at: CGPoint, _ size: Double, rx: Double, ry: Double, rz: Double, light: Double = 0.4) {
        save(ZStack { back; Canvas { c, _ in plain(c, glass(thing, at, size, rx: rx, ry: ry, rz: rz, light: light), halo: 0.25, unit: size) } }, w, h, "v3-" + name, clear: false)
    }
    macro("m-heart", "heart", 698, 787, Color(red: 0.13, green: 0, blue: 0.04), CGPoint(x: 430, y: 470), 560, rx: 0.36, ry: -0.72, rz: 0.24)
    macro("m-diamond", "diamond", 698, 787, Color(red: 0.01, green: 0.04, blue: 0.16), CGPoint(x: 300, y: 380), 640, rx: 0.34, ry: 0.62, rz: -0.30)
    macro("m-key", "key", 698, 787, Color(red: 0.12, green: 0.05, blue: 0), CGPoint(x: 330, y: 470), 640, rx: 0.30, ry: 0.66, rz: 0.72)
    macro("m-wing", "butterfly", 1400, 1580, .black, CGPoint(x: 1500, y: 1500), 2500, rx: 0.22, ry: -0.50, rz: 0.30)

    // Кольцо предметов вместо бус
    let beads = ["heart", "comma", "planet", "bolt", "mask", "key", "flower", "moon", "coin", "rocket", "cat", "star", "drop", "gear", "bell", "cherry", "crown", "lotus", "fish", "sun"].filter { Things.all[$0] != nil }
    save(Canvas { c, _ in for (i, b) in beads.enumerated() {
        let a = Double(i) / Double(beads.count) * 2 * .pi - .pi / 2
        plain(c, glass(b, CGPoint(x: 349 + 250 * cos(a), y: 393 + 250 * sin(a)), 44, rx: 0.14, ry: 0.4 * sin(Double(i)), rz: a + .pi / 2), halo: 0.2, unit: 80)
    } }, 698, 787, "v3-ring", clear: false)

    // Колокольчик лежит на боку: уведомлений нет. Кавычка из двух запятых. Один робот в девяти поворотах.
    single("bell", "bell", 300, rx: 0.20, ry: 0.45, rz: 1.75)
    cutout("quote", 900) { c in for x in [290.0, 610.0] { plain(c, glass("comma", CGPoint(x: x, y: 450), 290, rx: 0.16, ry: -0.42, light: 0.4, tint: .violet), halo: 0, unit: 700) } }
    save(Canvas { c, _ in for i in 0..<9 { plain(c, glass("robot", CGPoint(x: 129 + 220 * Double(i % 3), y: 153 + 240 * Double(i / 3)), 92, rx: 0.14, ry: -1.2 + 0.3 * Double(i), light: 0.4), halo: 0.25, unit: 190) } }, 698, 787, "v3-turn", clear: false)
    single("robot", "robot", 300, rx: 0.16, ry: 0.55)

    iconSpark()
    tiles()
    covers()
}
