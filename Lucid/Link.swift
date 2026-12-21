import WatchConnectivity

/// Связь телефона и часов. Телефон говорит, часы слушают.
/// Система хранит только последнюю посылку и сама отдаёт её, когда часы рядом и приложение на них открыто.
/// В фоне ничего не работает, и всё идёт напрямую между устройствами, без сервера.
final class Link: NSObject, WCSessionDelegate {
    static let shared = Link()

    /// Часы: пришёл новый выбор. Вызывается на главном потоке.
    var heard: ((Choice) -> Void)?
    private var choice: Choice?

    func start() {
        #if targetEnvironment(simulator)
        listen()
        #endif
        guard WCSession.isSupported(), WCSession.default.delegate == nil else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    func session(_ session: WCSession, activationDidCompleteWith state: WCSessionActivationState, error: Error?) {
        #if os(watchOS)
        hear(session.receivedApplicationContext)
        #else
        DispatchQueue.main.async { self.push() }
        #endif
    }

    #if os(watchOS)
    func session(_ session: WCSession, didReceiveApplicationContext context: [String: Any]) { hear(context) }

    private func hear(_ context: [String: Any]) {
        guard let new = Choice(message: context) else { return }
        DispatchQueue.main.async { self.heard?(new) }
    }
    #else
    func tell(_ new: Choice) {
        choice = new
        push()
        #if targetEnvironment(simulator)
        try? PropertyListSerialization.data(fromPropertyList: new.message, format: .binary, options: 0).write(to: Self.desk, options: .atomic)
        #endif
    }

    private func push() {
        let session = WCSession.default
        guard let choice, session.activationState == .activated, session.isPaired, session.isWatchAppInstalled else { return }
        // Метка времени: одинаковую посылку система не повторяет, а часы могли поставить приложение заново.
        try? session.updateApplicationContext(choice.message.merging(["at": Date.now]) { a, _ in a })
    }

    /// Часы привязали или поставили на них приложение: рассказываем всё с начала.
    func sessionWatchStateDidChange(_ session: WCSession) { DispatchQueue.main.async { self.push() } }
    func sessionDidBecomeInactive(_ session: WCSession) {}
    func sessionDidDeactivate(_ session: WCSession) { session.activate() }
    #endif

    #if targetEnvironment(simulator)
    // В симуляторе watchOS 27 нет службы, через которую пара узнаёт о приложениях друг друга, и посылки не ходят.
    // Поэтому там выбор передаётся файлом на Mac. В сборку для устройств этот кусок не попадает.
    private static let desk = URL(fileURLWithPath: "/tmp/lucid-link.plist")

    private func listen() {
        #if os(watchOS)
        Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
            guard let d = try? Data(contentsOf: Self.desk), let m = try? PropertyListSerialization.propertyList(from: d, format: nil) as? [String: Any] else { return }
            self.hear(m)
        }
        #endif
    }
    #endif
}
