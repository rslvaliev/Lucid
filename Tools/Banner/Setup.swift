// Настройка на большом телефоне: приветствие, имя, настроение, секции, готовая лента и первая цитата.
// Экраны повторяют Phone/WelcomeView.swift, фигуры и шрифты берутся прямо из Phone/Glassware.swift, кнопка настоящая.
import SwiftUI
import AppKit
@testable import Engine

typealias Section = Engine.Section

/// Плавность `.smooth(duration:)` из SwiftUI: пружина без отскока.
func glide(_ t: Double, _ duration: Double) -> Double { guard t > 0 else { return 0 }; let w = 2 * .pi / duration * t; return 1 - (1 + w) * exp(-w) }

/// Тот же ухаживающий за предметом механизм, что в `Charm`: загорелся, сделал оборот, дальше покачивается.
struct Lamp {
    var on = false, since = -9.0, lit = 0.0, litV = 0.0, spin = 0.0, spinV = 0.0, turns = 0.0, t = 0.0
    init(_ on: Bool = false) { self.on = on; lit = on ? 1 : 0 }
    mutating func light(_ now: Double) { on = true; since = now; turns += 1 }
    mutating func step(_ dt: Double) { t += dt; Follower.spring(&lit, &litV, to: on ? 1 : 0, 5, dt); Follower.spring(&spin, &spinV, to: turns * 2 * .pi, 5, dt) }
    var ry: Double { 0.38 + spin + lit * 0.34 * sin(1.1 * t) }
    var rx: Double { 0.12 + lit * 0.10 * sin(0.8 * t + 1) }
    func glow(_ now: Double) -> Double { on ? (since < 0 ? 1 : glide(now - since, 0.45)) : 0 }
}

struct CharmStill: View {
    let thing: String, lamp: Lamp, now: Double
    var body: some View {
        let g = lamp.glow(now)
        Canvas { c, s in
            var w = World(Things.all[thing]!.put(CGPoint(x: s.width / 2, y: s.height / 2), s.width * 0.31, turn: 0, rx: lamp.rx, ry: lamp.ry, light: 0.2), halo: 0.45)
            for i in w.slabs.indices { w.slabs[i].fine = 12; w.slabs[i].shades = 24 }
            drawWorld(c, middle: w, samples: [w], unit: s.width * 1.56)
        }
        .saturation(g).opacity(0.38 + 0.62 * g)
    }
}

@MainActor final class Setup {
    static let W = 402.0, H = 874.0, length = 16.6
    /// Когда палец отпускает кнопку на каждом экране и что он нажимает между ними.
    static let go = [1.3, 4.35, 7.35, 9.7, 12.0], feed = 12.4
    static let keys: [(at: Double, letter: String, spot: CGPoint)] = [(2.95, "M", CGPoint(x: 320, y: 732)), (3.25, "i", CGPoint(x: 300.5, y: 624)), (3.52, "a", CGPoint(x: 44, y: 678))]
    static let moods: [(Double, Mood)] = [(5.45, .rest), (6.2, .sense)], extra = (at: 8.55, section: Section.freedom)
    static let faces: [(y: Double, face: Buoy.Face)] = [(742, .init(title: "Begin", hue: .violet)), (480, .init(title: "Continue", hue: .blue)), (764, .init(title: "Continue", hue: .magenta)), (780, .init(title: "Continue", hue: .orange)), (764, .init(title: "Open the feed", hue: .violet))]
    static let figures: [Figure?] = [.spark, .speech, .heart, nil, .gift]

    let quote: Quote, upper: CGImage, lower: CGImage
    let buoy = Buoy(faces[0].face, size: GlassButton.size), follower = Follower()
    var mood: [Mood: Lamp] = [:], section: [Section: Lamp] = [:], gifts: [Lamp] = []
    var t = 0.0, clock = 0.0, wide = 0.0, wideV = 0.0

    var picked: [Section] { let s = Self.moods.reduce(into: Set<Section>()) { $0.formUnion($1.1.sections) }.union([Self.extra.section]); return Section.allCases.filter(s.contains) }
    lazy var total: Int = Section.quotes(Set(picked)).count

