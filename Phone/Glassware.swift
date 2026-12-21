import SwiftUI

/// Шрифт настройки и профиля: широкий жирный SF.
enum Ink {
    static func bold(_ size: CGFloat) -> Font { .system(size: size, weight: .bold).width(.expanded) }
    static func huge(_ size: CGFloat) -> Font { .system(size: size, weight: .black).width(.expanded) }
    static func note(_ size: CGFloat) -> Font { .system(size: size, weight: .medium).width(.expanded) }
}

/// Мелкая текстовая кнопка чуть уходит вглубь, без отскока.
struct Press: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.opacity(configuration.isPressed ? 0.5 : 1).scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.smooth(duration: 0.2), value: configuration.isPressed)
    }
}

/// Предмет секции. Невыбранный серый и стоит, выбранный загорается, делает оборот и дальше тихо покачивается.
struct Charm: View {
    let thing: String, on: Bool, calm: Bool
    @State private var sway = Sway()
    @State private var idle = true

    private final class Sway {
        private var lit = 0.0, litV = 0.0, spin = 0.0, spinV = 0.0, turns = 0.0, was: Bool?, last: Double?, t = 0.0
        func step(_ on: Bool, _ time: Double) -> (ry: Double, rx: Double) {
            let dt = min(max(time - (last ?? time), 0), 0.05)
            last = time; t += dt
            if let was, on, !was { turns += 1 }
            if was == nil { lit = on ? 1 : 0 }
            was = on
            Follower.spring(&lit, &litV, to: on ? 1 : 0, 5, dt)
            Follower.spring(&spin, &spinV, to: turns * 2 * .pi, 5, dt)
            return (0.38 + spin + lit * 0.34 * sin(1.1 * t), 0.12 + lit * 0.10 * sin(0.8 * t + 1))
        }
    }

    var body: some View {
        TimelineView(.animation(paused: calm || (idle && !on))) { line in
            let turn = calm ? (ry: 0.38, rx: 0.12) : sway.step(on, line.date.timeIntervalSinceReferenceDate)
            Canvas { c, s in
                guard let t = Things.all[thing] else { return }
                let w = World(t.put(CGPoint(x: s.width / 2, y: s.height / 2), s.width * 0.31, turn: 0, rx: turn.rx, ry: turn.ry, light: 0.2), halo: 0.45)
                drawWorld(c, middle: w, samples: [w], unit: s.width * 1.56)
            }
        }
        .saturation(on ? 1 : 0).opacity(on ? 1 : 0.38)
        .animation(.smooth(duration: 0.45), value: on)
        .accessibilityHidden(true)
        .task(id: on) {
            // Погасший предмет сначала плавно останавливается и только потом перестаёт рисоваться.
            if on { idle = false } else { try? await Task.sleep(for: .seconds(1.5)); if !Task.isCancelled { idle = true } }
        }
    }
}

