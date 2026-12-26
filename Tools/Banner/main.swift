// Живые баннеры для кейса: настоящие экраны приложения, как листаются цитаты. Запускает ./Tools/banner.sh
//   banner screens <папка> <watch|phone> <номер> <всего>    кадры экрана, работу можно делить между процессами
//   banner row <папка> <рамка часов> <рамка телефона>       готовые кадры блока 2800×1574 сырыми пикселями в stdout, можно [с какого] [сколько]
//   banner cat <любая папка> [с какого] [сколько]          плитка с кошкой 1396×1574, тоже в stdout
//   banner smile <любая папка> [с какого] [сколько]        слово SMILE 2800×1630; без номеров печатает проверку
//   banner setup <папка> <начало цитаты> <папка с клавиатурой> <номер> <всего>   кадры экрана настройки, затем reg собирает блок
//   banner reg <папка> <крыло> <рамка телефона> [с какого] [сколько]   большой телефон с настройкой 2800×3160
//   banner dial <любая папка> <рамка часов> [с какого] [сколько]       часы и кольцо предметов 2800×1574
//   banner hero <любая папка> <крыло> <рамка телефона> [с какого] [сколько]   большой телефон с искрой 2800×3160
import SwiftUI
import AppKit
@testable import Engine

let fps = Double(ProcessInfo.processInfo.environment["FPS"] ?? "60")!, length = 13.0, total = Int(length * fps)
let args = CommandLine.arguments, dir = URL(fileURLWithPath: args[2]), space = CGColorSpace(name: CGColorSpace.sRGB)!

/// Палец на экране: где он (в точках экрана, у колёсика в пикселях баннера), насколько виден и насколько прижат.
struct Finger { var at = CGPoint.zero, seen = 0.0, press = 0.0 }
func soft(_ a: Double, _ b: Double, _ t: Double) -> Double { ease((t - a) / (b - a)) }

/// Одно устройство: две цитаты и три действия за круг. Последней снова стоит первая цитата, поэтому ролик замыкается.
/// Касания проходят через `Hand` и `Follower` приложения, здесь описано только, куда идёт палец.
struct Reel {
    let lines: [String], size: CGSize, scale: Double, phone: Bool
    let warm: Double                           // с какого времени идёт фигура: на обложке она должна стоять красиво
    let flips: [Double], turn: Double          // когда листаем и когда берёмся за фигуру, секунды от начала круга
    static let drag = 2.5, swipe = 0.36         // сколько держим фигуру и сколько длится свайп
    static let mobile = Reel(lines: ["Plug into", "Adulthood"], size: CGSize(width: 402, height: 874), scale: 2, phone: true, warm: 6, flips: [0.4, 8.9], turn: 4.0)
    static let watch = Reel(lines: ["To swing back", "I can start again"], size: CGSize(width: 208, height: 248), scale: 3, phone: false, warm: 5, flips: [6.7, 10.6], turn: 1.5)

    @MainActor var quotes: [Quote] {
        let book = QuoteBook.tell(QuoteBook.all, in: .en)
        let found = lines.map { l in book.first { $0.text.replacingOccurrences(of: "*", with: "").hasPrefix(l) }! }
        return found + [found[0]]
    }
    /// Палец на фигуре: прижал, подождал, повёл вправо, влево и обратно в середину.
    func turning(_ u: Double) -> CGPoint {
        let v = min(max((u - 0.34) / (Self.drag - 0.44), 0), 1), k = v * v * (3 - 2 * v), wide = size.width * 0.36
        return CGPoint(x: size.width / 2 + wide * sin(2 * .pi * k), y: size.height * (phone ? 0.345 : 0.30) + 0.42 * wide * pow(sin(.pi * k), 2))
    }
    func swiping(_ u: Double) -> CGPoint {
        let v = min(max(u / 0.52, 0), 1), k = v * v * (3 - 2 * v)
        return CGPoint(x: 262 - 14 * k, y: 660 - 300 * k)
    }
    /// Колёсико на макете: палец скользит по нему снизу вверх.
    func crown(_ u: Double) -> CGPoint { CGPoint(x: 1010, y: 700 - 92 * ease(u / 0.7)) }

