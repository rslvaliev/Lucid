import Foundation

/// Формы для миров из `NewScenesA.swift` и `NewScenesB.swift`. Ось y смотрит вниз.
extension Shape2D {
    static func poly(_ p: [(Double, Double)]) -> [CGPoint] { p.map { CGPoint(x: $0.0, y: $0.1) } }
    /// Правая половина силуэта сверху вниз, левая достраивается зеркально.
    static func mirror(_ half: [(Double, Double)]) -> [CGPoint] { poly(half) + poly(half.reversed().map { (-$0.0, $0.1) }) }
    static func flipped(_ s: Contours) -> Contours { s.map { $0.map { CGPoint(x: -$0.x, y: $0.y) } } }
    static func arc(_ cx: Double, _ cy: Double, _ r: Double, _ from: Double, _ to: Double, _ n: Int = 18) -> [CGPoint] {
        (0...n).map { i in let a = from + (to - from) * Double(i) / Double(n); return CGPoint(x: cx + r * cos(a), y: cy + r * sin(a)) }
    }
    static func oval(_ cx: Double, _ cy: Double, _ rx: Double, _ ry: Double, _ n: Int = 28) -> [CGPoint] {
        (0..<n).map { i in let a = Double(i) / Double(n) * 2 * .pi; return CGPoint(x: cx + rx * cos(a), y: cy + ry * sin(a)) }
    }
    /// Прямоугольник с круглыми углами: середина, половины сторон, радиус.
    static func box(_ cx: Double, _ cy: Double, _ w: Double, _ h: Double, _ q: Double) -> [CGPoint] {
        arc(cx + w - q, cy + h - q, q, 0, .pi / 2, 5) + arc(cx - w + q, cy + h - q, q, .pi / 2, .pi, 5)
            + arc(cx - w + q, cy - h + q, q, .pi, 1.5 * .pi, 5) + arc(cx + w - q, cy - h + q, q, 1.5 * .pi, 2 * .pi, 5)
    }
    /// Долька купола: полоса силуэта между двумя меридианами, -1...1.
    static func gore(_ a: Double, _ b: Double, _ from: Double, _ to: Double, _ n: Int = 14, _ r: (Double) -> Double) -> Contours {
        let ys = (0...n).map { from + (to - from) * Double($0) / Double(n) }
        return [ys.map { CGPoint(x: a * r($0), y: $0) } + ys.reversed().map { CGPoint(x: b * r($0), y: $0) }]
    }
    /// Волнистая лента вдоль x от -1 до 1.
    static func swell(_ phase: Double, _ amp: Double, _ thick: Double, _ waves: Double = 2.2, _ n: Int = 30) -> Contours {
        let xs = (0...n).map { 2 * Double($0) / Double(n) - 1 }
        return [xs.map { CGPoint(x: $0, y: amp * sin($0 * waves * .pi + phase)) } + xs.reversed().map { CGPoint(x: $0, y: thick + 0.4 * amp * sin($0 * waves * .pi + phase)) }]
    }
    /// Лента вниз от начала координат, сужается к концу.
    static func ribbon(_ phase: Double, _ amp: Double, _ wide: Double, _ n: Int = 16) -> Contours {
        let us = (0...n).map { Double($0) / Double(n) }
        func x(_ u: Double) -> Double { amp * u * sin(u * 5.5 + phase) }
        return [us.map { CGPoint(x: x($0) + wide * (1 - 0.75 * $0), y: $0) } + us.reversed().map { CGPoint(x: x($0) - wide * (1 - 0.75 * $0), y: $0) }]
    }

    static let spark: Contours = [(0..<48).map { i in
        let a = Double(i) / 48 * 2 * .pi, c = cos(a), s = sin(a)
        return CGPoint(x: 0.82 * c * c * c, y: s * s * s)
    }]
    static let card: Contours = [box(0, 0, 0.66, 0.96, 0.16)]
    static func vane(_ side: Double) -> Contours {
        let edge: [(Double, Double)] = [(0.03, -1), (0.20, -0.78), (0.34, -0.48), (0.41, -0.16), (0.24, -0.10), (0.42, 0.02), (0.37, 0.28), (0.20, 0.30), (0.31, 0.44), (0.03, 0.66)]
        return [poly(edge.map { ($0.0 * side, $0.1) })]
    }
    static let quill: Contours = [rect(0.03, 0.98)]
    static let comma: Contours = [arc(0, -0.28, 0.52, 0.10, -4.45, 30) + poly([(0.02, 0.36), (-0.12, 0.60), (-0.38, 0.82), (-0.22, 0.94), (0.14, 0.74), (0.40, 0.38), (0.50, 0.02)])]
    static let cloud: Contours = [arc(-0.55, 0.12, 0.33, .pi / 2, 1.55 * .pi, 10) + arc(-0.02, -0.12, 0.48, 1.08 * .pi, 1.88 * .pi, 12) + arc(0.55, 0.10, 0.35, 1.45 * .pi, 2.5 * .pi, 12)]
    static let drop = flame(0)
    static let lens: Contours = [(0..<16).map { i in let u = Double(i) / 16; return CGPoint(x: 0.34 * sin(u * .pi), y: 2 * u - 1) } + (0..<16).map { i in let u = Double(i) / 16; return CGPoint(x: -0.34 * sin(u * .pi), y: 1 - 2 * u) }]
    /// Лепесток, растёт из начала координат вверх.
    static let petal: Contours = [(0..<14).map { i in let u = Double(i) / 14; return CGPoint(x: 0.30 * pow(sin(u * .pi), 0.8) * (0.6 + 0.6 * u), y: -u) } + (0..<14).map { i in let u = 1 - Double(i) / 14; return CGPoint(x: -0.30 * pow(sin(u * .pi), 0.8) * (0.6 + 0.6 * u), y: -u) }]