/// Все секции: нажал, и фигура загорелась.
struct SectionGrid: View {
    let profile: Profile, language: Language, calm: Bool
    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0, alignment: .top), count: 3), spacing: 6) {
            ForEach(Section.allCases) { s in
                let on = profile.sections.contains(s)
                Button { profile.toggle(s) } label: {
                    VStack(spacing: -2) {
                        Charm(thing: s.thing, on: on, calm: calm).frame(width: 84, height: 84)
                        Text(s.name(language)).font(.system(size: 12, weight: .semibold).width(.expanded)).multilineTextAlignment(.center)
                            .foregroundStyle(.white.opacity(on ? 1 : 0.5)).frame(maxWidth: .infinity, minHeight: 32, alignment: .top)
                            .animation(.smooth(duration: 0.45), value: on)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(Press())
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .sensoryFeedback(.selection, trigger: profile.sections)
    }
}

/// Имя прямо на экране, без рамки.
struct NameInput: View {
    @Bindable var profile: Profile
    let language: Language, hue: Hue
    var done: () -> Void = {}
    var body: some View {
        TextField("", text: $profile.name, prompt: Text(language == .ru ? "Имя" : "Name").foregroundStyle(.white.opacity(0.3)))
            .font(Ink.bold(34)).foregroundStyle(.white).tint(hue.tint.main).multilineTextAlignment(.center)
            .minimumScaleFactor(0.5)
            .textContentType(.givenName).textInputAutocapitalization(.words).autocorrectionDisabled().submitLabel(.done)
            .onSubmit(done)
            .frame(height: 48)
            .accessibilityLabel(language == .ru ? "Имя" : "Name")
    }
}

/// Главная фигура экрана.
enum Figure { case spark, speech, heart, gift, small
    /// Место на экране 402×874 и размер: мир нарисован в квадрате 402×402.
    var place: (k: Double, y: Double) {
        switch self { case .spark: (1, 282); case .speech: (0.66, 168); case .heart: (0.56, 172); case .gift: (0.72, 180); case .small: (0.25, 90) }
    }

    func world(_ t: Double) -> World {
        let o = CGPoint(x: 201, y: 201 + 6 * sin(1.1 * t))
        func thing(_ name: String, _ rays: [Tint]) -> World {
            World(Things.all[name]!.put(o, 108, turn: 0, rx: 0.12 + 0.12 * sin(0.8 * t), ry: 0.48 * sin(0.6 * t + 0.4), light: 0.2 + 0.5 * sin(0.45 * t)), halo: 0.5,
                  rays: Rays(from: o, length: 480, count: 12, tints: rays, t: t, strength: 0.55))
        }
        switch self {
        case .spark: return Worlds.spark(o, size: 124, reach: 480, glow: 0.8, t)
        case .small: return Worlds.spark(o, size: 124, reach: 900, glow: 0.6, t)
        case .speech: return thing("speech", [.blue, .cyan])
        case .gift: return thing("gift", [.magenta, .violet])
        case .heart: return Worlds.heart(CGSize(width: 402, height: 402), t)
        }
    }
}

/// Рисует фигуру во весь экран, чтобы лучи уходили до краёв.
struct FigureField: View {
    let figure: Figure, calm: Bool
    @State private var since = Date.now
    var body: some View {
        TimelineView(.animation(paused: calm)) { line in
            let t = calm ? 2.2 : line.date.timeIntervalSince(since) * Page.speed + 2.2
            Canvas { c, s in
                let (k, y) = figure.place, fit = min(s.width / 402, s.height / 874), z = k * fit
                c.translateBy(x: s.width / 2 - 201 * z, y: y * s.height / 874 - 201 * z)
                c.scaleBy(x: z, y: z)
                let w = figure.world(t)
                drawWorld(c, middle: w, samples: [w], unit: 402)
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false).accessibilityHidden(true)
    }
}

/// Смена страниц как в ленте: старая летит на тебя, расплывается и гаснет, новая приходит из черноты.
private struct Dive: ViewModifier {
    let away: Double, far: Double, anchor: UnitPoint
    func body(content: Content) -> some View { content.scaleEffect(1 + far * away, anchor: anchor).blur(radius: 24 * away).opacity(1 - away) }
}
extension AnyTransition {
    static func dive(_ far: Double = 0.16, _ anchor: UnitPoint = .center) -> AnyTransition {
        let t = AnyTransition.modifier(active: Dive(away: 1, far: far, anchor: anchor), identity: Dive(away: 0, far: far, anchor: anchor))
        return .asymmetric(insertion: t.animation(.smooth(duration: 0.7).delay(0.24)), removal: t.animation(.smooth(duration: 0.42)))
    }
}

/// Искра с иконки, плоская.
struct Glint: Shape {
    func path(in r: CGRect) -> Path {
        Path { $0.addLines(Shape2D.glint[0].map { CGPoint(x: r.midX + $0.x * r.width / 2, y: r.midY + $0.y * r.height / 2) }); $0.closeSubpath() }
    }
}

/// Прокрутка на весь экран. Система иногда сама добавляет ей отступы под вырез и нижнюю полоску: картинка съезжает вниз,
/// а области нажатия остаются на месте, и кнопки не срабатывают. Отступы у нас свои, поэтому системные выключаем.
/// Отскок у края тоже выключен: разогнанный список плавно тормозит ровно у конца.
struct Flush: UIViewRepresentable {
    final class Pin: UIView {
        private weak var list: UIScrollView?
        private var link: CADisplayLink?
        private var end = 0.0, gap = 0.0, speed = 0.0, pull = 0.0, since = 0.0

        override func didMoveToWindow() { super.didMoveToWindow(); if window == nil { rest() }; hold() }
        override func layoutSubviews() { super.layoutSubviews(); hold() }

        func hold() {
            var up = superview
            while let v = up, !(v is UIScrollView) { up = v.superview }
            guard let found = up as? UIScrollView else { return }
            if found.contentInsetAdjustmentBehavior != .never { found.contentInsetAdjustmentBehavior = .never }
            if found.bounces { found.bounces = false }
            if found !== list { list = found; found.panGestureRecognizer.addTarget(self, action: #selector(drag)) }
        }

        @objc private func drag(_ pan: UIPanGestureRecognizer) {
            guard let list else { return }
            if pan.state == .began { rest() }
            guard pan.state == .ended else { return }
            let x = list.contentOffset.y, v = -pan.velocity(in: list).y, low = max(0, list.contentSize.height - list.bounds.height)
            // Куда список докатился бы сам. Если не до края, пусть катится как обычно.
            let reach = x + v / 1000 / (1 - list.decelerationRate.rawValue)
            guard reach > low || reach < 0 else { return }
            end = reach > low ? low : 0; gap = x - end; speed = v
            guard abs(gap) > 1 else { return }
            // Скорость подхватываем с пальца. Такая жёсткость гасит её ровно к краю и не даёт его перелететь.
            pull = max(6, abs(v / gap)); since = CACurrentMediaTime()
            link = CADisplayLink(target: self, selector: #selector(glide))
            link?.preferredFrameRateRange = .init(minimum: 60, maximum: 120, preferred: 120)
            link?.add(to: .main, forMode: .common)
        }

        @objc private func glide(_ link: CADisplayLink) {
            guard let list, !list.isTracking else { return rest() }
            let t = max(0, link.targetTimestamp - since), left = (gap + (speed + pull * gap) * t) * exp(-pull * t)
            list.setContentOffset(CGPoint(x: 0, y: abs(left) < 0.3 ? end : end + left), animated: false)
            if abs(left) < 0.3 { rest() }
        }

        private func rest() { link?.invalidate(); link = nil }
    }
    func makeUIView(context: Context) -> Pin { let v = Pin(); v.isUserInteractionEnabled = false; return v }
    func updateUIView(_ v: Pin, context: Context) { v.hold() }
}

/// Список сверху и снизу растворяется в черноте. Доли высоты экрана.
func fade(_ top: Double, _ full: Double, _ low: Double, _ end: Double) -> LinearGradient {
    LinearGradient(stops: [.init(color: .clear, location: top), .init(color: .black, location: full), .init(color: .black, location: low), .init(color: .clear, location: end)], startPoint: .top, endPoint: .bottom)
}