    struct Moment { var position = 0.0, age = 0.0, time = 0.0, near = 0.0, rush = 0.0, pose = Pose(), samples = 9, finger = Finger(), dial = Finger() }
    func moments() -> [Moment] {
        let f = Follower(), hand = Hand(count: lines.count + 1, paging: phone); f.snap(to: 0); f.step(to: 0, now: 0); hand.step(now: 0)
        var out: [Moment] = []
        for i in 0...total {
            let t = Double(i) / fps, before = t - 1 / fps
            var finger = Finger(), dial = Finger(), wheel = 0.0
            func show(_ at: CGPoint, _ u: Double, _ long: Double) -> Finger { Finger(at: at, seen: soft(-0.22, 0, u) * (1 - soft(long, long + 0.26, u)), press: soft(-0.16, 0.04, u) * (1 - soft(long, long + 0.2, u))) }
            func crossed(_ x: Double) -> Bool { before < x && t >= x }
            let u = t - turn
            if u > -0.22, u < Self.drag + 0.3 { finger = show(turning(u), u, Self.drag) }
            if crossed(turn) { hand.began(turning(0), in: size, now: t) }
            if u > 0, u < Self.drag { hand.moved(turning(u)) }
            if crossed(turn + Self.drag) { hand.ended(.zero) }
            for (k, start) in flips.enumerated() {
                let u = t - start
                if phone {
                    if u > -0.22, u < Self.swipe + 0.3 { finger = show(swiping(u), u, Self.swipe) }
                    if crossed(start) { hand.began(swiping(0), in: size, now: t) }
                    if u > 0, u < Self.swipe { hand.moved(swiping(u)) }
                    if crossed(start + Self.swipe) { hand.ended(CGVector(dx: 0, dy: (swiping(u).y - swiping(u - 1 / fps).y) * fps)) }
                } else {
                    if u > -0.22, u < 1.0 { dial = show(crown(u), u, 0.7) }
                    wheel += ease(u / 0.7); if wheel > Double(k) + 0.5 { hand.turn(to: k + 1) }
                }
            }
            if i > 0 {
                hand.step(now: t)
                if phone { f.step(to: hand.target, touched: hand.touched, grip: hand.grip, now: t) } else { f.step(to: wheel, touched: hand.touched, now: t) }
            }
            out.append(Moment(position: f.position, age: f.age, time: warm + t, near: f.near, rush: f.rush, pose: hand.pose, samples: f.samples, finger: finger, dial: dial))
        }
        // Круг: первая цитата в начале продолжает ту же цитату в конце. Подмена времени происходит в полной черноте.
        let end = out[total].age
        for i in out.indices {
            if out[i].position.rounded() == 0 { out[i].age = min(end + Double(i) / fps, 10) }
            if Int(out[i].position.rounded()) == lines.count { out[i].time -= length }
            if abs(out[i].position - out[i].position.rounded()) < 0.0005 { out[i].position = out[i].position.rounded() }
        }
        return out
    }
}

func context(_ w: Int, _ h: Int) -> CGContext {
    CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4, space: space, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
}
func load(_ path: String) -> CGImage { NSBitmapImageRep(data: try! Data(contentsOf: URL(fileURLWithPath: path)))!.cgImage! }
func file(_ name: String, _ i: Int) -> URL { dir.appendingPathComponent(String(format: "%@_%04d.png", name, i)) }

@MainActor func screens(_ name: String, _ part: Int, _ parts: Int) {
    let reel = name == "phone" ? Reel.mobile : .watch, quotes = reel.quotes, moments = reel.moments()
    for i in stride(from: part, through: total, by: parts) where !FileManager.default.fileExists(atPath: file(name, i).path) {
        autoreleasepool {
            let m = moments[i]
            let r = ImageRenderer(content: Stage(quotes: quotes, position: m.position, age: m.age, near: m.near, rush: m.rush, time: m.time, samples: m.samples, phone: reel.phone, pose: m.pose).frame(width: reel.size.width, height: reel.size.height))
            r.scale = reel.scale
            guard let image = r.cgImage else { return }
            let c = context(image.width, image.height); c.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
            try! NSBitmapImageRep(cgImage: c.makeImage()!).representation(using: .png, properties: [:])!.write(to: file(name, i), options: .atomic)
        }
    }
}

