import Foundation

/// «Судьба»: при каждом заходе тасует всю колоду заново. Листать можно сколько угодно.
/// Сначала идут цитаты, которых ты ещё не видел, а когда увидишь все, круг начинается снова.
struct Fate {
    static let laps = 2           // сколько раз подряд уложена колода: 2000 экранов, до конца не докрутить
    static let pause = 10         // картинка и предмет на ней не повторяются минимум столько экранов

    private(set) var quotes: [Quote] = []
    private(set) var seen: Set<Int> = []
    var favour: Set<Int> = []     // цитаты выбранных секций: они идут первыми

    /// Новый порядок. `read`: номера экранов, на которых ты задержался в прошлый раз.
    /// `keep`: сколько цитат из начала колоды остаются на местах, когда она меняется прямо на глазах.
    mutating func deal(read: Set<Int> = [], keep: Int = 0, book: [Quote] = QuoteBook.all, laps: Int = Fate.laps) {
        seen.formUnion(read.filter(quotes.indices.contains).map { quotes[$0].id })
        if book.allSatisfy({ seen.contains($0.id) }) { seen = [] }
        if !favour.isEmpty, favour.isSubset(of: seen) { seen.subtract(favour) }     // секция прочитана целиком: начинаем её заново
        quotes = Array(quotes.prefix(keep))
        let held = Set(quotes.map(\.id))
        lay(book.filter { !seen.contains($0.id) && !held.contains($0.id) })
        lay(book.filter { seen.contains($0.id) && !held.contains($0.id) })
        for _ in 1..<laps { lay(book) }
    }

    /// Запоминает прочитанное по номерам цитат, а не по местам в колоде.
    mutating func mark(_ ids: Set<Int>) { seen.formUnion(ids) }

    /// Докладывает цитаты в случайном порядке: по одной на картинку, потом ещё по одной и так далее.
    private mutating func lay(_ pool: [Quote]) {
        let start = quotes.count
        var piles = Dictionary(grouping: pool.shuffled(), by: \.scene)
        while !piles.isEmpty {
            var round = Array(piles.keys)
            while !round.isEmpty {
                let recent = quotes.suffix(Self.pause).map(\.scene), subjects = recent.map(\.subject)
                func fresh(_ i: Int) -> Bool { !subjects.contains(round[i].subject) }
                // Почти всегда подходит первая же случайная картинка, весь круг просматриваем только в его конце.
                let i = (0..<8).lazy.map { _ in round.indices.randomElement()! }.first(where: fresh)
                    ?? round.indices.filter(fresh).randomElement()
                    ?? round.indices.filter { !recent.contains(round[$0]) }.randomElement()
                    ?? round.indices.randomElement()!
                let scene = round[i]
                round.swapAt(i, round.count - 1); round.removeLast()
                quotes.append(piles[scene]!.removeLast())
                if piles[scene]!.isEmpty { piles[scene] = nil }
            }
        }
        if !favour.isEmpty { lean(from: start) }
    }

    /// Сначала идут выбранные секции, потом всё остальное. Картинки по-прежнему не повторяются рядом.
    private mutating func lean(from start: Int) {
        let part = Array(quotes[start...])
        let lines = [part.filter { favour.contains($0.id) }, part.filter { !favour.contains($0.id) }]
        var heads = [0, 0], used = lines.map { [Bool](repeating: false, count: $0.count) }
        quotes.removeSubrange(start...)
        for _ in part {
            for i in 0...1 { while heads[i] < used[i].count, used[i][heads[i]] { heads[i] += 1 } }
            let recent = quotes.suffix(Self.pause).map(\.scene), subjects = recent.map(\.subject)
            func find(_ fits: (Quote) -> Bool) -> (Int, Int)? {
                for k in 0...1 { for i in heads[k]..<lines[k].count where !used[k][i] && fits(lines[k][i]) { return (k, i) } }
                return nil
            }
            // Последние цитаты секции могут оказаться с одной картинкой: тогда между ними встанет другая.
            let (k, i) = find { !subjects.contains($0.scene.subject) } ?? find { !recent.contains($0.scene) } ?? find { _ in true }!
            used[k][i] = true
            quotes.append(lines[k][i])
        }
    }
}

extension Fate {
    private static let key = "seen"

    /// Достаёт из памяти часов, что уже показано, и сразу тасует.
    static func load(from store: UserDefaults = .standard, book: [Quote] = QuoteBook.all, laps: Int = Fate.laps, favour: Set<Int> = []) -> Fate {
        var fate = Fate()
        fate.favour = favour
        fate.seen = Set(store.array(forKey: key) as? [Int] ?? [])
        fate.deal(book: book, laps: laps)
        return fate
    }

    func save(to store: UserDefaults = .standard) { store.set(Array(seen), forKey: Self.key) }
}
