import SwiftUI

/// Как повёрнута вся сцена: наклоном телефона или пальцем. На часах всегда ноль.
struct Pose {
    var yaw = 0.0, tilt = 0.0              // радианы
    var yawRate = 0.0, tiltRate = 0.0      // скорость поворота, нужна для motion blur
}

/// Вся картинка целиком. Зависит только от входных значений, поэтому её можно рендерить и на Mac.
struct Stage: View {
    let quotes: [Quote]
    var position = 0.0       // положение колёсика: 0 первая цитата, 1 вторая и так далее
    var age = 10.0           // сколько секунд цитата стоит перед глазами
    var near = 0.0           // касание: 0 фигура на месте, 1 подлетела вплотную и закрыла текст
    var rush = 0.0           // скорость подлёта, нужна для motion blur
    let time: Double
    var samples = 9
    var phone = false        // раскладка для высокого экрана
    var pose = Pose()
    var parting: Quote?      // прежний текст, который уходит при смене языка
    var parted = 1.0         // насколько он уже ушёл

    var body: some View {
        Canvas { c, size in
            // Между цитатами экран уходит в чёрный, поэтому видна всегда только ближайшая.
            let i = Int(position.rounded())
            guard quotes.indices.contains(i) else { return }
            let page = Page(quotes[i], size, phone: phone), away = min(abs(position - Double(i)) * 2, 1)
            page.drawText(c, away, near: near, age: age, time: time)
            if let parting, parted < 1 {
                Page(parting, size, phone: phone).drawText(c, max(away, parted), near: near, age: 10, time: time)
            }
            page.drawFigure(c, away, near: near, rush: rush, pose: pose, time: time, cap: samples)
        }
        .background(.black)
        .accessibilityElement()
        .accessibilityLabel(label)
    }

    private var label: String {
        let i = min(max(Int(position.rounded()), 0), quotes.count - 1)
        return quotes.isEmpty ? "" : [quotes[i].text, quotes[i].author].compactMap { $0 }.joined(separator: ". ")
    }
}

/// Одна цитата на экране и единственный переход, одинаковый для всех картинок.
/// Уход: фигура летит со своего места к середине экрана и на тебя, всё блюрится и гаснет в чёрный.
/// Приход: фигура появляется в середине уже слишком близко и отдаляется на своё место.
/// Это одна и та же кривая, а ведёт её только колёсико: как крутишь, с такой скоростью и в ту сторону всё и летит.
struct Page {
    static let figure = 0.56      // доля высоты, которую занимает фигура в полном размере
    static let bottom = 0.075     // отступ от нижних скруглённых углов
    static let shutter = 0.05     // самая длинная «выдержка» motion blur у фигур, секунды
    static let gap = 1.3          // предел расстояния между соседними копиями, точек: дальше видны отдельные контуры
    static let speed = 0.8        // общий темп анимаций
    static let close = 1.4        // во сколько раз фигура больше обычной, когда её коснулись

    /// Середина текста на телефоне. На самом низком экране чуть ниже, чтобы фигура не подходила к словам вплотную.
    static func middle(_ height: Double) -> Double { max(height * 0.70, 469) }

    let quote: Quote, size: CGSize, phone: Bool
    private let text: Lettering
    private let inner: CGSize     // холст, на котором живёт фигура: пропорции всегда как у часов
    private let home: CGPoint     // где середина фигуры в покое
    private let middle: Double    // где середина текста
    private let grown: Double     // во сколько раз она вырастает от касания