/// Контур корпуса часов, снят со слоя Watch Case в макете: ремешок с исходной картинки остаётся за ним.
let caseOutline: CGPath = {
    let p = CGMutablePath(); var word = "", n: [Double] = []
    for w in "M 28.979 77.520 C 0 121.151 0 181.788 0 303.063 L 0 395.937 C 0 517.212 0 577.849 28.979 621.480 C 41.765 640.731 58.269 657.235 77.520 670.021 C 121.151 699 181.788 699 303.063 699 C 424.338 699 484.975 699 528.605 670.021 C 547.857 657.235 564.361 640.731 577.147 621.480 C 606.126 577.849 606.126 517.212 606.126 395.937 L 606.126 303.063 C 606.126 292.123 606.126 281.676 606.105 271.691 C 609.104 273.005 612.418 273.734 615.902 273.734 L 618.346 273.734 C 627.795 273.734 635.455 266.075 635.455 256.626 L 635.455 178.416 C 635.455 168.967 627.795 161.308 618.346 161.308 L 615.902 161.308 C 611.115 161.308 606.650 162.684 602.880 165.062 C 599.392 127.278 592.156 100.118 577.147 77.520 C 564.361 58.269 547.857 41.765 528.605 28.979 C 484.975 0 424.338 0 303.063 0 C 181.788 0 121.151 0 77.520 28.979 C 58.269 41.765 41.765 58.269 28.979 77.520 Z".split(separator: " ") {
        guard let v = Double(w) else { word = String(w); if word == "Z" { p.closeSubpath() }; continue }
        n.append(v)
        func at(_ i: Int) -> CGPoint { CGPoint(x: 380 + n[i], y: 438 + n[i + 1]) }
        if word == "C", n.count == 6 { p.addCurve(to: at(4), control1: at(0), control2: at(2)); n = [] }
        else if word != "C", n.count == 2 { if word == "M" { p.move(to: at(0)) } else { p.addLine(to: at(0)) }; n = [] }
    }
    return p
}()

/// Блок «Часы и телефон» из макета, все размеры сняты с него.
func row(_ case_: CGImage, _ frame: CGImage, from: Int, count: Int) {
    let W = 2800, H = 1574, c = context(W, H)
    c.translateBy(x: 0, y: Double(H)); c.scaleBy(x: 1, y: -1); c.interpolationQuality = .high
    func put(_ image: CGImage, _ r: CGRect, round: Double = 0) {
        c.saveGState()
        if round > 0 { c.addPath(RoundedRectangle(cornerRadius: round, style: .continuous).path(in: r).cgPath); c.clip() }
        c.translateBy(x: r.minX, y: r.maxY); c.scaleBy(x: 1, y: -1); c.draw(image, in: CGRect(origin: .zero, size: r.size)); c.restoreGState()
    }
    func fill(_ r: Double, _ g: Double, _ b: Double, _ rect: CGRect) { c.setFillColor(CGColor(colorSpace: space, components: [r, g, b, 1])!); c.fill(rect) }
    // В макете корпус часов обрезан по краям исходной картинки, здесь кладём её целиком на то же место.
    let k = 635.45 / 0.928571, n = 699 / 0.65, whole = CGRect(x: 380 - 0.0571429 * k, y: 438 - 0.175 * n, width: k, height: n)
    /// Палец: светлый стеклянный кружок с мягкой тенью. Прижатый чуть меньше и плотнее.
    func touch(_ f: Finger, _ at: CGPoint) {
        guard f.seen > 0.003 else { return }
        let r = 40 * (1.35 - 0.35 * f.press), box = CGRect(x: at.x - r, y: at.y - r, width: 2 * r, height: 2 * r)
        c.saveGState(); c.setAlpha(f.seen); c.beginTransparencyLayer(auxiliaryInfo: nil)
        c.saveGState(); c.setShadow(offset: CGSize(width: 0, height: -6), blur: 26, color: CGColor(colorSpace: space, components: [0.12, 0.06, 0.35, 0.55])!)
        c.setFillColor(CGColor(colorSpace: space, components: [1, 1, 1, 0.30 + 0.22 * f.press])!); c.fillEllipse(in: box); c.restoreGState()
        c.setStrokeColor(CGColor(colorSpace: space, components: [1, 1, 1, 0.95])!); c.setLineWidth(4); c.strokeEllipse(in: box.insetBy(dx: 2, dy: 2))
        c.setStrokeColor(CGColor(colorSpace: space, components: [0.30, 0.20, 0.62, 0.45])!); c.setLineWidth(2); c.strokeEllipse(in: box.insetBy(dx: -1, dy: -1))      // на светлом фоне кружок держит тонкий контур
        c.endTransparencyLayer(); c.restoreGState()
    }
    let left = Reel.watch.moments(), right = Reel.mobile.moments()
    for i in from..<min(from + count, total) {
        autoreleasepool {
            fill(0, 0, 0, CGRect(x: 0, y: 0, width: W, height: H))
            fill(0.956863, 0.933333, 1, CGRect(x: 0, y: 0, width: 1396, height: H)); fill(0.121569, 0.454902, 1, CGRect(x: 1404, y: 0, width: 1396, height: H))
            put(load(file("watch", i).path), CGRect(x: 428.88, y: 484.44, width: 508.36, height: 606.13), round: 122.2)
            c.saveGState(); c.addPath(caseOutline); c.clip(); put(case_, whole); c.restoreGState()
            put(load(file("phone", i).path), CGRect(x: 1798.17, y: 129.36, width: 607.66, height: 1315.28), round: 94.9)
            put(frame, CGRect(x: 1764.37, y: 97, width: 675.26, height: 1380))
            let w = left[i].finger.at, p = right[i].finger.at
            touch(left[i].finger, CGPoint(x: 428.88 + w.x * 508.36 / 208, y: 484.44 + w.y * 606.13 / 248)); touch(left[i].dial, left[i].dial.at)
            touch(right[i].finger, CGPoint(x: 1798.17 + p.x * 607.66 / 402, y: 129.36 + p.y * 1315.28 / 874))
            FileHandle.standardOutput.write(Data(bytes: c.data!, count: W * H * 4))
        }
    }
}

