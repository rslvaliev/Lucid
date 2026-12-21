import Foundation

/// На каком языке показываем цитаты. Чтобы добавить язык, допиши его сюда и заведи таблицу, как в English.swift.
enum Language: String, CaseIterable, Identifiable {
    case ru, en
    var id: String { rawValue }

    /// Язык телефона, а если такого у нас нет, английский.
    static var system: Language { Locale.preferredLanguages.lazy.compactMap { Language(rawValue: String($0.prefix(2))) }.first ?? .en }
}

/// Паспорт цитаты: он разграничивает, что можно показывать всем, а что оставляем только для себя.
struct Passport {
    enum Rights: String {
        case own         // строка написана для приложения
        case free        // автор давно в общественном достоянии, перевод наш
        case held        // текст, скорее всего, ещё под защитой
    }
    let rights: Rights
    let checked: Bool    // авторство подтверждено источником
    let source: String
    let sections: Set<Section>

    /// Готова к публичной версии: права свободны, а автор проверен.
    var open: Bool { rights == .own || (rights == .free && checked) }
}

/// Одна и та же цитата на разных языках. Номер у неё общий, поэтому язык можно сменить прямо на открытом экране.
struct Edition {
    let texts: [Language: (text: String, author: String?)]
    let passport: Passport

    /// Ключ: номер цитаты в `QuoteBook`.
    static let all: [Int: Edition] = {
        var out: [Int: Edition] = [:]
        for line in table.split(separator: "\n") {
            let c = line.split(separator: "|", omittingEmptySubsequences: false).map { $0.trimmingCharacters(in: .whitespaces) }
            let sure = !c[3].hasSuffix("?"), rights = Passport.Rights(rawValue: c[3].replacingOccurrences(of: "?", with: ""))!
            out[QuoteBook.number(QuoteBook.parse(c[0]).0)] = Edition(texts: [.en: (c[1], c[2].isEmpty ? nil : c[2])],
                                                                    passport: Passport(rights: rights, checked: sure, source: c[4],
                                                                                       sections: Set(c[5].split(separator: " ").map { Section(rawValue: String($0))! })))
        }
        return out
    }()
}

extension Quote {
    var passport: Passport? { Edition.all[id]?.passport }

    /// Та же цитата с той же картинкой на другом языке. Нет перевода — нет и цитаты.
    func told(in language: Language) -> Quote? {
        if case .lesson(let figure) = scene { return .lesson(language, figure) }
        return language == self.language ? self : QuoteBook.books[language]?[id]
    }
}

extension QuoteBook {
    /// Готовые книги на всех языках, кроме исходного. Собираются один раз при запуске: на лету это стоило бы кадров.
    fileprivate static let books: [Language: [Int: Quote]] = Dictionary(uniqueKeysWithValues: Language.allCases.filter { $0 != .ru }.map { l in
        (l, Dictionary(uniqueKeysWithValues: all.compactMap { q in
            guard let t = Edition.all[q.id]?.texts[l] else { return nil }
            let (text, accents) = parse(t.text)
            return (q.id, Quote(id: q.id, text: text, author: t.author, scene: q.scene, accents: accents, language: l))
        }))
    })

    /// Цитаты, у которых есть все языки. Цитата без перевода на телефон не попадёт.
    static let translated = all.filter { q in Language.allCases.allSatisfy { q.told(in: $0) != nil } }

    /// Колода на нужном языке. Порядок общий, меняются только слова.
    static func tell(_ deck: [Quote], in language: Language) -> [Quote] {
        language == .ru ? deck : deck.map { $0.told(in: language) ?? $0 }
    }
}