    init(_ quote: Quote, _ size: CGSize, phone: Bool = false) {
        self.quote = quote; self.size = size; self.phone = phone
        if phone {
            // Высокий экран: фигура во всю ширину чуть выше середины, под ней текст с воздухом вокруг.
            text = Lettering.of(quote, width: min(size.width - 56, 360))
            let w = size.width * 0.96
            inner = CGSize(width: w, height: w * 248 / 208)
            home = CGPoint(x: size.width / 2, y: size.height * 0.345)
            middle = Self.middle(size.height)
            grown = 1.45
            return
        }
        text = Lettering.of(quote, width: size.width - 32)
        // Если текст высокий, фигура уменьшается и не налезает на него.
        let floor = size.height * (1 - Self.bottom)
        let k = min(1, (floor - text.height - 4) / (size.height * Self.figure))
        middle = (size.height * Self.figure * k + floor) / 2
        inner = CGSize(width: size.width * k, height: size.height * k)
        home = CGPoint(x: size.width / 2, y: inner.height * 0.29)
        grown = Self.close / k
    }

    private static func smooth(_ x: Double) -> Double { let v = min(max(x, 0), 1); return v * v * (3 - 2 * v) }

    /// `away` 0: цитата на месте, 1: экран полностью чёрный.
    /// `near` 1: фигура подлетела вплотную, текст ушёл вглубь и расплылся.
    func drawText(_ c: GraphicsContext, _ away: Double, near: Double, age: Double, time: Double) {
        let deep = Self.smooth(near), opacity = (1 - Self.smooth(away / 0.8)) * (1 - 0.3 * deep)
        guard opacity > 0.003 else { return }
        func paint(_ g: GraphicsContext) {
            var t = g
            t.translateBy(x: size.width / 2, y: middle)
            t.scaleBy(x: 1 - 0.07 * deep, y: 1 - 0.07 * deep)
            text.draw(t, age: age, time: time)
        }
        guard away > 0.001 || near > 0 else { paint(c); return }
        var g = c
        g.opacity = opacity
        g.addFilter(.blur(radius: size.width * (0.06 * Self.smooth(away / 0.8) + 0.035 * deep)))
        g.drawLayer { paint($0) }
    }

    func drawFigure(_ c: GraphicsContext, _ away: Double, near: Double, rush: Double, pose: Pose = Pose(), time: Double, cap: Int) {
        let opacity = 1 - Self.smooth((away - 0.4) / 0.6)
        guard opacity > 0.003 else { return }
        let flight = pow(away, 1.6)              // приближение: трогается мягко, но сразу
        let centre = Self.smooth(away / 0.75)    // до середины экрана долетает ещё яркой

        func world(_ shift: Double) -> World {
            var w = Worlds.make(quote.scene, inner, (time + shift) * Self.speed)
            if phone { for i in w.slabs.indices { w.slabs[i].fine = 12; w.slabs[i].shades = 24 } }
            // Камера тоже движется во время «выдержки», поэтому подлёт получает настоящий motion blur.
            let deep = Self.smooth(near + rush * shift)
            w.place(dx: (size.width - inner.width) / 2, dy: home.y - inner.height * 0.29, anchor: home, zoom: 1)
            w.turn(yaw: pose.yaw + pose.yawRate * shift, tilt: pose.tilt + pose.tiltRate * shift, centre: home, reach: inner.width / 2)
            w.place(dx: 0, dy: (size.height / 2 - home.y) * (1 - (1 - centre) * (1 - deep)),
                    anchor: home, zoom: exp(1.15 * flight + log(grown) * deep))
            return w
        }
        let blur = size.width * 0.09 * Self.smooth(away)
        let path = world(-Self.shutter / 2).travel(to: world(Self.shutter / 2))
        let open = Self.shutter * min(1, Double(cap) * Self.gap / max(path, 0.001))
        // Под блюром промежуточные положения не видны, не тратим на них силы.
        let count = blur > 3 ? 1 : min(max(Int((path * open / Self.shutter / Self.gap).rounded(.up)), 4), cap)
        func paint(_ g: GraphicsContext) {
            drawWorld(g, middle: world(0), samples: (0..<count).map { world(((Double($0) + 0.5) / Double(count) - 0.5) * open) }, unit: size.width)
        }
        guard away > 0.001 else { paint(c); return }
        var g = c
        g.opacity = opacity
        g.addFilter(.blur(radius: blur))
        g.drawLayer { paint($0) }
    }
}