/// Тот же SF Pro, что в макете, с любой насыщенностью и шириной.
let sfFace: CTFontDescriptor = {
    let file = ["/Library/Fonts/SF-Pro.ttf", "/System/Library/Fonts/SFNS.ttf"].first { FileManager.default.fileExists(atPath: $0) }!
    return (CTFontManagerCreateFontDescriptorsFromURL(URL(fileURLWithPath: file) as CFURL) as! [CTFontDescriptor])[0]
}()
func sfPro(_ size: Double, _ weight: Double, _ width: Double) -> CTFont {
    CTFontCreateWithFontDescriptor(CTFontDescriptorCreateCopyWithAttributes(sfFace, [kCTFontVariationAttribute: [0x77676874: weight, 0x77647468: width]] as CFDictionary), size, nil)
}

/// Блок SMILE 2800×1630: по слову слева направо бежит волна ширины, круг 5 секунд. В начале ширины ровно как на макете.
/// Слово всегда занимает одно и то же место от края до края: общую поправку к ширинам подбираем на каждом кадре.
struct Smile {
    static let W = 2800, H = 1630, seconds = 5.0, size = 871.898, left = 118.18, right = 2655.16, base = 1126.0
    struct Letter { let ch: UniChar, weight, width: Double; var after = false }      // after: буква уже за гребнем волны
    static let letters = [Letter(ch: 83, weight: 1000, width: 48.6), Letter(ch: 77, weight: 760, width: 60), Letter(ch: 73, weight: 1000, width: 100), Letter(ch: 76, weight: 760, width: 132), Letter(ch: 69, weight: 1000, width: 132, after: true)]
    /// Ширина шрифта меняется отрезками, с изломами, поэтому ведём видимую ширину буквы, а настройку шрифта подбираем по таблице.
    static let table: [[Double]] = letters.map { l in (0...240).map { glyph(l, 30 + Double($0) / 2).box.width } }
    static func fullness(_ k: Int, _ width: Double) -> Double { let t = table[k], i = (width - 30) * 2, j = min(Int(i), 239); return (t[j] + (t[j + 1] - t[j]) * (i - Double(j)) - t[0]) / (t[240] - t[0]) }
    static func axis(_ k: Int, _ full: Double) -> Double {
        let t = table[k], want = t[0] + (t[240] - t[0]) * min(max(full, 0), 1); var a = 0, b = 240
        while b - a > 1 { let m = (a + b) / 2; if t[m] <= want { a = m } else { b = m } }
        return 30 + (Double(a) + (want - t[a]) / max(t[b] - t[a], 1e-9)) / 2
    }
    /// Насколько буква раскрыта: 0 самая узкая, 1 самая широкая.
    static let wave: [(phase: Double, swing: Double)] = letters.indices.map { k in
        let x = fullness(k, letters[k].width) - 0.5, swing = max(0.38, abs(x)), p = asin(x / swing); return (letters[k].after ? .pi - p : p, swing)
    }
    static func open(_ k: Int, _ t: Double) -> Double { 0.5 + wave[k].swing * sin(wave[k].phase - 2 * .pi * t / seconds) }
    struct Glyph { let path: CGPath, box: CGRect }
    static func glyph(_ l: Letter, _ width: Double) -> Glyph {
        let f = sfPro(size, l.weight, width); var ch = l.ch, g = CGGlyph()
        CTFontGetGlyphsForCharacters(f, &ch, &g, 1)
        let p = CTFontCreatePathForGlyph(f, g, nil)!; return Glyph(path: p, box: p.boundingBoxOfPath)
    }
    static let gaps = [64.85, 91.70, 107.11, 83.78]      // видимые промежутки между буквами, сняты с макета
    /// Контуры букв и где начинается каждая.
    static func row(_ t: Double) -> (glyphs: [Glyph], x: [Double], widths: [Double], shift: Double) {
        func build(_ d: Double) -> ([Glyph], [Double], [Double], Double) {
            let w = letters.indices.map { axis($0, open($0, t) + d) }, g = zip(letters, w).map { glyph($0, $1) }
            var x = [left - g[0].box.minX]; for i in 1..<g.count { x.append(x[i - 1] + g[i - 1].box.maxX + gaps[i - 1] - g[i].box.minX) }
            return (g, x, w, x[4] + g[4].box.maxX - right)
        }
        var d0 = 0.0, r0 = build(0), d1 = r0.3 > 0 ? -0.03 : 0.03, r1 = build(d1)
        for _ in 0..<12 where abs(r1.3) > 0.02 && abs(r1.3 - r0.3) > 1e-6 { let d = d1 - r1.3 * (d1 - d0) / (r1.3 - r0.3); d0 = d1; r0 = r1; d1 = d; r1 = build(d) }
        return (r1.0, r1.1, r1.2, d1)
    }
    static func frames(_ from: Int, _ count: Int) {
        let c = context(W, H)
        for i in from..<min(from + count, Int(seconds * fps)) {
            autoreleasepool {
                let r = row(Double(i) / fps)
                c.setFillColor(CGColor(colorSpace: space, components: [0.121569, 0.454902, 1, 1])!); c.fill(CGRect(x: 0, y: 0, width: W, height: H)); c.setFillColor(CGColor(colorSpace: space, components: [1, 1, 1, 1])!)
                for (g, x) in zip(r.glyphs, r.x) { c.saveGState(); c.translateBy(x: x, y: Double(H) - base); c.addPath(g.path); c.fillPath(); c.restoreGState() }
                FileHandle.standardOutput.write(Data(bytes: c.data!, count: W * H * 4))
            }
        }
    }
    static func check() {
        let r = row(0); for (g, x) in zip(r.glyphs, r.x) { print(String(format: "слева %.2f ширина %.2f сверху %.2f высота %.2f", x + g.box.minX, g.box.width, base - g.box.maxY, g.box.height)) }
        var low = [Double](repeating: 999, count: 5), high = [Double](repeating: 0, count: 5), edge: [[Double]] = []
        for i in 0..<Int(seconds * fps) { let r = row(Double(i) / fps); for k in 0..<5 { low[k] = min(low[k], r.widths[k]); high[k] = max(high[k], r.widths[k]) }; edge.append(zip(r.glyphs, r.x).flatMap { [$1 + $0.box.minX, $1 + $0.box.maxX] }) }
        print("волна", wave.map { "\(Int($0.phase * 180 / .pi))° ±\(Int($0.swing * 100))%" }); print("поправка в начале", r.shift, "ширины от", low.map { Int($0) }, "до", high.map { Int($0) })
        let n = edge.count; var speed = 0.0, jerk = 0.0
        for i in 0..<n { for k in 0..<10 { let a = edge[i][k], b = edge[(i + 1) % n][k], c = edge[(i + 2) % n][k]; speed = max(speed, abs(b - a)); jerk = max(jerk, abs(c - 2 * b + a)) } }
        print(String(format: "край буквы: до %.1f точки за кадр, смена скорости до %.2f", speed, jerk))
    }
}

