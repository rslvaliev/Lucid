import SwiftUI

extension Quote {
    /// Первая страница ленты после настройки: показывает, что фигуру можно потрогать.
    static func lesson(_ language: Language, _ figure: SceneKind) -> Quote {
        let (text, accents) = QuoteBook.parse(language == .ru ? "Коснись фигуры и *покрути* её." : "Tap the shape and *spin* it.")
        return Quote(id: -1, text: text, author: language == .ru ? "Ещё одно касание вернёт её на место" : "Tap again to send it back",
                     scene: .lesson(figure), accents: accents, language: language)
    }
}

extension Worlds {
    /// Искра с иконки: жемчужное стекло и мягкие лучи. `size` это её половина, `glow` сила лучей.
    static func spark(_ at: CGPoint, size: Double, reach: Double, glow: Double, _ t: Double) -> World {
        let o = CGPoint(x: at.x + size * 0.035 * sin(t * 0.8), y: at.y + size * 0.04 * sin(t * 1.1))
        let rays = Rays(from: o, length: reach, count: 12, tints: [.violet], t: t, strength: glow)
        return World([Slab(shape: Shape2D.glint, tint: .pearl, at: o, size: size, rx: 0.10 + 0.22 * sin(t * 0.6), ry: 0.62 * sin(t * 0.5 - 1.2),
                           rz: 0.10 * sin(t * 0.4), depth: 0.19, light: 0.1 + 0.8 * sin(t * 0.45), fine: 12, shades: 24)], halo: 0.6, rays: rays)
    }
}

extension Shape2D {
    /// Искра: четыре вогнутые дуги между острыми концами.
    static let glint: Contours = [(0..<4).flatMap { q -> [CGPoint] in
        let a = Double(q) * .pi / 2, n = 14
        return (0..<n).map { i in
            let t = Double(i) / Double(n), u = 1 - t, waist = 0.13
            let x = u * u + 2 * u * t * waist, y = 2 * u * t * waist + t * t
            return CGPoint(x: x * cos(a) - y * sin(a), y: x * sin(a) + y * cos(a))
        }
    }]
}
