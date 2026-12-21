import SwiftUI

/// Профиль: имя, сколько прочитано и секции ленты.
struct ProfileView: View {
    let profile: Profile, language: Language, read: Int
    let done: () -> Void, again: () -> Void
    @FocusState private var typing: Bool
    @Environment(\.accessibilityReduceMotion) private var calm

    private func say(_ ru: String, _ en: String) -> String { language == .ru ? ru : en }

    var body: some View {
        GeometryReader { room in
            let u = room.size.height / 874
            ZStack(alignment: .top) {
                Color.black
                FigureField(figure: .small, calm: calm)
                ScrollView {
                    VStack(spacing: 0) {
                        NameInput(profile: profile, language: language, hue: .violet) { typing = false }.focused($typing)
                        Button { typing = true } label: {
                            Text(say("Изменить имя", "Change name")).font(Ink.note(14)).foregroundStyle(.white.opacity(0.6)).frame(height: 32).contentShape(Rectangle())
                        }
                        .buttonStyle(Press())
                        VStack(spacing: 0) {
                            Text("\(read)").font(Ink.huge(72)).foregroundStyle(.white).monospacedDigit()
                            Text(say("прочитано из \(QuoteBook.translated.count)", "read of \(QuoteBook.translated.count)")).font(Ink.note(14)).foregroundStyle(.white.opacity(0.6))
                        }
                        .accessibilityElement(children: .combine)
                        SectionGrid(profile: profile, language: language, calm: calm).padding(.top, 28)
                        Button(action: again) {
                            Text(say("Пройти настройку заново", "Run the setup again")).font(Ink.note(14)).foregroundStyle(.white.opacity(0.6)).frame(height: 44).contentShape(Rectangle())
                        }
                        .buttonStyle(Press()).padding(.top, 12)
                    }
                    .padding(.horizontal, 24).padding(.top, 130 * u).padding(.bottom, 170 * u).background(Flush())
                }
                .scrollIndicators(.hidden).scrollDismissesKeyboard(.interactively)
                .mask(fade(106 / 874, 130 / 874, 690 / 874, 735 / 874))
                GlassButton(say("Готово", "Done"), .violet, y: 780 * u, in: room.size, calm: calm) { typing = false; done() }
            }
        }
        .background(.black)
    }
}
