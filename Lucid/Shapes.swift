import Foundation

/// Формы для миров из `MoreScenes.swift`. Все в единичном круге, ось y смотрит вниз.
extension Shape2D {
    /// Сдвигает, уменьшает и поворачивает форму. Так из нескольких пластин собирается одно жёсткое тело:
    /// у них общий центр и общие повороты, а детали разнесены внутри самой формы.
    static func moved(_ s: Contours, _ dx: Double, _ dy: Double, _ k: Double = 1, turn: Double = 0) -> Contours {
        let c = cos(turn) * k, n = sin(turn) * k
        return s.map { $0.map { CGPoint(x: $0.x * c - $0.y * n + dx, y: $0.x * n + $0.y * c + dy) } }
    }

    static func rect(_ w: Double, _ h: Double) -> [CGPoint] { [CGPoint(x: -w, y: -h), CGPoint(x: w, y: -h), CGPoint(x: w, y: h), CGPoint(x: -w, y: h)] }

    /// Дуга с толщиной, углы в радианах.
    static func band(_ from: Double, _ to: Double, _ outer: Double, _ inner: Double, _ n: Int = 26) -> Contours {
        func arc(_ r: Double, _ i: Int) -> CGPoint { let a = from + (to - from) * Double(i) / Double(n); return CGPoint(x: r * cos(a), y: r * sin(a)) }
        return [(0...n).map { arc(outer, $0) } + (0...n).reversed().map { arc(inner, $0) }]
    }

    static let halfHearts: [Contours] = [0, 22].map { first in [(0...22).map { i in heart[0][(first + i) % 44] }] }
    static let coin: Contours = [1, 0.82, 0.70].map { r in polar(40) { _ in r } }
    static let square: Contours = [rect(0.72, 0.72)]
    static let squareFrame: Contours = [rect(0.72, 0.72), rect(0.57, 0.57)]
    static let rung: Contours = [rect(1, 0.10)]
    static let doorFrame: Contours = [rect(0.64, 1), rect(0.50, 0.87)]
    static let doorPanel: Contours = [rect(0.47, 0.85)]

    static let crescent: Contours = {
        let out = (0...30).map { i -> CGPoint in let a = 1.008 + Double(i) / 30 * (2 * .pi - 2.016); return CGPoint(x: cos(a), y: sin(a)) }
        let cut = (0...24).map { i -> CGPoint in let a = 4.810 - Double(i) / 24 * 3.337; return CGPoint(x: 0.45 + 0.85 * cos(a), y: 0.85 * sin(a)) }
        return [out + cut]
    }()

    static let crown: Contours = [soft([CGPoint(x: -0.80, y: 0.50), CGPoint(x: -1, y: -0.40), CGPoint(x: -0.46, y: 0.06), CGPoint(x: 0, y: -0.82),
                                        CGPoint(x: 0.46, y: 0.06), CGPoint(x: 1, y: -0.40), CGPoint(x: 0.80, y: 0.50)], 1)]

    static let key: Contours = {
        let bow = (0...28).map { i -> CGPoint in let a = 1.30 - Double(i) / 28 * 5.74; return CGPoint(x: 0.40 * cos(a), y: -0.58 + 0.40 * sin(a)) }
        let stem = [(-0.11, 0.98), (0.44, 0.98), (0.44, 0.78), (0.11, 0.78), (0.11, 0.60), (0.34, 0.60), (0.34, 0.41), (0.11, 0.41)].map { CGPoint(x: $0.0, y: $0.1) }
        return [bow + stem, polar(24) { _ in 0.19 }.map { CGPoint(x: $0.x, y: $0.y - 0.58) }]
    }()

    static let keyhole: Contours = {
        let hole = (0...20).map { i -> CGPoint in let a = 1.05 - Double(i) / 20 * 5.24; return CGPoint(x: 0.24 * cos(a), y: -0.18 + 0.24 * sin(a)) }
        return [polar(48) { _ in 1 }, hole + [CGPoint(x: -0.22, y: 0.52), CGPoint(x: 0.22, y: 0.52)]]
    }()

    /// Перо: острое с двух концов.
    static let feather: Contours = [(0..<20).map { i -> CGPoint in let u = Double(i) / 20; return CGPoint(x: 0.25 * pow(sin(u * .pi), 0.8), y: 2 * u - 1) }
                                    + (0..<20).map { i -> CGPoint in let u = Double(i) / 20; return CGPoint(x: -0.25 * pow(sin(u * .pi), 0.8), y: 1 - 2 * u) }]

    static let link: Contours = [(0.52, 0.48), (0.28, 0.48)].map { r, l in
        (0...14).map { i -> CGPoint in let a = .pi + Double(i) / 14 * .pi; return CGPoint(x: r * cos(a), y: -l + r * sin(a)) }
            + (0...14).map { i -> CGPoint in let a = Double(i) / 14 * .pi; return CGPoint(x: r * cos(a), y: l + r * sin(a)) }
    }

    static let hourglass: Contours = [soft([CGPoint(x: -0.66, y: -0.86), CGPoint(x: 0.66, y: -0.86), CGPoint(x: 0.07, y: 0), CGPoint(x: 0.66, y: 0.86),
                                            CGPoint(x: -0.66, y: 0.86), CGPoint(x: -0.07, y: 0)], 1)]
    static let hourglassCaps: Contours = [-0.97, 0.97].map { y in moved([rect(0.78, 0.07)], 0, y)[0] }

    /// Бриллиант по граням: три сверху, три снизу.
    static let facets: [Contours] = {
        func p(_ c: [(Double, Double)]) -> Contours { [c.map { CGPoint(x: $0.0, y: $0.1) }] }
        func flip(_ s: Contours) -> Contours { s.map { $0.map { CGPoint(x: -$0.x, y: $0.y) } } }
        let top = p([(-0.56, -0.66), (-0.20, -0.66), (-0.36, -0.22), (-0.98, -0.22)]), side = p([(-0.97, -0.14), (-0.37, -0.14), (-0.05, 0.88)])
        return [top, p([(-0.15, -0.66), (0.15, -0.66), (0.30, -0.22), (-0.30, -0.22)]), flip(top),
                side, p([(-0.30, -0.14), (0.30, -0.14), (0, 0.92)]), flip(side)]
    }()

    static let arrow: Contours = [[(0, -1), (0.78, -0.08), (0.28, -0.08), (0.28, 0.95), (-0.28, 0.95), (-0.28, -0.08), (-0.78, -0.08)].map { CGPoint(x: $0.0, y: $0.1) }]
    static let mouth = band(0.30, .pi - 0.30, 1, 0.66)
    static let ringBack = band(.pi, 2 * .pi, 1, 0.74), ringFront = band(0, .pi, 1, 0.74)

    static let rims: Contours = moved(ring(0.80), -0.52, 0, 0.44) + moved(ring(0.80), 0.52, 0, 0.44)
    static let lenses: Contours = moved(disc, -0.52, 0, 0.35) + moved(disc, 0.52, 0, 0.35)
    static let bridge = moved(band(.pi, 2 * .pi, 1, 0.45, 12), 0, 0, 0.14)
}
