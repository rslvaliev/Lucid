import SwiftUI

/// Цвет стеклянной кнопки.
enum Hue { case violet, blue, magenta, orange
    var tint: Tint { switch self { case .violet: .violet; case .blue: .blue; case .magenta: .magenta; case .orange: .orange } }
}

/// Стеклянная плита, которая парит в воздухе. Вся её механика без рисования.
/// Палец наклоняет плиту под собой. После нажатия она один раз переворачивается, и на обороте уже новая надпись.
final class Buoy {
    struct Face: Equatable { var title: String, hue: Hue }

    private(set) var faces: [Face]               // грань номер i смотрит на нас после i переворотов
    private var goal = Spring(), roll = Spring() // сколько переворотов сделано: цель тоже плавная, поэтому разгон мягкий
    private var push = Spring()                  // насколько плита вдавлена
    private var leanX = Spring(), leanY = Spring()       // куда наклонил палец
    private var way = Spring(), seat = Spring()  // высота на экране: куда едем и где сейчас
    private var finger: CGPoint?                 // -1...1 от середины
    private var last: Double?, now = 0.0
    private var bursts: [Double] = []            // когда нажимали
    private var fresh = false                    // переворот уже начат нажатием и ждёт новую надпись
    let calm: Bool, size: CGSize
    var height: Double { seat.x }

    static let rest = 0.52                       // наклон покоя: снизу видна толщина стекла

    /// Значение, которое догоняет цель плавно и без отскока.
    private struct Spring {
        var x = 0.0, v = 0.0
        mutating func go(to target: Double, _ stiffness: Double, _ dt: Double) {
            var a = x, b = v
            Follower.spring(&a, &b, to: target, stiffness, dt)
            x = a; v = b
        }
    }

    init(_ face: Face, size: CGSize, calm: Bool = false) { faces = [face]; self.size = size; self.calm = calm }

    func hold(_ p: CGPoint?) { finger = p }

    /// Нажали: вспышка и переворот. Если следом придёт новая надпись, она окажется на обороте.
    func tap() {
        finger = nil
        guard !calm else { return }
        bursts = bursts.suffix(2) + [now]
        faces.append(faces.last!); fresh = true
    }

    func show(_ face: Face) {
        guard face != faces.last else { return }
        if calm { faces = [face] }
        else if fresh { faces[faces.count - 1] = face }
        else { faces.append(face) }
        fresh = false
    }

    /// `place`: высота, на которой плита должна стоять. Едет она сама, без анимаций системы:
    /// те сбиваются, когда в этот же миг закрывается клавиатура, и плита прыгает вперёд и назад.
    func step(to time: Double, place: Double = 0) {
        if last == nil { way.x = place; seat.x = place }
        let dt = min(max(time - (last ?? time), 0), 0.05)
        last = time; now += dt
        goal.go(to: Double(faces.count - 1), 16, dt)
        roll.go(to: goal.x, 7.2, dt)
        way.go(to: place, 16, dt)
        seat.go(to: way.x, 8.5, dt)
        push.go(to: finger == nil ? 0 : 1, finger == nil ? 9 : 18, dt)
        leanX.go(to: Double(finger?.x ?? 0), 13, dt)
        leanY.go(to: Double(finger?.y ?? 0), 13, dt)
        if roll.x > Double(faces.count - 1) - 0.8 { fresh = false }
    }

    /// Плита `back` секунд назад: из нескольких таких снимков складывается смаз движения.
    private func pose(_ c: CGPoint, back: Double = 0) -> Slab {
        let t = now - back, float = calm ? 0 : 1 - 0.75 * push.x
        let turns = roll.x - roll.v * back
        let y = float * (5.0 * sin(1.25 * t) + 1.8 * sin(2.05 * t + 1)) + 5 * push.x
        // Посреди переворота плита чуть приподнимается, чтобы прокрутиться над своим местом.
        let hop = pow(sin(.pi * (turns - floor(turns))), 2)
        return Slab(shape: Self.pill(size.height / size.width), tint: tint(turns), at: CGPoint(x: c.x, y: c.y + y - 10 * hop),
                    size: size.width / 2 * (1 - 0.045 * push.x + 0.03 * hop),
                    rx: Self.rest + .pi * turns + float * 0.09 * sin(0.95 * t + 0.6) - 0.28 * leanY.x,
                    ry: 0.03 + float * 0.10 * sin(0.72 * t) + 0.16 * leanX.x, rz: float * 0.012 * sin(0.83 * t + 2),
                    depth: 0.10, light: 3.6 + float * 0.35 * sin(0.6 * t) + 0.5 * leanX.x, fine: 8, shades: 24)
    }

    private func tint(_ turns: Double) -> Tint {
        let i = min(max(Int(turns), 0), faces.count - 1), j = min(i + 1, faces.count - 1)
        return faces[i].hue == faces[j].hue ? faces[i].hue.tint : .mix(faces[i].hue.tint, faces[j].hue.tint, ease(turns - Double(i)))
    }

