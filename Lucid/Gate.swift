import SwiftUI

/// Часы ждут телефон: искра и одна фраза. Видно, пока настройка на телефоне не пройдена.
struct Gate: View {
    let language: Language, time: Double
    var age = 10.0           // сколько секунд экран открыт

    /// Контуры широкого жирного SF на экране шириной 208. Обычный `Text` на часах широкое начертание не берёт.
    private static let letters: [Language: Path] = Dictionary(uniqueKeysWithValues: Language.allCases.map { l in
        var out = Path()
        for (i, line) in words(l).split(separator: "\n").enumerated() {
            let o = Outline(String(line), size: size, weight: .bold, width: .expanded)
            out.addPath(o.path, transform: CGAffineTransform(translationX: -o.width / 2, y: Double(i) * size * 1.25))
        }
        return (l, out)
    })
    private static let size = 17.0

    private static func words(_ language: Language) -> String { language == .ru ? "Настрой меня\nна телефоне" : "Set me up\non your phone" }

    var body: some View {
        Canvas { c, s in
            // Искра прилетает из середины экрана, как и все фигуры.
            let come = ease(age / 0.9), w = s.width, home = CGPoint(x: w / 2, y: s.height * (0.5 - 0.11 * come) + 3 * sin(1.1 * time))
            let spark = Worlds.spark(home, size: w * (0.25 + 0.2 * (1 - come)), reach: w * 1.2, glow: 0.8, time)
            var far = c
            far.opacity = come
            if come < 1 { far.addFilter(.blur(radius: w * 0.07 * (1 - come))) }
            drawWorld(far, middle: spark, samples: [spark], unit: w)
            var ink = c
            ink.opacity = ease((age - 0.45) / 0.8)
            ink.translateBy(x: w / 2, y: s.height * 0.80)
            ink.scaleBy(x: w / 208, y: w / 208)
            ink.fill(Self.letters[language]!, with: .color(.white))
        }
        .background(.black)
        .accessibilityElement()
        .accessibilityLabel(Self.words(language))
    }
}