    init(_ start: String, _ upper: CGImage, _ lower: CGImage) {
        quote = QuoteBook.tell(QuoteBook.all, in: .en).first { $0.text.replacingOccurrences(of: "*", with: "").hasPrefix(start) }!
        self.upper = upper; self.lower = lower
        for m in Mood.allCases { mood[m] = Lamp() }
        let early = Self.moods.reduce(into: Set<Section>()) { $0.formUnion($1.1.sections) }
        for s in Section.allCases { section[s] = Lamp(early.contains(s)) }
        gifts = picked.map { _ in Lamp(true) }
        wide = Self.measure("Name")
        buoy.step(to: 0, place: 742); for i in 1...240 { buoy.step(to: Double(i) / 120, place: 742) }       // к началу ролика кнопка уже парит
        clock = 2; follower.reset()
    }

    static func font(_ size: Double) -> NSFont { NSFont.systemFont(ofSize: size, weight: .bold, width: .expanded) }
    static func measure(_ s: String) -> Double { (s as NSString).size(withAttributes: [.font: font(34)]).width }
    var typed: String { Self.keys.filter { $0.at <= t }.map(\.letter).joined() }

    /// Шаг на один кадр мелкими долями: пружины те же, что в приложении.
    func step() {
        let n = 4, dt = 1 / fps / Double(n)
        for _ in 0..<n {
            let was = t; t += dt; clock += dt
            func crossed(_ x: Double) -> Bool { was < x && t >= x }
            let k = Self.go.filter { $0 <= t }.count
            for (i, at) in Self.go.enumerated() {
                if crossed(at - 0.15) { buoy.hold(CGPoint(x: 0.18, y: 0.1)) }
                if crossed(at) { buoy.tap(); if i + 1 < Self.faces.count { buoy.show(Self.faces[i + 1].face) } }
            }
            buoy.step(to: clock, place: Self.faces[min(k, 4)].y)
            for (at, m) in Self.moods where crossed(at) { mood[m]!.light(t) }
            if crossed(Self.extra.at) { section[Self.extra.section]!.light(t) }
            if t > Self.go[1] { for m in Mood.allCases { mood[m]!.step(dt) } }
            if t > Self.go[2] { for s in Section.allCases { section[s]!.step(dt) } }
            if t > Self.go[3] { for i in gifts.indices { gifts[i].step(dt) } }
            if crossed(Self.keys[0].at) { wide = Self.measure(Self.keys[0].letter); wideV = 0 }      // подсказка пропала, буква сразу стоит по центру
            Follower.spring(&wide, &wideV, to: Self.measure(typed.isEmpty ? "Name" : typed), 22, dt)
            if t >= Self.feed { follower.step(to: 0, now: t) }
        }
    }

    /// Насколько экран `i` ушёл: 0 стоит на месте, 1 его ещё или уже нет.
    func away(_ i: Int) -> Double {
        if t >= Self.go[i] { return i == 4 ? 0 : glide(t - Self.go[i], 0.42) }        // последний экран уходит вместе с кнопкой, см. `body`
        return i == 0 ? 0 : 1 - glide(t - Self.go[i - 1] - 0.24, 0.7)
    }