    // Море
    static let hull: Contours = [poly([(-0.98, 0.14), (0.98, 0.14), (0.60, 0.56), (-0.60, 0.56)])]
    static let sailBig: Contours = [[CGPoint(x: 0.06, y: -1)] + (1...8).map { i in let u = Double(i) / 8; return CGPoint(x: 0.06 + 0.78 * sin(u * .pi / 2), y: -1 + 1.02 * (1 - cos(u * .pi / 2))) } + [CGPoint(x: 0.06, y: 0.02)]]
    static let sailSmall: Contours = [poly([(-0.06, -0.80), (-0.06, 0.02), (-0.62, 0.02)])]
    static let anchor: [Contours] = [[poly([(-0.07, -0.60), (0.07, -0.60), (0.07, 0.86), (-0.07, 0.86)])], [box(0, -0.36, 0.36, 0.07, 0.06)], moved(ring(0.52), 0, -0.80, 0.19),
                                     moved(band(0.30, .pi - 0.30, 1, 0.80), 0, 0.12, 0.78), [poly([(0.52, 0.42), (0.96, 0.10), (0.88, 0.56)]), poly([(-0.52, 0.42), (-0.88, 0.56), (-0.96, 0.10)])]]
    static let tail: Contours = [poly([(0, 0), (0.62, -0.58), (0.44, 0), (0.62, 0.58)])]
    static let fin: Contours = [poly([(-0.20, -0.46), (0.36, -0.86), (0.34, -0.42)])]
    static let dome: Contours = [arc(0, 0, 1, .pi, 2 * .pi, 26) + poly([(0.72, 0.16), (0.42, 0.02), (0, 0.16), (-0.42, 0.02), (-0.72, 0.16)])]

    // Небо
    static func envelope(_ a: Double, _ b: Double) -> Contours { gore(a, b, -1, 0.56) { y in let u = (y + 1) / 1.56; return 0.80 * pow(max(0, sin(.pi * (0.02 + 0.86 * u))), 0.62) } }
    static func canopy(_ a: Double, _ b: Double) -> Contours { gore(a, b, -0.86, 0, 12) { y in sqrt(max(0, 1 - pow(y / 0.88, 2))) } }
    static let crook: Contours = [poly([(-0.04, 0.04), (0.04, 0.04), (0.04, 0.82)]) + arc(0.20, 0.82, 0.16, .pi, 0, 8) + poly([(0.44, 0.82)]) + arc(0.20, 0.82, 0.24, 0, .pi, 10)]
    static let dart: [Contours] = [[poly([(1, 0.02), (-0.80, -0.66), (-0.42, 0)])], [poly([(1, 0.02), (-0.42, 0.04), (-0.80, 0.62)])]]
    static let kite: [Contours] = [[poly([(-0.03, -1), (-0.03, -0.28), (-0.72, -0.28)])], [poly([(0.03, -1), (0.72, -0.28), (0.03, -0.28)])], [poly([(-0.72, -0.22), (-0.03, -0.22), (-0.03, 1)])], [poly([(0.03, -0.22), (0.72, -0.22), (0.03, 1)])]]
    static let bow: Contours = [poly([(-0.08, 0), (-1, -0.62), (-1, 0.62)]), poly([(0.08, 0), (1, 0.62), (1, -0.62)])]
    static let rocket: Contours = [mirror([(0, -1), (0.20, -0.72), (0.32, -0.34), (0.34, 0.10), (0.24, 0.56)])]
    static let rocketFins: Contours = [poly([(0.34, 0.12), (0.70, 0.46), (0.66, 0.84), (0.28, 0.54)]), poly([(-0.34, 0.12), (-0.28, 0.54), (-0.66, 0.84), (-0.70, 0.46)])]
    static let flake: Contours = (0..<6).map { i in
        let side: [(Double, Double)] = [(0.055, -0.14), (0.055, -0.44), (0.30, -0.62), (0.34, -0.74), (0.055, -0.60), (0.055, -1)]
        return moved([mirror(side.reversed())], 0, 0, 1, turn: Double(i) * .pi / 3)[0]
    }