    private static func pill(_ h: Double) -> Shape2D.Contours {
        [[(1 - h, 0.0, 0.0), (h - 1, 0.0, 1.0), (h - 1, 0.0, 2.0), (1 - h, 0.0, 3.0)].flatMap { x, y, q in
            (0...18).map { i in let a = (q + Double(i) / 18) * .pi / 2; return CGPoint(x: x + h * cos(a), y: y + h * sin(a)) }
        }]
    }

    struct Shot { var world: World, samples: [World], back: World?, front: World?, text: CGAffineTransform, face: Face, ink: Double, lift: Double, hue: Tint }

    func shot(_ c: CGPoint) -> Shot {
        let slab = pose(c), path = abs(roll.v) * .pi * size.height / 2 / 110
        let n = min(max(Int((path / 0.9).rounded(.up)), 1), 5)
        let samples = (0..<n).map { World([pose(c, back: Double($0) / Double(n) / 110)]) }
        // Надпись лежит на передней грани и поворачивается вместе с ней.
        let turned = cos(slab.rx) * cos(slab.ry), up = turned >= 0 ? 1.0 : -1.0, near = slab.depth / 2 * up
        func p(_ x: Double, _ y: Double) -> CGPoint {
            let x1 = x * cos(slab.rz) - y * sin(slab.rz), y1 = x * sin(slab.rz) + y * cos(slab.rz)
            let y2 = y1 * cos(slab.rx) - near * sin(slab.rx), z2 = y1 * sin(slab.rx) + near * cos(slab.rx)
            let k = slab.size * 3.6 / (3.6 - (z2 * cos(slab.ry) - x1 * sin(slab.ry)))
            return CGPoint(x: slab.at.x + (x1 * cos(slab.ry) + z2 * sin(slab.ry)) * k, y: slab.at.y + y2 * k)
        }
        let o = p(0, 0), e = 0.02, u = p(e, 0), v = p(0, e * up), one = e * size.width / 2, flat = cos(Self.rest)
        let text = CGAffineTransform(a: (u.x - o.x) / one, b: (u.y - o.y) / one, c: (v.x - o.x) / one / flat, d: (v.y - o.y) / one / flat, tx: o.x, ty: o.y)
        let side = min(max(Int((slab.rx / .pi + 0.5).rounded(.down)), 0), faces.count - 1)

        var shards: [Slab] = [], flare = 0.0
        for (b, at) in bursts.enumerated() {
            let t = now - at
            guard t < 2.6 else { continue }
            flare += (1 - exp(-t / 0.08)) * exp(-t / 0.42)
            for i in 0..<14 where t < 1.5 {
                func r(_ k: Double) -> Double { let s = sin(Double(i * 7 + b * 31) * 12.9898 + k * 78.233) * 43758.5453; return s - floor(s) }
                // Осколки света срываются с кромки и плавно останавливаются, вращаясь.
                let x = (Double(i) + 0.5) / 14 * 2 - 1 + 0.1 * (r(1) - 0.5), dir = i % 2 == 0 ? -1.0 : 1.0, far = 1 - exp(-3.4 * t), life = 1 - t / 1.5
                let dx = (30 + 46 * r(2)) * x, dy = dir * (34 + 62 * r(3))
                shards.append(Slab(shape: Shape2D.glint, tint: i % 3 == 0 ? .pearl : slab.tint,
                                   at: CGPoint(x: c.x + x * size.width * 0.46 + dx * far, y: c.y + dir * size.height * 0.2 + dy * far - 10 * t),
                                   size: (6 + 8 * r(4)) * (0.5 + 0.5 * life), rx: 0.4 + t * (1 + r(5)), ry: r(6) * 6 + t * 3.2, rz: r(7) + t * dir,
                                   depth: 0.2, light: r(8) * 6, alpha: life * life * (1 - exp(-t / 0.05)), z: r(9) < 0.6 ? -1 : 1))
            }
        }
        let rays = flare > 0.004 ? Rays(from: CGPoint(x: c.x, y: slab.at.y), length: size.width * 0.68, count: 12, tints: [slab.tint], t: now * 1.6, strength: min(flare, 1)) : nil
        let behind = shards.filter { $0.z < 0 }, over = shards.filter { $0.z > 0 }
        return Shot(world: World([slab], halo: 0), samples: samples, back: behind.isEmpty && rays == nil ? nil : World(behind, halo: 0.5, rays: rays),
                    front: over.isEmpty ? nil : World(over, halo: 0.5), text: text, face: faces[side], ink: ease(abs(turned) * 2.2), lift: c.y - slab.at.y, hue: slab.tint)
    }

