import SwiftUI

/// Apple Watch Series 11, 46 мм, вид прямо. Пропорции корпуса, стекла и кнопок взяты из рамки симулятора,
/// металл подобран под iPhone 18 Pro Glacier. Экран прозрачный: картинка приложения кладётся под рамку.
/// Холст 640×960, корпус 436×506 с углом (82, 227), экран 364×434 с углом (118, 263).
struct WatchFrame: View {
    private func hex(_ h: UInt32, _ o: Double = 1) -> Color { Color(red: Double(h >> 16 & 255) / 255, green: Double(h >> 8 & 255) / 255, blue: Double(h & 255) / 255).opacity(o) }
    private func body(_ inset: Double) -> some InsettableShape { RoundedRectangle(cornerRadius: 125, style: .continuous).inset(by: inset) }
    /// Ребро корпуса закруглено: по краям темнее, посередине блик.
    private func metal(_ k: Double) -> Color {
        let v = pow(sin(.pi * min(max(0.10 + 0.86 * k, 0), 1)), 0.8), a = [104.0, 116, 146], b = [230.0, 236, 248]
        return Color(red: (a[0] + (b[0] - a[0]) * v) / 255, green: (a[1] + (b[1] - a[1]) * v) / 255, blue: (a[2] + (b[2] - a[2]) * v) / 255)
    }
    private var band: some View {
        Path { p in
            p.move(to: CGPoint(x: 152, y: 0)); p.addCurve(to: CGPoint(x: 132, y: 300), control1: CGPoint(x: 150, y: 120), control2: CGPoint(x: 134, y: 190))
            p.addLine(to: CGPoint(x: 468, y: 300)); p.addCurve(to: CGPoint(x: 448, y: 0), control1: CGPoint(x: 466, y: 190), control2: CGPoint(x: 450, y: 120)); p.closeSubpath()
        }
        .fill(LinearGradient(stops: [.init(color: hex(0x171B25), location: 0.205), .init(color: hex(0x59637C), location: 0.235), .init(color: hex(0x3B4357), location: 0.29), .init(color: hex(0x434C62), location: 0.47),
                                     .init(color: hex(0x363E51), location: 0.64), .init(color: hex(0x515B73), location: 0.70), .init(color: hex(0x141822), location: 0.735)], startPoint: .leading, endPoint: .trailing))
        .overlay(LinearGradient(stops: [.init(color: .black.opacity(0.75), location: 0), .init(color: .black.opacity(0.15), location: 0.5), .init(color: .black.opacity(0), location: 0.62), .init(color: .black.opacity(0.7), location: 0.80)], startPoint: .top, endPoint: .bottom).blendMode(.sourceAtop))
        .compositingGroup()
        .frame(width: 640, height: 300)
    }
    private var crown: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(LinearGradient(stops: [.init(color: hex(0x4A546B), location: 0), .init(color: hex(0xA9B4CB), location: 0.18), .init(color: hex(0xEEF2FA), location: 0.40), .init(color: hex(0xB4BED3), location: 0.66), .init(color: hex(0x465067), location: 1)], startPoint: .top, endPoint: .bottom))
            VStack(spacing: 0) { ForEach(0..<24, id: \.self) { _ in VStack(spacing: 0) { Color.black.opacity(0.42).frame(height: 1.2); Color.white.opacity(0.35).frame(height: 0.8); Color.clear.frame(height: 1.2) } } }
                .frame(width: 15, height: 76).offset(x: -1.5)
            LinearGradient(colors: [.black.opacity(0.55), .clear, .white.opacity(0.15), .black.opacity(0.35)], startPoint: .leading, endPoint: .trailing).clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }.frame(width: 24, height: 86)
    }
    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.clear
            band
            band.scaleEffect(y: -1).offset(y: 660)
            hex(0x2A3040).frame(width: 12, height: 70).offset(x: 512, y: 348)
            crown.offset(x: 517, y: 340)
            RoundedRectangle(cornerRadius: 4).fill(LinearGradient(colors: [hex(0x55607A), hex(0xC9D2E4), hex(0x7F8BA5)], startPoint: .leading, endPoint: .trailing)).frame(width: 11, height: 128).offset(x: 512, y: 492)
            ZStack {
                ForEach(0..<33, id: \.self) { i in body(Double(i) * 0.4).fill(metal(Double(i) / 32)) }
                body(0).strokeBorder(AngularGradient(stops: [.init(color: .black.opacity(0.22), location: 0), .init(color: .black.opacity(0.10), location: 0.12), .init(color: .white.opacity(0.10), location: 0.27), .init(color: .black.opacity(0.18), location: 0.42),
                    .init(color: .white.opacity(0.30), location: 0.62), .init(color: .white.opacity(0.45), location: 0.70), .init(color: .black.opacity(0.05), location: 0.84), .init(color: .black.opacity(0.22), location: 1)], center: .center), lineWidth: 13)
                body(12.6).fill(hex(0x161A24))
                body(14).fill(.black)
                body(15).strokeBorder(LinearGradient(colors: [.white.opacity(0.42), .white.opacity(0.06), .white.opacity(0.03), .white.opacity(0.24)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 3).blur(radius: 2)
            }
            .compositingGroup()
            .frame(width: 436, height: 506).offset(x: 82, y: 227)
            RoundedRectangle(cornerRadius: 92, style: .continuous).frame(width: 364, height: 434).offset(x: 118, y: 263).blendMode(.destinationOut)      // экран пробит насквозь, вместе с ремешком
        }.compositingGroup().frame(width: 640, height: 960)
    }
}