/// Плитка «Turn it.»: кошка сама обходит круг за 5 секунд. Поворот и наклон сдвинуты на четверть круга, поэтому она ни разу не замирает.
/// Первый кадр стоит в той же позе, что на макете: наклон 0,16, поворот 0,55.
@MainActor func cat(_ from: Int, _ count: Int) {
    let W = 1396, H = 1574, seconds = 5.0, all = Int(seconds * fps), start = asin(0.55 / 0.95)
    let font = sfPro(256, 760, 132)
    let title = CTLineCreateWithAttributedString(NSAttributedString(string: "Turn it.", attributes: [.init(kCTFontAttributeName as String): font, .init(kCTKernAttributeName as String): -7.15, .init(kCTForegroundColorAttributeName as String): CGColor(colorSpace: space, components: [0.043137, 0.023529, 0.078431, 1])!]))
    let ink = CTLineGetBoundsWithOptions(title, .useGlyphPathBounds)
    FileHandle.standardError.write("надпись \(ink), шрифт \(CTFontCopyFullName(font))\n".data(using: .utf8)!)
    func slabs(_ t: Double) -> [Slab] {
        let a = start + 2 * .pi * t / seconds, yaw = 0.95 * sin(a), tilt = 0.16 + 0.26 * (cos(a) - cos(start))
        return Things.all["cat"]!.put(CGPoint(x: 350, y: 500), 275, turn: 0, rx: tilt, ry: yaw, rz: 0.05 * (sin(a) - sin(start)), light: 0.35 + 0.5 * (yaw - 0.55), spread: 0.06).map { var s = $0; s.fine = 12; s.shades = 24; return s }
    }
    let c = context(W, H)
    for i in from..<min(from + count, all) {
        autoreleasepool {
            let t = Double(i) / fps, n = 7
            let r = ImageRenderer(content: Canvas { g, _ in
                drawWorld(g, middle: World(slabs(t), halo: 0), samples: (0..<n).map { World(slabs(t + ((Double($0) + 0.5) / Double(n) - 0.5) * 0.5 / fps), halo: 0) }, unit: 600)
            }.frame(width: 698, height: 787))
            r.scale = 2; r.isOpaque = false
            c.setFillColor(CGColor(colorSpace: space, components: [0.121569, 0.454902, 1, 1])!); c.fill(CGRect(x: 0, y: 0, width: W, height: H))
            // Надпись ставим по видимым краям букв: в макете они начинаются в точке (93,9; 122,3)
            c.textPosition = CGPoint(x: 93.875 - ink.minX, y: Double(H) - 122.25 - ink.maxY); CTLineDraw(title, c)
            c.draw(r.cgImage!, in: CGRect(x: 0, y: 0, width: W, height: H))
            FileHandle.standardOutput.write(Data(bytes: c.data!, count: W * H * 4))
        }
    }
}

