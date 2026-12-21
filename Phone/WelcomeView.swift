import SwiftUI

/// Настройка при первом запуске: имя, настрой, секции и готовый профиль. Любой вопрос можно пропустить.
/// Все размеры даны для экрана 402×874, как в макете, `u` переводит их в настоящий экран.
struct WelcomeView: View {
    let profile: Profile
    @Binding var language: Language
    let done: () -> Void

    private enum Step: Int { case hello, name, mood, sections, ready }
    @State private var step = Step.hello
    @State private var count = 0
    @FocusState private var typing: Bool
    @Environment(\.accessibilityReduceMotion) private var calm

    private func say(_ ru: String, _ en: String) -> String { language == .ru ? ru : en }

    private var figure: Figure? {
        switch step { case .hello: .spark; case .name: .speech; case .mood: .heart; case .sections: nil; case .ready: .gift }
    }
    /// Кнопка: высота на экране, надпись и цвет.
    private var button: (y: Double, title: String, hue: Hue) {
        let on = say("Продолжить", "Continue")
        return switch step {
        case .hello: (742, say("Начать", "Begin"), .violet)
        case .name: (480, on, .blue)
        case .mood: (764, on, .magenta)
        case .sections: (780, on, .orange)
        case .ready: (764, say("Открыть ленту", "Open the feed"), .violet)
        }
    }

    var body: some View {
        GeometryReader { room in
            let u = room.size.height / 874, f = min(1, max(0.8, u))
            ZStack(alignment: .top) {
                // Чёрное лежит под всем снаружи: внутри оно сразу закрыло бы уходящий экран.
                if let figure { FigureField(figure: figure, calm: calm).id(figure).transition(calm ? .opacity : .dive(0.9, UnitPoint(x: 0.5, y: figure.place.y / 874))) }
                Group {
                    switch step {
                    case .hello: hello(u, f)
                    case .name: name(u, f)
                    case .mood: mood(u, f)
                    case .sections: sections(u, f)
                    case .ready: summary(u, f)
                    }
                }
                .frame(width: room.size.width, height: room.size.height, alignment: .top)
                .transition(calm ? .opacity : .dive())
                GlassButton(button.title, button.hue, y: button.y * u, in: room.size, calm: calm) { forward() }
                skip.position(x: room.size.width - 76, y: 30 * u + 18)
            }
        }
        .background(.black)
    }

    private func forward() {
        switch step { case .hello: go(.name); case .name: go(.mood); case .mood: go(.sections); case .sections: go(.ready); case .ready: done() }
    }

    private func go(_ next: Step) {
        typing = false
        withAnimation(.smooth(duration: 0.8)) { step = next }
        if next == .name { DispatchQueue.main.asyncAfter(deadline: .now() + 1) { if step == .name { typing = true } } }
        if next == .ready {
            count = 0
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { withAnimation(.smooth(duration: 1.4)) { count = total } }
        }
    }

    private var total: Int { profile.favour.isEmpty ? QuoteBook.translated.count : profile.favour.count }

    private var skip: some View {
        let can = step != .hello && step != .ready
        return Button { forward() } label: {
            Text(say("Пропустить", "Skip")).font(Ink.note(14)).foregroundStyle(.white.opacity(0.6))
                .frame(width: 130, height: 44).contentShape(Rectangle())
        }
        .buttonStyle(Press())
        .opacity(can ? 1 : 0).disabled(!can).accessibilityHidden(!can)
        .animation(.smooth(duration: 0.4), value: step)
    }