    // Дом и предметы
    static let leaf: Contours = [(0..<14).map { i in let u = Double(i) / 14; return CGPoint(x: u, y: -0.26 * sin(u * .pi)) } + (0..<14).map { i in let u = 1 - Double(i) / 14; return CGPoint(x: u, y: 0.26 * sin(u * .pi)) }]
    static let ladder: Contours = [rect(0.045, 1).map { CGPoint(x: $0.x - 0.30, y: $0.y) }, rect(0.045, 1).map { CGPoint(x: $0.x + 0.30, y: $0.y) }] + (0..<6).map { i in rect(0.25, 0.045).map { CGPoint(x: $0.x, y: $0.y - 0.80 + 0.32 * Double(i)) } }
    static let beam: Contours = [poly([(0.04, -0.03), (1, -0.26), (1, 0.26), (0.04, 0.03)])]
    static let roof: Contours = [poly([(0, -0.92), (0.98, -0.10), (-0.98, -0.10)])]

    static func gear(_ n: Int) -> Contours {
        let step = 2 * Double.pi / Double(n)
        return [(0..<n).flatMap { i -> [CGPoint] in
            let a = Double(i) * step
            return [(-0.30, 0.78), (-0.17, 1.0), (0.17, 1.0), (0.30, 0.78)].map { CGPoint(x: $0.1 * cos(a + $0.0 * step), y: $0.1 * sin(a + $0.0 * step)) }
        }, polar(20) { _ in 0.34 }]
    }
    static let pawn: Contours = [arc(0, -0.60, 0.34, -.pi / 2, 0.85, 10) + poly([(0.42, -0.24), (0.42, -0.12), (0.18, -0.06), (0.26, 0.40), (0.56, 0.66), (0.60, 0.94), (-0.60, 0.94), (-0.56, 0.66), (-0.26, 0.40), (-0.18, -0.06), (-0.42, -0.12), (-0.42, -0.24)]) + arc(0, -0.60, 0.34, .pi - 0.85, 1.5 * .pi, 10)]
    /// Кусок пазла со стороной 1. Для каждой стороны: 1 выступ, -1 выемка, 0 ровно. Порядок: верх, право, низ, лево.
    static func puzzle(_ tabs: [Double]) -> Contours {
        var out: [CGPoint] = []
        for (i, tab) in tabs.enumerated() {
            var side = poly([(-0.5, -0.5)])
            if tab != 0 { side += (0...10).map { j in let a = 2.55 + Double(j) / 10 * 4.33; return CGPoint(x: 0.13 * cos(a), y: -0.5 + tab * (0.105 * sin(a) - 0.075 * 1.0)) } }
            let r = Double(i) * .pi / 2
            out += side.map { CGPoint(x: $0.x * cos(r) - $0.y * sin(r), y: $0.x * sin(r) + $0.y * cos(r)) }
        }
        return [out]
    }
    static let horseshoe: Contours = [poly([(0.60, -0.36)]) + arc(0, 0.30, 0.60, 0, .pi, 20) + poly([(-0.60, -0.36), (-0.26, -0.36)]) + arc(0, 0.30, 0.26, .pi, 0, 16) + poly([(0.26, -0.36)])]
    static let horseshoeTips: Contours = [poly([(0.26, -0.42), (0.60, -0.42), (0.60, -0.76), (0.26, -0.76)]), poly([(-0.60, -0.42), (-0.26, -0.42), (-0.26, -0.76), (-0.60, -0.76)])]
    static let bulb: Contours = [arc(0, -0.28, 0.62, 0.95, 0.95 - 5.04, 30) + poly([(-0.26, 0.46), (0.26, 0.46)])]
    static let screw: Contours = [box(0, 0.57, 0.27, 0.06, 0.05), box(0, 0.72, 0.25, 0.06, 0.05), box(0, 0.87, 0.17, 0.06, 0.05)]
    /// Колокол висит на начале координат.
    static let bell: Contours = [arc(0, 0.46, 0.38, .pi, 2 * .pi, 18) + poly([(0.40, 0.70), (0.46, 0.90), (0.58, 1.04), (0.62, 1.16), (-0.62, 1.16), (-0.58, 1.04), (-0.46, 0.90), (-0.40, 0.70)])]
    static let hat: Contours = [poly([(-0.52, -0.80), (0.52, -0.80), (0.46, 0.02), (-0.46, 0.02)])]
    static let hatBand: Contours = [poly([(-0.46, 0.06), (0.46, 0.06), (0.45, 0.28), (-0.45, 0.28)])]
    static let brim: Contours = [oval(0, 0.40, 0.95, 0.15)]
    static func mask(_ mood: Double) -> Contours {
        let face = soft(mirror([(0.30, -0.80), (0.74, -0.72), (0.76, -0.10), (0.50, 0.56), (0.10, 0.92)]), 2)
        let mouth = (0...12).map { i -> CGPoint in let u = Double(i) / 6 - 1; return CGPoint(x: 0.36 * u, y: 0.34 - 0.16 * mood * u * u) }
            + (0...12).reversed().map { i -> CGPoint in let u = Double(i) / 6 - 1; return CGPoint(x: 0.36 * u, y: 0.36 + 0.17 * (1 - u * u) - 0.16 * mood * u * u) }
        return [face, oval(-0.34, -0.24, 0.17, 0.10, 16), oval(0.34, -0.24, 0.17, 0.10, 16), mouth]
    }
    static let cat: Contours = [soft(mirror([(0.28, -0.50), (0.74, -0.96), (0.86, -0.16), (0.76, 0.40), (0.36, 0.76)]), 1)]
    static let ticks: Contours = (0..<12).map { i in moved([rect(i % 3 == 0 ? 0.045 : 0.025, i % 3 == 0 ? 0.10 : 0.06)], 0, 0).map { c in c.map { CGPoint(x: $0.x, y: $0.y - 0.80) } }[0] }.enumerated().map { i, c in moved([c], 0, 0, 1, turn: Double(i) * .pi / 6)[0] }
    static let cup: Contours = [mirror([(0.62, -0.42), (0.54, 0.20), (0.34, 0.56)])]
    static let spokes: Contours = (0..<4).map { i in moved([rect(0.022, 0.95)], 0, 0, 1, turn: Double(i) * .pi / 4)[0] }

