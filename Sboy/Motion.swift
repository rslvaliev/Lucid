import Foundation

/// Плавный переход с нулевой скоростью и ускорением на концах.
func ease(_ x: Double) -> Double {
    let v = min(max(x, 0), 1)
    return v * v * v * (v * (v * 6 - 15) + 10)
}

/// Догоняет колёсико с инерцией: без рывков и без отскока (критически затухающая пружина).
final class Follower {
    static let opening = -0.5                // первая цитата появляется из чёрного
    private(set) var position = opening
    private(set) var velocity = 0.0          // страниц в секунду
    private(set) var age = 0.0               // сколько секунд цитата стоит перед глазами
    private(set) var read: Set<Int> = []     // экраны, на которых задержались дольше секунды
    private(set) var near = 0.0              // касание: 0 фигура на месте, 1 подлетела вплотную
    private(set) var rush = 0.0              // скорость этого подлёта, в секунду
    private var held = false                 // куда летим: к экрану или обратно
    private var page = -1
    private(set) var samples = 9             // предел промежуточных положений для motion blur
    private var last: Double?
    private var pace = 1.0 / 60

    func reset() { position = Self.opening; velocity = 0; age = 0; near = 0; rush = 0; held = false; page = -1; read = []; last = nil }

    /// Без анимации: сразу в конечное положение.
    func snap(to target: Double, touched: Int? = nil) {
        position = target; velocity = 0; age = 10; page = Int(target.rounded()); last = nil
        held = touched == page; near = held ? 1 : 0; rush = 0
        read.insert(page)
    }

    /// `touched`: цитата, которой коснулись, или nil.
    func step(to target: Double, touched: Int? = nil, grip: Double = 11, now: Double) {
        defer { last = now }
        guard let last, now > last else { return }
        let dt = min(now - last, 0.1), stiffness = position < 0 ? min(grip, 5) : grip   // открытие спокойнее, а листание держится за рукой
        Self.spring(&position, &velocity, to: target, stiffness, dt)
        let shown = Int(position.rounded())
        // Цитата сменилась в полной черноте: новая начинает со своего обычного места.
        if shown != page { page = shown; age = 0; near = 0; rush = 0; held = false }
        // Пока листаем прочь, фигура не отступает: из приближения сразу улетает дальше, без остановки.
        if Int(target.rounded()) == page { held = touched == page }
        Self.spring(&near, &rush, to: held ? 1 : 0, Self.dive, dt)
        if !held, near < 0.001, abs(rush) < 0.01 { near = 0; rush = 0 }
        if abs(position - Double(page)) < 0.4 { age = min(age + dt, 10) }
        if age > 1 { read.insert(page) }
        // Если часы не успевают, жертвуем качеством размытия, а не плавностью.
        pace += (dt - pace) * 0.03
        if pace > 1.0 / 38, samples > 4 { samples -= 1; pace = 1.0 / 60 }
    }

    private static let dive = 6.5            // как быстро фигура подлетает от касания: больше число, быстрее

    /// Точный шаг пружины без отскока.
    static func spring(_ x: inout Double, _ v: inout Double, to target: Double, _ stiffness: Double, _ dt: Double) {
        let gap = x - target, pull = (v + stiffness * gap) * dt, fade = exp(-stiffness * dt)
        v = (v - stiffness * pull) * fade
        x = target + (gap + pull) * fade
    }
}