    func title(_ text: String, _ note: String? = nil, size: CGFloat = 28) -> some View {
        VStack(spacing: 10) {
            Text(text).font(Ink.bold(size)).foregroundStyle(.white).lineSpacing(1)
            if let note { Text(note).font(Ink.note(14)).foregroundStyle(.white.opacity(0.6)) }
        }
        .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true).padding(.horizontal, 24)
    }

    func hello() -> some View {
        ZStack(alignment: .top) {
            title("Someone left\nyou a message", size: 38).padding(.top, 529)
            HStack(spacing: 18) { ForEach(Language.allCases) { l in Text(l.rawValue.uppercased()).font(Ink.note(14)).foregroundStyle(.white.opacity(l == .en ? 1 : 0.45)).frame(width: 44, height: 44) } }.padding(.top, 800)
        }.frame(maxWidth: .infinity)
    }

    func name() -> some View {
        let word = typed, focus = Self.go[0] + 1, x = Self.W / 2 - wide / 2, blink = word.isEmpty || t - Self.keys.last!.at > 0.5 ? 0.5 + 0.5 * cos(2 * .pi * (t - focus) / 1.1) : 1
        return ZStack(alignment: .topLeading) {
            VStack(spacing: 18) { title("What should we call you?"); Color.clear.frame(height: 48) }.padding(.top, 284).frame(width: Self.W)
            ZStack(alignment: .topLeading) {
                Text("Name").font(Ink.bold(34)).foregroundStyle(.white.opacity(0.3)).opacity(1 - glide(t - Self.keys[0].at, 0.12)).fixedSize()
                    .offset(x: Self.W / 2 - Self.measure("Name") / 2)
                ForEach(0..<Self.keys.count, id: \.self) { i in
                    let before = Self.keys[..<i].map(\.letter).joined(), p = glide(self.t - Self.keys[i].at, 0.16)
                    Text(Self.keys[i].letter).font(Ink.bold(34)).foregroundStyle(.white).fixedSize().opacity(p)
                        .offset(x: x + Self.measure(before))
                }
                Capsule().fill(Tint.blue.main).frame(width: 2, height: 41).opacity(glide(t - focus, 0.2) * (0.15 + 0.85 * blink)).offset(x: word.isEmpty ? x - 1 : x + wide + 1)
            }
            .frame(width: Self.W, height: 48, alignment: .leading).offset(y: 372)
        }
    }

    func moodList() -> some View {
        VStack(spacing: 14) {
            title("What do you need right now?", "Pick as many as you like")
            VStack(spacing: 0) {
                ForEach(Mood.allCases) { m in
                    HStack(spacing: 6) {
                        CharmStill(thing: m.thing, lamp: self.mood[m]!, now: self.t).frame(width: 60, height: 60)
                        Text(m.name(.en)).font(Ink.bold(16)).lineLimit(1).foregroundStyle(.white.opacity(0.5 + 0.5 * self.mood[m]!.glow(self.t)))
                        Spacer(minLength: 0)
                    }.frame(height: 60)
                }
            }.padding(.horizontal, 20)
        }.padding(.top, 208)
    }

    func sections() -> some View {
        let shown = Array(Section.allCases.prefix(15)), cell = (Self.W - 48) / 3
        return ZStack(alignment: .top) {
            title("Pick your sections", "Your feed starts with them").padding(.top, 76)
            ZStack(alignment: .topLeading) {
                Color.clear
                ForEach(Array(shown.enumerated()), id: \.offset) { i, s in
                    VStack(spacing: -2) {
                        CharmStill(thing: s.thing, lamp: self.section[s]!, now: self.t).frame(width: 84, height: 84)
                        Text(s.name(.en)).font(.system(size: 12, weight: .semibold).width(.expanded)).multilineTextAlignment(.center).foregroundStyle(.white.opacity(0.5 + 0.5 * self.section[s]!.glow(self.t))).frame(maxWidth: .infinity, minHeight: 32, alignment: .top)
                    }.frame(width: cell).offset(x: 24 + cell * Double(i % 3), y: 168 + 120 * Double(i / 3))
                }
            }
            .frame(width: Self.W, height: Self.H).clipped()
            .mask(LinearGradient(stops: [.init(color: .clear, location: 146 / 874), .init(color: .black, location: 172 / 874), .init(color: .black, location: 690 / 874), .init(color: .clear, location: 735 / 874)], startPoint: .top, endPoint: .bottom))
        }
    }

    func summary() -> some View {
        let start = Self.go[3] + 0.35, digits = String(total).map(String.init)
        return VStack(spacing: 0) {
            title("Mia, your feed is ready")
            HStack(spacing: 0) { ForEach(0..<digits.count, id: \.self) { i in
                let p = glide(self.t - start - 0.12 * Double(i), 1.1)
                Text(digits[i]).font(Ink.huge(72)).monospacedDigit().blur(radius: 7 * (1 - p)).opacity(p).offset(y: 46 * (1 - p))
            } }.foregroundStyle(.white).padding(.top, 16)
            Text("quotes to start with").font(Ink.note(14)).foregroundStyle(.white.opacity(0.6))
            HStack(spacing: 0) { ForEach(Array(picked.enumerated()), id: \.offset) { i, s in CharmStill(thing: s.thing, lamp: self.gifts[i], now: self.t).frame(width: 50, height: 50) } }.padding(.top, 24)
            Text("Your profile stays on your phone and watch").font(Ink.note(12)).foregroundStyle(.white.opacity(0.5)).padding(.top, 34)
        }.padding(.top, 312)
    }

    /// Фигура экрана. Лучи обновляем через кадр: они мягкие и медленные, а гифка заметно легче.
    func figure(_ i: Int, _ figure: Figure) -> some View {
        let born = i == 0 ? -1.3 : Self.go[i - 1], time = (t - born) * Page.speed + 2.2, half = floor((t - born) * fps / 2 + 0.01) * 2 / fps * Page.speed + 2.2
        return Canvas { c, _ in
            let (k, y) = figure.place
            c.translateBy(x: 201 - 201 * k, y: y - 201 * k); c.scaleBy(x: k, y: k)
            func world(_ t: Double) -> World { var w = figure.world(t); w.rays = nil; for i in w.slabs.indices { w.slabs[i].fine = 12; w.slabs[i].shades = 24 }; return w }
            if let r = figure.world(half).rays { drawWorld(c, middle: World([], rays: r), samples: [World([])], unit: 402) }
            drawWorld(c, middle: world(time), samples: (0..<5).map { world(time + ((Double($0) + 0.5) / 5 - 0.5) * 0.5 / fps) }, unit: 402)
        }.frame(width: Self.W, height: Self.H)
    }

    func dive<V: View>(_ v: V, _ away: Double, _ far: Double = 0.16, _ anchor: UnitPoint = .center) -> some View { v.scaleEffect(1 + far * away, anchor: anchor).blur(radius: 24 * away).opacity(1 - away) }

    @ViewBuilder func page(_ i: Int) -> some View {
        switch i { case 0: hello(); case 1: name(); case 2: moodList(); case 3: sections(); default: summary() }
    }

    func keyboard() -> some View {
        let up = glide(t - Self.go[0] - 1, 0.5) - glide(t - Self.go[1], 0.5), top = 546.0
        return ZStack(alignment: .topLeading) {
            Image(decorative: upper, scale: 3); Image(decorative: lower, scale: 3).opacity(glide(t - Self.keys[0].at - 0.08, 0.14))
            ForEach(0..<Self.keys.count, id: \.self) { i in
                let k = Self.keys[i], p = soft(k.at - 0.07, k.at, self.t) * (1 - soft(k.at + 0.05, k.at + 0.24, self.t))
                RoundedRectangle(cornerRadius: 8.5, style: .continuous).fill(.white.opacity(0.34 * p)).frame(width: 33.5, height: 43).offset(x: k.spot.x - 16.75, y: k.spot.y - 21.5 - 0.6)
            }
        }
        .frame(width: Self.W, height: Self.H, alignment: .topLeading)
        .mask(alignment: .topLeading) { UnevenRoundedRectangle(topLeadingRadius: 36, bottomLeadingRadius: 62, bottomTrailingRadius: 62, topTrailingRadius: 36, style: .continuous).frame(width: Self.W, height: Self.H - top).offset(y: top) }
        .offset(y: (Self.H - top + 8) * (1 - up))
    }

    var finger: Finger {
        let button = Self.go.enumerated().map { i, at in (at, CGPoint(x: 236, y: Self.faces[i].y + 4)) }
        let rows = Self.moods.map { at, m in (at, CGPoint(x: 210, y: 347 + 60 * Double(Mood.allCases.firstIndex(of: m)!))) }
        let all = button + rows + Self.keys.map { ($0.at, CGPoint(x: $0.spot.x, y: $0.spot.y + 6)) } + [(Self.extra.at, CGPoint(x: 319, y: 578))]
        for (at, p) in all where abs(t - at) < 0.36 {
            let quick = Self.keys.contains { $0.at == at }, a = quick ? 0.12 : 0.34, b = quick ? 0.13 : 0.3
            let seen = soft(at - a, at - 0.05, t) * (1 - soft(at + 0.02, at + b, t))
            if seen > 0.003 { return Finger(at: p, seen: seen, press: soft(at - 0.16, at - 0.03, t) * (1 - soft(at, at + 0.2, t))) }
        }
        return Finger()
    }

    var body: some View {
        let k = Self.go.filter { $0 <= t }.count, last = glide(t - Self.go[4], 0.42), f = finger
        let skip = glide(t - Self.go[0], 0.4) - glide(t - Self.go[3], 0.4)
        return ZStack(alignment: .topLeading) {
            Color.black
            if t >= Self.feed {
                Stage(quotes: [quote], position: follower.position, age: follower.age, time: t - Self.feed + 2, samples: 9, phone: true).frame(width: Self.W, height: Self.H)
                HStack(spacing: 4) {
                    ForEach(Language.allCases) { l in Text(l.rawValue.uppercased()).font(.system(size: 13, weight: .semibold).width(.condensed)).foregroundStyle(.white.opacity(l == .en ? 0.85 : 0.35)).frame(width: 44, height: 44) }
                    Glint().fill(.white.opacity(0.45)).frame(width: 16, height: 16).frame(width: 44, height: 44)
                }.opacity(glide(t - Self.feed, 0.6)).frame(width: Self.W, height: Self.H, alignment: .bottom)
            }
            if last < 0.998 {
                dive(ZStack(alignment: .topLeading) {
                    ForEach([k - 1, k].filter { (0..<5).contains($0) && self.away($0) < 0.998 }, id: \.self) { i in
                        ZStack(alignment: .top) {
                            if let g = Self.figures[i] { self.dive(self.figure(i, g), self.away(i), 0.9, UnitPoint(x: 0.5, y: g.place.y / 874)) }
                            self.dive(self.page(i).frame(width: Self.W, height: Self.H, alignment: .top), self.away(i))
                        }
                    }
                    Canvas { c, _ in self.buoy.draw(c, x: 201) }.frame(width: Self.W, height: Self.H)
                    Text("Skip").font(Ink.note(14)).foregroundStyle(.white.opacity(0.6)).frame(width: 130, height: 44).position(x: Self.W - 76, y: 48).opacity(skip)
                    if t > Self.go[0] + 1, t < Self.go[1] + 0.9 { keyboard() }
                }.frame(width: Self.W, height: Self.H), last)
            }
            Canvas { c, _ in
                guard f.seen > 0.003 else { return }
                let r = 26 * (1.35 - 0.35 * f.press), box = CGRect(x: f.at.x - r, y: f.at.y - r, width: 2 * r, height: 2 * r)
                var g = c; g.opacity = f.seen
                var s = g; s.addFilter(.shadow(color: Color(red: 0.12, green: 0.06, blue: 0.35, opacity: 0.55), radius: 8, y: 4))
                s.fill(Path(ellipseIn: box), with: .color(.white.opacity(0.30 + 0.22 * f.press)))
                g.stroke(Path(ellipseIn: box.insetBy(dx: 1.2, dy: 1.2)), with: .color(.white.opacity(0.95)), lineWidth: 2.4)
            }.frame(width: Self.W, height: Self.H)
        }.frame(width: Self.W, height: Self.H).clipped()
    }

    /// Кадры экрана: работу делят несколько процессов, пружины каждый считает с самого начала.
    static func screens(_ start: String, _ keys: String, _ part: Int, _ parts: Int) {
        let s = Setup(start, load(keys + "/kU.png"), load(keys + "/kL.png")), only = ProcessInfo.processInfo.environment["AT"]?.split(separator: ",").map { Int(Double($0)! * fps) }
        for i in 0..<Int(length * fps) {
            if i > 0 { s.step() }
            guard only?.contains(i) ?? (i / 4 % parts == part), !FileManager.default.fileExists(atPath: file("setup", i).path) else { continue }
            autoreleasepool {
                let r = ImageRenderer(content: s.body); r.scale = Hero.k; r.isOpaque = true
                try! NSBitmapImageRep(cgImage: r.cgImage!).representation(using: .png, properties: [:])!.write(to: file("setup", i), options: .atomic)
            }
        }
    }
}

