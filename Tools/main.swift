// Рендер сцен на Mac без Xcode: ./Tools/preview.sh <папка>
import SwiftUI
import AppKit

setvbuf(stdout, nil, _IOLBF, 0)
let out = URL(fileURLWithPath: CommandLine.arguments[1])
let mode = CommandLine.arguments[2]

func check(_ ok: Bool, _ name: String) { print(ok ? "ok   \(name)" : "FAIL \(name)"); if !ok { exit(1) } }

@MainActor func png<V: View>(_ v: V, _ name: String, scale: CGFloat = 2) {
    let r = ImageRenderer(content: v); r.scale = scale
    try! NSBitmapImageRep(cgImage: r.cgImage!).representation(using: .png, properties: [:])!.write(to: out.appendingPathComponent(name))
}
func watch<V: View>(_ v: V, _ w: CGFloat, _ h: CGFloat) -> some View {
    v.frame(width: w, height: h).clipShape(RoundedRectangle(cornerRadius: w * 0.25, style: .continuous)).padding(5).background(Color(white: 0.22))
}
let launch = DispatchTime.now().uptimeNanoseconds
let book = QuoteBook.all
let loaded = Double(DispatchTime.now().uptimeNanoseconds - launch) / 1e6
let pictures = Picture.all, first = Dictionary(book.map { ($0.scene, $0) }) { a, _ in a }
func one(_ p: Picture) -> Quote { first[p]! }
func one(_ k: SceneKind) -> Quote { one(.drawn(k)) }
func title(_ p: Picture) -> String {
    if case .built(let i) = p { "\(Built.all[i].thing)+\(Built.all[i].friend) \(Built.all[i].dance)" } else { p.subject }
}