/// Блок «Телефон крупно» 2800×3160: искра за круг делает полный оборот, лучи медленно идут вокруг неё. Первый кадр как на макете.
@MainActor enum Hero {
    static let W = 2800, H = 3160, seconds = 6.0
    static let screen = CGRect(x: 811.55, y: 304.76, width: 1178.41, height: 2562.02), k = 1178.41 / 402, moment = 5.3      // момент, в который снята картинка макета

    static func spark(_ t: Double) -> World {
        let a = 2 * .pi * t / seconds, size = 124.0
        let at = CGPoint(x: 201 - 3.9 * cos(a) + 2 * sin(a), y: 282 - 2.2 * cos(a) - 4 * sin(a))
        return World([Slab(shape: Shape2D.glint, tint: .pearl, at: at, size: size, rx: 0.0915 + 0.10 * sin(a), ry: 0.6155 + a, rz: 0.0853 * cos(a), depth: 0.19, light: 0.649 + 0.5 * sin(a), fine: 12, shades: 24)], halo: 0.6)
    }
    /// Те же лучи, что рисует движок, но замкнутые в круг. Каждый идёт с одной скоростью, а на старт возвращается, пока погашен.
    /// Обновляем их через кадр: они мягкие и медленные, на глаз то же самое, а гифка почти вдвое легче.
    static func rays(_ c: GraphicsContext, _ t: Double, reach: Double = 480) {
        let from = spark(t).slabs[0].at, u = t / seconds, a0 = 2 * .pi * u, drift = 0.8
        var g = c; g.blendMode = .plusLighter; g.addFilter(.blur(radius: reach * 0.014))
        g.drawLayer { l in
            for i in 0..<12 {
                let k = Double(i), home = 0.2 + 0.6 * (k * 0.618034).truncatingRemainder(dividingBy: 1), sway = 0.8 * (sin(a0 + k) - sin(k))
                let away = min(abs(u - home) / 0.17, 1), lit = away * away * (3 - 2 * away)
                let a = k / 12 * 2 * .pi + 0.35 * sin(k * 2.4) + 0.06 * moment + 0.10 * sin(moment * 0.5 + k) + drift * (u - (u < home ? 0 : 1))
                let w = 0.035 + 0.055 * (0.5 + 0.5 * sin(moment * 0.7 + k * 1.9 + sway))
                let power = lit * 0.8 * (0.35 + 0.65 * (0.5 + 0.5 * sin(moment * 0.9 + k * 2.7 + sway)))
                var ray = Path(); ray.move(to: from)
                ray.addLine(to: CGPoint(x: from.x + reach * cos(a - w), y: from.y + reach * sin(a - w))); ray.addLine(to: CGPoint(x: from.x + reach * cos(a + w), y: from.y + reach * sin(a + w))); ray.closeSubpath()
                let color = Tint.violet.main
                l.fill(ray, with: .radialGradient(Gradient(colors: [color.opacity(power), color.opacity(power * 0.35), color.opacity(0)]), center: from, startRadius: 0, endRadius: reach))
            }
        }
    }
    /// Кнопка как на макете: чёрное превращено в прозрачность.
    static func button() -> CGImage {
        let w = 350.0, h = 72.0, r = h / w, n = 18
        let pill: Shape2D.Contours = [[(1 - r, 0.0, 0.0), (-1 + r, 0.0, 1.0), (-1 + r, 0.0, 2.0), (1 - r, 0.0, 3.0)].flatMap { (x, y, q) in (0...n).map { i in let a = (q + Double(i) / Double(n)) * .pi / 2; return CGPoint(x: x + r * cos(a), y: y + r * sin(a)) } }]
        let v = ImageRenderer(content: ZStack { Color.black
            Capsule().fill(Tint.violet.main).frame(width: w * 0.86, height: h * 0.8).blur(radius: 24).opacity(0.5)
            Canvas { c, s in
                let world = World([Slab(shape: pill, tint: .violet, at: CGPoint(x: s.width / 2, y: s.height / 2), size: w / 2, rx: 0.52, ry: 0.07, depth: 0.10, light: 3.6, fine: 8, shades: 24)], halo: 0)
                drawWorld(c, middle: world, samples: [world], unit: 190)
            }
        }.frame(width: 402, height: 150)); v.scale = 3
        let c = CGContext(data: nil, width: 1206, height: 450, bitsPerComponent: 8, bytesPerRow: 1206 * 4, space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        c.draw(v.cgImage!, in: CGRect(x: 0, y: 0, width: 1206, height: 450)); let p = c.data!.assumingMemoryBound(to: UInt8.self)
        for i in stride(from: 0, to: 1206 * 450 * 4, by: 4) { p[i + 3] = max(p[i], p[i + 1], p[i + 2]) }
        return c.makeImage()!
    }
    /// `shots`: брать готовые кадры экрана из папки вместо искры, тогда надписей поверх нет, только часы и рамка.
    static func frames(_ wing: CGImage, _ frame: CGImage, _ from: Int, _ count: Int, shots: Bool = false) {
        func layer(_ clear: Bool) -> CGContext { let c = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: W * 4, space: space, bitmapInfo: (clear ? CGImageAlphaInfo.premultipliedLast : .noneSkipLast).rawValue)!; c.interpolationQuality = .high; return c }
        func flip(_ r: CGRect) -> CGRect { CGRect(x: r.minX, y: Double(H) - r.maxY, width: r.width, height: r.height) }
        let under = layer(false), over = layer(true), c = layer(false)
        let glass = RoundedRectangle(cornerRadius: 162.193).path(in: flip(screen)).cgPath
        under.draw(wing, in: CGRect(x: 0, y: 0, width: W, height: H)); under.setFillColor(CGColor(colorSpace: space, components: [0, 0, 0, 1])!)
        under.addPath(RoundedRectangle(cornerRadius: 184.084).path(in: flip(CGRect(x: 811.55, y: 304.76, width: 1178.41, height: 2550.67))).cgPath); under.fillPath(); under.addPath(glass); under.fillPath()
        /// Строку ставим по видимым краям букв, снятым с макета: `wide` ширина, `x` левый край, без него ставим по центру экрана.
        func text(_ s: String, _ size: Double, _ weight: Double, _ wide: Double, _ x: Double?, _ base: Double, _ alpha: Double = 1) {
            func line(_ kern: Double) -> CTLine { CTLineCreateWithAttributedString(NSAttributedString(string: s, attributes: [.init(kCTFontAttributeName as String): sfPro(size, weight, 132), .init(kCTKernAttributeName as String): kern, .init(kCTForegroundColorAttributeName as String): CGColor(colorSpace: space, components: [1, 1, 1, alpha])!])) }
            func ink(_ l: CTLine) -> CGRect { CTLineGetBoundsWithOptions(l, .useGlyphPathBounds) }
            let kern = (wide - ink(line(-0.01)).width) / Double(s.count - 1) - 0.01, l = line(kern), box = ink(l)
            let start = x.map { $0 - box.minX } ?? 1404.4 - (CTLineGetTypographicBounds(l, nil, nil, nil) - kern) / 2
            over.textPosition = CGPoint(x: start, y: Double(H) - base); CTLineDraw(l, over)
        }
        if !shots { over.draw(button(), in: flip(CGRect(x: 811.55, y: 2259.99, width: 1178.41, height: 439.71)))
        text("Someone left", 111.3924, 760, 856.5, nil, 1962.4); text("you a message", 111.3924, 760, 960.92, 920.71, 2091.4)
        text("RU", 41.0393, 540, 63.29, 1278.22, 2729.05, 0.4); text("EN", 41.0393, 540, 60.61, 1461.31, 2729.05); text("Begin", 55.6962, 760, 176.28, 1313.02, 2496.7) }
        text("9:41", 41.0393, 540, 88.38, 901.57, 407.4)
        over.draw(frame, in: flip(CGRect(x: 746, y: 242, width: 1309.5, height: 2676.19)))
        let cover = over.makeImage()!, dt = 1 / fps, n = 7
        for i in from..<min(from + count, Int((shots ? Setup.length : seconds) * fps)) {
            autoreleasepool {
                let t = Double(i) * dt
                @MainActor func live() -> CGImage { let r = ImageRenderer(content: ZStack { Color.black; Canvas { g, _ in rays(g, Double(i / 2 * 2) * dt); drawWorld(g, middle: spark(t), samples: (0..<n).map { spark(t + ((Double($0) + 0.5) / Double(n) - 0.5) * 0.5 * dt) }, unit: 402) } }.frame(width: 402, height: 874)); r.scale = k; return r.cgImage! }
                let picture = shots ? load(file("setup", i).path) : live()
                memcpy(c.data!, under.data!, W * H * 4)
                c.saveGState(); c.addPath(glass); c.clip(); c.draw(picture, in: flip(screen)); c.restoreGState()
                c.draw(cover, in: CGRect(x: 0, y: 0, width: W, height: H))
                FileHandle.standardOutput.write(Data(bytesNoCopy: c.data!, count: W * H * 4, deallocator: .none))
            }
        }
    }
}

