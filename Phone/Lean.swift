import CoreMotion

/// Наклон телефона. Нулём считается то, как ты держишь его сейчас: к новой позе датчик привыкает за пару секунд,
/// поэтому всё работает и сидя, и лёжа.
final class Lean {
    static let strength = 0.75     // насколько фигура поворачивается вслед за телефоном
    static let limit = 0.30        // предел поворота, радианы

    private let motion = CMMotionManager()
    private var rest: (x: Double, y: Double)?, last: Double?

    func start() {
        guard motion.isDeviceMotionAvailable, !motion.isDeviceMotionActive else { return }
        motion.deviceMotionUpdateInterval = 1.0 / 60
        motion.startDeviceMotionUpdates()
    }

    func stop() { motion.stopDeviceMotionUpdates(); rest = nil; last = nil }

    func read(now: Double) -> (yaw: Double, tilt: Double) {
        guard let g = motion.deviceMotion?.gravity else { return (0, 0) }
        let old = rest ?? (g.x, g.y), k = 1 - exp(-min(max(now - (last ?? now), 0), 0.1) / 2.5)
        let new = (x: old.x + (g.x - old.x) * k, y: old.y + (g.y - old.y) * k)
        rest = new; last = now
        func soft(_ v: Double) -> Double { Self.limit * tanh(v * Self.strength / Self.limit) }
        return (soft(g.x - new.x), soft(g.y - new.y))
    }
}