    // Вторая половина новых миров
    static let bead: Contours = [polar(20) { _ in 1 }]
    static let wingTop: Contours = [soft(poly([(0.04, -0.02), (0.30, -0.80), (0.96, -0.98), (1, -0.34), (0.56, 0.10)]), 2)]
    static let wingLow: Contours = [soft(poly([(0.04, 0.06), (0.62, 0.14), (0.82, 0.56), (0.46, 0.98), (0.12, 0.56)]), 2)]
    static let blade: Contours = [poly([(0.06, -0.04), (0.26, -0.24), (1, -0.24), (1, 0.04), (0.06, 0.04)])]
    static let page: Contours = [poly([(0.02, -0.58), (0.86, -0.58), (0.86, 0.58), (0.02, 0.58)])]
    static let notes: Contours = [oval(-0.42, 0.58, 0.24, 0.21, 20), oval(0.48, 0.44, 0.24, 0.21, 20)]
    static let noteStem: Contours = [poly([(-0.32, -0.56), (0.70, -0.78), (0.70, 0.44), (0.58, 0.44), (0.58, -0.44), (-0.20, -0.27), (-0.20, 0.58), (-0.32, 0.58)])]
    /// Половина круга инь-ян.
    static let yin: Contours = [arc(0, 0, 1, -.pi / 2, .pi / 2, 24) + arc(0, 0.5, 0.5, .pi / 2, -.pi / 2, 14).dropFirst() + arc(0, -0.5, 0.5, .pi / 2, 1.5 * .pi, 14).dropFirst().dropLast()]
    static let heartFrame: Contours = heart + moved(heart, 0, 0.02, 0.74)
    /// Полоса флага: волна растёт от древка к краю.
    static func banner(_ phase: Double, _ top: Double, _ bottom: Double, _ n: Int = 18) -> Contours {
        func wave(_ x: Double) -> Double { 0.16 * x * sin(x * 5 - phase) }
        let xs = (0...n).map { Double($0) / Double(n) }
        return [xs.map { CGPoint(x: 1.5 * $0, y: top + wave($0)) } + xs.reversed().map { CGPoint(x: 1.5 * $0, y: bottom + wave($0)) }]
    }
    /// Тонкая волнистая нить от -1 до 1.
    static func thread(_ phase: Double, _ amp: Double, _ n: Int = 26) -> Contours {
        let xs = (0...n).map { 2 * Double($0) / Double(n) - 1 }
        return [xs.map { CGPoint(x: $0, y: amp * sin($0 * 4 + phase) - 0.012) } + xs.reversed().map { CGPoint(x: $0, y: amp * sin($0 * 4 + phase) + 0.012) }]
    }
    static let wheel3: Contours = (0..<6).map { i in moved([box(0, -0.52, 0.05, 0.30, 0.02)], 0, 0, 1, turn: Double(i) * .pi / 3)[0] }
}
