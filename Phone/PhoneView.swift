import SwiftUI

/// Lucid на телефоне. Картинку рисует та же `Stage`, что и на часах, здесь пальцы, наклон, язык и профиль.
struct PhoneView: View {
    @State private var fate: Fate
    @State private var deck: [Quote]             // что листаем: урок, если он нужен, и колода
    @State private var shown: [Quote]            // то же самое на выбранном языке
    @State private var profile: Profile
    @State private var cover: Cover?             // что лежит поверх ленты
    @State private var hidden: Bool              // лента полностью закрыта и отдыхает
    @State private var before: Set<Section> = [] // секции, с которыми открыли профиль
    @State private var hand: Hand
    @State private var follower = Follower()
    @State private var lean = Lean()
    @State private var openedAt = Date.now
    @State private var parting: Quote?           // текст на прежнем языке
    @State private var switchedAt = Date.distantPast
    @State private var away: Bool               // стоим в черноте: приложение в фоне или лента ещё не открыта
    @State private var room = CGSize.zero
    @AppStorage("taught") private var taught = false
    @AppStorage("language") private var language = Language.system
    @GestureState private var pressing = false
    @Environment(\.scenePhase) private var phase
    @Environment(\.accessibilityReduceMotion) private var calm

    private let light = UIImpactFeedbackGenerator(style: .soft), click = UISelectionFeedbackGenerator()

    private enum Cover { case welcome, profile }

    init() {
        let profile = Profile(), fate = Fate.load(book: QuoteBook.translated, favour: profile.favour)
        let deck = (UserDefaults.standard.bool(forKey: "taught") ? [] : [Self.lesson()]) + fate.quotes
        let spoken = UserDefaults.standard.string(forKey: "language").flatMap(Language.init) ?? .system
        _fate = State(initialValue: fate)
        _deck = State(initialValue: deck)
        _shown = State(initialValue: QuoteBook.tell(deck, in: spoken))
        _hand = State(initialValue: Hand(count: deck.count))
        _profile = State(initialValue: profile)
        _cover = State(initialValue: profile.ready ? nil : .welcome)
        _hidden = State(initialValue: !profile.ready)
        _away = State(initialValue: !profile.ready)
    }

    /// Урок каждый раз с новой фигурой: прошлую помним, чтобы она не выпала два раза подряд.
    private static func lesson() -> Quote {
        let last = UserDefaults.standard.string(forKey: "lessonFigure")
        let figure = SceneKind.allCases.filter { $0.rawValue != last }.randomElement()!
        UserDefaults.standard.set(figure.rawValue, forKey: "lessonFigure")
        return .lesson(.ru, figure)
    }