    private func title(_ text: String, _ note: String? = nil, size: CGFloat = 28) -> some View {
        VStack(spacing: 10) {
            Text(text).font(Ink.bold(size)).foregroundStyle(.white).lineSpacing(1).accessibilityAddTraits(.isHeader)
            if let note { Text(note).font(Ink.note(14)).foregroundStyle(.white.opacity(0.6)) }
        }
        .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true).padding(.horizontal, 24)
    }

    private func hello(_ u: Double, _ f: Double) -> some View {
        ZStack(alignment: .top) {
            title(say("Тебе просили\nпередать", "Someone left\nyou a message"), size: 38 * f).padding(.top, 529 * u)
            HStack(spacing: 18) {
                ForEach(Language.allCases) { l in
                    Button { withAnimation(.smooth(duration: 0.4)) { language = l } } label: {
                        Text(l.rawValue.uppercased()).font(Ink.note(14)).foregroundStyle(.white.opacity(l == language ? 1 : 0.45))
                            .frame(width: 44, height: 44).contentShape(Rectangle())
                    }
                    .buttonStyle(Press())
                    .accessibilityAddTraits(l == language ? .isSelected : [])
                }
            }
            .padding(.top, 822 * u - 22)
        }
        .frame(maxWidth: .infinity)
    }

    private func name(_ u: Double, _ f: Double) -> some View {
        VStack(spacing: 18 * u) {
            title(say("Как тебя называть?", "What should we call you?"), size: 28 * f)
            NameInput(profile: profile, language: language, hue: .blue) { go(.mood) }.focused($typing).padding(.horizontal, 24)
        }
        .padding(.top, 284 * u)
    }

    private func mood(_ u: Double, _ f: Double) -> some View {
        VStack(spacing: 14 * u) {
            title(say("Что тебе сейчас ближе?", "What do you need right now?"), say("Можно выбрать несколько", "Pick as many as you like"), size: 28 * f)
            VStack(spacing: 0) {
                ForEach(Mood.allCases) { m in
                    let on = profile.moods.contains(m)
                    Button { profile.toggle(m) } label: {
                        HStack(spacing: 6) {
                            Charm(thing: m.thing, on: on, calm: calm).frame(width: 60, height: 60)
                            Text(m.name(language)).font(Ink.bold(16)).lineLimit(1).minimumScaleFactor(0.7).foregroundStyle(.white.opacity(on ? 1 : 0.5))
                                .animation(.smooth(duration: 0.45), value: on)
                            Spacer(minLength: 0)
                        }
                        .frame(height: 60 * u).contentShape(Rectangle())
                    }
                    .buttonStyle(Press())
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
            .padding(.horizontal, 20)
            .sensoryFeedback(.selection, trigger: profile.moods)
        }
        .padding(.top, 208 * u)
    }

    private func sections(_ u: Double, _ f: Double) -> some View {
        ZStack(alignment: .top) {
            title(say("Зажги свои секции", "Pick your sections"), say("С них начнётся лента", "Your feed starts with them"), size: 28 * f).padding(.top, 76 * u)
            ScrollView { SectionGrid(profile: profile, language: language, calm: calm).padding(.horizontal, 24).padding(.top, 168 * u).padding(.bottom, 170 * u).background(Flush()) }
                .scrollIndicators(.hidden)
                .mask(fade(146 / 874, 172 / 874, 690 / 874, 735 / 874))
        }
    }

    private func summary(_ u: Double, _ f: Double) -> some View {
        let picked = profile.sections.isEmpty ? Section.allCases : Section.allCases.filter(profile.sections.contains), shown = picked.prefix(picked.count > 7 ? 6 : 7)
        return VStack(spacing: 0) {
            title(profile.called.isEmpty ? say("Твоя лента готова", "Your feed is ready") : say("\(profile.called), твоя лента готова", "\(profile.called), your feed is ready"), size: 28 * f)
            Text("\(count)").font(Ink.huge(72 * f)).foregroundStyle(.white).monospacedDigit().contentTransition(.numericText(value: Double(count))).padding(.top, 16 * u)
            Text(profile.favour.isEmpty ? say("цитат в ленте", "quotes in your feed") : say("цитат для начала", "quotes to start with")).font(Ink.note(14)).foregroundStyle(.white.opacity(0.6))
            HStack(spacing: 0) {
                ForEach(shown) { s in Charm(thing: s.thing, on: true, calm: calm).frame(width: 50, height: 50).accessibilityElement().accessibilityLabel(s.name(language)) }
                if picked.count > shown.count { Text("+\(picked.count - shown.count)").font(Ink.bold(16)).foregroundStyle(.white.opacity(0.7)).frame(width: 50) }
            }
            .padding(.top, 24 * u)
            Text(say("Профиль хранится только на твоих телефоне и часах", "Your profile stays on your phone and watch")).font(Ink.note(12)).foregroundStyle(.white.opacity(0.5))
                .multilineTextAlignment(.center).padding(.horizontal, 40).padding(.top, 34 * u)
        }
        .padding(.top, 312 * u)
    }
}