MainActor.assumeIsolated {
    switch args[1] {
    case "screens": screens(args[3], Int(args[4])!, Int(args[5])!)
    case "row": row(load(args[3]), load(args[4]), from: args.count > 5 ? Int(args[5])! : 0, count: args.count > 6 ? Int(args[6])! : total)
    case "cat": cat(args.count > 3 ? Int(args[3])! : 0, args.count > 4 ? Int(args[4])! : .max / 2)
    case "smile": if args.count > 3 { Smile.frames(Int(args[3])!, Int(args[4])!) } else { Smile.check() }
    case "hero": Hero.frames(load(args[3]), load(args[4]), args.count > 5 ? Int(args[5])! : 0, args.count > 6 ? Int(args[6])! : 9999)
    case "setup": Setup.screens(args[3], args[4], Int(args[5])!, Int(args[6])!)
    case "reg": Hero.frames(load(args[3]), load(args[4]), args.count > 5 ? Int(args[5])! : 0, args.count > 6 ? Int(args[6])! : 9999, shots: true)
    case "dial": Dial.frames(load(args[3]), args.count > 4 ? Int(args[4])! : 0, args.count > 5 ? Int(args[5])! : 9999)
    case "check": for r in [Reel.watch, .mobile] { let m = r.moments(); print("конец", m[total], "начало", m[0]); print("вблизи", m.map(\.near).max()!, "поворот", m.map(\.pose.yaw).min()!, m.map(\.pose.yaw).max()!); print("самый быстрый шаг", zip(m, m.dropFirst()).map { abs($1.position - $0.position) }.max()!) }
    default: break
    }
}
