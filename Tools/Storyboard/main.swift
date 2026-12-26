// Кадры раскадровки ролика из движка приложения: ./Tools/storyboard.sh <папка> [кадры, например 03 08c; без них все]
// Фигуры выходят PNG 1920×1080 с прозрачным фоном, экраны устройств отдельно и целиком.
import SwiftUI
import AppKit
@testable import Engine
let out = URL(fileURLWithPath: CommandLine.arguments[1])
let wanted = CommandLine.arguments.dropFirst(2)
let W = 1920.0, H = 1080.0, mid = CGPoint(x: 960, y: 540)

/// Чёрный фон превращаем в прозрачность: на чёрном кадре картинка останется точно такой же.
@MainActor func save<V: View>(_ v: V, _ w: Double, _ h: Double, _ name: String, scale: Double = 1, clear: Bool = true) {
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

/// Кадр ролика. `rush`: наезд камеры за время выдержки, от него motion blur. `blur`: общий блюр перехода.
@MainActor func shot(_ name: String, rush: Double = 0, blur: Double = 0, fade: Double = 1, unit: Double = 900, _ world: World) {
    var world = world
    for i in world.slabs.indices { world.slabs[i].fine = 14; world.slabs[i].shades = 24 }
    let n = rush == 0 ? 1 : 28
    let copies = (0..<n).map { i -> World in
        var w = world; w.place(dx: 0, dy: 0, anchor: mid, zoom: exp(rush * (Double(i) / Double(max(n - 1, 1)) - 0.5))); return w }
    save(Canvas { c, _ in drawWorld(c, middle: world, samples: copies, unit: unit) }.blur(radius: blur).opacity(fade), W, H, name)
}
func scene(_ k: SceneKind, _ t: Double, _ x: Double, _ y: Double, _ w: Double, yaw: Double = 0, tilt: Double = 0) -> World {
    let s = CGSize(width: w, height: w * 248 / 208), at = CGPoint(x: x, y: y)
    var world = Worlds.make(k, s, t)
    world.place(dx: x - w / 2, dy: y - s.height * 0.29, anchor: at, zoom: 1)
    world.turn(yaw: yaw, tilt: tilt, centre: at, reach: w / 2)
    return world
}
func thing(_ name: String, _ x: Double, _ y: Double, _ size: Double, turn: Int = 0, rx: Double = 0.12, ry: Double = 0.4, rz: Double = 0, rays: [Tint]) -> World {
    let o = CGPoint(x: x, y: y)
    return World(Things.all[name]!.put(o, size, turn: turn, rx: rx, ry: ry, rz: rz, light: 0.2), halo: 0.5, rays: Rays(from: o, length: size * 3, count: 12, tints: rays, t: 5.3, strength: 0.4))
}
/// Стена из стеклянных кирпичей, `gap` раздвигает её от середины.
func wall(_ gap: Double, light: Double) -> [Slab] {
    var bricks: [Slab] = []
    for r in 0..<7 { for c in 0..<9 {
        let x = 960 + (Double(c) - 4 + (r % 2 == 0 ? 0.25 : -0.25)) * 250, y = 540 + Double(r - 3) * 168, d = hypot(x - 960, y - 540)
        let push = gap * exp(-d / 420), a = atan2(y - 540, x - 960), n = Double(r * 3 + c)
        bricks.append(Slab(shape: [Shape2D.rect(1, 0.62)], tint: (r + c) % 4 == 0 ? .blue : .violet, at: CGPoint(x: x + cos(a) * push * 330, y: y + sin(a) * push * 260), size: 112,
                           rx: 0.10 * sin(n) + push * 0.7 * sin(a), ry: 0.16 * sin(n * 1.7) - push * 0.9 * cos(a), rz: push * 0.5 * sin(n), depth: 0.3, light: light + n * 0.12, alpha: 0.75))
    } }
    return bricks
}
/// Все экраны приложения сеткой 28×20. Молния стоит в середине: с неё камера и отъезжает.
let deck: [Engine.Picture] = {
    var p = Engine.Picture.all, i = p.firstIndex(of: .drawn(.bolt))!; p.swapAt(i, 10 * 28 + 14); i = 0; return p
}()
@MainActor func everything(_ name: String, zoom: Double, x: Double, y: Double, gather: Double = 1, blur: Double = 0, fade: Double = 1) {
    let cw = W / 28, ch = H / 20
    save(Canvas { c, _ in
        for (i, p) in deck.enumerated() {
            let cx = (Double(i % 28) + 0.5) * cw, cy = (Double(i / 28) + 0.5) * ch
            let at = CGPoint(x: mid.x + (cx - x) * zoom * gather, y: mid.y + (cy - y) * zoom * gather), w = ch * zoom * 1.05 * (0.4 + 0.6 * gather)
            guard at.x > -w, at.x < W + w, at.y > -w, at.y < H + w else { continue }
            var world = Worlds.make(p, CGSize(width: w, height: w * 248 / 208), 5.3 + Double(i) * 0.13)
            world.place(dx: at.x - w / 2, dy: at.y - w * 248 / 208 * 0.29, anchor: at, zoom: 1); world.rays = nil
            if w > 150 { for j in world.slabs.indices { world.slabs[j].fine = 14; world.slabs[j].shades = 24 } }
            drawWorld(c, middle: world, samples: [world], unit: w)
        }
    }.blur(radius: blur).opacity(fade), W, H, name)
}
/// Рамка с настоящей прозрачностью, а не из чёрного.
@MainActor func frame<V: View>(_ v: V, _ name: String, scale: Double) {
    guard wanted.isEmpty || wanted.contains(where: name.hasPrefix) else { return }
    let r = ImageRenderer(content: v); r.scale = scale; r.isOpaque = false
    try! NSBitmapImageRep(cgImage: r.cgImage!).representation(using: .png, properties: [:])!.write(to: out.appendingPathComponent(name + ".png"))
    print(name)
}
/// Рой предметов: `put` ставит каждого, пустой ответ пропускает.
let swarm = ["heart", "coin", "butterfly", "rocket", "crown", "crescent", "bolt", "diamond", "flower", "robot", "planet", "flame", "cat", "key", "lotus", "guitar", "shield", "umbrella", "trophy", "whale", "camera", "cherry", "bell", "mask", "balloon", "owl", "cup", "star", "fish", "mushroom", "ghost", "compass", "cake", "magnet", "sunflower", "glasses"]
func swarm(_ n: Int, _ place: (Int) -> (x: Double, y: Double, size: Double, z: Double)?) -> World {
    World((0..<n).flatMap { i -> [Slab] in
        guard let p = place(i) else { return [] }
        let k = Double(i)
        return Things.all[swarm[i % swarm.count]]!.put(CGPoint(x: p.x, y: p.y), p.size, turn: i / swarm.count * 3, rx: 0.35 * sin(k * 1.3), ry: 0.6 * sin(k * 2.1), rz: 0.5 * sin(k * 0.9), light: 0.2 + k * 0.1, z: p.z)
    }, halo: 0.5)
}
/// Смаз наезда для любой картинки: среднее из копий, `rush` насколько камера сдвинулась за выдержку.
@MainActor func smear<V: View>(_ name: String, rush: Double, zoom: Double = 1, blur: Double = 0, @ViewBuilder _ v: () -> V) {
    let n = rush == 0 ? 1 : 24, v = v()
    save(ZStack {
        ForEach(0..<n, id: \.self) { i in
            ZStack { Color.black; v.scaleEffect(zoom * exp(rush * (Double(i) / Double(max(n - 1, 1)) - 0.5))) }.compositingGroup().opacity(1 / Double(i + 1))
        }
    }.frame(width: W, height: H).blur(radius: blur), W, H, name)
}
/// Кнопка приложения: `turn` секунд от начала переворота в полёте, `hold` секунд под пальцем, `tap` секунд после нажатия.
@MainActor func button(turn: Double? = nil, hold: Double = 0, tap: Double? = nil, scale: Double = 3) -> some View {
    let b = Buoy(.init(title: turn == nil ? "Begin" : " ", hue: .violet), size: GlassButton.size); var t = 0.0
    func run(_ d: Double) { let end = t + d; while t < end { t += 1 / 120; b.step(to: t) } }
    b.step(to: 0); run(1.2)
    if let turn { b.show(.init(title: "Begin", hue: .violet)); run(turn) }
    if hold > 0 { b.hold(CGPoint(x: 0.3, y: 0.2)); run(hold) }
    if let tap { b.tap(); run(tap) }
    return Canvas { c, s in var c = c; c.translateBy(x: s.width / 2, y: s.height / 2); b.draw(c, x: 0, scale: scale) }.frame(width: W, height: H)
}
/// Фраза ролика в том же кегле, что и в макете.
func phrase(_ lines: [String], _ size: Double) -> some View {
    VStack(spacing: 0) { ForEach(lines, id: \.self) { Text($0).font(.system(size: size, weight: .bold).width(.expanded)).foregroundStyle(.white).fixedSize().frame(height: size * 1.18) } }
}
/// Кнопка крупно и под любым углом. Буквы лежат на стекле, у каждой своя перспектива.
func drawPlate(_ c: GraphicsContext, _ title: String, at: CGPoint, size: Double, rx: Double, ry: Double, rz: Double) {
    let h = 72.0 / 350, depth = 0.10
    let pill: Shape2D.Contours = [[(1 - h, 0.0), (h - 1, 1.0), (h - 1, 2.0), (1 - h, 3.0)].flatMap { x, q in
        (0...18).map { i in let a = (q + Double(i) / 18) * .pi / 2, y = 0.0; return CGPoint(x: x + h * cos(a), y: y + h * sin(a)) } }]
    let world = World([Slab(shape: pill, tint: .violet, at: at, size: size, rx: rx, ry: ry, rz: rz, depth: depth, light: 3.6, fine: 14, shades: 24)], halo: 0.35)
    drawWorld(c, middle: world, samples: [world], unit: 700)
    func p(_ x: Double, _ y: Double) -> CGPoint {
        let x1 = x * cos(rz) - y * sin(rz), y1 = x * sin(rz) + y * cos(rz), z = depth / 2
        let y2 = y1 * cos(rx) - z * sin(rx), z2 = y1 * sin(rx) + z * cos(rx), k = size * 3.6 / (3.6 - (z2 * cos(ry) - x1 * sin(ry)))
        return CGPoint(x: at.x + (x1 * cos(ry) + z2 * sin(ry)) * k, y: at.y + y2 * k)
    }
    let font = Font.system(size: 200, weight: .bold).width(.expanded), unit = 0.1086 / 200
    func wide(_ t: String) -> Double { c.resolve(Text(t).font(font)).measure(in: CGSize(width: 9999, height: 9999)).width }
    let all = wide(title), e = 0.01
    for i in title.indices {
        let a = wide(String(title[..<i])), b = wide(String(title[...i])), x = ((a + b) / 2 - all / 2) * unit
        let o = p(x, 0), u = p(x + e, 0), v = p(x, e), one = e / unit
        guard (u.x - o.x) * (v.y - o.y) > (u.y - o.y) * (v.x - o.x) else { continue }     // кнопка повернулась спиной
        var g = c
        g.concatenate(CGAffineTransform(a: (u.x - o.x) / one, b: (u.y - o.y) / one, c: (v.x - o.x) / one, d: (v.y - o.y) / one, tx: o.x, ty: o.y))
        g.draw(Text(String(title[i])).font(font).foregroundStyle(.white), at: .zero)
    }
}
/// Строка по дуге эллипса от угла `from` до `to` в градусах. Кегль подбирается сам, чтобы дуга заполнилась.
func drawArc(_ c: GraphicsContext, _ line: String, _ centre: CGPoint, rx: Double, ry: Double, tilt: Double, from: Double, to: Double) {
    let n = 600, pts = (0...n).map { i -> CGPoint in
        let a = (from + (to - from) * Double(i) / Double(n)) * .pi / 180, x = rx * cos(a), y = ry * sin(a)
        return CGPoint(x: centre.x + x * cos(tilt) - y * sin(tilt), y: centre.y + x * sin(tilt) + y * cos(tilt)) }
    var run = [0.0]; for i in 1...n { run.append(run[i - 1] + hypot(pts[i].x - pts[i - 1].x, pts[i].y - pts[i - 1].y)) }
    let font = Font.system(size: 200, weight: .black).width(.expanded)
    func wide(_ t: String) -> Double { c.resolve(Text(t).font(font)).measure(in: CGSize(width: 99999, height: 9999)).width }
    let k = run[n] / wide(line)
    for i in line.indices {
        let at = (wide(String(line[..<i])) + wide(String(line[...i]))) / 2 * k, j = min(max(run.firstIndex { $0 >= at } ?? n, 1), n)
        var g = c; g.translateBy(x: pts[j].x, y: pts[j].y); g.rotate(by: .radians(atan2(pts[j].y - pts[j - 1].y, pts[j].x - pts[j - 1].x))); g.scaleBy(x: k, y: k)
        g.draw(Text(String(line[i])).font(font).foregroundStyle(.white), at: .zero)
    }
}
/// Псевдослучайное число 0…1, одно и то же при каждом запуске.
func dice(_ a: Int, _ b: Double) -> Double { let s = sin(Double(a) * 12.9898 + b * 78.233) * 43758.5453; return s - floor(s) }
/// Звёздное небо из маленьких искр. `calm`: круг, где звёзд нет.
func stars(_ n: Int, seed: Double, big: Double = 26, calm: (CGPoint, Double)? = nil) -> [Slab] {
    (0..<n).compactMap { i in
        let at = CGPoint(x: dice(i, seed) * W, y: dice(i, seed + 1) * H), far = dice(i, seed + 2)
        if let (o, r) = calm, hypot(at.x - o.x, at.y - o.y) < r { return nil }
        return Slab(shape: Shape2D.glint, tint: [.pearl, .cyan, .violet, .pearl, .blue][i % 5], at: at, size: 5 + big * far * far * far, rx: 0.3 * sin(Double(i)), ry: 0.8 * sin(Double(i) * 1.7), rz: 0.2 * sin(Double(i) * 2.3),
                    depth: 0.2, light: Double(i), alpha: 0.35 + 0.65 * far, z: -9)
    }
}
func put(_ name: String, _ x: Double, _ y: Double, _ size: Double, turn: Int = 0, rx: Double = 0.1, ry: Double = 0, rz: Double = 0, z: Double = 0, alpha: Double = 1, paint: Tint? = nil) -> [Slab] {
    var s = Things.all[name]!.put(CGPoint(x: x, y: y), size, turn: turn, rx: rx, ry: ry, rz: rz, light: 0.2 + x * 0.001, alpha: alpha, z: z)
    if let paint { for i in s.indices { s[i].tint = paint } }
    return s
}
/// Море облаков внизу кадра, три ряда на разной глубине. `drift` сдвигает ряды с разной скоростью.
func clouds(_ drift: Double, row: Int) -> [Slab] {
    (0..<(9 - row)).flatMap { i -> [Slab] in
        let size = [120.0, 175, 250][row], step = W / Double(6 - row), k = Double(i)
        return put("cloud", (k - 0.7) * step + drift * [40.0, 90, 170][row], [850.0, 950, 1080][row] + 26 * sin(k * 2.1 + Double(row)), size * (1 + 0.15 * sin(k * 1.7)), rx: 0.15, ry: 0.35 * sin(k * 1.3), z: Double(row), paint: [Tint.blue, .violet, .violet][row])
    }
}
/// Несколько слоёв друг над другом: каждый следующий ближе.
@MainActor func layers(_ name: String, _ list: [(world: World, unit: Double, blur: Double)], over: ((GraphicsContext) -> Void)? = nil) {
    save(ZStack { ForEach(list.indices, id: \.self) { i in
        Canvas { c, _ in var w = list[i].world; for j in w.slabs.indices { w.slabs[j].fine = 14; w.slabs[j].shades = 24 }; drawWorld(c, middle: w, samples: [w], unit: list[i].unit) }.blur(radius: list[i].blur)
    }; Canvas { c, _ in over?(c) } }, W, H, name)
}
/// Слои кадра снизу вверх: стекло и надписи вперемешку, чтобы предметы заходили на буквы, а буквы на предметы.
@MainActor func glass(_ w: World, _ unit: Double = 500, blur: Double = 0) -> AnyView {
    var w = w; for j in w.slabs.indices { w.slabs[j].fine = 14; w.slabs[j].shades = 24 }
    return AnyView(Canvas { [w] c, _ in drawWorld(c, middle: w, samples: [w], unit: unit) }.blur(radius: blur))
}
@MainActor func ink(_ draw: @escaping (GraphicsContext) -> Void) -> AnyView { AnyView(Canvas { c, _ in draw(c) }) }
@MainActor func stack(_ name: String, _ list: [AnyView]) { save(ZStack { ForEach(list.indices, id: \.self) { list[$0] } }, W, H, name) }
/// Слово серединой в точке. `lit` подсвечивает его снизу фиолетовым, как облака.
func word(_ c: GraphicsContext, _ t: String, _ x: Double, _ y: Double, _ size: Double, rot: Double = 0, weight: Font.Weight = .bold, wide: Font.Width = .expanded, glow: Bool = true) {
    var g = c; g.translateBy(x: x, y: y); g.rotate(by: .degrees(rot))
    var text = g.resolve(Text(t).font(.system(size: size, weight: weight).width(wide)).foregroundStyle(.white))
    if glow { text.shading = .linearGradient(Gradient(colors: [.white, .white, Color(red: 0.66, green: 0.47, blue: 1)]), startPoint: CGPoint(x: 0, y: -size * 0.36), endPoint: CGPoint(x: 0, y: size * 0.42)) }
    g.draw(text, at: .zero)
}
/// Строка как ряд стены: от середины кадра её расталкивает так же, как маски. `mess` насколько буквы сбились.
func row(_ c: GraphicsContext, _ line: String, y: Double, width: Double, mess: Double) {
    let font = Font.system(size: 200, weight: .heavy).width(.compressed)
    func wide(_ t: String) -> Double { c.resolve(Text(t).font(font)).measure(in: CGSize(width: 99999, height: 9999)).width }
    let k = width / wide(line)
    for (n, i) in line.indices.enumerated() {
        let x = 960 - width / 2 + (wide(String(line[..<i])) + wide(String(line[...i]))) / 2 * k, near = exp(-pow((x - 960) / 420, 2)), up = y < 540 ? -1.0 : 1
        word(c, String(line[i]), x, y + up * 46 * near + mess * 34 * sin(Double(n) * 2.3) * near, 200 * k, rot: (x - 960) / 420 * near * 9 * -up + mess * 20 * sin(Double(n) * 1.9) * (0.25 + near), weight: .heavy, wide: .compressed, glow: false)
    }
}
/// Кольцо предметов вокруг устройства. Дальняя и ближняя половины отдельно, чтобы устройство стояло внутри.
func ring(_ front: Bool, _ t: Double) -> World {
    swarm(30) { i in
        let a = Double(i) / 30 * 2 * .pi + t, d = sin(a)
        guard (d > 0) == front else { return nil }
        let lane = 1 + 0.16 * sin(Double(i) * 2.4)
        return (960 + 760 * lane * cos(a), 520 + 270 * lane * d + 70 * sin(Double(i) * 1.7), 88 + 40 * d + 12 * sin(Double(i)), d)
    }
}
/// Взрыв из середины: `k` 0…1 насколько разлетелись.
func burst(_ k: Double) -> World {
    swarm(64) { i in
        let a = Double(i) * 2.39996, r = pow((Double(i) + 1.5) / 64, 0.62), d = r * k
        return (960 + 1250 * d * cos(a), 540 + 760 * d * sin(a), 14 + 135 * d, d)
    }
}
/// Плотная стена крупных фигур: фон за устройствами.
@MainActor func backdrop(_ name: String, shift: Double) {
    let pick = SceneKind.allCases
    save(Canvas { c, _ in
        for r in 0..<6 { for q in 0..<11 {
            let at = CGPoint(x: (Double(q) + (r % 2 == 0 ? 0.0 : 0.5) + shift) * 188, y: (Double(r) + 0.5) * 184), w = 235.0
            var world = Worlds.make(pick[(r * 23 + q * 7) % pick.count], CGSize(width: w, height: w * 248 / 208), 5.3 + Double(r * 11 + q) * 0.4 + shift)
            world.place(dx: at.x - w / 2, dy: at.y - w * 248 / 208 * 0.29, anchor: at, zoom: 1); world.rays = nil
            for j in world.slabs.indices { world.slabs[j].fine = 14; world.slabs[j].shades = 24 }
            drawWorld(c, middle: world, samples: [world], unit: w)
        } }
    }, W, H, name)
}
/// Одна фигура в квадрате: для клеток мозаики.
@MainActor func cell(_ k: SceneKind, _ t: Double) {
    var world = scene(k, t, 400, 400, 800)
    for i in world.slabs.indices { world.slabs[i].fine = 14; world.slabs[i].shades = 24 }
    save(Canvas { c, _ in drawWorld(c, middle: world, samples: [world], unit: 800) }, 800, 800, "c-" + k.rawValue)
}
let english = QuoteBook.tell(QuoteBook.all, in: .en)
func quote(_ start: String) -> Quote { english.first { $0.text.hasPrefix(start) }! }
@MainActor func phone(_ name: String, _ q: Quote, position: Double = 0, age: Double = 10, near: Double = 0, yaw: Double = 0, time: Double = 6) {
    save(Stage(quotes: [q, q], position: position, age: age, near: near, time: time, phone: true, pose: Pose(yaw: yaw)), 402, 874, name, scale: 2.5, clear: false)
}
@MainActor func watch(_ name: String, _ q: [Quote], position: Double, age: Double = 10, time: Double = 6) {
    save(Stage(quotes: q, position: position, age: age, time: time), 208, 248, name, scale: 5, clear: false)
}

MainActor.assumeIsolated {
    // Ролик по кадрам, смотри Reel.run. Несколько процессов с разным первым кадром рисуют сцену параллельно
    // `look <имя>…`: крупный вид предметов из Things, до восьми на лист
    if wanted.first == "look" {
        let all = Array(wanted.dropFirst())
        save(Reel.compose(0, n: 1) { _ in [pane(all.enumerated().flatMap { i, n in put(n, 240 + 480 * Double(i % 4), 280 + 520 * Double(i / 4), 190, rx: 0.15, ry: 0.45) }, halo: 0.45, unit: 800)] }, W, H, "look", clear: false); exit(0)
    }
    // `starts <вариант> <секунда>…`: пробные кадры. a, b, c это цитаты для сцен 2–3, d…g варианты сцены 6, h…n сцены 9
    if wanted.first == "starts" {
        for v in wanted.dropFirst(2) { let kind = Array(wanted)[1]; save(Reel.compose(Double(v)!, n: 5) { kind.hasPrefix("f") && kind.count == 2 ? Finals.layers(kind, $0) : ["gyro", "cube", "eye"].contains(kind) ? Gems.words(kind, $0) : kind == "d" ? Births.letters($0) : kind == "e" ? Births.mind($0) : kind == "f" ? Louder.dynamite($0) : kind == "g" ? Louder.music($0) : kind == "h" ? Grips.words($0) : kind == "i" ? Grips.carousel($0) : kind == "j" ? Turns.key($0) : kind == "k" ? Turns.diamond($0) : kind == "s8" ? Burst.layers($0) : kind == "s10" ? Quotes.layers($0) : kind == "l" ? Lenses.lens($0) : kind == "m" ? Lenses.tunnel($0) : kind == "n" ? Lenses.phases($0) : Starts.layers(kind, $0) }, W, H, "starts-\(kind)-\(v)", clear: false) }
        exit(0)
    }
    if wanted.first == "reel" { Reel.run(Array(wanted.dropFirst())); exit(0) }
    if wanted.first == "frames" { print(Reel.count(Array(wanted)[1])); exit(0) }
    save(Chaos.frame(0.8), W, H, "nz-a"); save(Chaos.frame(2.2), W, H, "nz-b"); save(Chaos.frame(3.2), W, H, "nz-c")
    save(Cog.frame(0.8), W, H, "cog-a"); save(Cog.frame(1.58), W, H, "cog-b"); save(Cog.frame(2.65), W, H, "cog-c")
    // 1. Точка
    shot("01a", unit: 300, Worlds.spark(mid, size: 12, reach: 150, glow: 0.5, 2))
    shot("01b", unit: 500, Worlds.spark(mid, size: 95, reach: 720, glow: 0.7, 3.2))
    shot("01c", Worlds.spark(mid, size: 300, reach: 1700, glow: 0.9, 4.6))
    // 2. Послание
    shot("02a", Worlds.spark(CGPoint(x: 1300, y: 500), size: 270, reach: 1500, glow: 0.8, 5.4))
    shot("02b", Worlds.spark(CGPoint(x: 1530, y: 470), size: 190, reach: 1100, glow: 0.7, 6.8))
    shot("02c", rush: 0.5, blur: 10, Worlds.spark(CGPoint(x: 1000, y: 540), size: 1000, reach: 2600, glow: 0.8, 8))
    // 3. Шестерни
    shot("03a", rush: 0.25, blur: 16, scene(.gears, 2, 1150, 520, 3000))
    shot("03b", scene(.gears, 3, 1330, 560, 1500))
    shot("03c", scene(.gears, 4.4, 1660, 560, 2300, yaw: 0.35, tilt: 0.2))
    // 4. Стена и дверь
    shot("04a", World(wall(0, light: 0.2), halo: 0.35))
    var open = scene(.door, 5.6, 960, 540, 1050); open.slabs = wall(3.6, light: 0.8) + open.slabs
    shot("04b", open)
    shot("04c", rush: 0.4, blur: 5, scene(.door, 2.24, 900, 540, 3500))
    // Надпись на кирпичах: целая стена, потом она же разлетается, и видна дверь
    stack("mural-a", [glass(World([], halo: 0, rays: Rays(from: mid, length: 1500, count: 16, tints: [.yellow, .magenta], t: 4, strength: 0.9))), ink { c in Mural.draw(c, gap: 0, light: 0.2) }])
    stack("mural-b", [ink { c in Mural.draw(c, gap: 3.6, light: 0.8) }, glass(scene(.door, 5.6, 960, 540, 1050), 900),
                      ink { c in word(c, "Draw a", 426, 533, 148, glow: false); word(c, "on it.", 1411, 533, 148, glow: false) }])
    // 5. Молния
    shot("05a", rush: 0.15, blur: 6, scene(.bolt, 2, 960, 560, 2500))
    shot("05b", scene(.bolt, 3.1, 960, 540, 1750))
    shot("05c", scene(.bolt, 4.4, 1390, 540, 1150))
    // 6. Все экраны
    let cx = (14 + 0.5) * W / 28, cy = (10 + 0.5) * H / 20
    everything("06a", zoom: 11, x: cx, y: cy)
    everything("06b", zoom: 3.4, x: cx, y: cy)
    everything("06c", zoom: 1, x: 960, y: 540)
    // 7. Иконка и первое открытие
    everything("07a", zoom: 1, x: 960, y: 540, gather: 0.42, blur: 1.5)
    let clover = quote("The clover")
    phone("07b-screen", clover, position: 0.2, age: 0.1, time: 6.4)
    phone("07c-screen", clover, age: 0.75, time: 6)
    // 8. Касание
    let soft = quote("The world is softer")
    phone("08a-screen", soft, time: 6); phone("08b-screen", soft, near: 0.55, time: 6.6); phone("08c-screen", soft, near: 1, yaw: 0.5, time: 7.4)
    print("касание:", soft.scene)
    var big = Worlds.make(soft.scene, CGSize(width: 1500, height: 1500 * 248 / 208), 7.4 * Page.speed)
    let hand = CGPoint(x: 1300, y: 540)
    big.place(dx: hand.x - 750, dy: hand.y - 1500 * 248 / 208 * 0.29, anchor: hand, zoom: 1); big.turn(yaw: 0.6, tilt: -0.15, centre: hand, reach: 750)
    shot("08c", big)
    // 9. Колёсико
    let spin = [quote("If you want to spin"), quote("A quiet revolt")]
    print("колёсико:", spin.map(\.scene))
    watch("09a-screen", spin, position: 0); watch("09b-screen", spin, position: 0.3, time: 6.8); watch("09c-screen", spin, position: 1, age: 0.9, time: 7.6)
    // 10. Секции
    shot("10a", thing("heart", 1400, 540, 330, ry: 0.5, rays: [.red, .magenta]))
    shot("10b", thing("coin", 1400, 540, 330, ry: -0.55, rays: [.yellow, .orange]))
    shot("10c", scene(.butterfly, 5.2, 1400, 560, 1050))
    // 11. Ночь
    shot("11a", scene(.moon, 3, 480, 560, 1000)); shot("11b", scene(.moon, 4.5, 960, 470, 1150)); shot("11c", rush: 0.12, blur: 14, fade: 0.55, scene(.moon, 6, 1500, 360, 1400))
    // 12. Финал
    shot("12a", rush: 0.25, blur: 8, Worlds.spark(mid, size: 560, reach: 2200, glow: 0.8, 3.4))
    shot("12b", Worlds.spark(CGPoint(x: 960, y: 370), size: 170, reach: 1400, glow: 0.75, 4.8))
    shot("12c", unit: 300, Worlds.spark(mid, size: 12, reach: 150, glow: 0.5, 2))

    // Варианты 2, 3 и 4
    frame(WatchFrame(), "watch-frame", scale: 2.5)
    shot("ring1-back", unit: 500, ring(false, 0.1)); shot("ring1-front", unit: 500, ring(true, 0.1))
    shot("ring2-back", unit: 500, ring(false, 0.75)); shot("ring2-front", unit: 500, ring(true, 0.75))
    shot("burst1", rush: 0.10, unit: 500, burst(0.42)); shot("burst2", rush: 0.12, unit: 500, burst(1))
    backdrop("backdrop1", shift: 0); backdrop("backdrop2", shift: -0.45)
    shot("tunnel1", scene(.tunnel, 6, 960, 540, 2500)); shot("tunnel2", rush: 0.35, blur: 2, scene(.tunnel, 7.4, 960, 540, 5200))
    for (i, k) in [SceneKind.fire, .butterfly, .planet, .eye, .diamond, .wings, .jellyfish, .lotus, .galaxy, .rocket, .smile, .crown, .moon, .heart, .cat, .gears].enumerated() { cell(k, 4 + Double(i) * 0.6) }
    for (n, start) in ["Sleep well", "Smile at", "Miracles", "Be the error", "First it", "A dream", "Love is the politest", "Freedom begins"].enumerated() {
        phone("p\(n + 1)-screen", quote(start), time: 5 + Double(n) * 0.7); watch("w\(n + 1)-screen", [quote(start)], position: 0, time: 5 + Double(n) * 0.7)
    }
    // Экраны без фигуры: она уже вылетела в кадр
    @MainActor func bare(_ name: String, _ q: Quote, _ w: Double, _ h: Double, phone: Bool, near: Double = 0, scale: Double) {
        save(Canvas { c, size in Page(q, size, phone: phone).drawText(c, 0, near: near, age: 10, time: 6) }, w, h, name, scale: scale, clear: false)
    }
    bare("x1-phone", quote("Sleep well"), 402, 874, phone: true, scale: 2.5)
    bare("x2-phone", quote("First it"), 402, 874, phone: true, scale: 2.5)
    bare("x3-phone", soft, 402, 874, phone: true, near: 1, scale: 2.5)
    bare("x4-watch", quote("Sleep well"), 208, 248, phone: false, scale: 5)
    var coin = thing("coin", 400, 400, 235, ry: -0.55, rays: [.yellow, .orange])
    for i in coin.slabs.indices { coin.slabs[i].fine = 14; coin.slabs[i].shades = 24 }
    save(Canvas { [coin] c, _ in drawWorld(c, middle: coin, samples: [coin], unit: 800) }, 800, 800, "x5-coin")

    // Вариант 5: дневное стекло для светлого фона. d- обычные, v- фиолетовый силуэт, m- краска ещё сходит.
    // n-, nv-, nm- то же самое для чёрного фона: с ореолом и запасом по краям.
    @MainActor func day(_ name: String, _ source: World, night: Bool = false) {
        var w = source; w.rays = nil; w.halo = night ? 0.5 : 0
        let e = w.extent, c = CGPoint(x: 400, y: 400)
        w.place(dx: 400 - e.midX, dy: 400 - e.midY, anchor: c, zoom: 1); w.place(dx: 0, dy: 0, anchor: c, zoom: (night ? 600 : 730) / max(e.width, e.height))
        for i in w.slabs.indices { w.slabs[i].fine = 14; w.slabs[i].shades = 24 }
        var paint = w; for i in paint.slabs.indices { paint.slabs[i].tint = .violet }
        let glass = w, violet = paint
        let real = Canvas { c, _ in drawWorld(c, middle: glass, samples: [glass], unit: 500) }, flat = Canvas { c, _ in drawWorld(c, middle: violet, samples: [violet], unit: 500) }
        let mark = night ? "n" : "", fine = night ? 1.75 : 1
        save(real, 800, 800, (night ? "n-" : "d-") + name, scale: fine); save(flat, 800, 800, mark + "v-" + name, scale: fine)
        func veil(_ a: Double, _ b: Double) -> LinearGradient { LinearGradient(stops: [.init(color: .white.opacity(a), location: 0.35), .init(color: .white.opacity(b), location: 0.7)], startPoint: .topLeading, endPoint: .bottomTrailing) }
        save(ZStack { real.mask(veil(0, 1)); flat.mask(veil(1, 0)) }, 800, 800, mark + "m-" + name, scale: fine)
    }
    for (i, k) in [SceneKind.butterfly, .planet, .moon, .rocket, .gears, .eye, .cat, .lotus, .jellyfish, .diamond, .heart, .wings].enumerated() { for night in [false, true] { day(k.rawValue, scene(k, 5.2 + Double(i) * 0.6, 400, 400, 800), night: night) } }
    for (i, n) in ["coin", "key", "guitar", "umbrella", "camera", "robot", "whale", "sunflower", "trophy", "shield", "mask", "cherry", "balloon", "compass"].enumerated() { for night in [false, true] { day(n, thing(n, 400, 400, 235, rx: 0.15, ry: 0.35 - Double(i % 3) * 0.4, rays: [.violet]), night: night) } }
    // Макро стекла вместо съёмок
    shot("macro1", blur: 30, scene(.moon, 4.5, 700, 700, 4200)); shot("macro2", blur: 34, scene(.lotus, 5, 960, 300, 3600))
    shot("macro3", blur: 30, scene(.diamond, 6, 1200, 500, 4200)); shot("macro4", blur: 34, scene(.jellyfish, 5, 800, 500, 3800))
    // Финал: искра вместо точки над i в слове Lucid
    shot("final-spark", unit: 700, Worlds.spark(CGPoint(x: 1324, y: 386), size: 127, reach: 1500, glow: 0.8, 4.8))
    // Начало: кнопка Begin вылетает из глубины, её нажимают. Потом текст и искра вместе уходят в середину
    smear("begin-a", rush: 0.35, zoom: 0.8) { button(turn: 0.42) }
    smear("begin-b", rush: 0) { button(hold: 0.6) }
    smear("begin-c", rush: 0) { button(hold: 0.4, tap: 0.3) }
    smear("away-a", rush: 0.18, zoom: 0.46) { ZStack {
        phrase(["Someone", "left you"], 300)
        Canvas { c, _ in let w = Worlds.spark(mid, size: 300, reach: 1700, glow: 0.9, 4.9); drawWorld(c, middle: w, samples: [w], unit: 900) }
    }.frame(width: W, height: H) }
    smear("away-c", rush: 0.2, zoom: 0.3) { phrase(["a message."], 264).frame(width: W, height: H) }
    // Кнопка боком и близко, потом лицом к курсору
    smear("turn-a", rush: 0.06) { Canvas { c, _ in drawPlate(c, "Begin", at: CGPoint(x: 850, y: 550), size: 1230, rx: 0.42, ry: -1.02, rz: -0.14) }.frame(width: W, height: H) }
    smear("turn-b", rush: 0) { button(hold: 0.6, scale: 3.9) }
    smear("turn-c", rush: 0) { button(hold: 0.4, tap: 0.22, scale: 3.9) }
    let arrow: Shape2D.Contours = [[(-0.55, -0.95), (-0.55, 0.62), (-0.19, 0.29), (0.05, 0.86), (0.32, 0.75), (0.08, 0.19), (0.57, 0.17)].map { CGPoint(x: $0.0, y: $0.1) }]
    let pointer = World([Slab(shape: arrow, tint: .pearl, at: CGPoint(x: 400, y: 400), size: 300, rx: 0.12, ry: 0.32, depth: 0.2, light: 0.3, fine: 14, shades: 24)], halo: 0.4)
    save(Canvas { c, _ in drawWorld(c, middle: pointer, samples: [pointer], unit: 500) }, 800, 800, "cursor")
    // Цитаты: строка кольцом вокруг планеты, одна улыбка среди грустных масок, ракета в вихре предметов
    let far = [(150.0, 170.0, 74.0, 1), (1790, 200, 104, 3), (1700, 930, 66, 5), (70, 1010, 84, 6), (520, 70, 34, 2), (1330, 1010, 40, 4)].flatMap { put("planet", $0.0, $0.1, $0.2, turn: $0.3, rx: 0.2, ry: 0.4, rz: -0.2, z: -5) }
    layers("quote-a", [(World(stars(90, seed: 3), halo: 0.5), 400, 0), (World(far, halo: 0.5), 400, 0), (scene(.planet, 5.2, 960, 560, 1000), 900, 0)]) { c in
        drawArc(c, "IF YOU WANT TO SPIN,", CGPoint(x: 960, y: 560), rx: 800, ry: 400, tilt: -0.1, from: 197, to: 343)
        drawArc(c, "YOU NEED AN AXIS OF YOUR OWN.", CGPoint(x: 960, y: 560), rx: 840, ry: 420, tilt: -0.1, from: 168, to: 12)
    }
    var crowd: [Slab] = []
    for r in 0..<5 { for q in 0..<9 {
        let x = 960 + (Double(q) - 4) * 236, y = 540 + Double(r - 2) * 262, d = hypot(x - 960, (y - 540)), k = Double(r * 9 + q)
        guard d > 60 else { continue }
        let push = exp(-d / 330), a = atan2(y - 540, x - 960)
        crowd += put("sadmask", x + cos(a) * push * 230, y + sin(a) * push * 170, 98, rx: 0.1 + 0.9 * push * sin(a), ry: 0.12 * sin(k) - 1.2 * push * cos(a), rz: 1.3 * push * sin(k * 2.2), z: -1, alpha: 0.5, paint: (r + q) % 3 == 0 ? .blue : .violet)
    } }
    layers("quote-b", [(World(crowd, halo: 0.12, rays: Rays(from: mid, length: 900, count: 12, tints: [.yellow, .orange], t: 5.3, strength: 0.5)), 300, 0)])
    let dream = swarm(74) { i in
        let a = Double(i) * 2.39996, r = pow((Double(i) + 1.5) / 74, 0.55)
        return (960 + 1230 * r * cos(a), 540 + 760 * r * sin(a), 10 + 105 * r * r, r)
    }
    shot("quote-c", rush: 0.07, unit: 500, World(dream.slabs + stars(50, seed: 8), halo: 0.5, rays: Rays(from: mid, length: 1500, count: 14, tints: [.violet, .magenta], t: 5, strength: 0.5)))
    // Ночь: небо, луна и море облаков во всех трёх кадрах
    func sky(_ seed: Double) -> World { World(stars(150, seed: seed), halo: 0.6) }
    func moon(_ x: Double, _ y: Double, _ size: Double) -> World { World(put("crescent", x, y, size, rx: 0.1, ry: 0.35, rz: -0.2), halo: 0.6, rays: Rays(from: CGPoint(x: x, y: y), length: size * 3.4, count: 14, tints: [.yellow, .violet], t: 5, strength: 0.35)) }
    func sea(_ d: Double, _ row: Int, _ more: [Slab] = []) -> (world: World, unit: Double, blur: Double) { (World(more + clouds(d, row: row), halo: 0.35), 500, row == 2 ? 7 : 0) }
    let bells = [(250.0, 800.0, 80.0, 1.2), (640, 850, 104, -1.1), (1010, 795, 70, 1.0), (1330, 860, 112, 1.25), (1680, 800, 84, -1.15)].flatMap { put("bell", $0.0, $0.1, $0.2, turn: Int($0.0) % 5, ry: 0.3, rz: $0.3, z: 0.5) }
    layers("night-a", [(sky(1), 300, 0), (moon(420, 400, 330), 900, 0), sea(0, 0), sea(0, 1, bells), sea(0, 2)])
    layers("night-b", [(sky(2), 300, 0), (moon(960, 380, 370), 900, 0), (World(put("cat", 1010, 470, 120, ry: 0.2, rz: 0.12) + put("owl", 1560, 640, 130, ry: -0.3, rz: -0.1) + put("whale", 340, 560, 190, ry: 0.4, rz: -0.12), halo: 0.5), 500, 0), sea(1, 0), sea(1, 1), sea(1, 2)])
    let table = ["cup", "flag", "egg", "teapot", "flag", "cherry", "cake", "flag", "strawberry", "glass", "flag", "apple", "cup"].enumerated().flatMap { i, n in
        put(n, 90 + Double(i) * 145, (n == "flag" ? 720 : 800) + 24 * sin(Double(i) * 1.9), n == "flag" ? 120 : 100, turn: i, ry: 0.35 * sin(Double(i)), rz: 0.16 * sin(Double(i) * 2.7), z: 0.5) }
    layers("night-c", [(sky(4), 300, 0), (moon(1560, 270, 250), 900, 0), sea(2, 0), sea(2, 1, table), sea(2, 2)])
    // Цитаты, где текст часть композиции
    func masks(_ list: [(Double, Double, Double, Double)]) -> World { World(list.enumerated().flatMap { i, m in put("sadmask", m.0, m.1, m.2, rx: 0.1, ry: 0.35 * sin(Double(i) * 2), rz: m.3, z: 1, paint: i % 3 == 1 ? .blue : .violet) }, halo: 0.3) }
    stack("woven-b", [glass(World(crowd, halo: 0.12, rays: Rays(from: mid, length: 900, count: 12, tints: [.yellow, .orange], t: 5.3, strength: 0.5)), 300),
                      ink { c in row(c, "SMILE AT THE SYSTEM.", y: 245, width: 1800, mess: 0); row(c, "IT THROWS IT OFF.", y: 835, width: 1640, mess: 1) },
                      glass(masks([(112, 408, 118, -0.2), (585, 118, 92, 0.25), (1392, 395, 104, 0.3), (1815, 128, 122, 0.2), (300, 720, 112, 0.35), (520, 1020, 100, -0.3), (1300, 975, 96, 0.4), (1700, 730, 126, -0.25)]), 400),
                      glass(thing("mask", 960, 540, 250, ry: 0.25, rays: [.yellow, .orange]), 700)])
    let hung: [(name: String, x: Double, y: Double, size: Double, rot: Double)] = [
        ("star", 110, 250, 70, 0.1), ("heart", 985, 455, 92, -0.1), ("key", 1785, 420, 96, 0.12), ("fish", 150, 720, 100, 0.08), ("diamond", 850, 700, 66, -0.05), ("bell", 1690, 690, 92, -0.12),
        ("butterfly", 190, 480, 62, 0.1), ("planet", 1090, 960, 88, 0.1), ("cup", 1830, 960, 82, 0.06), ("feather", 700, 130, 60, 0.3), ("cherry", 1620, 120, 60, 0), ("leaf", 330, 985, 72, 0.4), ("lamp", 1010, 170, 64, 0)]
    let words: [(text: String, x: Double, y: Double, size: Double, rot: Double)] = [("Everything", 560, 330, 160, -3), ("hangs", 1470, 290, 160, 3.5), ("by thin", 500, 590, 150, 2.5), ("threads.", 1300, 590, 150, -2.5), ("And yet", 660, 860, 160, -2), ("it holds.", 1440, 850, 160, 2)]
    func threads(_ c: GraphicsContext, _ ends: [(Double, Double, Double)], _ a: Double) {
        for (x, y, lean) in ends { var p = Path(); p.move(to: CGPoint(x: x - lean * y, y: -10)); p.addLine(to: CGPoint(x: x, y: y)); c.stroke(p, with: .linearGradient(Gradient(colors: [.white.opacity(0.3), Color(red: 0.79, green: 0.69, blue: 1).opacity(a)]), startPoint: .zero, endPoint: CGPoint(x: 0, y: y)), lineWidth: 3.2) }
    }
    let small = (0..<26).map { i in (dice(i, 5) * W, 90 + dice(i, 6) * 940, 16 + 20 * dice(i, 7)) }
    stack("woven-c", [ink { c in threads(c, small.map { ($0.0, $0.1 - $0.2, 0.01) }, 0.25) },
                      glass(World(small.enumerated().flatMap { i, p in put(swarm[(i * 5) % swarm.count], p.0, p.1, p.2, turn: i, ry: 0.5 * sin(Double(i)), alpha: 0.6) }, halo: 0.4), 300),
                      ink { c in
                          threads(c, hung.map { ($0.x, $0.y - $0.size * 0.8, 0.03 * sin($0.x)) }, 0.8)
                          threads(c, words.flatMap { w in [-1.0, 1].map { d in (w.x + d * w.size * Double(w.text.count) * 0.24, w.y - w.size * 0.34 + d * sin(w.rot * .pi / 180) * w.size * Double(w.text.count) * 0.24, 0.02 * d) } }, 1)
                          for w in words { word(c, w.text, w.x, w.y, w.size, rot: w.rot) }
                      },
                      glass(World(hung.enumerated().flatMap { i, h in put(h.name, h.x, h.y, h.size, turn: i, ry: 0.4 * sin(Double(i) * 1.7), rz: h.rot, z: 1) }, halo: 0.5), 500)])
    // Ночь: слова стоят в облаках, как город на горизонте
    @MainActor func shore(_ d: Double, _ r: Int, _ more: [Slab] = []) -> AnyView { glass(World(more + clouds(d, row: r), halo: 0.35), blur: r == 2 ? 7 : 0) }
    let asleep = [(70.0, 790.0, 84.0, 1.2), (742, 610, 66, -0.5), (1180, 872, 84, 1.0), (1850, 800, 92, -1.15)].flatMap { put("bell", $0.0, $0.1, $0.2, turn: Int($0.0) % 5, ry: 0.3, rz: $0.3, z: 0.5) }
    stack("woven-na", [glass(sky(1), 300), glass(moon(430, 330, 300), 900), ink { c in word(c, "No", 1010, 420, 300) }, shore(0, 0), ink { c in word(c, "notifications.", 955, 735, 220) }, shore(0, 1, asleep), shore(0, 2)])
    stack("woven-nb", [glass(sky(2), 300), glass(moon(960, 270, 260), 900), glass(World(put("cat", 1000, 330, 88, ry: 0.2, rz: 0.12), halo: 0.5)), ink { c in word(c, "No account.", 750, 600, 190) }, shore(1, 0),
                       ink { c in word(c, "No noise.", 1130, 815, 235) }, shore(1, 1, put("owl", 1610, 640, 100, ry: -0.3, rz: -0.08, z: -1) + put("whale", 250, 760, 180, ry: 0.4, rz: -0.12, z: 1.5)), shore(1, 2)])
    let feast = ["cup", "flag", "egg", "teapot", "flag", "cherry", "cake", "strawberry", "flag", "glass", "apple", "flag", "cup"].enumerated().flatMap { i, n in
        put(n, 90 + Double(i) * 145, (n == "flag" ? 830 : 890) + 22 * sin(Double(i) * 1.9), n == "flag" ? 120 : 92, turn: i, ry: 0.35 * sin(Double(i)), rz: 0.16 * sin(Double(i) * 2.7), z: 1.5) }
    stack("woven-nc", [glass(sky(4), 300), glass(moon(1500, 250, 240), 900), ink { c in word(c, "Sleep well.", 660, 235, 205) }, shore(2, 0), ink { c in word(c, "The revolution starts", 960, 520, 138); word(c, "after breakfast.", 960, 710, 170) }, shore(2, 1, feast), shore(2, 2)])
    // Секции: слово во весь кадр, вместо O предмет раздела. Сзади едут названия остальных разделов
    let names = ["HEARTBREAK", "COURAGE", "NIETZSCHE", "FAITH", "CREATIVITY", "IRONY", "SUCCESS", "STOICS", "FRIENDSHIP", "MEANING", "MOTIVATION", "PEACE OF MIND"]
    @MainActor func section(_ name: String, _ head: String, _ tail: String, _ hero: String, _ size: Double, _ tints: [Tint], _ kin: [String], shift: Int, fall: Double, turn: Int = 0, scale: Double = 1) {
        let font = Font.system(size: size, weight: .black).width(.expanded)
        func bit(_ seed: Double, _ n: Int, _ low: Double, _ high: Double, alpha: Double, clear: Bool) -> World {
            World((0..<n).flatMap { i -> [Slab] in
                let x = (Double(i) + 0.15 + 0.7 * dice(i, seed)) / Double(n) * W, y = dice(i, seed + 1) * H
                if clear, abs(y - 540) < size * 0.33 { return [] }
                let k = Double(i) + seed
                return put(kin[i % kin.count], x, y, low + (high - low) * dice(i, seed + 2), turn: kin.count > 1 ? i : turn, rx: 0.5 * sin(k * 1.3), ry: 0.9 * sin(k * 2.1), rz: fall * sin(k * 1.7), alpha: alpha)
            }, halo: 0.4)
        }
        stack(name, [
            ink { c in for r in 0..<6 {
                let line = (0..<8).map { names[(r * 5 + $0 + shift) % names.count] }.joined(separator: "   ")
                let t = c.resolve(Text(line).font(.system(size: 150, weight: .black).width(.expanded)).foregroundStyle(Color(red: 0.56, green: 0.33, blue: 1).opacity(0.2)))
                c.draw(t, at: CGPoint(x: (r % 2 == 0 ? -1.0 : 1) * Double(shift) * 130 - Double(r) * 210, y: 90 + Double(r) * 180), anchor: .leading)
            } },
            glass(World([], halo: 0, rays: Rays(from: mid, length: 1300, count: 14, tints: tints, t: 5 + Double(shift), strength: 0.5))),
            glass(bit(11 + Double(shift), 34, 26, 62, alpha: 0.75, clear: false), 300),
            ink { c in
                let a = c.resolve(Text(head).font(font).foregroundStyle(.white)), b = c.resolve(Text(tail).font(font).foregroundStyle(.white)), big = CGSize(width: 9999, height: 9999)
                let wa = a.measure(in: big).width, wb = b.measure(in: big).width, o = size * 0.86, x = 960 - (wa + o + wb) / 2
                c.draw(a, at: CGPoint(x: x, y: 540), anchor: .leading); c.draw(b, at: CGPoint(x: x + wa + o, y: 540), anchor: .leading)
                var w = World(put(hero, x + wa + o / 2, 540, size * 0.44 * scale, turn: turn, rx: 0.1, ry: 0.42, rz: -0.06), halo: 0.6); for j in w.slabs.indices { w.slabs[j].fine = 14; w.slabs[j].shades = 24 }
                drawWorld(c, middle: w, samples: [w], unit: 700)
            },
            glass(bit(23 + Double(shift), 15, 60, 120, alpha: 1, clear: true), 500),
            glass(World([(90.0, 960.0, 260.0), (1800, 130, 230), (1500, 1040, 200)].enumerated().flatMap { i, v in put(kin[(i + 1) % kin.count], v.0, v.1, v.2, turn: kin.count > 1 ? i + 2 : turn, rx: 0.3, ry: 0.7 - Double(i) * 0.5, rz: 0.4 - Double(i) * 0.4) }, halo: 0.4), 700, blur: 13)])
    }
    section("section-a", "L", "VE", "heart", 560, [.red, .magenta], ["heart"], shift: 0, fall: 0.5, scale: 1.08)
    section("section-b", "M", "NEY", "coin", 386, [.yellow, .orange], ["coin", "coin", "diamond", "coin", "crown"], shift: 1, fall: 1.4)
    section("section-c", "FREED", "M", "butterfly", 292, [.magenta, .cyan], ["butterfly", "dove", "balloon", "butterfly", "kite", "feather"], shift: 2, fall: 0.5, scale: 1.25)

    // Ночь: дом засыпает. Сначала окна близко, в них живут фигуры и буквы
    func arch(_ w: Double, _ h: Double) -> [CGPoint] { (0...24).map { i in let a = .pi + .pi * Double(i) / 24; return CGPoint(x: w * cos(a), y: -h + w + w * sin(a)) } + [CGPoint(x: w, y: h), CGPoint(x: -w, y: h)] }
    let tenants = [["owl", "*N", "*O", "", "lamp", "cactus", "teapot"], ["cat", "*P", "*I", "*N", "*G", "*S", "robot"], ["candle", "", "guitar", "fish", "", "ghost", "tulip"]]
    var walls: [Slab] = [], guests: [Slab] = [], letters: [(String, Double, Double)] = []
    for (r, line) in tenants.enumerated() { for (q, who) in line.enumerated() {
        let x = 960 + (Double(q) - 3) * 282, y = 540 + Double(r - 1) * 372, on = !who.isEmpty, k = Double(r * 7 + q)
        walls.append(Slab(shape: [arch(0.92, 1.32)], tint: on ? [.orange, .yellow, .orange][(r + q) % 3] : .blue, at: CGPoint(x: x, y: y), size: 112, depth: 0.02, light: k * 0.4, alpha: on ? 0.5 : 0.22, z: -2))
        walls.append(Slab(shape: [arch(1.06, 1.46), arch(0.92, 1.32)], tint: .violet, at: CGPoint(x: x, y: y), size: 112, rx: 0.06, ry: (x - 960) / 960 * -0.12, depth: 0.3, light: k * 0.3, z: -1))
        walls.append(Slab(shape: [Shape2D.rect(1.2, 0.09)], tint: .pearl, at: CGPoint(x: x, y: y + 160), size: 112, rx: 0.3, depth: 0.4, light: k * 0.2, z: 1))
        if who.hasPrefix("*") { letters.append((String(who.dropFirst()), x, y + 22)) } else if on { guests += put(who, x, y + 42, 84, turn: r + q, ry: 0.35 * sin(k * 1.7), rz: 0.1 * sin(k * 2.3), z: 2) }
    } }
    stack("house-a", [glass(World(walls, halo: 0.5), 400), ink { c in for l in letters { word(c, l.0, l.1, l.2, 212, weight: .black, glow: false) } }, glass(World(guests, halo: 0.4), 400)])
    // Потом далеко: горящие окна складываются в слова
    let dots: [Character: [String]] = ["N": ["10001", "11001", "10101", "10101", "10011", "10001", "10001"], "O": ["01110", "10001", "10001", "10001", "10001", "10001", "01110"], "I": ["11111", "00100", "00100", "00100", "00100", "00100", "11111"],
        "S": ["01111", "10000", "10000", "01110", "00001", "00001", "11110"], "E": ["11111", "10000", "10000", "11110", "10000", "10000", "11111"], "L": ["10000", "10000", "10000", "10000", "10000", "10000", "11111"], "P": ["11110", "10001", "10001", "11110", "10000", "10000", "10000"], "W": ["10001", "10001", "10001", "10101", "10101", "11011", "10001"]]
    func facade(_ lines: [String], _ on: [Tint], dark: Double, last: Bool, yaw: Double) -> World {
        let cols = 35, rows = 19; var lamps = Set<Int>()
        for (n, line) in lines.enumerated() { let left = (cols - line.count * 6 + 1) / 2; for (i, ch) in line.enumerated() { for (y, bits) in dots[ch]!.enumerated() { for (x, b) in bits.enumerated() where b == "1" { lamps.insert((y + 1 + n * 10) * cols + left + i * 6 + x) } } } }
        var w = World([], halo: 0.6)
        for r in 0..<rows { for q in 0..<cols {
            let id = r * cols + q, lit = lamps.contains(id), one = last && r == 9 && q == 17
            w.slabs.append(Slab(shape: [Shape2D.rect(0.72, 0.92)], tint: one ? .yellow : lit ? on[id * 7 % on.count] : (id % 3 == 0 ? .blue : .violet), at: CGPoint(x: 960 + Double(q - 17) * 56, y: 540 + Double(r - 9) * 59), size: 27, depth: 0.35, light: Double(id) * 0.21, alpha: one || lit ? 1 : dark, z: one || lit ? 1 : 0))
        } }
        w.turn(yaw: yaw, tilt: 0.06, centre: mid, reach: 960)
        return w
    }
    stack("house-b", [glass(facade(["NO", "NOISE"], [.yellow, .orange, .yellow], dark: 0.3, last: false, yaw: 0.3), 420)])
    stack("house-c", [glass(facade(["SLEEP", "WELL"], [.violet, .pearl, .blue], dark: 0.12, last: true, yaw: -0.22), 420)])
    // Три направления для ночи. 1: луна поверх огромных слов, как искра в начале ролика
    stack("dir-1", [glass(sky(6), 300), glass(World([], halo: 0, rays: Rays(from: mid, length: 1700, count: 14, tints: [.yellow, .violet], t: 5, strength: 0.6))),
                    ink { c in word(c, "Sleep", 960, 330, 440, glow: false); word(c, "well.", 960, 770, 440, glow: false) },
                    glass(World(put("crescent", 1000, 540, 400, rx: 0.1, ry: 0.42, rz: -0.25), halo: 0.6), 900)])
    // 2: весь ролик закручивается в центр: предметы и слова одной спиралью
    let whirl = World((0..<105).flatMap { i -> [Slab] in
        let arm = Double(i % 3), k = Double(i / 3) / 35, r = 1220 * pow(1 - k, 1.5) + 34, a = arm * 2 * .pi / 3 + 7.2 * k + 0.55
        return put(swarm[i % swarm.count], 960 + r * cos(a) + 0.07 * r * sin(Double(i) * 2.3), 540 + 0.62 * r * sin(a) + 0.05 * r * cos(Double(i) * 1.9), 8 + r * 0.092, turn: i, rx: 0.4 * sin(Double(i)), ry: 0.8 * sin(Double(i) * 1.7), rz: a, z: r / 1000, alpha: 0.45 + 0.55 * min(r / 500, 1))
    }, halo: 0.4)
    func coil(_ c: GraphicsContext, _ line: String, start: Double) {
        let font = Font.system(size: 200, weight: .black).width(.expanded); var a = start, r = 880.0
        for ch in line {
            let t = c.resolve(Text(String(ch)).font(font).foregroundStyle(.white)), size = r * 0.21, w = t.measure(in: CGSize(width: 9999, height: 9999)).width * size / 200
            func pace() -> Double { r * (sin(a) * sin(a) + 0.3844 * cos(a) * cos(a)).squareRoot() }
            a += w / 2 / pace()
            var g = c; g.translateBy(x: 960 + r * cos(a), y: 540 + 0.62 * r * sin(a)); g.rotate(by: .radians(atan2(0.62 * cos(a), -sin(a)))); g.scaleBy(x: size / 200, y: size / 200); g.draw(t, at: .zero)
            let turn = w / 2 / pace(); a += turn; r *= exp(-0.21 * turn)
        }
    }
    stack("dir-2", [glass(World(stars(70, seed: 9), halo: 0.5), 300), glass(whirl, 400), ink { c in coil(c, "NO PINGS. NO NOISE. SLEEP WELL.", start: 3.0) }, glass(Worlds.spark(mid, size: 46, reach: 520, glow: 0.7, 3), 400)])
    // 3: продолжение секций: слова во весь кадр, обе буквы O это луны
    let round = Shape2D.arc(0, 0, 1, 0, 2 * .pi, 60)
    var moons: [Slab] = [Slab(shape: [round], tint: .yellow, at: CGPoint(x: 750, y: 330), size: 190, rx: 0.1, ry: 0.3, depth: 0.3, light: 0.3)]
    let craters: [(Double, Double, Double)] = [(-0.35, -0.3, 0.24), (0.38, 0.05, 0.3), (-0.2, 0.45, 0.17), (0.3, -0.52, 0.12)]
    for (x, y, r) in craters { moons.append(Slab(shape: [round], tint: .orange, at: CGPoint(x: 772 + x * 190, y: 330 + y * 190), size: 190 * r, rx: 0.1, ry: 0.3, depth: 0.3, light: 0.8, z: 1)) }
    moons += put("crescent", 1190, 330, 185, ry: 0.35, rz: -0.2)
    let kin = ["star", "owl", "crescent", "pillow", "lamp", "star", "candle", "bed", "cat", "star"]
    var float: [Slab] = []
    for i in 0..<26 {
        let k = Double(i), x = (k + 0.5) / 26 * W, y = i % 2 == 0 ? 60 + 70 * dice(i, 2) : 960 + 80 * dice(i, 3)
        float += put(kin[i % kin.count], x, y, 40 + 46 * dice(i, 4), turn: i, ry: 0.6 * sin(k * 1.7), rz: 0.4 * sin(k * 2.2))
    }
    let close: [Slab] = put("star", 40, 560, 150, ry: 0.5, rz: 0.3) + put("pillow", 1880, 1040, 180, turn: 2, ry: -0.5, rz: -0.3)
    stack("dir-3", [glass(sky(3), 300), glass(World([], halo: 0, rays: Rays(from: CGPoint(x: 960, y: 330), length: 1500, count: 14, tints: [.yellow, .violet], t: 6, strength: 0.5))),
                    ink { c in word(c, "G", 330, 330, 440, weight: .black, glow: false); word(c, "D", 1590, 330, 440, weight: .black, glow: false); word(c, "NIGHT", 960, 740, 440, weight: .black, glow: false) },
                    glass(World(moons, halo: 0.6), 700), glass(World(float, halo: 0.45), 400),
                    glass(World(close, halo: 0.4), 600, blur: 12)])
    // Выбор разделов: сколько их, потом все сразу, и курсор отмечает нужные
    let topics: [[(name: String, icon: String)]] = [
        [("Love", "heart"), ("Heartbreak", "sadmask"), ("Irony", "mask")], [("Friendship", "link"), ("Positivity", "sunflower")],
        [("Peace of mind", "lotus"), ("Nietzsche", "bolt")], [("Self-worth", "diamond"), ("Affirmations", "speech")],
        [("Money", "coin"), ("Faith", "candle"), ("Before sleep", "crescent")], [("Creativity", "palette"), ("Motivation", "rocket")],
        [("Courage", "shield"), ("Freedom", "butterfly"), ("Stoics", "temple")], [("Success", "trophy"), ("Meaning", "compass"), ("Unfiltered", "flame")]]
    let icons = topics.flatMap { $0.map(\.icon) }
    func mouse(_ x: Double, _ y: Double, _ size: Double) -> World {
        World([Slab(shape: arrow, tint: .pearl, at: CGPoint(x: x + 0.52 * size, y: y + 0.95 * size), size: size, rx: 0.12, ry: 0.32, depth: 0.2, light: 0.3)], halo: 0.5)
    }
    func orbit(_ front: Bool) -> World {
        var out: [Slab] = []
        for (i, icon) in icons.enumerated() {
            let a = (Double(i) + 0.5) / 20 * 2 * .pi, d = sin(a), k = Double(i)
            guard (d > 0) == front else { continue }
            out += put(icon, 960 + 850 * cos(a), 555 + 430 * d - 40 * cos(a), 88 + 26 * d, rx: 0.1, ry: 0.5 * sin(k * 1.7), rz: 0.15 * sin(k * 2.3), z: d)
        }
        return World(out, halo: 0.5)
    }
    stack("pick-a", [glass(sky(7), 300), glass(World([], halo: 0, rays: Rays(from: mid, length: 1500, count: 14, tints: [.violet, .magenta], t: 5, strength: 0.6))), glass(orbit(false), 500),
                     ink { c in word(c, "20", 960, 375, 560, weight: .black, glow: false); word(c, "sections", 960, 710, 225, weight: .black, glow: false) }, glass(orbit(true), 500)])
    @MainActor func menu(_ name: String, lit: Set<String>, rest: Double, over: String) {
        let probe = 100.0
        func wide(_ c: GraphicsContext, _ t: String) -> Double { c.resolve(Text(t).font(.system(size: probe, weight: .bold).width(.expanded))).measure(in: CGSize(width: 9999, height: 999)).width / probe }
        save(Canvas { c, _ in
            let sizes = topics.map { line -> Double in 1840 / (line.reduce(0.0) { $0 + wide(c, $1.name) + 1.24 } + 0.36 * Double(line.count - 1)) }
            var y = (H - sizes.reduce(0, +) * 1.2) / 2, dim: [Slab] = [], hot: [Slab] = [], spot = CGPoint.zero
            for (line, size) in zip(topics, sizes) {
                var x = 40.0; y += size * 0.6
                for t in line {
                    let on = lit.contains(t.name), w = wide(c, t.name) * size, k = x + y
                    let s = put(t.icon, x + size * 0.5, y, size * (on ? 0.58 : 0.44), ry: 0.4 * sin(k), rz: 0.12 * sin(k * 1.3), alpha: on ? 1 : rest + 0.15)
                    if on { hot += s } else { dim += s }
                    let ink = on ? Color.white : Color(red: 0.72, green: 0.62, blue: 1).opacity(rest)
                    c.draw(Text(t.name).font(.system(size: size, weight: .bold).width(.expanded)).foregroundStyle(ink), at: CGPoint(x: x + size * 1.24, y: y), anchor: .leading)
                    if t.name == over { spot = CGPoint(x: x + size * 1.24 + w * 0.72, y: y + size * 0.12) }
                    x += size * 1.6 + w
                }
                y += size * 0.6
            }
            for (list, halo) in [(dim, 0.15), (hot, 0.9)] { var w = World(list, halo: halo); for j in w.slabs.indices { w.slabs[j].fine = 14; w.slabs[j].shades = 24 }; drawWorld(c, middle: w, samples: [w], unit: 420) }
            var m = mouse(spot.x, spot.y, 92); m.slabs[0].fine = 14; m.slabs[0].shades = 24; drawWorld(c, middle: m, samples: [m], unit: 300)
        }, W, H, name)
    }
    menu("pick-b", lit: ["Love"], rest: 0.6, over: "Love")
    menu("pick-c", lit: ["Love", "Money", "Freedom"], rest: 0.32, over: "Freedom")
    // Числа из фигур и цитат. Чужих авторов в стене текста нет, только собственные фразы приложения
    let kit = Chaos.kit, own = english.filter { $0.author == nil && (18...52).contains($0.text.count) }.map(\.text)
    func pickOne(_ i: Int) -> String { kit[(i * 89 + 7) % kit.count] }
    /// Точки внутри букв, ровно `count` штук: шаг сетки подбирается сам.
    @MainActor func inside(_ text: String, _ size: Double, _ y: Double, count: Int) -> [CGPoint] {
        let r = ImageRenderer(content: ZStack { Color.black; Canvas { c, _ in word(c, text, 960, y, size, weight: .black, glow: false) } }.frame(width: W, height: H))
        var p = [UInt8](repeating: 0, count: Int(W * H))
        CGContext(data: &p, width: Int(W), height: Int(H), bitsPerComponent: 8, bytesPerRow: Int(W), space: CGColorSpaceCreateDeviceGray(), bitmapInfo: 0)!.draw(r.cgImage!, in: CGRect(x: 0, y: 0, width: W, height: H))
        func grid(_ step: Double) -> [CGPoint] {
            var out: [CGPoint] = [], row = 0, y = 4.0
            while y < H { var x = row % 2 == 0 ? 4.0 : 4 + step / 2; while x < W { if p[Int(y) * Int(W) + Int(x)] > 128 { out.append(CGPoint(x: x, y: y)) }; x += step }; y += step * 0.866; row += 1 }
            return out
        }
        var step = 60.0; while grid(step).count < count { step -= 0.25 }
        return Array(grid(step).prefix(count))
    }
    func edge(_ n: Int, _ seed: Double, _ low: Double, _ high: Double, from: Double = 0.78) -> [Slab] {
        (0..<n).flatMap { i -> [Slab] in
            let a = Double(i) * 2.39996 + seed, r = from + 0.35 * dice(i, seed), k = Double(i) + seed
            return put(pickOne(i * 3 + Int(seed)), 960 + 960 * r * cos(a), 540 + 560 * r * sin(a), low + (high - low) * dice(i, seed + 1), turn: i, rx: 0.4 * sin(k), ry: 0.7 * sin(k * 1.7), rz: 0.5 * sin(k * 2.3))
        }
    }
    if wanted.isEmpty || wanted.contains(where: { "crowd-a".hasPrefix($0) }) {
        var crowd: [Slab] = []
        for r in 0..<7 { for q in 0..<11 {
            let x = (Double(q) + (r % 2 == 0 ? 0 : 0.5)) * 190 - 10, y = Double(r) * 178 + 6, i = r * 11 + q, k = Double(i), d = hypot((x - 960) / 1.25, y - 540)
            guard d > 270 else { continue }
            crowd += put(pickOne(i), x, y, 78 + 34 * min(d / 800, 1), turn: i, rx: 0.3 * sin(k), ry: 0.5 * sin(k * 1.7), rz: 0.35 * sin(k * 2.3))
        } }
        stack("crowd-a", [glass(World(crowd, halo: 0.35), 400), glass(World([], halo: 0, rays: Rays(from: mid, length: 1300, count: 14, tints: [.yellow, .magenta, .violet], t: 6.2, strength: 0.7))), glass(World(Array(Chaos.star(3.99).suffix(1)), halo: 0.6), 900)])
    }
    if wanted.isEmpty || wanted.contains(where: { "crowd-b".hasPrefix($0) }) {
        let body = inside("560", 760, 420, count: 560).enumerated().flatMap { i, o in put(pickOne(i), o.x, o.y, 22, turn: i, ry: 0.3 * sin(Double(i)), rz: 0.25 * sin(Double(i) * 2.3)) }
        stack("crowd-b", [glass(World([], halo: 0, rays: Rays(from: CGPoint(x: 960, y: 420), length: 1500, count: 14, tints: [.violet, .magenta, .blue], t: 5, strength: 0.6))), glass(World(edge(46, 3, 26, 62), halo: 0.35), 350),
                          glass(World(body, halo: 0.5), 200), ink { c in word(c, "figures", 960, 900, 230, weight: .black, glow: false) }, glass(World(put("heart", 60, 1010, 190, ry: 0.5, rz: 0.4) + put("diamond", 1870, 985, 180, turn: 3, ry: -0.5, rz: -0.3), halo: 0.3), 600, blur: 12)])
    }
    func lines(_ c: GraphicsContext, _ color: Color) {
        for r in 0..<27 {
            let text = (0..<5).map { own[(r * 17 + $0 * 5) % own.count] }.joined(separator: "   ")
            c.draw(Text(text).font(.system(size: 33, weight: .bold).width(.expanded)).foregroundStyle(color), at: CGPoint(x: -Double((r * 137) % 420) - 20, y: 8 + Double(r) * 41), anchor: .leading)
        }
    }
    stack("crowd-c", [ink { c in lines(c, Color(red: 0.56, green: 0.33, blue: 1).opacity(0.34)) },
                      ink { c in var g = c; g.clipToLayer { m in word(m, "1120", 960, 400, 600, weight: .black, glow: false); word(m, "quotes", 960, 850, 330, weight: .black, glow: false) }
                          g.fill(Path(CGRect(x: 0, y: 0, width: W, height: H)), with: .color(Color(red: 0.36, green: 0.16, blue: 0.86))); lines(g, .white) },
                      glass(World(edge(30, 5, 40, 84, from: 0.98), halo: 0.45), 400)])
    // Цитаты летят лучами из центра, буквы растут к краям. Слева строки читаются к центру, чтобы не стоять вверх ногами
    func burstLines(_ c: GraphicsContext, _ rot: Double, _ bright: Double, skip: Double = 0) {
        let n = 34, font = Font.system(size: 100, weight: .bold).width(.expanded)
        for i in 0..<n {
            let a = Double(i) / Double(n) * 2 * .pi + rot, left = cos(a) < 0, text = own[(i * 23 + 4) % own.count] + "  "
            if abs(sin(a)) * 700 < skip { continue }
            var r = 80.0 + 60 * dice(i, 4), chars = Array(text); if left { chars.reverse() }
            var j = 0
            while r < 1250 {
                let size = r * 0.105, t = c.resolve(Text(String(chars[j % chars.count])).font(font).foregroundStyle(i % 3 == 0 ? Color.white : i % 3 == 1 ? Color(red: 0.79, green: 0.69, blue: 1) : Color(red: 0.62, green: 0.42, blue: 1)))
                let w = t.measure(in: CGSize(width: 999, height: 999)).width * size / 100
                var g = c; g.opacity = bright * min((r - 60) / 420, 1); g.translateBy(x: 960 + (r + w / 2) * cos(a), y: 540 + (r + w / 2) * sin(a)); g.rotate(by: .radians(left ? a + .pi : a)); g.scaleBy(x: size / 100, y: size / 100); g.draw(t, at: .zero)
                r += w; j += 1
            }
        }
    }
    func flying(_ n: Int, _ rot: Double, skip: Double = 0) -> World {
        World((0..<n).flatMap { i -> [Slab] in
            let a = (Double(i * 7 % 34) + 0.5) / 34 * 2 * .pi + rot, r = 200 + 960 * pow(dice(i, 12), 0.7), k = Double(i)
            if abs(sin(a)) * r < skip { return [] }
            return put(pickOne(i * 5), 960 + r * cos(a), 540 + r * sin(a), r * 0.078, turn: i, rx: 0.4 * sin(k), ry: 0.6 * sin(k * 1.7), rz: 0.4 * sin(k * 2.3))
        }, halo: 0.45)
    }
    if wanted.isEmpty || wanted.contains(where: { "rays-a".hasPrefix($0) }) {
        smear("rays-a", rush: 0.022) { ZStack { Canvas { c, _ in burstLines(c, 0.05, 1) }; glass(flying(64, 0.05), 350) }.frame(width: W, height: H) }
    }
    stack("rays-b", [ink { c in burstLines(c, 0.2, 0.6, skip: 80) }, glass(flying(60, 0.2, skip: 210), 350),
                     ink { c in word(c, "Slow is a speed, too.", 960, 565, 160, glow: false) }, glass(World(put("snail", 1270, 395, 165, ry: 0.35), halo: 0.7), 500)])
    var globe = scene(.planet, 5.2, 0, 0, 1180); globe.rays = nil; for i in globe.slabs.indices { globe.slabs[i].tint = .violet }
    let ball = globe
    stack("rays-c", [ink { c in burstLines(c, 0.35, 0.2) }, glass(World(edge(26, 7, 34, 80), halo: 0.45), 350),
                     ink { c in word(c, "NE", 1240, 370, 620, weight: .black, glow: false); word(c, "FOR YOU", 960, 830, 330, weight: .black, glow: false) },
                     glass({ var w = ball; w.place(dx: 460, dy: 372, anchor: .zero, zoom: 1); return w }(), 900)])
}