MainActor.assumeIsolated {
    switch mode {
    case "test":
        var orders = Set<[Int]>()
        var close = 0
        for _ in 0..<200 {
            var f = Fate(); f.deal()
            if f.quotes.count != book.count * Fate.laps { check(false, "в колоде не все цитаты") }
            for lap in 0..<Fate.laps where Set(f.quotes[lap * book.count ..< (lap + 1) * book.count].map(\.id)).count != book.count { check(false, "повтор внутри круга") }
            for i in 1..<f.quotes.count where f.quotes[max(0, i - Fate.pause)..<i].contains(where: { $0.scene == f.quotes[i].scene }) { check(false, "картинка повторилась раньше \(Fate.pause) экранов") }
            for i in 1..<f.quotes.count where f.quotes[max(0, i - Fate.pause)..<i].contains(where: { $0.scene.subject == f.quotes[i].scene.subject }) { close += 1 }
            orders.insert(f.quotes.prefix(book.count).map(\.id))
        }
        check(orders.count == 200, "200 заходов: порядок каждый раз новый, в каждом круге все цитаты, картинки рядом не повторяются")
        print("     предмет повторился раньше \(Fate.pause) экранов: \(close) раз на \(200 * book.count * Fate.laps)")
        var f = Fate(), met: [Int] = []
        f.deal()
        for _ in 0..<book.count / 5 { met += f.quotes.prefix(5).map(\.id); f.deal(read: Set(0..<5)) }
        check(Set(met).count == book.count && f.seen.isEmpty, "по 5 цитат за заход: без повторов, пока не увидишь все, потом заново")
        let store = UserDefaults(suiteName: "lucid-test")!
        f.deal(read: [0, 3]); f.save(to: store)
        check(Fate.load(from: store).seen == f.seen && f.seen.count == 2, "прочитанное сохраняется")
        store.removePersistentDomain(forName: "lucid-test")
        check(Set(book.map(\.text)).count == book.count && Set(book.map(\.id)).count == book.count, "нет дублей, всего \(book.count)")
        print("     Ницше: \(book.filter { $0.author == "Фридрих Ницше" }.count), без автора: \(book.filter { $0.author == nil }.count)")
        check(Set(pictures).count == 560 && book.count == 1120 && Dictionary(grouping: book, by: \.scene).values.allSatisfy { $0.count == 2 }, "560 экранов, 1120 цитат, по 2 на каждый")
        check(Set(Built.all.map { "\($0.thing) \($0.dance)" }).count == Built.all.count, "ни один предмет не танцует один танец дважды")
        print("     танцы: " + Dance.allCases.map { d in "\(d) \(Built.all.filter { $0.dance == d }.count)" }.joined(separator: ", "))
        var bad: [String] = []
        for (w, h) in [(208.0, 248.0), (187.0, 223.0)] {
            for q in book + QuoteBook.tell(book, in: .en) {
                let l = Lettering.of(q, width: w - 32)
                if l.height > h * 0.50 { bad.append("\(Int(w)) pt высота \(l.height): \(q.text)") }
                if l.size < 12 { bad.append("\(Int(w)) pt мелкий кегль \(l.size): \(q.text)") }
                if l.authorWidth > w - 32 { bad.append("\(Int(w)) pt имя автора шире экрана: \(q.author!)") }
                for r in l.lines where r.reduce(0, { $0 + l.words[$1].room }) + 0.2 * l.size * Double(r.count - 1) > w - 32 + 0.01 { bad.append("\(Int(w)) pt строка шире экрана: \(q.text)") }
                for x in l.words {
                    if let a = x.accent, !x.base.matches(a) { bad.append("контуры не совпали: \(x.text)") }
                }
                // Текст не должен вылезать за поля ни в один момент своей анимации.
                for i in 0...240 {
                    let t = Double(i) / 20
                    for p in l.place(age: t, time: t) where p.x < -(w - 32) / 2 - 0.01 || p.x + p.advances.reduce(0, +) > (w - 32) / 2 + 0.01 { bad.append("\(Int(w)) pt вылезает на \(t) с: \(q.text)"); break }
                }
            }
        }
        bad.forEach { print("     " + $0) }
        check(bad.isEmpty, "все цитаты на обоих языках помещаются на 42 и 46 мм, все превращения плавные")
        check(book.filter { $0.accents.contains(true) }.allSatisfy { TypeStyle.of($0).accent != nil } &&
              book.filter { TypeStyle.of($0).accent != nil }.allSatisfy { $0.accents.filter { $0 }.count == 1 }, "играет ровно одно слово и только там, где есть второй стиль")

        let f2 = Follower(); var top = 0.0, jerk = 0.0, was = 0.0, recoil = false, settled = 0.0
        f2.snap(to: 0); f2.step(to: 0, now: 0)
        for i in 1...120 {
            let p0 = f2.position; f2.step(to: 1, now: Double(i) / 60)
            recoil = recoil || f2.position < p0 - 1e-9; top = max(top, f2.position); jerk = max(jerk, abs(f2.velocity - was)); was = f2.velocity
            if settled == 0, f2.position > 0.99 { settled = Double(i) / 60 }
        }
        check(!recoil && top <= 1.000001 && settled < 1, String(format: "колёсико: без отскока, доезжает за %.2f с", settled))

        // Касание: подлёт и возврат, в том числе посреди пути, и уход колёсиком из приближения.
        let f3 = Follower(), page = { (x: Double) in x * x * (3 - 2 * x) }
        f3.snap(to: 0); f3.step(to: 0, now: 0)
        var hop = 0.0, kick = 0.0, over = false, came = 0.0, lit = 0.0, left = 1.0
        for i in 1...600 {
            let t = Double(i) / 60, seen = page(f3.near), pace = f3.rush, at = Int(f3.position.rounded())
            let on = t < 2 || (t >= 4 && t < 4.2) || (t >= 6 && t < 8)      // коснулся, отпустил, передумал на полпути, коснулся и прокрутил
            f3.step(to: t < 8 ? 0 : 1, touched: on ? 0 : nil, now: t)
            over = over || f3.near < 0 || f3.near > 1
            if at != Int(f3.position.rounded()) { lit = max(lit, 1 - abs(f3.position - 1) * 2); left = min(left, seen); continue }
            hop = max(hop, abs(page(f3.near) - seen)); kick = max(kick, abs(f3.rush - pace))
            if came == 0, page(f3.near) > 0.99 { came = t }
        }
        check(!over && hop < 0.06 && kick < 1.2, String(format: "касание: без отскока, подлетает за %.2f с, за кадр не больше %.3f пути", came, hop))
        check(lit < 0.1 && left > 0.9 && f3.near == 0, "касание: колёсико уводит прямо из приближения, сброс только в черноте")

        // Игра шириной: у каждой буквы большой размах, но за кадр она меняется чуть-чуть.
        let l = Lettering.of(one(.collage), width: 176)
        var low = 1.0, high = 0.0, leap = 0.0, idle = 1.0, old = l.place(age: 10, time: 0)
        for i in 1...3600 {
            let new = l.place(age: 10, time: Double(i) / 60)
            var moved = 0.0
            for (a, b) in zip(old, new) where l.words[b.word].accent != nil {
                low = min(low, b.wide[0]); high = max(high, b.wide[0])
                for (m, n) in zip(a.wide, b.wide) { moved = max(moved, abs(m - n)) }
            }
            leap = max(leap, moved); idle = min(idle, moved); old = new
        }
        check(low < 0.05 && high > 0.95 && leap < 0.06 && idle > 0.005, String(format: "буквы играют шириной от %.2f до %.2f, за кадр не больше %.3f и никогда не замирают", low, high, leap))

    case "motion0", "motion1", "motion2", "motion3", "motion4", "motion5":
        // Каждый процесс проверяет свою шестую часть картинок.
        let part = Int(String(mode.last!))!, mine = pictures.indices.filter { $0 % 6 == part }.map { pictures[$0] }, size = CGSize(width: 208, height: 248)
        var rough: [String] = [], outside: [String] = []
        for k in mine {
            // Ищем рывки: за кадр деталь не должна сдвигаться сильно больше, чем за соседние.
            var prev = Worlds.make(k, size, 0), worst = 0.0, still = Double.infinity
            for i in 1...(240 * 30) {
                let w = Worlds.make(k, size, Double(i) / 240 * Page.speed), m = prev.travel(to: w)
                worst = max(worst, m); still = min(still, m); prev = w
            }
            if worst > 0.9 { rough.append("\(title(k)) \(worst)") }
            if still < 0.005 { rough.append("\(title(k)) замирает") }
            // Фигура не должна ни вылезать за экран, ни наезжать на текст.
            var box = CGRect.null
            for i in 0...600 { box = box.union(Worlds.make(k, size, Double(i) / 10).extent) }
            if box.minX < -8 || box.maxX > 216 || (box.minY < -12 && !title(k).hasSuffix(" mobile")) ||   // нити подвесок нарочно уходят вверх
                 box.maxY > 248 * 0.585 { outside.append(String(format: "%@ x %.2f…%.2f y %.2f…%.2f", title(k), box.minX / 208, box.maxX / 208, box.minY / 248, box.maxY / 248)) }
        }
        (rough + outside).forEach { print("     " + $0) }
        check(rough.isEmpty, "часть \(part): \(mine.count) картинок без рывков и остановок")
        check(outside.isEmpty, "часть \(part): ни одна фигура не наезжает на текст и не вылезает за экран")
    case _ where mode.hasPrefix("scenes") || mode.hasPrefix("later"):
        // Лист из 100 экранов: цифра в конце говорит, какая сотня.
        let order = Array(pictures.dropFirst((Int(String(mode.last!))! - 1) * 100))
        let v = VStack(spacing: 0) { ForEach(0..<10) { r in HStack(spacing: 0) { ForEach(0..<10) { c in
            watch(Stage(quotes: [one(order[r * 10 + c])], time: mode.hasPrefix("scenes") ? 5.3 : 13.1), 208, 248) } } } }
        png(v, mode + ".png", scale: 0.7)
    case "touch":
        // Как выглядит касание. Верхний ряд по времени, ниже разные экраны вплотную.
        let f = Follower(); f.snap(to: 0); f.step(to: 0, now: 0)
        var shots: [(Double, Double, Double)] = []
        for n in 1...80 { f.step(to: 0, touched: 0, now: Double(n) / 60); if [1, 8, 13, 18, 24, 32, 45, 70].contains(n) { shots.append((f.near, f.rush, Double(n) / 60)) } }
        png(VStack(spacing: 0) {
            HStack(spacing: 0) { ForEach(0..<8) { i in watch(Stage(quotes: [one(pictures[120])], near: shots[i].0, rush: shots[i].1, time: 5 + shots[i].2), 208, 248) } }
            ForEach(0..<4) { r in HStack(spacing: 0) { ForEach(0..<8) { c in watch(Stage(quotes: [one(pictures[(r * 8 + c) * 15 + 4])], near: 1, time: 7), 208, 248) } } }
        }, "touch.png", scale: 0.8)
    case "near1", "near2", "near3", "near4", "near5":
        // Лист из 100 экранов вплотную, как после касания.
        let order = Array(pictures.dropFirst((Int(String(mode.last!))! - 1) * 100))
        png(VStack(spacing: 0) { ForEach(0..<10) { r in HStack(spacing: 0) { ForEach(0..<10) { c in
            watch(Stage(quotes: [one(order[r * 10 + c])], near: 1, time: 5.3), 208, 248) } } } }, mode + ".png", scale: 0.6)
    case "hand":
        // Телефон: языки, раскладка и жесты.
        let screen = CGSize(width: 402, height: 874), mine = QuoteBook.translated, told = mine.map { $0.told(in: .en)! }
        check(mine.count == book.count && Edition.all.count == book.count && Set(mine.map(\.scene)).count == pictures.count, "телефон: \(Set(mine.map(\.scene)).count) экранов, \(mine.count) цитат, каждая на всех языках")
        check(Edition.all.values.allSatisfy { $0.passport.rights != .own || $0.texts[.en]!.author == nil } && zip(mine, told).allSatisfy { ($0.author == nil) == ($1.author == nil) }, "подпись есть ровно там же, где в русской книге")
        check(zip(mine, told).allSatisfy { $0.accents.contains(true) == $1.accents.contains(true) }, "выделенные слова есть в обоих языках")
        check(Set(told.map(\.text)).count == told.count, "английские тексты не повторяются")
        check(told.allSatisfy { !($0.text + ($0.author ?? "")).unicodeScalars.contains { (0x400...0x4FF).contains($0.value) || "*|".unicodeScalars.contains($0) } }, "в английских текстах нет русских букв и служебных знаков")
        print("     можно публиковать: \(mine.filter { $0.passport!.open }.count), проверить автора: \(mine.filter { !$0.passport!.checked }.count), под защитой: \(mine.filter { $0.passport!.rights == .held }.count)")

        // Прогоняем жесты по кадрам, 120 в секунду, и следим, чтобы ничего не прыгало.
        let hand = Hand(count: 40), f = Follower(); f.snap(to: 0)
        var now = 0.0, slide = 0.0, spin = 0.0, whip = 0.0
        func run(_ seconds: Double, _ each: (Double) -> Void = { _ in }) {
            for i in 1...Int(seconds * 120) {
                each(Double(i) / (seconds * 120)); now += 1.0 / 120
                let p = f.position, y = hand.pose
                hand.step(now: now); f.step(to: hand.target, touched: hand.touched, grip: hand.grip, now: now)
                slide = max(slide, abs(f.position - p)); spin = max(spin, abs(hand.pose.yaw - y.yaw)); whip = max(whip, abs(hand.pose.yawRate - y.yawRate))
            }
        }
        let mid = CGPoint(x: 200, y: 500)
        func swipe(_ dx: Double, _ dy: Double, _ t: Double, flick: Bool = true) {
            hand.began(mid, in: screen, now: now)
            run(t) { hand.moved(CGPoint(x: mid.x + dx * $0, y: mid.y + dy * $0)) }
            hand.ended(flick ? CGVector(dx: dx / t, dy: dy / t) : .zero); run(1.2)
        }
        run(0.5)
        swipe(0, -120, 0.15); check(hand.page == 1 && abs(f.position - 1) < 0.001, "свайп вверх: следующая цитата")
        swipe(0, 120, 0.15); check(hand.page == 0, "свайп вниз: предыдущая")
        swipe(-110, 5, 0.15); check(hand.page == 1, "свайп влево тоже листает вперёд")
        swipe(0, -60, 0.6, flick: false); check(hand.page == 1 && abs(f.position - 1) < 0.001, "не дотянул: цитата возвращается")
        swipe(0, -700, 0.25); check(hand.page == 2, "сильный свайп листает ровно одну")
        hand.began(mid, in: screen, now: now); run(0.08); hand.ended(.zero); run(1.2)
        check(hand.touched == 2 && f.near > 0.99, "касание: фигура подлетела и осталась")
        hand.began(mid, in: screen, now: now); run(0.4) { hand.moved(CGPoint(x: mid.x + 160 * $0, y: mid.y)) }
        check(hand.page == 2 && hand.pose.yaw > 0.4, "вблизи палец вбок крутит фигуру")
        hand.ended(.zero); run(1.5); check(hand.touched == 2 && abs(hand.pose.yaw) < 0.01, "отпустил: повернулась обратно и осталась рядом")
        var strayed = 0.0, tipped = 0.0
        for (dx, dy) in [(0.0, -400.0), (0, 400), (-300, -300), (300, 40)] {
            hand.began(mid, in: screen, now: now)
            run(0.15) { hand.moved(CGPoint(x: mid.x + dx * $0, y: mid.y + dy * $0)); strayed = max(strayed, abs(f.position - 2)); tipped = max(tipped, abs(hand.pose.tilt)) }
            hand.ended(CGVector(dx: dx / 0.15, dy: dy / 0.15)); run(1.2) { _ in strayed = max(strayed, abs(f.position - 2)) }
        }
        check(hand.page == 2 && hand.touched == 2 && strayed < 0.001 && tipped > 0.2, "вблизи свайп в любую сторону только крутит, экран не двигается")
        hand.began(mid, in: screen, now: now); run(0.08); hand.ended(.zero); run(1.2)
        check(hand.touched == nil && f.near < 0.01, "второе касание: фигура вернулась")
        swipe(0, -120, 0.15); check(hand.page == 3, "после осмотра свайп снова листает")
        hand.began(mid, in: screen, now: now); run(0.6); check(hand.touched == 3, "удержание: фигура подлетела сама")
        run(0.4) { hand.moved(CGPoint(x: mid.x - 200 * $0, y: mid.y - 400 * $0)) }
        check(hand.page == 3 && abs(f.position - 3) < 0.001, "удержание: потянул вверх, экран не двигается")
        check(hand.pose.yaw < -0.4 && hand.pose.tilt > 0.1, "удержание: крутится за пальцем")
        hand.ended(.zero); run(1.5); check(hand.touched == nil && f.near < 0.01 && hand.page == 3, "удержание: отпустил, и она вернулась")
        hand.began(mid, in: screen, now: now); run(0.2) { hand.moved(CGPoint(x: mid.x, y: mid.y - 100 * $0)) }; hand.cancelled(); run(1)
        check(hand.page == 3 && !hand.busy && abs(f.position - 3) < 0.001, "система забрала касание: ничего не залипло")
        hand.reset(); f.snap(to: 0); run(0.5); hand.began(mid, in: screen, now: now); run(0.5) { hand.moved(CGPoint(x: mid.x, y: mid.y + 500 * $0)) }
        check(f.position > -0.25, "перед первой цитатой упор мягкий"); hand.ended(.zero); run(1)
        check(slide < 0.06 && spin < 0.045, String(format: "жесты без скачков: за кадр не больше %.3f страницы и %.3f рад", slide, spin))

    case "sections":
        // Секции: у каждой цитаты есть своя, выбранные идут первыми, прочитанная секция начинается заново.
        let mine = QuoteBook.translated
        check(Edition.all.values.allSatisfy { !$0.passport.sections.isEmpty }, "у каждой цитаты есть хотя бы одна секция")
        for s in Section.allCases { let n = Section.quotes([s]).count; if n < 30 || Things.all[s.thing] == nil { check(false, "секция \(s): \(n) цитат") } }
        print("     " + Section.allCases.map { "\($0.name(.ru)) \(Section.quotes([$0]).count)" }.joined(separator: ", "))
        for chosen in [[.stoic], [.heartbreak], [.love, .money], Mood.rest.sections, Mood.smile.sections] as [Set<Section>] {
            let ids = Section.quotes(chosen); var near = 0, late = 0
            for _ in 0..<40 {
                var f = Fate(); f.favour = ids; f.deal(book: mine)
                if f.quotes.count != mine.count * Fate.laps || (0..<Fate.laps).contains(where: { lap in Set(f.quotes[lap * mine.count ..< (lap + 1) * mine.count].map(\.id)).count != mine.count }) { check(false, "выбор потерял цитаты") }
                for i in 1..<f.quotes.count where f.quotes[max(0, i - Fate.pause)..<i].contains(where: { $0.scene == f.quotes[i].scene }) { near += 1 }
                late = max(late, f.quotes.prefix(ids.count).filter { !ids.contains($0.id) }.count)
            }
            check(near <= 4 && late <= 12, "\(chosen.map { $0.name(.ru) }.sorted().joined(separator: ", ")): сначала \(ids.count) своих, чужих между ними до \(late), картинка рядом повторилась \(near) раз из \(80 * mine.count)")
        }
        var f = Fate(); f.favour = Section.quotes([.stoic]); f.deal(book: mine)
        f.mark(f.favour); f.deal(book: mine)
        check(f.favour.contains(f.quotes[0].id) && f.seen.isDisjoint(with: f.favour), "секция прочитана: начинается заново")
        check(Section.quotes([]).isEmpty && Section.quotes(Set(Section.allCases)).isEmpty, "ничего или всё: лента без предпочтений")
        // Новые секции пришли, пока лента открыта: начало на месте, дальше выбранное, без потерь и повторов.
        var g = Fate(); g.deal(book: mine)
        let head = g.quotes.prefix(4).map(\.id); g.favour = Section.quotes([.stoic]); g.deal(read: [0, 1], keep: 4, book: mine)
        let lap = g.quotes.prefix(mine.count), next = lap.dropFirst(4).prefix(20).filter { g.favour.contains($0.id) }.count
        check(g.quotes.prefix(4).map(\.id) == head && Set(lap.map(\.id)).count == mine.count && g.quotes.count == mine.count * Fate.laps && next >= 18
              && !lap.prefix(4).map(\.scene).contains(lap[4].scene), "секции сменились на ходу: открытая цитата на месте, дальше \(next) своих из 20")
        let t0 = DispatchTime.now().uptimeNanoseconds; f.deal(book: mine)
        print(String(format: "     тасовка с выбором %.1f мс", Double(DispatchTime.now().uptimeNanoseconds - t0) / 1e6))
        for l in Language.allCases { for (w, h) in [(375.0, 667.0), (402, 874)] {
            let t = Lettering.of(.lesson(l, .diamond), width: min(w - 56, 360)); check(t.authorWidth < w - 40 && Page.middle(h) + t.height / 2 < h - 60, "урок помещается: \(l) \(Int(w))")
        } }
    case "link":
        // Посылка с телефона доходит до часов без потерь, часы её помнят, и лента начинается с выбранного.
        let box = UserDefaults(suiteName: "lucid-link")!
        check(!Choice(from: box).ready, "пока телефон молчит, часы просят его настроить")
        for c in [Choice(ready: true, sections: [.love, .stoic], language: .en), Choice(ready: false, sections: [.love], language: .ru), Choice(ready: true, sections: Set(Section.allCases), language: .ru)] {
            let got = Choice(message: c.message.merging(["at": Date.now]) { a, _ in a })!
            got.save(to: box)
            check(got == c && Choice(from: box) == c && PropertyListSerialization.propertyList(c.message, isValidFor: .binary), "выбор дошёл и запомнился: готово \(c.ready), секций \(c.sections.count), \(c.language)")
        }
        check(Choice(message: ["ready": true, "sections": ["love", "будущая"], "language": "ru"])?.sections == [.love] && Choice(message: [:]) == nil, "незнакомая секция и пустая посылка не ломают часы")
        box.removePersistentDomain(forName: "lucid-link")
        let mine = Choice(ready: true, sections: [.love], language: .en), deal = Fate.load(from: UserDefaults(suiteName: "lucid-link2")!, favour: mine.favour), told = QuoteBook.tell(deal.quotes, in: .en)
        check(deal.quotes.prefix(20).filter { mine.favour.contains($0.id) }.count >= 18 && told.allSatisfy { $0.language == .en } && told.map(\.id) == deal.quotes.map(\.id), "на часах сначала любовь и всё по-английски")
        png(HStack(spacing: 0) {
            ForEach([0.3, 0.6, 1.0, 4.0], id: \.self) { watch(Gate(language: .ru, time: $0 + 2, age: $0), 208, 248) }
            watch(Gate(language: .en, time: 7), 208, 248); watch(Gate(language: .ru, time: 9), 162, 197)
        }, "gate.png", scale: 1.2)
    case "button":
        // Кнопка: парит без остановок, нажатие и переворот идут без рывков, надпись меняется ровно на ребре.
        let c = CGPoint(x: 230, y: 170), b = Buoy(.init(title: "Начать", hue: .violet), size: CGSize(width: 350, height: 72))
        var shots: [Buoy.Shot] = [], wait = [String](), frames: [Int: Buoy.Shot] = [:]
        for n in 0..<900 {
            let t = Double(n) / 60
            b.step(to: t)
            if n >= 120, n < 132 { b.hold(CGPoint(x: 0.5, y: -0.3)) }
            if n == 132 { b.tap(); b.show(.init(title: "Продолжить", hue: .blue)) }
            if n == 400 { b.show(.init(title: "Продолжить", hue: .magenta)) }     // «Пропустить»: переворот без вспышки
            let s = b.shot(c); shots.append(s); frames[n] = s
        }
        func move(_ a: Buoy.Shot, _ b: Buoy.Shot) -> Double { a.world.travel(to: b.world) }
        let speed = (1..<shots.count).map { move(shots[$0 - 1], shots[$0]) * 60 }
        let jerk = (1..<speed.count).map { abs(speed[$0] - speed[$0 - 1]) }
        let still = stride(from: 0, to: speed.count - 12, by: 1).map { speed[$0..<$0 + 12].max()! }.min()!
        if still < 1 { wait.append("замирает: \(still)") }
        print(String(format: "     скорость до %.0f pt/с, самый большой шаг скорости за кадр %.0f, в самом тихом месте %.1f", speed.max()!, jerk.max()!, still))
        check(wait.isEmpty && jerk.max()! < speed.max()! * 0.25, "кнопка всё время движется и не дёргается")
        let swaps = (1..<shots.count).filter { shots[$0].face != shots[$0 - 1].face }
        check(swaps.count == 2 && swaps.allSatisfy { shots[$0].ink < 0.25 && shots[$0 - 1].ink < 0.25 }, "надпись меняется, когда плита стоит ребром")
        check(shots.allSatisfy { $0.ink < 0.02 || ($0.text.a > 0.8 && $0.text.d > 0) }, "надпись никогда не зеркальная и не вверх ногами")
        // Переезд на другую высоту: только вперёд, без отката и без скачков.
        let ride = Buoy(.init(title: "Продолжить", hue: .blue), size: CGSize(width: 350, height: 72)); var path: [Double] = []
        for n in 0..<150 { ride.step(to: Double(n) / 60, place: n < 10 ? 480 : 764); path.append(ride.height) }
        let hops = (1..<path.count).map { path[$0] - path[$0 - 1] }, kick = (1..<hops.count).map { abs(hops[$0] - hops[$0 - 1]) }.max()!
        check(path[0] == 480 && abs(path.last! - 764) < 0.5 && hops.min()! >= 0 && hops.max()! < 20 && kick < 3, "кнопка переезжает плавно: шаг за кадр до \(Int(hops.max()!)) pt, без отката")
        // Раскадровка одного нажатия.
        let show = [100, 131, 136, 141, 146, 151, 156, 162, 170, 185, 205, 260]
        let film = Buoy(.init(title: "Начать", hue: .violet), size: CGSize(width: 350, height: 72)); var cells: [AnyView] = []
        for n in 0...260 {
            film.step(to: Double(n) / 60)
            if n >= 120, n < 132 { film.hold(CGPoint(x: 0.5, y: -0.3)) }
            if n == 132 { film.tap(); film.show(.init(title: "Продолжить", hue: .blue)) }
            if show.contains(n) {
                let r = ImageRenderer(content: Canvas { g, s in var g = g; g.translateBy(x: 0, y: s.height / 2); film.draw(g, x: s.width / 2) }.frame(width: 402, height: 260).background(.black)); r.scale = 1.5
                cells.append(AnyView(Image(decorative: r.cgImage!, scale: 1.5)))
            }
        }
        png(VStack(spacing: 2) { ForEach(0..<4) { y in HStack(spacing: 2) { ForEach(0..<3) { cells[y * 3 + $0] } } } }, "button.png", scale: 1)
        let t0 = DispatchTime.now().uptimeNanoseconds
        for n in 0..<120 {
            film.step(to: 5 + Double(n) / 60); if n == 5 { film.tap() }
            let r = ImageRenderer(content: Canvas { g, s in var g = g; g.translateBy(x: 0, y: s.height / 2); film.draw(g, x: s.width / 2) }.frame(width: 460, height: 340)); r.scale = 3; _ = r.cgImage
        }
        print(String(format: "     кадр кнопки во время нажатия %.1f мс", Double(DispatchTime.now().uptimeNanoseconds - t0) / 120e6))
    case "fit1", "fit2", "fit3", "fit4":
        // Раскладка всех цитат на обоих языках, каждый процесс берёт свой размер экрана.
        let (w, h) = [(375.0, 667.0), (390, 844), (402, 874), (440, 956)][Int(String(mode.last!))! - 1], inner = CGSize(width: w * 0.96, height: w * 0.96 * 248 / 208)
        var tight: [String] = [], low = [Picture: CGFloat](), smallest = (100.0, "")
        for p in pictures {
            var box = CGRect.null
            for i in 0...200 { box = box.union(Worlds.make(p, inner, Double(i) / 5).extent) }
            low[p] = h * 0.345 - inner.height * 0.29 + box.maxY
        }
        for l in Language.allCases { for q in QuoteBook.translated.map({ $0.told(in: l)! }) {
            let t = Lettering.of(q, width: min(w - 56, 360)), top = Page.middle(h) - t.height / 2
            if low[q.scene]! > top - 6 { tight.append("\(Int(w)) \(l): фигура ниже на \(Int(low[q.scene]! - top + 6)), \(title(q.scene)): \(q.text)") }
            if Page.middle(h) + t.height / 2 > h - 60 { tight.append("\(Int(w)) \(l): текст задевает выбор языка: \(q.text)") }
            if l != .ru, q.accents.contains(true) != (TypeStyle.of(q).accent != nil) { tight.append("\(l): акцент не совпал: \(q.text)") }
            if t.words.contains(where: { x in x.accent.map { !x.base.matches($0) } ?? false }) { tight.append("\(l): контуры не совпали: \(q.text)") }
            if Double(t.size) < smallest.0 { smallest = (Double(t.size), q.text) }
        } }
        for l in Language.allCases { for k in SceneKind.allCases {
            let t = Lettering.of(.lesson(l, k), width: min(w - 56, 360))
            if low[.drawn(k)]! > Page.middle(h) - t.height / 2 - 6 { tight.append("\(Int(w)) \(l): фигура урока налезает на текст: \(k)") }
        } }
        tight.prefix(40).forEach { print("     " + $0) }
        check(tight.isEmpty, "экран \(Int(w))×\(Int(h)): фигуры, тексты и выбор языка не мешают друг другу, мешают \(tight.count); самый мелкий кегль \(smallest.0): \(smallest.1)")
    case "turn1", "turn2", "turn3", "turn4", "turn5", "turn6":
        // Наклон не должен давать рывков и на самих фигурах. По 100 экранов на процесс.
        var jump = 0.0, where_ = ""
        for p in pictures.dropFirst((Int(String(mode.last!))! - 1) * 100).prefix(100) {
            func at(_ n: Int) -> World {
                let t = Double(n) / 120
                var w = Worlds.make(p, CGSize(width: 386, height: 460), t * Page.speed)
                w.turn(yaw: 0.9 * sin(t * 1.6), tilt: 0.5 * sin(t * 1.1), centre: CGPoint(x: 193, y: 133), reach: 193)
                return w
            }
            var last = at(0)
            for i in 1...600 { let next = at(i), d = last.travel(to: next); if d > jump { jump = d; where_ = title(p) }; last = next }
        }
        check(jump < 9, String(format: "поворот фигур плавный: за кадр не больше %.1f точки, ", jump) + where_)

    case "start":
        // Первый миг поворота: сцена не должна подскочить, когда угол перестаёт быть нулём.
        var jump = 0.0, where_ = ""
        for p in pictures { for (yaw, tilt) in [(0.002, 0.0), (0, 0.002), (-0.002, -0.002)] {
            let still = Worlds.make(p, CGSize(width: 386, height: 460), 4)
            var w = still
            w.turn(yaw: yaw, tilt: tilt, centre: CGPoint(x: 193, y: 133), reach: 193)
            let d = still.travel(to: w); if d > jump { jump = d; where_ = title(p) }
        } }
        check(jump < 1.5, String(format: "поворот начинается с места: сдвиг при 0,002 рад не больше %.2f точки, ", jump) + where_)
    case "sizes":
        // Кегль и строки каждой цитаты на всех размерах часов и телефонов: чтобы сверить две версии раскладки.
        for q in QuoteBook.translated.flatMap({ [$0, $0.told(in: .en)!] }) { for w in [144.0, 155, 166, 176, 179, 319, 334, 346, 360] {
            let t = Lettering.of(q, width: w); print(q.id, q.language, w, t.size, t.height, t.lines) } }
    case "wrist":
        // Часы: листает колёсико, палец только крутит фигуру.
        let hand = Hand(paging: false), f = Follower(), face = CGSize(width: 208, height: 248), mid = CGPoint(x: 100, y: 120)
        var now = 0.0, crown = 5.0, strayed = 0.0, spin = 0.0
        f.snap(to: crown); hand.turn(to: 5)
        func run(_ seconds: Double, _ each: (Double) -> Void = { _ in }) {
            for i in 1...Int(seconds * 60) {
                each(Double(i) / (seconds * 60)); now += 1.0 / 60
                let y = hand.pose
                hand.step(now: now); f.step(to: crown, touched: hand.touched, now: now)
                strayed = max(strayed, abs(f.position - crown)); spin = max(spin, hypot(hand.pose.yaw - y.yaw, hand.pose.tilt - y.tilt))
            }
        }
        func drag(_ dx: Double, _ dy: Double) { hand.began(mid, in: face, now: now); run(0.4) { hand.moved(CGPoint(x: mid.x + dx * $0, y: mid.y + dy * $0)) } }
        run(0.3)
        drag(70, 0); check(hand.pose.yaw > 0.4 && hand.touched == 5 && f.near > 0.5, "часы: повёл пальцем, фигура подлетает и крутится")
        hand.ended(.zero); run(1.5); check(abs(hand.pose.yaw) < 0.01 && hand.touched == nil && f.near < 0.01, "часы: отпустил, и она плавно вернулась")
        hand.began(mid, in: face, now: now); run(0.08); hand.ended(.zero); run(1.2); check(hand.touched == 5 && f.near > 0.99, "часы: касание приближает")
        for (dx, dy) in [(0.0, -90.0), (0, 90), (-80, 60)] { drag(dx, dy); check(abs(hand.pose.yaw) + abs(hand.pose.tilt) > 0.3, "часы: вблизи крутится в сторону \(Int(dx)) \(Int(dy))"); hand.ended(.zero); run(1.2) }
        check(hand.touched == 5 && strayed < 0.001, "часы: палец не листает цитаты")
        hand.began(mid, in: face, now: now); run(0.08); hand.ended(.zero); run(1.2); check(hand.touched == nil && f.near < 0.01, "часы: второе касание отпускает")
        hand.began(mid, in: face, now: now); run(0.6); check(hand.touched == 5, "часы: удержание приближает"); hand.ended(.zero); run(1.2); check(hand.touched == nil, "часы: отпустил удержание, вернулась")
        hand.began(mid, in: face, now: now); run(0.08); hand.ended(.zero); run(1); drag(60, 0); crown = 6; hand.turn(to: 6); run(1.5); hand.ended(.zero); run(1.5)
        check(hand.touched == nil && !hand.busy && abs(f.position - 6) < 0.001 && f.near < 0.01 && abs(hand.pose.yaw) < 0.01, "часы: колёсико листает прямо во время вращения, ничего не залипает")
        check(spin < 0.09, String(format: "часы: поворот без рывков, за кадр не больше %.3f рад", spin))
    case "sweepwatch":
        // Как sweep, но для часов: 25 разных экранов вблизи, медленный поворот, время стоит.
        var worst = 0.0, usual = 0.0, where_ = ""
        for k in stride(from: 0, to: pictures.count, by: 20).map({ pictures[$0] }) {
            var last: [UInt8] = [], steps: [Double] = []
            for n in 0...200 {
                var px = [UInt8](repeating: 0, count: 208 * 248 * 4)
                autoreleasepool {
                    let r = ImageRenderer(content: Stage(quotes: [one(k)], near: 1, time: 5.3, pose: Pose(yaw: Double(n) / 100 - 1, tilt: 0.2)).frame(width: 208, height: 248)); r.scale = 1
                    let ink = CGContext(data: &px, width: 208, height: 248, bitsPerComponent: 8, bytesPerRow: 832, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                    ink.draw(r.cgImage!, in: CGRect(x: 0, y: 0, width: 208, height: 248))
                }
                if n > 0 { steps.append(zip(px, last).reduce(0.0) { $0 + abs(Double($1.0) - Double($1.1)) } / Double(px.count)) }
                last = px
            }
            let step = steps.sorted()[steps.count / 2]
            for m in 1..<steps.count - 1 { let j = steps[m] - (steps[m - 1] + steps[m + 1]) / 2; if j > worst { worst = j; usual = step; where_ = "\(title(k)) при \(Double(m + 1) / 100 - 1)" } }
        }
        print(String(format: "часы, поворот вблизи: самый резкий скачок %.3f при обычном шаге %.3f, ", worst, usual) + where_)
    case "edgeswatch":
        // 24 экрана часов вблизи, повёрнутые пальцем.
        png(VStack(spacing: 0) { ForEach(0..<3) { r in HStack(spacing: 0) { ForEach(0..<8) { c in
            watch(Stage(quotes: [one(pictures[(r * 8 + c) * 20 + 3])], near: 1, time: 5.3, pose: Pose(yaw: c % 2 == 0 ? 0.6 : -0.8, tilt: 0.25)), 208, 248) } } } }, "edgeswatch.png", scale: 1.2)
    case "phone":
        // Верхний ряд: 10 экранов на русском, второй: на английском, третий: вблизи и повёрнуты.
        let mine = QuoteBook.translated, ten = stride(from: 7, to: pictures.count, by: 50).map { i in mine.filter { $0.scene == pictures[i] } }
        func phone(_ q: Quote, near: Double = 0, pose: Pose = Pose(), time: Double = 5.3) -> some View {
            Stage(quotes: [q], near: near, time: time, phone: true, pose: pose).frame(width: 402, height: 874)
                .clipShape(RoundedRectangle(cornerRadius: 60, style: .continuous)).padding(8).background(Color(white: 0.22))
        }
        png(VStack(spacing: 0) {
            HStack(spacing: 0) { ForEach(0..<10) { phone(ten[$0][0]) } }
            HStack(spacing: 0) { ForEach(0..<10) { phone(ten[$0][1].told(in: .en)!, pose: Pose(yaw: 0.25, tilt: 0.1)) } }
            HStack(spacing: 0) { ForEach(0..<10) { phone(ten[$0][0].told(in: .en)!, near: 1, pose: Pose(yaw: $0 % 2 == 0 ? 0.8 : -0.8, tilt: 0.3)) } }
        }, "phone.png", scale: 0.4)
    case "edges":
        // Рёбра вблизи: каждая фигура телефона в трёх поворотах, в полном разрешении.
        let mine = stride(from: 7, to: pictures.count, by: 50).map { one(pictures[$0]) }
        for part in 0..<2 {
            png(VStack(spacing: 0) { ForEach([Pose(yaw: 0.45, tilt: 0.1), Pose(yaw: -0.9, tilt: 0.35)].indices, id: \.self) { r in
                HStack(spacing: 0) { ForEach(0..<5) { i in
                    Stage(quotes: [mine[part * 5 + i]], near: 1, time: 5.3, phone: true, pose: [Pose(yaw: 0.45, tilt: 0.1), Pose(yaw: -0.9, tilt: 0.35)][r])
                        .frame(width: 402, height: 874).frame(height: 560).clipped()
                } }
            } }, "edges\(part).png", scale: 1)
        }
    case "phones1", "phones2", "phones3", "phones4", "phones5":
        // Лист из 100 экранов телефона: по очереди русский и английский.
        let order = Array(pictures.dropFirst((Int(String(mode.last!))! - 1) * 100))
        png(VStack(spacing: 0) { ForEach(0..<5) { r in HStack(spacing: 0) { ForEach(0..<20) { c in
            let q = QuoteBook.translated.filter { $0.scene == order[r * 20 + c] }[c % 2]
            Stage(quotes: [c % 2 == 0 ? q : q.told(in: .en)!], time: 5.3, phone: true).frame(width: 402, height: 874).padding(6).background(Color(white: 0.22)) } } } }, mode + ".png", scale: 0.25)
    case "sweep0", "sweep1", "sweep2", "sweep3", "sweep4", "sweep5", "sweep6":   // sweep0: только экраны из ONLY, через запятую
        // Медленный поворот вблизи при остановленном времени: картинка должна меняться ровно, без вспышек.
        let w = 201, h = 437
        var sharp: [(Double, String)] = []
        let only = (ProcessInfo.processInfo.environment["ONLY"] ?? "").split(separator: ",").map(String.init), part = Int(String(mode.last!))!
        for p in part == 0 ? pictures.filter({ only.contains(title($0)) }) : Array(pictures.dropFirst((part - 1) * 100).prefix(100)) {
            let q = one(p)
            var last: [UInt8] = [], steps: [Double] = []
            for n in 0...240 {
                var px = [UInt8](repeating: 0, count: w * h * 4)
                autoreleasepool {
                    let r = ImageRenderer(content: Stage(quotes: [q], near: 1, time: 5.3, phone: true, pose: Pose(yaw: Double(n) / 120 - 1, tilt: 0.2)).frame(width: 402, height: 874))
                    r.scale = 0.5
                    let ink = CGContext(data: &px, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                    ink.draw(r.cgImage!, in: CGRect(x: 0, y: 0, width: w, height: h))
                }
                if n > 0 { steps.append(zip(px, last).reduce(0.0) { $0 + abs(Double($1.0) - Double($1.1)) } / Double(px.count)) }
                last = px
            }
            let jumps = (1..<steps.count - 1).map { steps[$0] - (steps[$0 - 1] + steps[$0 + 1]) / 2 }, worst = jumps.max()!
            sharp.append((worst, String(format: "обычный шаг %.3f, скачок %.3f при повороте %.2f: ", steps.sorted()[steps.count / 2], worst, Double(jumps.firstIndex(of: worst)! + 2) / 120 - 1) + title(p)))
        }
        sharp.sorted { $0.0 > $1.0 }.prefix(part == 0 ? 20 : 4).forEach { print("     " + $0.1) }
        check(sharp.allSatisfy { $0.0 < 0.2 }, "телефон, поворот вблизи: \(sharp.count) экранов без вспышек")
    case "benchphone":
        // Телефон в полном разрешении. Запускать одного, без другой нагрузки.
        let ink = CGContext(data: nil, width: 1206, height: 2622, bitsPerComponent: 8, bytesPerRow: 0,
                            space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        @MainActor func cost(_ frames: Int = 30, _ make: (Double) -> Stage) -> Double {
            (0..<frames).map { i in
                let t0 = DispatchTime.now().uptimeNanoseconds
                autoreleasepool { let r = ImageRenderer(content: make(2 + Double(i) / 30).frame(width: 402, height: 874)); r.scale = 3; ink.draw(r.cgImage!, in: CGRect(x: 0, y: 0, width: 1206, height: 2622)) }
                return Double(DispatchTime.now().uptimeNanoseconds - t0) / 1e6
            }.min()!
        }
        func span(_ a: UInt64) -> Double { Double(DispatchTime.now().uptimeNanoseconds - a) / 1e6 }
        let t1 = DispatchTime.now().uptimeNanoseconds, deck = Fate.load(from: UserDefaults(suiteName: "lucid-bench")!, book: QuoteBook.translated).quotes, t2 = span(t1)
        let t3 = DispatchTime.now().uptimeNanoseconds; _ = QuoteBook.tell(deck, in: .en)
        print(String(format: "запуск: книга %.1f мс, перевод и тасовка %.1f мс, смена языка %.2f мс", loaded, t2, span(t3)))
        let lays = QuoteBook.translated.flatMap { [$0, $0.told(in: .en)!] }.map { q in let a = DispatchTime.now().uptimeNanoseconds; _ = Lettering.of(q, width: 346); return (span(a), q.text) }.sorted { $0.0 > $1.0 }
        print(String(format: "раскладка нового текста: в среднем %.2f мс, худшая %.2f мс: ", lays.reduce(0) { $0 + $1.0 } / Double(lays.count), lays[0].0) + lays[0].1)
        let mine = stride(from: 3, to: pictures.count, by: 20).map { one(pictures[$0]) }
        let cases: [(String, (Quote, Double) -> Stage)] = [
            ("пустой экран", { _, t in Stage(quotes: [], time: t, phone: true) }),
            ("покой", { Stage(quotes: [$0], time: $1, phone: true, pose: Pose(yaw: 0.1)) }),
            ("переход", { Stage(quotes: [$0, $0], position: 0.25, time: $1, phone: true) }),
            ("подлёт", { Stage(quotes: [$0], near: 0.5, rush: 3, time: $1, phone: true) }),
            ("вблизи", { Stage(quotes: [$0], near: 1, time: $1, phone: true, pose: Pose(yaw: 0.6, yawRate: 2)) })]
        for (name, make) in cases {
            let all = mine.map { q in cost { make(q, $0) } }
            print(String(format: "%@: в среднем %.2f мс, худший %.2f мс", name, all.reduce(0, +) / Double(all.count), all.max()!))
        }
        for (name, make) in [cases[1], cases[4]] {
            let all = pictures.map { p in (cost(6) { make(one(p), $0) }, title(p)) }.sorted { $0.0 > $1.0 }
            print(String(format: "все %d, %@: в среднем %.2f мс", all.count, name, all.reduce(0) { $0 + $1.0 } / Double(all.count)))
            all.prefix(5).forEach { print(String(format: "     %.2f мс ", $0.0) + $0.1) }
        }
    case "strip":
        // Настоящий переход по времени: рука поворачивает колёсико за 0,9 с. Нижний ряд: поворот назад.
        let times = [0.3, 0.45, 0.6, 0.75, 0.85, 1.0, 1.2, 1.5, 2.2]
        func shots(_ from: Double, _ to: Double) -> [(Double, Double)] {
            let f = Follower(); f.snap(to: from); f.step(to: from, now: 0)
            var out: [(Double, Double)] = []
            for n in 1...140 {
                let t = Double(n) / 60
                f.step(to: from + (to - from) * min(t / 0.9, 1), now: t)
                if times.contains(where: { abs($0 - t) < 0.005 }) { out.append((f.position, f.age)) }
            }
            return out
        }
        let rows: [(SceneKind, SceneKind, Double, Double)] = [(.collage, .star, 0, 1), (.harmonograph, .grid, 0, 1), (.eye, .fire, 1, 0)]
        let v = VStack(spacing: 0) { ForEach(0..<3) { r in
            let row = rows[r], s = shots(row.2, row.3)
            HStack(spacing: 0) { ForEach(0..<s.count, id: \.self) { i in
                watch(Stage(quotes: [one(row.0), one(row.1)], position: s[i].0, age: s[i].1, time: 6 + times[i]), 208, 248) } } } }
        png(v, "strip.png", scale: 0.8)
    case "video0", "video1", "video2", "video3", "video4", "video5":
        // 60 собранных экранов одной лентой. Каждый процесс рисует свою шестую часть.
        let qs = (0..<60).map { one(.built($0 * 137 % Built.all.count)) }, f = Follower(), each = 3.0, total = Int(each * Double(qs.count) * 60), part = Int(String(mode.last!))!
        for n in 0..<total {
            let t = Double(n) / 60
            let crown = (1..<qs.count).reduce(0.0) { $0 + min(max((t - Double($1) * each + 0.5) / 0.9, 0), 1) }
            f.step(to: crown, now: t)
            guard n * 6 / total == part else { continue }
            autoreleasepool { png(watch(Stage(quotes: qs, position: f.position, age: f.age, time: t + 2), 208, 248), String(format: "f%05d.png", n)) }
        }
    case "bench", "benchwatch":   // benchwatch: то же без прохода по всем экранам
        // Стоимость кадра на Mac. Абсолютные числа не про часы, важны соотношения.
        @MainActor func cost<V: View>(_ make: (Double) -> V) -> Double {
            var ms: [Double] = []
            // Рисуем в память: сама по себе картинка ленивая, без этого пиксели не считаются.
            let ink = CGContext(data: nil, width: 416, height: 496, bitsPerComponent: 8, bytesPerRow: 0,
                                space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            for i in 0..<40 {
                let t0 = DispatchTime.now().uptimeNanoseconds
                autoreleasepool { let r = ImageRenderer(content: make(2 + Double(i) / 30)); r.scale = 2; ink.draw(r.cgImage!, in: CGRect(x: 0, y: 0, width: 416, height: 496)) }
                if i >= 8 { ms.append(Double(DispatchTime.now().uptimeNanoseconds - t0) / 1e6) }
            }
            return ms.min()!   // самый чистый кадр: чужая нагрузка на Mac может только замедлить
        }
        let start = DispatchTime.now().uptimeNanoseconds
        _ = Fate.load(from: UserDefaults(suiteName: "lucid-bench")!)
        print(String(format: "запуск: книга %.1f мс, тасовка %.1f мс", loaded, Double(DispatchTime.now().uptimeNanoseconds - start) / 1e6))
        if mode == "bench" {
        // Два круга в случайном порядке: фоновая нагрузка не ложится на одни и те же экраны.
        var best = [Double](repeating: .infinity, count: pictures.count)
        for _ in 0..<2 { for i in pictures.indices.shuffled() { best[i] = min(best[i], cost { Stage(quotes: [one(pictures[i])], time: $0).frame(width: 208, height: 248) }) } }
        let all = pictures.indices.map { (title(pictures[$0]), best[$0]) }
        for (name, part) in [("нарисованные", all.prefix(90)), ("собранные", all.dropFirst(90))] {
            print(String(format: "%@: в среднем %.2f мс", name, part.reduce(0) { $0 + $1.1 } / Double(part.count)))
            part.sorted { $0.1 > $1.1 }.prefix(12).forEach { print(String(format: "     %.2f мс ", $0.1) + $0.0) }
        }
        }
        // Переход и слова меряем вперемешку на восьми разных экранах: иначе цифра зависит от одной цитаты и от нагрева.
        let some = stride(from: 0, to: pictures.count, by: 62).map { pictures[$0] }
        var parts = [[Double]](repeating: [Double](repeating: .infinity, count: some.count), count: 6)
        for _ in 0..<3 { for (i, k) in some.enumerated() {
            parts[0][i] = min(parts[0][i], cost { Stage(quotes: [one(k)], time: $0).frame(width: 208, height: 248) })
            parts[1][i] = min(parts[1][i], cost { Stage(quotes: [one(k), one(.rings)], position: 0.25, time: $0).frame(width: 208, height: 248) })
            parts[2][i] = min(parts[2][i], cost { Stage(quotes: [one(k)], age: 0.8, time: $0).frame(width: 208, height: 248) })
            parts[3][i] = min(parts[3][i], cost { Stage(quotes: [one(k)], near: 0.5, rush: 3, time: $0).frame(width: 208, height: 248) })
            parts[4][i] = min(parts[4][i], cost { Stage(quotes: [one(k)], near: 1, time: $0).frame(width: 208, height: 248) })
            parts[5][i] = min(parts[5][i], cost { Stage(quotes: [one(k)], near: 1, time: $0, pose: Pose(yaw: 0.6, yawRate: 2)).frame(width: 208, height: 248) })
        } }
        for (name, p) in zip(["покой", "переход", "слова", "подлёт", "вплотную", "кручу вблизи"], parts) {
            print(String(format: "%@: в среднем %.2f мс, худший %.2f мс", name, p.reduce(0, +) / Double(p.count), p.max()!))
        }
    default: break
    }
}
