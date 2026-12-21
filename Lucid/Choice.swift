import Foundation

/// То, что человек выбрал на телефоне и что должно быть таким же на часах.
struct Choice: Equatable {
    var ready = false            // настройка на телефоне пройдена
    var sections: Set<Section> = []
    var language = Language.system

    var favour: Set<Int> { Section.quotes(sections) }
}

extension Choice {
    /// Что часы запомнили с прошлого раза. Пока телефон ничего не прислал, настройка не пройдена.
    init(from store: UserDefaults) {
        self.init(ready: store.bool(forKey: "ready"),
                  sections: Set((store.stringArray(forKey: "sections") ?? []).compactMap(Section.init)),
                  language: store.string(forKey: "language").flatMap(Language.init) ?? .system)
    }

    func save(to store: UserDefaults = .standard) { message.forEach { store.set($1, forKey: $0) } }

    /// Посылка между устройствами. Незнакомые секции пропускаем: версии приложений могут разойтись.
    init?(message: [String: Any]) {
        guard let ready = message["ready"] as? Bool, let names = message["sections"] as? [String],
              let language = (message["language"] as? String).flatMap(Language.init) else { return nil }
        self.init(ready: ready, sections: Set(names.compactMap(Section.init)), language: language)
    }

    var message: [String: Any] { ["ready": ready, "sections": sections.map(\.rawValue).sorted(), "language": language.rawValue] }
}