    /// `x`: середина плиты по ширине, высоту плита знает сама.
    func draw(_ g: GraphicsContext, x: Double, scale: Double = 1) {
        var g = g
        g.translateBy(x: x, y: seat.x)
        g.scaleBy(x: scale, y: scale)
        let c = CGPoint.zero, shot = shot(c), w = size.width, h = size.height
        // Отсвет на «полу»: чем выше плита, тем он шире и слабее. По нему видно, что она висит.
        var floor = g
        floor.addFilter(.blur(radius: 11 + 0.5 * shot.lift))
        let wide = w * (0.62 + 0.012 * shot.lift)
        floor.fill(Path(ellipseIn: CGRect(x: c.x - wide / 2, y: c.y + h * 0.86, width: wide, height: 11)), with: .color(shot.hue.main.opacity(0.55 - 0.022 * shot.lift)))
        var glow = g
        glow.addFilter(.blur(radius: 24))
        glow.fill(Path(roundedRect: CGRect(x: c.x - w * 0.43, y: shot.world.slabs[0].at.y - h * 0.4, width: w * 0.86, height: h * 0.8), cornerRadius: h * 0.4), with: .color(shot.hue.main.opacity(0.42 + 0.2 * push.x)))

        if let b = shot.back { drawWorld(g, middle: b, samples: [b], unit: w * 0.5) }
        drawWorld(g, middle: shot.world, samples: shot.samples, unit: 190)
        var ink = g
        ink.opacity = shot.ink
        ink.concatenate(shot.text)
        ink.draw(Text(shot.face.title).font(.system(size: 19, weight: .bold).width(.expanded)).foregroundStyle(.white), at: .zero)
        if let f = shot.front { drawWorld(g, middle: f, samples: [f], unit: w * 0.5) }
    }
}

/// Главная кнопка. Она одна на все экраны настройки: меняет место, цвет и надпись, но никогда не исчезает.
struct GlassButton: View {
    let face: Buoy.Face, spot: CGPoint, scale: Double, action: () -> Void
    @State private var buoy: Buoy
    @State private var touches = 0
    @State private var taps = 0
    @GestureState private var down = false

    static let size = CGSize(width: 350, height: 72)

    /// `y`: высота середины кнопки на экране размером `room`.
    init(_ title: String, _ hue: Hue, y: Double, in room: CGSize, calm: Bool, action: @escaping () -> Void) {
        face = .init(title: title, hue: hue); self.action = action
        spot = CGPoint(x: room.width / 2, y: y); scale = min(1, room.width / 402)
        _buoy = State(initialValue: Buoy(.init(title: title, hue: hue), size: Self.size, calm: calm))
    }

    var body: some View {
        Color.clear
            .frame(width: Self.size.width, height: Self.size.height)
            .contentShape(Capsule())
            .gesture(press)
            .accessibilityElement()
            .accessibilityLabel(face.title)
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { go() }
            .scaleEffect(scale)
            .position(spot)
            .background {
                // Холст во весь экран и стоит на месте: движется только то, что на нём нарисовано.
                TimelineView(.animation) { line in
                    let _ = buoy.step(to: line.date.timeIntervalSinceReferenceDate, place: spot.y)
                    Canvas { g, s in
                        _ = line.date
                        // Система обрезает слой по нарисованному. Лучи от нажатия резко меняли бы его размер, а закрытие клавиатуры
                        // превращало бы это в рывок. Две невидимые точки по углам держат слой всегда во весь экран.
                        for p in [CGPoint.zero, CGPoint(x: s.width - 1, y: s.height - 1)] { g.fill(Path(CGRect(origin: p, size: CGSize(width: 1, height: 1))), with: .color(.white.opacity(0.004))) }
                        buoy.draw(g, x: spot.x, scale: scale)
                    }
                }
                .allowsHitTesting(false).accessibilityHidden(true)
            }
            .onChange(of: face) { _, new in buoy.show(new) }
            .onChange(of: down) { _, now in if now { touches += 1 } else { DispatchQueue.main.async { buoy.hold(nil) } } }
            .sensoryFeedback(.impact(flexibility: .soft, intensity: 0.6), trigger: touches)
            .sensoryFeedback(.impact(flexibility: .rigid, intensity: 0.9), trigger: taps)
    }

    private var press: some Gesture {
        DragGesture(minimumDistance: 0)
            .updating($down) { _, d, _ in d = true }
            .onChanged { g in buoy.hold(inside(g.location) ? at(g.location) : nil) }
            .onEnded { g in if inside(g.location) { go() } }
    }

    private func go() { taps += 1; buoy.tap(); action() }
    private func inside(_ p: CGPoint) -> Bool { CGRect(origin: .zero, size: Self.size).insetBy(dx: -24, dy: -30).contains(p) }
    private func at(_ p: CGPoint) -> CGPoint {
        CGPoint(x: min(max(p.x / Self.size.width * 2 - 1, -1), 1), y: min(max(p.y / Self.size.height * 2 - 1, -1), 1))
    }
}
