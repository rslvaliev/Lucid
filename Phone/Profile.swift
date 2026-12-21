import Foundation
import Observation

/// Профиль живёт только на этом телефоне: ни сервера, ни входа. Секции и язык уходят на часы напрямую, см. Link.
@Observable final class Profile {
    var name: String { didSet { if name.count > 24 { name = String(name.prefix(24)) }; store.set(name, forKey: "name") } }
    var moods: Set<Mood> { didSet { store.set(moods.map(\.rawValue), forKey: "moods") } }
    var sections: Set<Section> { didSet { store.set(sections.map(\.rawValue), forKey: "sections") } }
    /// Настройка пройдена. Больше сама не появится.
    var ready: Bool { didSet { store.set(ready, forKey: "ready") } }

    @ObservationIgnored private let store: UserDefaults

    init(_ store: UserDefaults = .standard) {
        self.store = store
        name = store.string(forKey: "name") ?? ""
        moods = Set((store.stringArray(forKey: "moods") ?? []).compactMap(Mood.init))
        sections = Set((store.stringArray(forKey: "sections") ?? []).compactMap(Section.init))
        ready = store.bool(forKey: "ready")
    }

    var called: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }
    var favour: Set<Int> { Section.quotes(sections) }

    func toggle(_ mood: Mood) {
        moods.formSymmetricDifference([mood])
        sections = moods.reduce(into: []) { $0.formUnion($1.sections) }
    }
    func toggle(_ section: Section) { sections.formSymmetricDifference([section]) }
}