/// Блок «Часы и кольцо» 2800×1574, круг 12 секунд: искра на часах оборачивается дважды, кольцо предметов один раз.
@MainActor enum Dial {
    nonisolated static let W = 2800, H = 1574, seconds = 12.0
    nonisolated static let beads = ["heart", "comma", "planet", "bolt", "mask", "key", "flower", "coin", "rocket", "cat", "star", "drop", "gear", "bell", "cherry", "crown", "lotus", "fish"]
    static let screen = CGRect(x: 298, y: 336.09, width: 756.36, height: 901.82)
    static let words: Path = {
        var out = Path()
        for (i, line) in ["Set me up", "on your phone"].enumerated() { let o = Outline(line, size: 17, weight: .bold, width: .expanded); out.addPath(o.path, transform: CGAffineTransform(translationX: -o.width / 2, y: Double(i) * 17 * 1.25)) }
        return out
    }()
    static func watch(_ i: Int) -> some View {
        let t = Double(i) / fps, k = 52.0 / 124, n = 5
        return Canvas { c, s in
            var g = c; g.translateBy(x: s.width / 2 - 201 * k, y: s.height * 0.39 - 282 * k); g.scaleBy(x: k, y: k)
            Hero.rays(g, (Double(i / 2 * 2) / fps).truncatingRemainder(dividingBy: Hero.seconds), reach: 208 * 1.2 / k)
            drawWorld(g, middle: Hero.spark(t), samples: (0..<n).map { Hero.spark(t + ((Double($0) + 0.5) / Double(n) - 0.5) * 0.5 / fps) }, unit: 208 / k)
            var ink = c; ink.translateBy(x: s.width / 2, y: s.height * 0.80); ink.fill(words, with: .color(.white))
        }.frame(width: 208, height: 248)
        .mask { RoundedRectangle(cornerRadius: 44, style: .continuous).padding(9).blur(radius: 8) }      // к краю стекла лучи гаснут мягко, как на макете
        .background(.black)
    }
    static func ring(_ t: Double) -> some View {
        Canvas { c, _ in
            for (i, b) in beads.enumerated() {
                func world(_ t: Double) -> World {
                    let a = Double(i) / Double(beads.count) * 2 * .pi - .pi / 2 + 2 * .pi * t / seconds, u = 4 * .pi * t / seconds, k = Double(i)
                    let r = 250.0, tilt = 0.14 + 0.16 * (sin(u + k * 1.7) - sin(k * 1.7)), yaw = 0.4 * sin(u + k)
                    return World(Things.all[b]!.put(CGPoint(x: 349 + r * cos(a), y: 393 + r * sin(a)), 44, turn: 0, rx: tilt, ry: yaw, rz: a + .pi / 2, light: 0.2 + 0.4 * (yaw - 0.4 * sin(k)), spread: 0.06).map { var s = $0; s.fine = 12; s.shades = 24; return s }, halo: 0.2)
                }
                drawWorld(c, middle: world(t), samples: (0..<4).map { world(t + ((Double($0) + 0.5) / 4 - 0.5) * 0.5 / fps) }, unit: 80)
            }
        }.frame(width: 698, height: 787).background(.black)
    }
    static func frames(_ case_: CGImage, _ from: Int, _ count: Int) {
        let c = context(W, H), grow = 945.45 / 635.45, k = 945.45 / 0.928571, n = 1040 / 0.65
        c.translateBy(x: 0, y: Double(H)); c.scaleBy(x: 1, y: -1); c.interpolationQuality = .high
        func put(_ image: CGImage, _ r: CGRect) { c.saveGState(); c.translateBy(x: r.minX, y: r.maxY); c.scaleBy(x: 1, y: -1); c.draw(image, in: CGRect(origin: .zero, size: r.size)); c.restoreGState() }
        var place = CGAffineTransform(a: grow, b: 0, c: 0, d: grow, tx: 225.27 - 380 * grow, ty: 267 - 438 * grow)
        let outline = caseOutline.copy(using: &place)!
        for i in from..<min(from + count, Int(seconds * fps)) {
            autoreleasepool {
                c.setFillColor(CGColor(colorSpace: space, components: [0, 0, 0, 1])!); c.fill(CGRect(x: 0, y: 0, width: W, height: H))
                c.setFillColor(CGColor(colorSpace: space, components: [0.121569, 0.454902, 1, 1])!); c.fill(CGRect(x: 0, y: 0, width: 1396, height: H))
                let a = ImageRenderer(content: watch(i)); a.scale = 756.36 / 208; let b = ImageRenderer(content: ring(Double(i) / fps)); b.scale = 2
                // Чёрная подложка чуть шире экрана: иначе между ним и корпусом просвечивает фон.
                c.setFillColor(CGColor(colorSpace: space, components: [0, 0, 0, 1])!); c.addPath(RoundedRectangle(cornerRadius: 186, style: .continuous).path(in: screen.insetBy(dx: -5, dy: -5)).cgPath); c.fillPath()
                c.saveGState(); c.addPath(RoundedRectangle(cornerRadius: 181.8, style: .continuous).path(in: screen).cgPath); c.clip(); put(a.cgImage!, screen); c.restoreGState()
                c.saveGState(); c.addPath(outline); c.clip(); put(case_, CGRect(x: 225.27 - 0.0571429 * k, y: 267 - 0.175 * n, width: k, height: n)); c.restoreGState()
                put(b.cgImage!, CGRect(x: 1404, y: 0, width: 1396, height: H))
                FileHandle.standardOutput.write(Data(bytesNoCopy: c.data!, count: W * H * 4, deallocator: .none))
            }
        }
    }
}