    var body: some View {
        GeometryReader { room in
            TimelineView(.animation(paused: phase == .background || hidden)) { line in
                let now = line.date.timeIntervalSinceReferenceDate, since = line.date.timeIntervalSince(switchedAt)
                let _ = move(now)
                Stage(quotes: shown, position: follower.position, age: min(follower.age, max(0, since - 0.25)),
                      near: follower.near, rush: follower.rush, time: calm ? 2 : max(0, line.date.timeIntervalSince(openedAt)) + 2,
                      samples: follower.samples, phone: true, pose: hand.pose, parting: parting, parted: min(since / 0.45, 1))
            }
            .contentShape(Rectangle())
            .gesture(touch(room.size))
            .accessibilityAdjustableAction { hand.turn(to: hand.page + ($0 == .increment ? 1 : -1)) }
        }
        .onGeometryChange(for: CGSize.self) { $0.size } action: { room = $0; prepare() }
        .ignoresSafeArea()
        .overlay(alignment: .bottom) { picker }
        .blur(radius: cover == nil ? 0 : 22)
        .opacity(cover == nil ? 1 : 0)
        .allowsHitTesting(cover == nil)
        .accessibilityHidden(cover != nil)
        .overlay {
            // Отступы под вырез и клавиатуру снимаем здесь, снаружи перехода. Внутри него экран увеличен, система
            // возвращает отступы на время анимации, и вся вёрстка сжимается и разъезжается обратно.
            ZStack {
                switch cover {
                case .welcome: WelcomeView(profile: profile, language: Binding { language } set: { speak($0) }, done: finish).transition(calm ? .opacity : .dive())
                case .profile: ProfileView(profile: profile, language: language, read: fate.seen.count, done: close, again: restart).transition(calm ? .opacity : .dive())
                case nil: EmptyView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .ignoresSafeArea()
        }
        .background(.black)
        .statusBarHidden()
        .persistentSystemOverlays(.hidden)
        .onChange(of: chosen, initial: true) { _, new in if let new { Link.shared.tell(new) } }
        .onChange(of: pressing) { _, down in if !down { DispatchQueue.main.async { hand.cancelled() } } }
        .onChange(of: phase) { _, new in
            // Входим по первому же сигналу: окно ещё растёт, а анимация уже идёт. Ждать .active нельзя, она началась бы дважды.
            if new == .background { leave() } else { enter() }
        }
        .onAppear {
            Link.shared.start()
            hand.feel = {
                guard $0 == .page else { return light.impactOccurred(intensity: 0.7) }
                click.selectionChanged()
                if !taught, hand.page > 0 { taught = true }
                prepare()
            }
            if !calm, !away { lean.start() }
        }
    }

    /// Что отправить на часы. Пока идёт настройка, часы ждут. Пока открыт профиль, молчим:
    /// незачем пересобирать там ленту на каждое касание.
    private var chosen: Choice? {
        if cover == .profile, phase != .background { return nil }
        return Choice(ready: cover != .welcome, sections: profile.sections, language: language)
    }

    private func move(_ now: Double) {
        guard !away else { return }              // в фоне стоим в черноте, даже если система просит кадр
        hand.step(lean: calm ? (0, 0) : lean.read(now: now), now: now)
        if calm { follower.snap(to: hand.target.rounded(), touched: hand.touched) }
        else { follower.step(to: hand.target, touched: hand.touched, grip: hand.grip, now: now) }
        // Урок нужен один раз: простоял перед глазами секунду, значит показан, даже если дальше не листали.
        if !taught, deck.first?.id == -1, follower.read.contains(0) { DispatchQueue.main.async { taught = true } }
    }

    /// Пока цитату читают, раскладываем соседние: к свайпу их текст уже готов.
    private func prepare() {
        for (step, wait) in [(1, 0.8), (-1, 0.9)] {
            DispatchQueue.main.asyncAfter(deadline: .now() + wait) {
                let i = hand.page + step
                if room.width > 0, shown.indices.contains(i) { _ = Page(shown[i], room, phone: true) }
            }
        }
    }

    private func touch(_ size: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .updating($pressing) { _, down, _ in down = true }
            .onChanged { g in
                if !hand.busy { hand.began(g.startLocation, in: size, now: Date.now.timeIntervalSinceReferenceDate) }
                hand.moved(g.location)
            }
            .onEnded { hand.ended(CGVector(dx: $0.velocity.width, dy: $0.velocity.height)) }
    }

    private var picker: some View {
        HStack(spacing: 4) {
            ForEach(Language.allCases) { l in
                Button { speak(l) } label: {
                    Text(l.rawValue.uppercased())
                        .font(.system(size: 13, weight: .semibold).width(.condensed))
                        .foregroundStyle(.white.opacity(l == language ? 0.85 : 0.35))
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Locale(identifier: l.rawValue).localizedString(forLanguageCode: l.rawValue) ?? l.rawValue)
                .accessibilityAddTraits(l == language ? .isSelected : [])
            }
            Button { show(.profile) } label: {
                Glint().fill(.white.opacity(0.45)).frame(width: 16, height: 16).frame(width: 44, height: 44).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(language == .ru ? "Профиль" : "Profile")
        }
        .animation(.smooth(duration: 0.4), value: language)
    }

    /// Старые слова уходят в блюр, новые проявляются по одному. Фигура при этом не останавливается.
    private func speak(_ new: Language) {
        guard new != language else { return }
        parting = shown.indices.contains(hand.page) ? shown[hand.page] : nil
        switchedAt = .now
        language = new
        shown = QuoteBook.tell(deck, in: new)
        prepare()
        click.selectionChanged()
    }

    /// Открывает настройку или профиль. Лента уходит в черноту и, когда её уже не видно, перестаёт рисоваться.
    private func show(_ new: Cover) {
        if cover == nil { before = profile.sections; remember() }
        withAnimation(.smooth(duration: 0.45)) { cover = new }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { if cover != nil { hidden = true } }
    }

    /// Настройка заново. Запоминаем сразу: если закрыть приложение посреди неё, в следующий раз откроется она, а не лента.
    private func restart() {
        profile.ready = false
        show(.welcome)
        // Имя спросим заново. Стираем, когда профиль уже растворился, чтобы оно не пропало на глазах.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { if cover == .welcome { profile.name = "" } }
    }

    /// Настройка пройдена: колода собирается под человека, лента открывается с урока.
    private func finish() {
        profile.ready = true
        taught = false
        reopen()
    }

    /// Секции не менялись — возвращаемся на ту же цитату, иначе собираем новую ленту.
    private func close() {
        guard before == profile.sections, !away else { return reopen() }
        hidden = false
        withAnimation(.smooth(duration: 0.6).delay(0.25)) { cover = nil }
    }

    private func reopen() {
        leave()
        withAnimation(.smooth(duration: 0.4)) { cover = nil }
        // Первая цитата появляется из чёрного, когда страница настройки уже растворилась.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { hidden = false; enter() }
    }

    /// Прочитанное записываем по самим цитатам: в ленте может стоять ещё и урок.
    private func remember() {
        fate.mark(Set(follower.read.filter(deck.indices.contains).map { deck[$0].id }.filter { $0 >= 0 }))
    }

    /// Вышел: запоминаем прочитанное и сразу тасуем. Вошёл: первая цитата появляется из чёрного.
    private func leave() {
        away = true
        lean.stop()
        remember()
        fate.favour = profile.favour
        fate.deal(book: QuoteBook.translated)
        fate.save()
        deck = (taught ? [] : [Self.lesson()]) + fate.quotes
        shown = QuoteBook.tell(deck, in: language)
        hand.count = deck.count
        hand.reset(); follower.reset()
        parting = nil
        prepare()
    }

    private func enter() {
        guard away, cover == nil else { return }
        away = false
        openedAt = .now
        follower.reset()
        if !calm { lean.start() }
    }
}

#Preview { PhoneView() }
