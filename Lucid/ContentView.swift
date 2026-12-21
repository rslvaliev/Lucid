import SwiftUI
#if os(watchOS)
import WatchKit
#endif

struct ContentView: View {
    /// Насколько туго листается: сколько делений колёсика приходится на одну цитату. Больше число, дольше крутить.
    static let turn = 2.1

    @State private var choice: Choice        // секции и язык, выбранные на телефоне
    @State private var fate: Fate
    @State private var shown: [Quote]        // колода на выбранном языке
    @State private var veil = 0.0            // черта между старой лентой и новой: 1 всё черно
    @State private var parting: Quote?       // текст на прежнем языке
    @State private var switchedAt = Date.distantPast
    @State private var crown = 0.0
    @State private var hand = Hand(paging: false)   // палец: касание и поворот фигуры
    @State private var size = CGSize(width: 208, height: 248)
    @State private var away = false          // приложение ушло в фон
    @State private var taps = 0              // перерисовывает экран, когда анимация выключена
    @GestureState private var pressing = false
    @State private var openedAt = Date.now
    @State private var follower = Follower()
    @FocusState private var focused: Bool
    @Environment(\.scenePhase) private var phase
    @Environment(\.isLuminanceReduced) private var dimmed
    @Environment(\.accessibilityReduceMotion) private var calm

    init() {
        let choice = Choice(from: .standard), fate = Fate.load(favour: choice.favour)
        _choice = State(initialValue: choice)
        _fate = State(initialValue: fate)
        _shown = State(initialValue: QuoteBook.tell(fate.quotes, in: choice.language))
    }

    var body: some View {
        // Без ограничения частоты: до 60 кадров в секунду, сколько даёт экран.
        TimelineView(.animation(paused: dimmed || calm)) { line in
            let t = max(0, line.date.timeIntervalSince(openedAt)), now = line.date.timeIntervalSinceReferenceDate, _ = taps
            let still = dimmed || calm, since = line.date.timeIntervalSince(switchedAt)
            let _ = move(now, still)
            if choice.ready {
                Stage(quotes: shown, position: follower.position, age: min(follower.age, max(0, since - 0.25)),
                      near: follower.near, rush: follower.rush, time: calm ? 2 : t + 2, samples: follower.samples,
                      pose: still ? Pose() : hand.pose, parting: still ? nil : parting, parted: min(since / 0.45, 1))
            } else {
                Gate(language: choice.language, time: calm ? 2 : t + 2, age: still ? 10 : t)
            }
        }
        .opacity(1 - veil)
        .background(.black)
        .ignoresSafeArea()
        .onGeometryChange(for: CGSize.self) { $0.size } action: { size = $0 }
        // Касание: фигура подлетает и закрывает текст. Ещё одно касание или колёсико отпускает её.
        // Повёл пальцем: фигура подлетает и крутится за ним, отпустил: плавно возвращается.
        .contentShape(Rectangle())
        .gesture(touch)
        .onChange(of: pressing) { _, down in if !down { DispatchQueue.main.async { hand.cancelled() } } }
        .onChange(of: page) { _, new in hand.turn(to: new) }
        .accessibilityAction { hand.tap(); taps += 1 }
        .focusable()
        .focused($focused)
        #if os(watchOS)
        // Крутится плавно, но останавливается ровно на цитате. Не докрутил до середины: цитата возвращается.
        .digitalCrownRotation($crown, from: 0, through: Double(shown.count - 1) * Self.turn, by: Self.turn,
                              sensitivity: .low, isContinuous: false, isHapticFeedbackEnabled: true)
        // Заход считаем по сигналам системы: scenePhase внутри экрана не успевает сообщить об уходе в фон.
        .onReceive(NotificationCenter.default.publisher(for: WKApplication.didEnterBackgroundNotification)) { _ in leave() }
        .onReceive(NotificationCenter.default.publisher(for: WKApplication.willEnterForegroundNotification)) { _ in enter() }
        #endif
        .onAppear {
            focused = true
            #if os(watchOS)
            Link.shared.heard = take
            Link.shared.start()
            #endif
        }
        .onChange(of: phase) { _, new in if new == .active { enter(); focused = true } }
    }

    private func move(_ now: Double, _ still: Bool) {
        guard !away, choice.ready else { return }    // в фоне стоим в черноте, даже если система просит кадр
        if still { return follower.snap(to: crown / Self.turn, touched: hand.touched) }
        hand.step(now: now)
        follower.step(to: crown / Self.turn, touched: hand.touched, now: now)
    }

    private var touch: some Gesture {
        DragGesture(minimumDistance: 0)
            .updating($pressing) { _, down, _ in down = true }
            .onChanged { g in
                if !hand.busy { hand.began(g.startLocation, in: size, now: Date.now.timeIntervalSinceReferenceDate) }
                hand.moved(g.location)
            }
            .onEnded { _ in hand.ended(.zero); taps += 1 }
    }

    /// Цитата, к которой повёрнуто колёсико.
    private var page: Int { Int((crown / Self.turn).rounded()) }

    /// Вышел из приложения: запоминаем прочитанное и сразу тасуем, чтобы при входе не мелькнула старая цитата.
    private func leave() {
        away = true
        fate.favour = choice.favour
        fate.deal(read: follower.read)
        fate.save()
        shown = QuoteBook.tell(fate.quotes, in: choice.language)
        parting = nil
        crown = 0
        hand.reset()
        follower.reset()
    }

    /// С телефона пришёл выбор. Язык и секции меняются прямо на открытой цитате. Он часто приходит сразу после открытия,
    /// и перезапуск ленты выглядел бы как вторая анимация. В черноту уходим, только когда лента меняется на экран с искрой.
    private func take(_ new: Choice) {
        guard new != choice else { return }
        let old = choice
        choice = new
        new.save()
        if away { return leave() }
        if new.ready == old.ready {
            if new.language != old.language {
                parting = shown.indices.contains(page) ? shown[page] : nil
                switchedAt = .now
            }
            if new.sections != old.sections {
                // Всё, что уже видели, и открытая цитата остаются на местах, новые секции начинаются дальше.
                let last = max(page, Int(follower.position.rounded()), follower.read.max() ?? 0)
                fate.favour = new.favour
                fate.deal(read: follower.read, keep: last + 1)
                fate.save()
            }
            shown = QuoteBook.tell(fate.quotes, in: new.language)
        } else {
            withAnimation(.smooth(duration: 0.4)) { veil = 1 } completion: {
                let gone = away                  // за это время человек мог выйти
                leave()
                veil = 0
                if !gone { enter() }
            }
        }
    }

    /// Вошёл снова: первая цитата появляется из чёрного. Опущенная на минуту рука выходом не считается.
    private func enter() {
        guard away else { return }               // сигналов о входе бывает два, а начинаем один раз
        away = false
        openedAt = .now
        follower.reset()
    }
}

#if os(watchOS)
// Превью: Xcode показывает часы справа от кода (⌥⌘↩ открывает и прячет их).
#Preview { ContentView() }
#endif
