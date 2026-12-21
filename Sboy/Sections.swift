import Foundation

/// Секция цитат. Какие цитаты в неё входят, записано в последнем столбце English.swift.
enum Section: String, CaseIterable, Identifiable {
    case love, heartbreak, friends, joy
    case calm, worth, affirm, faith, night
    case drive, courage, freedom, success, money
    case wisdom, nietzsche, stoic, art, irony, raw
    var id: String { rawValue }

    /// Название на двух языках и предмет, которым секция обозначена.
    private var card: (ru: String, en: String, thing: String) {
        switch self {
        case .love: ("Любовь", "Love", "heart")
        case .heartbreak: ("Разбитое сердце", "Heartbreak", "sadmask")
        case .friends: ("Дружба", "Friendship", "link")
        case .joy: ("Позитив", "Positivity", "sunflower")
        case .calm: ("Душевный покой", "Peace of mind", "lotus")
        case .worth: ("Самооценка", "Self-worth", "diamond")
        case .affirm: ("Аффирмации", "Affirmations", "speech")
        case .faith: ("Вера", "Faith", "candle")
        case .night: ("Перед сном", "Before sleep", "crescent")
        case .drive: ("Мотивация", "Motivation", "rocket")
        case .courage: ("Смелость", "Courage", "shield")
        case .freedom: ("Свобода", "Freedom", "butterfly")
        case .success: ("Успех", "Success", "trophy")
        case .money: ("Деньги", "Money", "coin")
        case .wisdom: ("Смысл жизни", "Meaning", "compass")
        case .nietzsche: ("Ницше", "Nietzsche", "bolt")
        case .stoic: ("Стоики", "Stoics", "temple")
        case .art: ("Творчество", "Creativity", "palette")
        case .irony: ("Ирония", "Irony", "mask")
        case .raw: ("Без фильтров", "Unfiltered", "flame")
        }
    }
    var thing: String { card.thing }
    func name(_ language: Language) -> String { language == .ru ? card.ru : card.en }

    /// Номера цитат из этих секций. Если не выбрано ничего или выбрано всё, предпочтений нет.
    static func quotes(_ chosen: Set<Section>) -> Set<Int> {
        chosen.isEmpty || chosen.count == allCases.count ? [] : Set(Edition.all.filter { !$0.value.passport.sections.isDisjoint(with: chosen) }.keys)
    }
}

/// За чем человек пришёл. Ответ заранее отмечает подходящие секции.
enum Mood: String, CaseIterable, Identifiable {
    case rest, heal, power, trust, sense, smile
    var id: String { rawValue }

    func name(_ language: Language) -> String {
        switch self {
        case .rest: language == .ru ? "Успокоиться и уснуть" : "Wind down and sleep"
        case .heal: language == .ru ? "Пережить сложное время" : "Get through a hard time"
        case .power: language == .ru ? "Набраться сил" : "Gather strength"
        case .trust: language == .ru ? "Поверить в себя" : "Believe in myself"
        case .sense: language == .ru ? "Найти смысл" : "Find meaning"
        case .smile: language == .ru ? "Просто улыбнуться" : "Just smile"
        }
    }

    /// Предмет, которым ответ обозначен.
    var thing: String {
        switch self {
        case .rest: Section.night.thing
        case .heal: Section.heartbreak.thing
        case .power: Section.drive.thing
        case .trust: Section.worth.thing
        case .sense: Section.wisdom.thing
        case .smile: Section.joy.thing
        }
    }

    var sections: Set<Section> {
        switch self {
        case .rest: [.night, .calm, .stoic]
        case .heal: [.heartbreak, .calm, .faith, .affirm]
        case .power: [.drive, .courage, .success]
        case .trust: [.worth, .affirm, .courage]
        case .sense: [.wisdom, .nietzsche, .stoic, .faith]
        case .smile: [.joy, .irony, .raw]
        }
    }
}
