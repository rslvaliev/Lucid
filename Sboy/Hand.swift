import Foundation

/// Палец на экране: превращает касания в листание, подлёт фигуры и её поворот.
/// Ничего не знает про SwiftUI, поэтому его проверяет `./Tools/preview.sh <папка> hand`.
///
/// Провёл: листает. Коснулся: фигура подлетает и остаётся, палец её крутит, а листание выключено до второго касания.
/// Держишь: подлетает, крутится за пальцем и возвращается, когда отпустишь.
/// На часах листает колёсико (`paging: false`): повёл пальцем, и фигура сразу подлетает и крутится, отпустил, и она вернулась.
final class Hand {
    static let hold = 0.22        // через сколько секунд касание становится удержанием
    static let slack = 10.0       // сколько точек палец может дрожать, пока это ещё касание
    static let limit = 1.0        // дальше этого угла фигура не поворачивается, радианы

    enum Feel { case page, touch }
    var feel: (Feel) -> Void = { _ in }

    var count: Int                        // сколько экранов в колоде
    let paging: Bool
    private(set) var page = 0             // цитата, к которой летим
    private(set) var touched: Int?        // цитата, фигура которой подлетела
    private(set) var pose = Pose()

    private enum Mode { case free, waiting, paging, turning }
    private var mode = Mode.free, held = false, sideways = false
    private var start = CGPoint.zero, since = 0.0
    private var pull = 0.0                // на сколько страниц палец уже утянул
    private var want = (yaw: 0.0, tilt: 0.0)
    private var span = 1.0, reach = 1.0   // путь пальца на страницу и на поворот, точек
    private var last: Double?

    init(count: Int = .max, paging: Bool = true) { self.count = count; self.paging = paging }
    var busy: Bool { mode != .free }

    /// Где должна быть лента. Первую и последнюю цитату можно лишь чуть оттянуть.
    var target: Double {
        let x = Double(page) + pull, end = Double(count - 1)
        return x < 0 ? -0.22 * tanh(-x / 0.5) : x > end ? end + 0.22 * tanh((x - end) / 0.5) : x
    }
    /// Под пальцем лента идёт плотно, отпущенная докатывается мягко.
    var grip: Double { mode == .paging ? 24 : 9 }

    func began(_ p: CGPoint, in size: CGSize, now: Double) {
        mode = .waiting; start = p; since = now; held = false
        span = size.height * 0.46; reach = size.width * 0.40
    }

    func moved(_ p: CGPoint) {
        var dx = p.x - start.x, dy = p.y - start.y
        if mode == .waiting {
            guard hypot(dx, dy) > Self.slack else { return }
            sideways = abs(dx) > abs(dy)
            // Вблизи палец только крутит фигуру, в любую сторону. Листать можно, когда она вернулась на место.
            mode = touched == page || !paging ? .turning : .paging
            // На своём месте повёрнутая фигура заехала бы на текст, поэтому крутим её только вблизи.
            if mode == .turning, touched != page { held = true; touch(page) }
            start = p; dx = 0; dy = 0      // отсчёт заново, чтобы лента не прыгнула на эти 10 точек
        }
        switch mode {
        case .paging: pull = min(max(-(sideways ? dx : dy) / span, -0.98), 0.98)
        case .turning:
            // Чем дальше, тем туже: упора и рывка нет.
            want = (Self.limit * tanh(dx / reach), -0.7 * Self.limit * tanh(dy / reach))
        default: break
        }
    }

    /// `velocity`: скорость пальца в точках в секунду.
    func ended(_ velocity: CGVector) {
        switch mode {
        case .waiting: tap()
        case .paging:
            let throwing = pull - (sideways ? velocity.dx : velocity.dy) * 0.16 / span
            turn(to: page + (throwing > 0.32 ? 1 : throwing < -0.32 ? -1 : 0))
        case .turning: if held { touch(nil) }
        case .free: break
        }
        rest()
    }

    /// Система забрала касание себе: например, свайп домой.
    func cancelled() {
        guard mode != .free else { return }
        if held { touched = nil }
        rest()
    }

    /// Касание без пальца: для VoiceOver.
    func tap() { touch(touched == page ? nil : page) }

    func turn(to new: Int) {
        let next = min(max(new, 0), count - 1)
        guard next != page else { return }
        page = next; touched = nil; feel(.page)
    }

    func reset() { page = 0; touched = nil; pose = Pose(); rest(); last = nil }

    private func rest() { mode = .free; held = false; pull = 0; want = (0, 0) }
    private func touch(_ new: Int?) { touched = new; feel(.touch) }

    /// Каждый кадр. `lean`: наклон телефона, уже в радианах.
    func step(lean: (yaw: Double, tilt: Double) = (0, 0), now: Double) {
        if mode == .waiting, now - since > Self.hold {
            mode = .turning; held = touched != page
            if held { touch(page) }
        }
        defer { last = now }
        guard let last, now > last else { return }
        let dt = min(now - last, 0.1), firm = mode == .turning ? 16.0 : 7.0
        var p = pose
        (p.yaw, p.yawRate) = Self.glide(p.yaw, p.yawRate, want.yaw + lean.yaw, firm, dt)
        (p.tilt, p.tiltRate) = Self.glide(p.tilt, p.tiltRate, want.tilt + lean.tilt, firm, dt)
        pose = p
    }

    private static func glide(_ x: Double, _ v: Double, _ target: Double, _ firm: Double, _ dt: Double) -> (Double, Double) {
        var x = x, v = v
        Follower.spring(&x, &v, to: target, firm, dt)
        return (x, v)
    }
}
