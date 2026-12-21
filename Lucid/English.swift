/// Английская книга и паспорта всех цитат.
///
/// Русский текст | английский | автор | права, «?» значит автор ещё не проверен | источник | секции.
/// Секции те же, что в Sections.swift: по ним лента собирается под человека.
/// У англоязычных авторов стоит оригинал, длинные фразы сокращены. У остальных собственный перевод.
/// Русский текст слово в слово повторяет строку из Quotes.swift или Shelf.swift: по нему цитата находит перевод.
extension Edition {
    static let table = """
    Я должен создать свою систему, или стану рабом чужой. | I must create a system, or be enslav’d by another man’s. | William Blake | free? | Jerusalem | freedom
    Ты не винтик. Ты люфт. | You are not a cog. You are the play in the gears. |  | own | | worth
    Цена вещи — это кусок жизни, который ты за неё отдаёшь. | The cost of a thing is the amount of life which is required to be exchanged for it. | Henry David Thoreau | free? | Walden | money wisdom
    Сегодня люди всему знают цену, но ничего не умеют ценить. | Nowadays people know the price of everything and the value of nothing. | Oscar Wilde | free? | The Picture of Dorian Gray | money
    Я решил любить. Ненависть — слишком тяжёлая ноша. | I have decided to stick with love. Hate is too great a burden to bear. | Martin Luther King Jr. | held? | Where Do We Go from Here?, 1967 | love
    У сердца свои доводы, которых разум не знает. | The heart has its reasons, which reason does not know. | Blaise Pascal | free? | Pensées | love
    Не ломай стену. Нарисуй на ней *дверь*. | Don’t break the wall. Draw a *door* on it. |  | own | | drive
    *Решитесь* больше не служить — и вы свободны. | *Resolve* to serve no more, and you are free. | Étienne de La Boétie | free? | Discours de la servitude volontaire | freedom
    Благородная душа чтит саму себя. | The noble soul has reverence for itself. | Friedrich Nietzsche | free? | Jenseits von Gut und Böse, 287 | worth nietzsche
    Я такой, какой есть, и этого достаточно. | I exist as I am, that is enough. | Walt Whitman | free? | Song of Myself | worth affirm
    Свою мечту создаёшь ты сам. | You make your own dream. | John Lennon | held? | интервью Playboy, 1980 | drive
    Нашим обществом управляют безумцы ради безумных целей. | Our society is run by insane people for insane objectives. | John Lennon | held? | интервью 1968 года | raw
    Тигры гнева мудрее лошадей наставления. | The tigers of wrath are wiser than the horses of instruction. | William Blake | free | The Marriage of Heaven and Hell | raw
    Что меня не убивает, то делает меня сильнее. | What does not kill me makes me stronger. | Friedrich Nietzsche | free? | Götzen-Dämmerung | courage nietzsche
    Зачем мне ноги, если у меня есть крылья, чтобы летать? | Feet, what do I need you for when I have wings to fly? | Frida Kahlo | held | Diario, 1953 | affirm freedom
    Я не птица, и никакие сети меня не удержат. | I am no bird; and no net ensnares me. | Charlotte Brontë | free? | Jane Eyre | affirm freedom
    Любовь смотрит не глазами, а душой. | Love looks not with the eyes, but with the mind. | William Shakespeare | free? | A Midsummer Night’s Dream, I.1 | love
    Нет ничего святого, кроме цельности твоего собственного ума. | Nothing is at last sacred but the integrity of your own mind. | Ralph Waldo Emerson | free? | Self-Reliance | worth
    Цена — это то, что ты платишь. Ценность — то, что получаешь. | Price is what you pay. Value is what you get. | Warren Buffett | held? | письмо акционерам за 2008 год | success money
    Они наживают богатства и становятся от этого беднее. | They gather riches and become poorer with them. | Friedrich Nietzsche | free? | Zarathustra, Vom neuen Götzen | money nietzsche
    В любви всегда есть немного безумия. А в безумии — немного разума. | There is always some madness in love. But there is always some reason in madness. | Friedrich Nietzsche | free? | Zarathustra, Vom Lesen und Schreiben | love nietzsche
    Замкните меня в ореховой скорлупе — я и там буду царём бесконечности. | I could be bounded in a nutshell, and count myself a king of infinite space. | William Shakespeare | free? | Hamlet II.2 | worth affirm
    Кто не умеет повиноваться себе, тому приказывают. | He who cannot obey himself will be commanded. | Friedrich Nietzsche | free? | Zarathustra, Von der Selbst-Überwindung | nietzsche
    Человек рождён свободным, а между тем всюду он в оковах. | Man is born free, and everywhere he is in chains. | Jean-Jacques Rousseau | free? | Du contrat social | freedom
    Нужно носить в себе хаос, чтобы родить танцующую звезду. | One must have chaos within to give birth to a dancing star. | Friedrich Nietzsche | free? | Zarathustra | nietzsche
    Если звёзды зажигают — значит — это кому-нибудь нужно? | If the stars are lit, does it mean that someone needs them? | Vladimir Mayakovsky | free? | Послушайте! | joy faith
    Понятия не имею, куда двинусь дальше, но обещаю: скучно вам не будет. | I don’t know where I’m going from here, but I promise it won’t be boring. | David Bowie | held? | концерт к 50-летию, 1997 | drive
    Я — гражданин мира. | I am a citizen of the world. | Diogenes | free? | | affirm freedom
    Хороший бизнес — лучшее *искусство*. | Good business is the best *art*. | Andy Warhol | held? | The Philosophy of Andy Warhol | success irony
    На карту мира без *Утопии* не стоит и смотреть. | A map of the world that does not include *Utopia* is not worth even glancing at. | Oscar Wilde | free? | The Soul of Man under Socialism | wisdom
    У кого есть «зачем», тот вынесет почти любое «как». | He who has a why to live can bear almost any how. | Friedrich Nietzsche | free? | Götzen-Dämmerung | wisdom nietzsche
    Что для меня свобода? Никакого страха. | I’ll tell you what freedom is to me: no fear. | Nina Simone | held? | телеинтервью конца 1960-х | courage freedom
    Что делается из любви, всегда по ту сторону добра и зла. | What is done out of love always happens beyond good and evil. | Friedrich Nietzsche | free? | Jenseits von Gut und Böse, 153 | nietzsche
    Спи спокойно. Революция начнётся после завтрака. | Sleep well. The revolution starts after breakfast. |  | own | | irony night
    Твоё время ограничено. Не трать его на чужую жизнь. | Your time is limited, so don’t waste it living someone else’s life. | Steve Jobs | held? | речь в Стэнфорде, 2005 | drive wisdom
    Внутри расписания всегда есть щель. Живи в ней. | There is always a gap inside the schedule. Live there. |  | own | | calm night
    Дорога излишеств ведёт ко дворцу мудрости. | The road of excess leads to the palace of wisdom. | William Blake | free | The Marriage of Heaven and Hell | raw
    Не проси разрешения на воображение. | Don’t ask permission to imagine. |  | own | | joy affirm
    Кто хочет быть человеком, должен быть нонконформистом. | Whoso would be a man, must be a nonconformist. | Ralph Waldo Emerson | free? | Self-Reliance | freedom
    Свобода — это всегда свобода для инакомыслящих. | Freedom is always the freedom of those who think differently. | Rosa Luxemburg | free? | Die russische Revolution | freedom
    Величайшая вещь на свете — уметь принадлежать себе. | The greatest thing in the world is to know how to belong to oneself. | Michel de Montaigne | free | Essais, I.39 | worth
    Свободен тот, кто живёт так, как хочет. | Free is the one who lives as they wish. | Epictetus | free? | Discourses, IV.1 | freedom stoic
    *Улыбайся* системе. Её это сбивает. | *Smile* at the system. It throws it off. |  | own | | joy irony
    *Нормальность* — просто чья-то старая идея. | *Normal* is just somebody’s old idea. |  | own | | worth
    Моя формула величия: amor fati, любовь к судьбе. | My formula for greatness is amor fati, the love of fate. | Friedrich Nietzsche | free? | Ecce homo | nietzsche
    Стань тем, кто ты есть. | Become who you are. | Friedrich Nietzsche | free? | Zarathustra | worth nietzsche
    Кто малым владеет, тем меньше владеют. | Whoever possesses little is possessed that much less. | Friedrich Nietzsche | free? | Zarathustra, Vom neuen Götzen | nietzsche
    Непослушание — изначальная добродетель человека. | Disobedience, in the eyes of any one who has read history, is man’s original virtue. | Oscar Wilde | free? | The Soul of Man under Socialism | freedom raw
    Играй по нотам, но в своей тональности. | Play the written notes, but in your own key. |  | own | | worth art
    Одного несогласного хватит, чтобы тишина стала разговором. | One dissenter is enough to turn silence into a conversation. |  | own | | worth
    Любовь к себе — начало романа длиною в жизнь. | To love oneself is the beginning of a lifelong romance. | Oscar Wilde | free? | An Ideal Husband | love worth
    Я противоречу себе? Значит, противоречу. Я вмещаю множества. | Do I contradict myself? Very well then I contradict myself. I am large, I contain multitudes. | Walt Whitman | free? | Song of Myself | worth
    Сопротивляйся много, подчиняйся мало. | Resist much, obey little. | Walt Whitman | free? | To the States | freedom
    Странность — это точность, которую ещё не поняли. | Strangeness is precision nobody has understood yet. |  | own | | worth
    Кто не шагает в ногу со всеми, возможно, слышит другого барабанщика. | If a man does not keep pace with his companions, perhaps it is because he hears a different drummer. | Henry David Thoreau | free | Walden | worth
    Весь прогресс зависит от неразумных людей. | All progress depends on the unreasonable man. | George Bernard Shaw | free | Man and Superman | freedom
    Если не ждёшь неожиданного, не найдёшь его. | If you do not expect the unexpected, you will not find it. | Heraclitus | free? | фр. 18 | wisdom
    Чудо любит тех, кто свернул не туда. | Miracles love those who took a wrong turn. |  | own | | joy
    Что есть печать свободы? Больше не стыдиться самого себя. | What is the seal of freedom? No longer being ashamed of oneself. | Friedrich Nietzsche | free? | Die fröhliche Wissenschaft, 275 | worth freedom nietzsche
    Мир мягче, чем кажется. Нажми. | The world is softer than it looks. Press it. |  | own | | joy
    Смелым помогает удача. | Fortune favours the bold. | Virgil | free? | Aeneis X.284 | drive courage success
    Сомнения — предатели: они крадут то, что ты мог бы выиграть, если бы не боялся попробовать. | Our doubts are traitors, and make us lose the good we oft might win, by fearing to attempt. | William Shakespeare | free? | Measure for Measure I.4 | drive success
    Зрелость — это вернуть себе серьёзность, с которой *играл* ребёнком. | Maturity means finding again the seriousness one had as a child, at *play*. | Friedrich Nietzsche | free? | Jenseits von Gut und Böse, 94 | joy nietzsche
    Человек вполне человек лишь тогда, когда *играет*. | Man is only fully human when he *plays*. | Friedrich Schiller | free? | Über die ästhetische Erziehung, 15 | joy
    Воображение важнее знания. | Imagination is more important than knowledge. | Albert Einstein | free? | интервью Вереку, 1929 | art
    Настоящее путешествие не в новых землях, а в новых глазах. | The only true voyage is not to new lands, but to have other eyes. | Marcel Proust | free? | La Prisonnière | wisdom
    А он, мятежный, просит бури, как будто в бурях есть покой! | And he, rebellious, seeks the storm, as if in storms there could be peace! | Mikhail Lermontov | free? | Парус | courage
    Есть новый мир, который ждёт открытия, и не один! На корабли! | There is a new world to discover, and more than one! To the ships! | Friedrich Nietzsche | free? | Die fröhliche Wissenschaft, 289 | nietzsche
    Деньги, которые есть, — орудие свободы. Деньги, за которыми гонишься, — орудие рабства. | The money we have is the instrument of freedom. The money we chase is that of slavery. | Jean-Jacques Rousseau | free? | Confessions, I | freedom money
    Свобода — это ответственность. Вот почему большинство её боится. | Liberty means responsibility. That is why most men dread it. | George Bernard Shaw | free? | Man and Superman, Maxims for Revolutionists | freedom wisdom
    Я не человек, я динамит. | I am no man, I am dynamite. | Friedrich Nietzsche | free? | Ecce homo, Warum ich ein Schicksal bin, 1 | affirm nietzsche
    Мечта — это план, который ещё не испугался. | A dream is a plan that hasn’t got scared yet. |  | own | | drive
    Бояться нужно только самого страха. | The only thing we have to fear is fear itself. | Franklin D. Roosevelt | free? | инаугурационная речь, 1933 | courage
    Где нельзя больше любить, там нужно пройти мимо. | Where one can no longer love, there one should pass by. | Friedrich Nietzsche | free? | Zarathustra, Vom Vorübergehen | love heartbreak nietzsche
    Птица не взлетит слишком высоко, если летит на своих крыльях. | No bird soars too high, if he soars with his own wings. | William Blake | free? | Marriage of Heaven and Hell | courage freedom
    Свободен от чего? Какое мне дело! Скажи, свободен для чего? | Free from what? What does it matter! Tell me: free for what? | Friedrich Nietzsche | free? | Zarathustra, Vom Wege des Schaffenden | freedom wisdom nietzsche
    Среди зимы я понял, что во мне живёт непобедимое лето. | In the depths of winter I learned that within me lay an invincible summer. | Albert Camus | held? | Retour à Tipasa | heartbreak joy affirm courage
    Лучше жить во льдах, чем среди современных добродетелей! | Better to live amid the ice than among modern virtues! | Friedrich Nietzsche | free? | Der Antichrist, 1 | nietzsche raw
    Я преобразился в нуль форм. | I have transformed myself in the zero of form. | Kazimir Malevich | free? | От кубизма и футуризма к супрематизму | art
    В нашей власти начать мир заново. | We have it in our power to begin the world over again. | Thomas Paine | free? | Common Sense | drive
    Система держится на тех, кто не спрашивает. Спроси. | The system rests on those who do not ask. Ask. |  | own | | freedom raw
    Будь ошибкой, из-за которой переписывают программу. | Be the error that makes them rewrite the program. |  | own | | freedom
    Быть великим — значит быть непонятым. | To be great is to be misunderstood. | Ralph Waldo Emerson | free? | Self-Reliance | worth success
    И на самом высоком троне мира мы сидим на собственном заду. | On the highest throne in the world, we still sit only on our own bottom. | Michel de Montaigne | free? | Essais III.13 | irony raw
    Завтра сделай одну вещь, которой *нет* в инструкции. | Tomorrow, do one thing that is *not* in the manual. |  | own | | drive success
    Любовь нужно придумать *заново*. | Love has to be *reinvented*. | Arthur Rimbaud | free? | Une saison en enfer | love
    В конце концов мы любим своё *желание*, а не желанное. | In the end one loves one’s *desire*, not what is desired. | Friedrich Nietzsche | free? | Jenseits von Gut und Böse, 175 | love heartbreak nietzsche
    Я не ищу. Я *нахожу*. | I do not seek. I *find*. | Pablo Picasso | held? | беседа с Мариусом де Сайясом, 1923 | affirm art
    Имей мужество пользоваться собственным умом! | Have the courage to use your own mind! | Immanuel Kant | free? | Was ist Aufklärung? | courage
    Трудность не в новых идеях, а в том, чтобы сбежать от старых. | The difficulty lies, not in the new ideas, but in escaping from the old ones. | John Maynard Keynes | free? | General Theory, предисловие | freedom
    Доверяй себе: на эту струну отзывается каждое сердце. | Trust thyself: every heart vibrates to that iron string. | Ralph Waldo Emerson | free? | Self-Reliance | worth courage
    Я бунтую, следовательно, мы существуем. | I rebel, therefore we exist. | Albert Camus | held? | L'Homme révolté | freedom
    Пусть завтра *удивится* тебе. | Let tomorrow be *surprised* by you. |  | own | | drive
    Убивают не гневом, а *смехом*. | One kills not with anger but with *laughter*. | Friedrich Nietzsche | free? | Zarathustra, Vom Lesen und Schreiben | nietzsche raw
    Всё глубокое любит маску. | Everything deep loves a mask. | Friedrich Nietzsche | free? | Jenseits von Gut und Böse, 40 | nietzsche
    Любовь снимает маски, без которых, как мы боимся, не прожить и в которых, как мы знаем, жить нельзя. | Love takes off the masks that we fear we cannot live without and know we cannot live within. | James Baldwin | held? | The Fire Next Time | love
    Я не хочу состоять в клубе, который готов принять меня в члены. | I don’t want to belong to any club that will accept me as a member. | Groucho Marx | held? | Groucho and Me | irony
    Смелость — это сопротивление страху, а не его отсутствие. | Courage is resistance to fear, mastery of fear, not absence of fear. | Mark Twain | free? | Pudd'nhead Wilson, гл. 12 | courage
    Всякая истина крива, само время — круг. | All truth is crooked, time itself is a circle. | Friedrich Nietzsche | free? | Zarathustra, Vom Gesicht und Räthsel | wisdom nietzsche
    Помни, что время — деньги. | Remember that time is money. | Benjamin Franklin | free? | Advice to a Young Tradesman | money
    Все мы в канаве, но некоторые смотрят на звёзды. | We are all in the gutter, but some of us are looking at the stars. | Oscar Wilde | free? | Lady Windermere's Fan | joy night
    Кто хочет научиться летать, должен сперва научиться стоять, ходить, бегать, лазать и танцевать. | He who would learn to fly must first learn to stand and walk and run and climb and dance. | Friedrich Nietzsche | free? | Zarathustra, Vom Geist der Schwere | drive freedom nietzsche
    Любовь — это маяк: он смотрит на бури и не дрожит. | Love is an ever-fixed mark that looks on tempests and is never shaken. | William Shakespeare | free? | сонет 116 | love
    Внимание — самая редкая и самая чистая форма щедрости. | Attention is the rarest and purest form of generosity. | Simone Weil | free? | письмо Жоэ Буске, 13 апреля 1942 | friends calm
    Я живу в Возможности. | I dwell in Possibility. | Emily Dickinson | free? | I dwell in Possibility | affirm
    Чтобы писать, женщине нужны деньги и своя комната. | A woman must have money and a room of her own if she is to write fiction. | Virginia Woolf | free? | A Room of One's Own | money art
    Пусть твоя жизнь станет трением, которое остановит машину. | Let your life be a counter friction to stop the machine. | Henry David Thoreau | free? | Civil Disobedience | freedom
    Никто не порабощён безнадёжнее тех, кто ошибочно считает себя свободным. | None are more hopelessly enslaved than those who falsely believe they are free. | Johann Wolfgang von Goethe | free? | Die Wahlverwandtschaften | freedom
    Молодые думают, что деньги — это всё. С возрастом они это знают. | Young people imagine that money is everything, and when they grow older they know it. | Oscar Wilde | free? | The Picture of Dorian Gray | money irony
    Понимают жизнь, глядя назад. Но жить приходится вперёд. | Life is understood backwards. But it must be lived forwards. | Søren Kierkegaard | free? | дневник, 1843 | wisdom
    Тревога — это головокружение свободы. | Anxiety is the dizziness of freedom. | Søren Kierkegaard | free? | Begrebet Angest | calm freedom
    Человек — это канат над пропастью. | Man is a rope over an abyss. | Friedrich Nietzsche | free? | Zarathustra, Vorrede, 4 | wisdom nietzsche
    Только в отлив видно, кто плавал голышом. | You only find out who is swimming naked when the tide goes out. | Warren Buffett | held? | письмо акционерам за 2001 год | irony raw
    Зайди чуть глубже, чем умеешь. Когда ноги не достают до дна, ты почти там, где нужно. | Go a little further into the water. When your feet aren’t quite touching the bottom, you’re just about in the right place. | David Bowie | held? | телеинтервью, 1997 | drive courage
    Можно идти со всеми и смотреть в другую сторону. | You can walk with everyone and look the other way. |  | own | | worth
    Человека можно уничтожить, но нельзя победить. | A man can be destroyed but not defeated. | Ernest Hemingway | held? | The Old Man and the Sea | courage
    Мягкое и слабое побеждает твёрдое и сильное. | The soft and weak overcome the hard and strong. | Laozi | free? | Дао дэ цзин, 36 | wisdom
    Моя любовь глубока, как море: чем больше отдаю, тем больше остаётся. | My love is deep as the sea: the more I give to thee, the more I have. | William Shakespeare | free? | Romeo and Juliet II.2 | love
    Тихий бунт тоже бунт. | A quiet revolt is still a revolt. |  | own | | freedom
    Тьма не может прогнать тьму. Это может только свет. | Darkness cannot drive out darkness; only light can do that. | Martin Luther King Jr. | held? | Strength to Love | faith
    Кто-то сидит сегодня в тени, потому что кто-то давно посадил дерево. | Someone’s sitting in the shade today because someone planted a tree a long time ago. | Warren Buffett | held? | NewsInc., январь 1991 | friends
    С человеком как с деревом: чем выше он тянется к свету, тем глубже в темноту уходят корни. | It is with man as with the tree: the more he reaches for the light, the deeper his roots go into the dark. | Friedrich Nietzsche | free? | Zarathustra, Vom Baum am Berge | wisdom nietzsche
    Самые тихие слова приносят бурю. | It is the stillest words that bring the storm. | Friedrich Nietzsche | free? | Zarathustra, Die stillste Stunde | nietzsche
    В жизни есть лишь одно счастье — любить и быть любимым. | There is only one happiness in life: to love and be loved. | George Sand | free? | письмо Лине Каламатта, 1862 | love joy
    Свобода приходит нагая, бросая на сердце цветы. | Freedom comes naked, casting flowers upon the heart. | Velimir Khlebnikov | free? | | freedom
    Прекраснее всего на чёрной земле то, что любишь. | The most beautiful thing on the black earth is whatever one loves. | Sappho | free? | фр. 16 | love
    Сначала это странно. Потом это ты. Потом это мода. | First it’s strange. Then it’s you. Then it’s fashion. |  | own | | worth irony
    Змея, которая не может сменить кожу, погибает. Так и ум, которому не дают менять мнения. | The snake that cannot shed its skin perishes. So do minds that are kept from changing their opinions. | Friedrich Nietzsche | free? | Morgenröthe, 573 | wisdom nietzsche
    Безумие порой — божественнейший разум. | Much Madness is divinest Sense. | Emily Dickinson | free? | Much Madness is divinest Sense | worth
    Жизнь — либо дерзкое приключение, либо ничто. | Life is either a daring adventure or nothing. | Helen Keller | held? | Let Us Have Faith, 1940 | drive courage
    Отойди, не заслоняй мне солнце. | Stand out of my sunlight. | Diogenes | free? | | freedom raw
    Богатство — это то, чего не видно. | Wealth is what you don’t see. | Morgan Housel | held? | The Psychology of Money | money
    Любовь, что движет солнце и другие звёзды. | The love that moves the sun and the other stars. | Dante Alighieri | free? | Paradiso XXXIII | love faith night
    Ночь живее и богаче красками, чем день. | The night is more alive and more richly coloured than the day. | Vincent van Gogh | free? | письмо брату Тео, 8 сентября 1888 | night
    Мудрому богатство служит, глупцом оно правит. | Riches serve the wise man and rule the fool. | Seneca | free? | De vita beata, 26 | money stoic
    За лишние деньги можно купить только лишнее. | Superfluous wealth can buy superfluities only. | Henry David Thoreau | free? | Walden | money
    Не ищи иголку в стоге сена. Купи весь стог. | Don’t look for the needle in the haystack. Just buy the haystack! | John C. Bogle | held? | The Little Book of Common Sense Investing | money
    Из двух зол я выбираю то, которого ещё не пробовала. | Between two evils, I always pick the one I never tried before. | Mae West | held? | фильм Klondike Annie, 1936 | raw
    Это *мой* путь. А где ваш? Потому что того самого пути нет. | This is *my* way. Where is yours? For the way does not exist. | Friedrich Nietzsche | free? | Zarathustra, Vom Geist der Schwere | wisdom nietzsche
    Как только *поверишь* себе, сразу поймёшь, как жить. | As soon as you *trust* yourself, you will know how to live. | Johann Wolfgang von Goethe | free? | Faust I | worth
    Кому мало достаточного, тому ничего не достаточно. | Nothing is enough for the one to whom enough is little. | Epicurus | free? | Ватиканские изречения, 68 | calm
    Единственный способ избавиться от искушения — поддаться ему. | The only way to get rid of a temptation is to yield to it. | Oscar Wilde | free? | The Picture of Dorian Gray | irony raw
    Плохо платит учителю тот, кто навсегда остаётся учеником. | One repays a teacher badly by always remaining a pupil. | Friedrich Nietzsche | free? | Zarathustra, Von der schenkenden Tugend | wisdom nietzsche
    Живи сейчас самими вопросами. | Live the questions now. | Rainer Maria Rilke | free? | Briefe an einen jungen Dichter | wisdom
    Любовь — самый вежливый способ всё перевернуть. | Love is the politest way to turn everything upside down. |  | own | | love
    Хочешь, чтобы тебя любили, — люби. | If you want to be loved, love. | Seneca | free? | Письма к Луцилию, 9 (он цитирует Гекатона) | love stoic
    Скажи своё слово и разбейся о него! | Speak your word and break upon it! | Friedrich Nietzsche | free? | Zarathustra, Die stillste Stunde | drive nietzsche
    Свобода — это право говорить людям то, чего они не хотят слышать. | If liberty means anything at all, it means the right to tell people what they do not want to hear. | George Orwell | free? | предисловие к Animal Farm | freedom
    Я поверил бы только в такого бога, который умеет танцевать. | I would believe only in a god who knew how to dance. | Friedrich Nietzsche | free? | Zarathustra, Vom Lesen und Schreiben | faith nietzsche
    Я праздную себя и воспеваю себя. | I celebrate myself, and sing myself. | Walt Whitman | free? | Song of Myself | worth affirm
    Без музыки жизнь была бы ошибкой. | Without music, life would be a mistake. | Friedrich Nietzsche | free? | Götzen-Dämmerung, Sprüche und Pfeile, 33 | nietzsche art
    Потерян тот день, когда мы ни разу не танцевали. | Lost is the day on which we have not danced once. | Friedrich Nietzsche | free? | Zarathustra, Von alten und neuen Tafeln, 23 | joy drive nietzsche
    Попробуй снова. Проиграй снова. Проиграй лучше. | Try again. Fail again. Fail better. | Samuel Beckett | held? | Worstward Ho | drive success
    Нельзя соединить точки, глядя вперёд. Только оглядываясь назад. | You can’t connect the dots looking forward; you can only connect them looking backwards. | Steve Jobs | held? | речь в Стэнфорде, 2005 | drive success
    То, что стояло на пути, становится путём. | What stood in the way becomes the way. | Marcus Aurelius | free? | К себе самому, V.20 | drive stoic
    Мы не решаемся не потому, что трудно. Трудно потому, что не решаемся. | It is not because things are hard that we do not dare. They are hard because we do not dare. | Seneca | free? | Письма к Луцилию, 104 | drive courage success stoic
    Живите опасно! Стройте города у Везувия! | Live dangerously! Build your cities on the slopes of Vesuvius! | Friedrich Nietzsche | free? | Die fröhliche Wissenschaft, 283 | courage nietzsche
    Ничто великое в мире не совершалось без страсти. | Nothing great in the world has been accomplished without passion. | G. W. F. Hegel | free? | Vorlesungen über die Philosophie der Geschichte | drive success art
    Деньги — как навоз: от них нет толку, пока их не разбросаешь. | Money is like muck, not good except it be spread. | Francis Bacon | free? | Essays, Of Seditions and Troubles | money
    Надо возделывать свой сад. | We must cultivate our garden. | Voltaire | free? | Candide | calm
    Любить — значит вместе смотреть в одну сторону. | To love is to look together in the same direction. | Antoine de Saint-Exupéry | held? | Terre des hommes | love
    Из чего бы ни были сделаны наши души, его и моя — одно и то же. | Whatever our souls are made of, his and mine are the same. | Emily Brontë | free? | Wuthering Heights | love
    Человек тем богаче, чем от большего может отказаться. | A man is rich in proportion to the number of things which he can afford to let alone. | Henry David Thoreau | free? | Walden | wisdom
    Дайте мне точку опоры, и я переверну Землю. | Give me a place to stand, and I will move the Earth. | Archimedes | free? | в передаче Паппа | drive success
    Я — это другой. | I is another. | Arthur Rimbaud | free? | Письма ясновидца | worth
    Главная проблема инвестора, и даже его худший враг, скорее всего, он сам. | The investor’s chief problem, and even his worst enemy, is likely to be himself. | Benjamin Graham | held? | The Intelligent Investor | money
    Сиди в последнем ряду и пиши свой сценарий. | Sit in the back row and write your own script. |  | own | | art
    Из всего написанного я люблю только то, что пишут своей кровью. | Of all that is written, I love only what is written with one’s own blood. | Friedrich Nietzsche | free? | Zarathustra, Vom Lesen und Schreiben | nietzsche art raw
    Встаньте, как львы после сна. | Rise like Lions after slumber. | Percy Bysshe Shelley | free? | The Masque of Anarchy | courage
    Одна из всех — за всех — противу всех! | One out of all, for all, against all! | Marina Tsvetaeva | free? | Роландов рог | drive
    Никому отчёта не давать, себе лишь самому служить и угождать. | To answer to no one, to serve and please oneself alone. | Alexander Pushkin | free? | Из Пиндемонти | worth freedom
    Кто не знает, в какую гавань плывёт, тому ни один ветер не попутный. | If you do not know which harbour you are sailing for, no wind is favourable. | Seneca | free? | Письма к Луцилию, 71 | drive success wisdom stoic
    Свобода начинается там, где перестаёшь объяснять. | Freedom begins where you stop explaining. |  | own | | freedom
    Человек обречён быть свободным. | Man is condemned to be free. | Jean-Paul Sartre | held? | L'existentialisme est un humanisme | freedom
    Отсутствие денег — корень всех зол. | Lack of money is the root of all evil. | George Bernard Shaw | free? | Man and Superman, Maxims for Revolutionists | money irony raw
    Беден не тот, у кого мало, а тот, кто хочет большего. | It is not the one who has little, but the one who craves more, that is poor. | Seneca | free? | Письма к Луцилию, 2 | money stoic
    Встреча двух людей — как соединение двух веществ: если есть реакция, изменятся оба. | The meeting of two people is like the contact of two substances: if there is any reaction, both are transformed. | Carl Jung | held? | Modern Man in Search of a Soul | friends
    Одна душа в двух телах. | One soul dwelling in two bodies. | Aristotle | free? | Диоген Лаэртский, V.20 | friends
    Люби и делай что хочешь. | Love, and do what you will. | Augustine of Hippo | free? | In epistulam Ioannis ad Parthos, VII.8 | love
    Любовь — это всё, что есть, и это всё, что мы о ней знаем. | That Love is all there is, is all we know of Love. | Emily Dickinson | free? | That Love is all there is | love faith
    Мы любим жизнь не потому, что привыкли жить, а потому, что привыкли любить. | We love life not because we are used to living, but because we are used to loving. | Friedrich Nietzsche | free? | Так говорил Заратустра | love nietzsche
    Любовь лечат только одним: любить ещё больше. | There is no remedy for love but to love more. | Henry David Thoreau | free? | дневник, 1839 | love heartbreak
    Любовь побеждает всё. Покоримся любви и мы. | Love conquers all. Let us, too, yield to love. | Virgil | free? | Буколики, X | love
    Счастлива только душа, которая любит. | Happy alone is the soul that loves. | Johann Wolfgang von Goethe | free? | Эгмонт | love
    Запряги свою повозку в звезду. | Hitch your wagon to a star. | Ralph Waldo Emerson | free? | Цивилизация | drive success
    Вина не в звёздах, а в нас самих. | The fault, dear Brutus, is not in our stars, but in ourselves. | William Shakespeare | free? | Юлий Цезарь | wisdom
    Смотри на бег звёзд так, будто бежишь вместе с ними. | Watch the stars in their courses as if you were running with them. | Marcus Aurelius | free? | VII, 47 | wisdom stoic night
    Вид звёзд всегда заставляет меня мечтать. | The sight of the stars always makes me dream. | Vincent van Gogh | free? | письмо 638 | affirm night
    Мы сделаны из звёздного вещества. | We are made of star-stuff. | Carl Sagan | held? | Космос | night
    Пора снова зажечь звёзды. | It is high time to light the stars again. | Guillaume Apollinaire | free? | Груди Тиресия | joy night
    Земля смеётся цветами. | Earth laughs in flowers. | Ralph Waldo Emerson | free? | Гаматрейя | joy
    Цветы есть повсюду — для тех, кто хочет их видеть. | There are flowers everywhere for those who want to see them. | Henri Matisse | free? | Джаз | joy
    Увидеть мир в песчинке и небо в диком цветке. | To see a World in a Grain of Sand and a Heaven in a Wild Flower. | William Blake | free? | Прорицания невинности | faith wisdom
    Своими порывами можно распоряжаться, как садовник. | One can tend one’s drives like a gardener. | Friedrich Nietzsche | free? | Утренняя заря, 560 | wisdom nietzsche
    Сгори в собственном пламени: как стать новым, не став сперва пеплом? | Burn in your own flame: how could you become new if you had not first become ashes? | Friedrich Nietzsche | free? | Так говорил Заратустра | drive nietzsche
    Только великие страсти поднимают душу к великому. | Only great passions lift the soul to great things. | Denis Diderot | free? | Философские мысли | drive art
    Огонь испытывает золото, а беда — сильных. | Fire tests gold, and misfortune tests the strong. | Seneca | free? | О провидении, 5 | success stoic
    Любовь мгновенно зажигает благородное сердце. | Love is quickly kindled in the noble heart. | Dante Alighieri | free? | Ад, V | love
    Кто хочет зажечь молнию, должен долго быть тучей. | Whoever wants to kindle lightning must long be a cloud. | Friedrich Nietzsche | free? | стихи, 1883 | drive nietzsche
    Я бродил, одинокий, как облако. | I wandered lonely as a cloud. | William Wordsworth | free? | Нарциссы | art night
    Я ничто. И всё же во мне все мечты мира. | I am nothing. And yet I have in me all the dreams of the world. | Fernando Pessoa | free? | Табачная лавка | affirm night
    Немного мечты опасно. Но лечит не меньше мечтать, а больше. | A little dreaming is dangerous. The cure is not to dream less, but to dream more. | Marcel Proust | free? | Под сенью девушек в цвету | night
    Капля точит камень. | The drop hollows the stone. | Ovid | free? | Письма с Понта | drive success
    Где стоишь, копай глубже! Там, внизу, источник! | Where you stand, dig deep! Down there is the well! | Friedrich Nietzsche | free? | Весёлая наука, пролог, 3 | drive nietzsche
    Будь водой, друг мой. | Be water, my friend. | Bruce Lee | held? | интервью, 1971 | wisdom
    Умираю от жажды у самого источника. | I die of thirst beside the fountain. | François Villon | free? | Баллада поэтического состязания | heartbreak
    Что такое сорняк? Растение, чьи достоинства ещё не открыты. | What is a weed? A plant whose virtues have not yet been discovered. | Ralph Waldo Emerson | free? | Судьба республики | wisdom
    Травинка — не меньше, чем странствие звёзд. | I believe a leaf of grass is no less than the journey-work of the stars. | Walt Whitman | free? | Песня о себе, 31 | joy
    Теория сера, мой друг. Зелено золотое дерево жизни. | Grey, dear friend, is all theory. Green is the golden tree of life. | Johann Wolfgang von Goethe | free? | Фауст | wisdom
    Я так рада, что живу в мире, где есть октябрь. | I’m so glad I live in a world where there are Octobers. | L. M. Montgomery | free? | Аня из Зелёных Мезонинов | joy
    Каждый знает, что он единственный в мире, раз и навсегда. | At bottom, everyone knows that they are in this world only once, as something unique. | Friedrich Nietzsche | free? | Шопенгауэр как воспитатель, 1 | worth wisdom nietzsche
    Если пришла зима, далеко ли весна? | If Winter comes, can Spring be far behind? | Percy Bysshe Shelley | free? | Ода западному ветру | heartbreak joy
    Государство — самое холодное из всех холодных чудовищ. | The state is the coldest of all cold monsters. | Friedrich Nietzsche | free? | Так говорил Заратустра | nietzsche raw
    Всё очень неопределённо, и именно это меня успокаивает. | Everything is very uncertain, and that is exactly what calms me. | Tove Jansson | held? | Волшебная зима | calm
    Всем правит молния. | Lightning steers all things. | Heraclitus | free? | B64 | wisdom
    Верное и почти верное слово — как молния и светлячок. | The right word and the almost right word: the lightning and the lightning-bug. | Mark Twain | free? | письмо, 1888 | art
    Мир принадлежит энергичным. | The world belongs to the energetic. | Ralph Waldo Emerson | free? | Ресурсы | drive success
    Красота будет судорожной или не будет вовсе. | Beauty will be convulsive or will not be at all. | André Breton | held? | Надя | art
    Каждый человек — луна: у него есть тёмная сторона, которую он никому не показывает. | Every one is a moon, and has a dark side which he never shows to anybody. | Mark Twain | free? | По экватору | wisdom night
    Мечтатель находит дорогу лишь при луне и видит рассвет раньше всех. | A dreamer is one who can only find his way by moonlight, and sees the dawn before the rest of the world. | Oscar Wilde | free? | Критик как художник | night
    Была лунная ночь, будто небо тихо поцеловало землю. | It was a moonlit night, as though the sky had softly kissed the earth. | Joseph von Eichendorff | free? | Лунная ночь | night
    Чтобы быть великим, будь целым. | To be great, be whole. | Fernando Pessoa | free? | Рикарду Рейш | worth
    Надежда — существо с перьями, которое живёт в душе. | Hope is the thing with feathers that perches in the soul. | Emily Dickinson | free? | 254 | joy faith
    Хорошее легко. Всё божественное ходит нежными шагами. | What is good is light. Everything divine walks on tender feet. | Friedrich Nietzsche | free? | Казус Вагнер, 1 | joy calm nietzsche
    Нужно быть лёгким, как птица, а не как перо. | One must be light like a bird, and not like a feather. | Paul Valéry | free? | | wisdom
    Ангелы летают потому, что легко к себе относятся. | Angels can fly because they can take themselves lightly. | G. K. Chesterton | free? | Ортодоксия | joy freedom
    Ступай легко: ты ступаешь по моим мечтам. | Tread softly because you tread on my dreams. | W. B. Yeats | free? | Он мечтает о небесной ткани | night
    Принимай без гордости, отпускай легко. | Accept without pride, let go without struggle. | Marcus Aurelius | free? | VIII, 33 | calm stoic
    Величайшие события — не самые шумные, а самые тихие наши часы. | The greatest events are not our loudest but our stillest hours. | Friedrich Nietzsche | free? | Так говорил Заратустра | calm wisdom nietzsche night
    Ничто не даст тебе покоя, кроме тебя самого. | Nothing can bring you peace but yourself. | Ralph Waldo Emerson | free? | Доверие к себе | calm
    Внутрь ведёт таинственный путь. | Inward goes the mysterious way. | Novalis | free? | Цветочная пыльца, 16 | wisdom
    Тишина тоже умеет цвести. | Silence knows how to bloom, too. |  | own | | calm night
    Я ушёл в лес, потому что хотел жить осознанно. | I went to the woods because I wished to live deliberately. | Henry David Thoreau | free? | Уолден | worth wisdom
    В лесу расходились две дороги. Я выбрал ту, где ходили реже. | Two roads diverged in a wood, and I took the one less traveled by. | Robert Frost | held? | Неизбранная дорога | freedom wisdom
    На середине жизни я очутился в тёмном лесу. | Midway through the journey of life I found myself in a dark wood. | Dante Alighieri | free? | Ад, I | wisdom
    Сидеть в тени в ясный день и смотреть на зелень — лучший отдых. | To sit in the shade on a fine day, and look upon verdure, is the most perfect refreshment. | Jane Austen | free? | Мэнсфилд-парк | joy calm
    Пустыня красива тем, что где-то в ней прячется колодец. | What makes the desert beautiful is that somewhere it hides a well. | Antoine de Saint-Exupéry | held? | Маленький принц | joy wisdom
    То, за что тебя ругают, развивай: это и есть ты. | What others reproach you for, cultivate: it is you. | Jean Cocteau | held? | Потомак | worth
    Вам нужны мягкие люди? Посадите цветы в другом месте. | You want soft people? Plant your flowers somewhere else. |  | own | | worth raw
    Я цвету редко. Зато без разрешения. | I rarely bloom. But never with permission. |  | own | | worth raw
    Нет смысла возвращаться во вчера: тогда я была другим человеком. | It’s no use going back to yesterday, because I was a different person then. | Lewis Carroll | free? | Alice’s Adventures in Wonderland | wisdom
    Природа любит прятаться. | Nature loves to hide. | Heraclitus | free? | B123 | wisdom
    Всё великое начинается под землёй, где никто не аплодирует. | Everything great begins underground, where nobody applauds. |  | own | | drive success
    После дождя вырастают самые неожиданные мысли. | The most unexpected thoughts grow after the rain. |  | own | | calm
    Счастье узнаёшь не по размеру, а по тому, как тихо становится внутри. | You know happiness not by its size, but by how quiet it gets inside. |  | own | | joy calm night
    Самое малое, самое тихое, самое лёгкое — вот что творит лучшее счастье. | The least, the softest, the lightest: that is what makes the best happiness. | Friedrich Nietzsche | free? | Так говорил Заратустра | joy calm nietzsche
    Красота — лишь обещание счастья. | Beauty is only the promise of happiness. | Stendhal | free? | О любви | joy art
    Не спрашивай цветок о планах на пятилетку. | Don’t ask a flower about its five-year plan. |  | own | | joy calm
    Лови день и как можно меньше верь завтрашнему. | Seize the day, and trust tomorrow as little as you can. | Horace | free? | Оды, I, 11 | drive wisdom
    Не будь глаз солнечным, он не увидел бы солнца. | If the eye were not sunlike, it could never see the sun. | Johann Wolfgang von Goethe | free? | Кроткие ксении | faith
    Нужно стать тем, кто только говорит «да». | Some day I want only to be a Yes-sayer. | Friedrich Nietzsche | free? | Весёлая наука, 276 | joy affirm nietzsche
    Повернуться к свету — уже движение. | Turning towards the light is already movement. |  | own | | calm drive
    Роза не знает «почему». Она цветёт, потому что цветёт. | The rose is without why. It blooms because it blooms. | Angelus Silesius | free | Cherubinischer Wandersmann, I.289 | joy
    Красная роза не эгоистична оттого, что хочет быть красной розой. | A red rose is not selfish because it wants to be a red rose. | Oscar Wilde | free | The Soul of Man under Socialism | worth
    Что в имени? Роза пахнет розой, как её ни назови. | What’s in a name? That which we call a rose by any other name would smell as sweet. | William Shakespeare | free? | Ромео и Джульетта | wisdom
    Роза есть роза есть роза есть роза. | Rose is a rose is a rose is a rose. | Gertrude Stein | free? | Священная Эмили | art irony
    Красота — сама себе оправдание. | Beauty is its own excuse for being. | Ralph Waldo Emerson | free? | Родора | art
    Собирайте розы, пока можно. | Gather ye rosebuds while ye may. | Robert Herrick | free? | Девственницам | drive
    Пожизненный срок у жёлудя один: стать дубом. | An acorn has only one life sentence: to become an oak. |  | own | | drive
    Начало — больше половины дела. | The beginning is more than half of the whole. | Aristotle | free? | Никомахова этика, I | drive success
    Как многое ещё возможно! | How much is still possible! | Friedrich Nietzsche | free? | Так говорил Заратустра | drive nietzsche
    Большое умеет долго быть маленьким. | Big things know how to stay small for a long time. |  | own | | calm
    Я хочу удивить Париж яблоком. | I want to astonish Paris with an apple. | Paul Cézanne | free? | по записи Гюстава Жеффруа | worth art
    Чтобы испечь яблочный пирог с нуля, сперва создай вселенную. | If you wish to make an apple pie from scratch, you must first invent the universe. | Carl Sagan | held? | Космос | wisdom irony
    Из-за нетерпения нас изгнали из рая, из-за нетерпения мы не возвращаемся. | Because of impatience we were driven out of Paradise, because of impatience we cannot return. | Franz Kafka | free? | Цюрауские афоризмы | wisdom
    Оставайтесь голодными. Оставайтесь безрассудными. | Stay hungry. Stay foolish. | Steve Jobs | held? | Стэнфорд, 2005 | drive
    Высший плод самодостаточности — свобода. | The greatest fruit of self-sufficiency is freedom. | Epicurus | free? | Ватиканские изречения, 77 | freedom wisdom
    Не порти то, что есть, желая того, чего нет. | Do not spoil what you have by desiring what you have not. | Epicurus | free? | Ватиканские изречения, 35 | calm
    Спелое падает само. Не тряси. | Ripe things fall on their own. Don’t shake the tree. |  | own | | calm
    Мягкость — это не слабость, это зрелость. | Softness is not weakness, it is ripeness. |  | own | | calm worth
    Хочу сделать с тобой то, что весна делает с вишнями. | I want to do with you what spring does with the cherry trees. | Pablo Neruda | held? | Двадцать стихотворений о любви, 14 | love
    Двоим лучше, чем одному. | Two are better than one. | Ecclesiastes | free? | 4:9 | friends faith
    Каждый из нас — половинка и ищет свою половинку. | Each of us is a half, and is always looking for the other half. | Plato | free? | Пир | love
    Пара — это когда две тени не спорят, кто длиннее. | A couple is when two shadows don’t argue over who is longer. |  | own | | love
    Ничто великое не возникает вдруг, даже гроздь винограда. | Nothing great comes into being all at once, not even a cluster of grapes. | Epictetus | free? | Беседы, I, 15 | drive success stoic
    «Виноград ещё зелёный», — сказала лиса и ушла. | “The grapes are still sour,” said the fox, and walked away. | Aesop | free? | Лисица и виноград | irony
    Кто хочет быть счастлив, пусть будет: в завтрашнем дне уверенности нет. | Let whoever wants to be happy, be so: of tomorrow there is no certainty. | Lorenzo de’ Medici | free? | Песнь о Вакхе | joy
    Умеренность губительна. Ничто не имеет такого успеха, как излишество. | Moderation is a fatal thing. Nothing succeeds like excess. | Oscar Wilde | free? | Женщина, не стоящая внимания | success irony
    Нет любви искреннее, чем любовь к еде. | There is no love sincerer than the love of food. | George Bernard Shaw | free? | Человек и сверхчеловек | love irony
    Я могу устоять перед всем, кроме искушения. | I can resist everything except temptation. | Oscar Wilde | free? | Веер леди Уиндермир | irony
    Сладкое не нужно заслуживать. | Sweet things don’t have to be earned. |  | own | | joy calm
    Маленькая радость — тоже полноценная радость. | A small joy is a full-sized joy. |  | own | | joy
    Мир — моя устрица, и я открою её мечом. | The world’s mine oyster, which I with sword will open. | William Shakespeare | free? | Виндзорские насмешницы | joy
    Смел был человек, который первым съел устрицу. | He was a bold man that first eat an oyster. | Jonathan Swift | free? | Учтивая беседа | courage irony
    Я был как мальчик на берегу: искал камешек поглаже, а рядом лежал океан истины. | I was like a boy on the sea-shore, finding a smoother pebble, whilst the great ocean of truth lay before me. | Isaac Newton | free? | по записи Спенса | wisdom
    Всё прекрасное так же трудно, как и редко. | All things excellent are as difficult as they are rare. | Baruch Spinoza | free? | Этика, V | drive success
    Под мостовой — пляж. | Under the paving stones, the beach. | Paris, May 1968 | held? | лозунг | joy
    Настоящий рай — это потерянный рай. | The true paradises are the paradises we have lost. | Marcel Proust | free? | Обретённое время | heartbreak
    Рай там, где я. | Paradise is where I am. | Voltaire | free? | Светский человек | joy affirm
    Отпуск начинается в голове. Багаж не нужен. | A holiday starts in your head. No luggage needed. |  | own | | joy
    В горах кратчайший путь — от вершины к вершине. Но для него нужны длинные ноги. | In the mountains the shortest way is from peak to peak. But for that you need long legs. | Friedrich Nietzsche | free? | Так говорил Заратустра | success nietzsche
    Горы зовут, и я должен идти. | The mountains are calling and I must go. | John Muir | free? | письмо, 1873 | affirm
    Великое творится, когда встречаются люди и горы. | Great things are done when men and mountains meet. | William Blake | free? | записная книжка | drive success
    Над всеми вершинами — тишина. | Over all the hilltops is calm. | Johann Wolfgang von Goethe | free? | Ночная песнь странника | calm night
    Одной борьбы за вершину довольно, чтобы наполнить сердце человека. | The struggle itself toward the heights is enough to fill a man’s heart. | Albert Camus | held? | Миф о Сизифе | drive success
    Кто умеет дышать воздухом моих книг, знает, что это воздух высот. | Whoever can breathe the air of my writings knows that it is an air of the heights. | Friedrich Nietzsche | free? | Ecce homo, предисловие | nietzsche
    Свободный человек, ты всегда будешь любить море! | Free man, you will always cherish the sea! | Charles Baudelaire | free? | Человек и море | freedom
    Нельзя дважды войти в одну реку. | You cannot step twice into the same river. | Heraclitus | free? | B91 | wisdom
    Время — река, которая уносит меня. Но река — это я. | Time is a river that carries me away. But I am the river. | Jorge Luis Borges | held? | Новое опровержение времени | affirm wisdom
    Море, наше море снова открыто! | The sea, our sea, lies open again! | Friedrich Nietzsche | free? | Весёлая наука, 343 | nietzsche
    Будь как скала, о которую бьются волны: стоит, а вода вокруг стихает. | Be like the rock against which the waves break: it stands, and the waters around it fall asleep. | Marcus Aurelius | free? | IV, 49 | calm stoic
    И сладко мне тонуть в этом море. | And sweet to me is shipwreck in this sea. | Giacomo Leopardi | free? | Бесконечность | heartbreak art
    Тому, кто хочет *вращаться*, нужна своя ось. | If you want to *spin*, you need an axis of your own. |  | own | | worth wisdom
    Вселенная — перемена. Жизнь — *мнение*. | The universe is change. Life is *opinion*. | Marcus Aurelius | free? | IV, 3 | wisdom stoic
    Есть многое на небе и земле, чего нет в вашей философии, Горацио. | There are more things in heaven and earth, Horatio, than are dreamt of in your philosophy. | William Shakespeare | free? | Гамлет | wisdom
    Моя страна — весь мир. | My country is the whole world. | Virginia Woolf | free? | Три гинеи | friends freedom
    Мир вращается вокруг тех, кто изобретает новые ценности. Вращается неслышно. | The world revolves around the inventors of new values. It revolves inaudibly. | Friedrich Nietzsche | free? | Так говорил Заратустра | wisdom nietzsche
    Дружба танцует вокруг земли и зовёт нас проснуться к счастью. | Friendship dances around the world, calling us all to awaken to happiness. | Epicurus | free? | Ватиканские изречения, 52 | friends
    Солнце новое каждый день. | The sun is new every day. | Heraclitus | free? | B6 | joy
    Рассветает только тот день, к которому мы пробудились. | Only that day dawns to which we are awake. | Henry David Thoreau | free? | Уолден | wisdom
    Доброе утро нашим проснувшимся душам. | And now good-morrow to our waking souls. | John Donne | free? | С добрым утром | joy night
    Проснувшись, подумай: нельзя ли сегодня обрадовать хотя бы одного человека? | On waking, ask yourself: could I give joy to at least one person today? | Friedrich Nietzsche | free? | Человеческое, слишком человеческое, 589 | friends joy nietzsche
    Озаряюсь бесконечным. | I flood myself with the light of the immense. | Giuseppe Ungaretti | held? | Утро | joy affirm faith
    Подумай, что этот день больше никогда не взойдёт. | Think that this day will never dawn again. | Dante Alighieri | free? | Чистилище, XII | wisdom
    Моё сердце взлетает, когда я вижу в небе радугу. | My heart leaps up when I behold a rainbow in the sky. | William Wordsworth | free? | Радуга | joy affirm
    Надежда — это радуга над бурным ручьём жизни. | Hope is the rainbow over the rushing stream of life. | Friedrich Nietzsche | free? | черновики, 1882 | joy faith nietzsche
    Серый — тоже цвет, просто ещё не решился. | Grey is a colour too, it just hasn’t decided yet. |  | own | | joy calm
    В каждую жизнь должен пролиться дождь. | Into each life some rain must fall. | Henry Wadsworth Longfellow | free? | Дождливый день | heartbreak joy
    Птица выбирается из яйца. Яйцо — это мир. Кто хочет родиться, разрушает мир. | The bird fights its way out of the egg. The egg is the world. Whoever will be born must destroy a world. | Hermann Hesse | held? | Демиан | wisdom
    Сложи все яйца в одну корзину — и следи за корзиной! | Put all your eggs in the one basket and watch that basket! | Mark Twain | free? | Простофиля Вильсон | irony
    Неважно, что родился на утином дворе, если вылупился из лебединого яйца. | It does not matter that you were born in a duck yard, if you have lain in a swan’s egg. | Hans Christian Andersen | free? | Гадкий утёнок | worth
    Трещина — это не поломка. Это выход. | A crack is not a breakdown. It’s a way out. |  | own | | heartbreak
    Истинная любовь как привидение: все о ней говорят, но мало кто её видел. | True love is like ghosts: everyone talks about it, but few have seen it. | François de La Rochefoucauld | free? | 76 | love heartbreak
    Мы чаще страдаем в воображении, чем на самом деле. | We suffer more often in imagination than in reality. | Seneca | free? | письмо 13 | calm wisdom stoic
    Я никто! А ты кто? Ты тоже никто? | I’m Nobody! Who are you? Are you Nobody too? | Emily Dickinson | free? | 288 | worth
    Прошлое не умирает. Оно даже не прошлое. | The past is never dead. It’s not even past. | William Faulkner | held? | Реквием по монахине | heartbreak wisdom
    Когда я играю с кошкой, кто знает, не она ли играет со мной? | When I play with my cat, who knows if she is not playing with me? | Michel de Montaigne | free? | II, 12 | irony
    Все хорошие вещи идут к цели криво. Как кошки, они выгибают спину. | All good things approach their goal crookedly. Like cats, they arch their backs. | Friedrich Nietzsche | free? | Так говорил Заратустра | nietzsche
    Я — Кот, который гуляет сам по себе, и все места для меня одинаковы. | I am the Cat who walks by himself, and all places are alike to me. | Rudyard Kipling | free? | Просто сказки | worth
    Мы здесь все не в своём уме. | We’re all mad here. | Lewis Carroll | free? | Алиса в Стране чудес | irony
    Он удивлялся, что у кошек дырки в шкуре ровно там, где глаза. | He marvelled that cats had holes cut in their fur at the very spot where their eyes were. | Georg Christoph Lichtenberg | free? | G | irony
    Кошка в перчатках мышей не поймает. | The cat in gloves catches no mice. | Benjamin Franklin | free? | Альманах бедного Ричарда | irony raw
    Просто жить мало, — сказала бабочка. — Нужны солнце, свобода и маленький цветок. | Just living is not enough, said the butterfly. One must have sunshine, freedom, and a little flower. | Hans Christian Andersen | free? | Мотылёк | joy freedom
    Всё меняется, ничто не исчезает. | Everything changes, nothing perishes. | Ovid | free? | Метаморфозы, XV | wisdom
    Кто целует радость на лету, живёт в рассвете вечности. | He who kisses the joy as it flies lives in eternity’s sunrise. | William Blake | free? | Вечность | joy wisdom
    Порхай, как бабочка, жаль, как пчела. | Float like a butterfly, sting like a bee. | Muhammad Ali | held? | 1964 | drive success
    Время — лишь ручей, в котором я ужу рыбу. | Time is but the stream I go a-fishing in. | Henry David Thoreau | free? | Уолден | wisdom
    Мёртвое плывёт по течению, против него плывёт только живое. | A dead thing can go with the stream, but only a living thing can go against it. | G. K. Chesterton | free? | Вечный человек | wisdom
    Рыба и гости портятся через три дня. | Fish and visitors stink in three days. | Benjamin Franklin | free? | Альманах бедного Ричарда | friends irony
    Гипотезы — это сети: ловит лишь тот, кто их забрасывает. | Hypotheses are nets: only the one who casts them will catch. | Novalis | free? | Диалоги, 5 | wisdom
    Лучше провалиться в оригинальном, чем преуспеть в подражании. | It is better to fail in originality, than to succeed in imitation. | Herman Melville | free? | Готорн и его мхи | success art
    Море — это только движение и любовь. | The sea is only movement and love. | Jules Verne | free? | 20 000 льё под водой | love
    На дно неведомого — чтобы найти новое! | To the depths of the Unknown, to find something new! | Charles Baudelaire | free? | Путешествие | courage art
    Большим не нужно шуметь. Вода расступается сама. | The big ones don’t need to make noise. The water parts by itself. |  | own | | worth success
    Мысли, которые правят миром, приходят голубиными шагами. | Thoughts that come on doves’ feet guide the world. | Friedrich Nietzsche | free? | Так говорил Заратустра | wisdom nietzsche
    Лёгкий голубь думает, что без воздуха летал бы ещё лучше. | The light dove imagines that in airless space it would fly better still. | Immanuel Kant | free? | Критика чистого разума | wisdom
    Одна ласточка не делает весны. | One swallow does not make a spring. | Aristotle | free? | Никомахова этика, I | wisdom
    Мир — это не отсутствие войны, а сила души. | Peace is not the absence of war, but strength of mind. | Baruch Spinoza | free? | Политический трактат | wisdom
    Война окончена! Если вы этого хотите. | War is over! If you want it. | John Lennon | held? | плакат, 1969 | irony
    Слово, раз выпущенное, не вернёшь. | A word once sent abroad flies irrevocably. | Horace | free? | Наука поэзии | wisdom
    Сова Минервы вылетает только в сумерках. | The owl of Minerva takes flight only at dusk. | G. W. F. Hegel | free? | Философия права | night
    Начало философии — удивление. | Philosophy begins in wonder. | Plato | free? | Теэтет | wisdom
    Знание можно передать, мудрость — нет. | Knowledge can be conveyed, but not wisdom. | Hermann Hesse | held? | Сиддхартха | wisdom
    Много знать ещё не значит быть умным. | Much learning does not teach understanding. | Heraclitus | free? | B40 | wisdom
    Будь философом, но среди всей философии оставайся человеком. | Be a philosopher; but, amidst all your philosophy, be still a man. | David Hume | free? | Исследование о человеческом разумении | wisdom
    Ложись спать чуть мудрее, чем проснулся. | Go to bed a little wiser than you were when you got up. | Charlie Munger | held? | 2007 | night
    Хорошо видишь только сердцем. Главное глазам не видно. | One sees clearly only with the heart. What is essential is invisible to the eyes. | Antoine de Saint-Exupéry | held? | Маленький принц | love wisdom
    Будь лисой, чтобы видеть капканы, и львом, чтобы пугать волков. | Be a fox to recognise the traps, and a lion to frighten the wolves. | Niccolò Machiavelli | free? | Государь, 18 | wisdom
    Лиса знает много разного, а ёж — одно, но важное. | The fox knows many things, but the hedgehog knows one big thing. | Archilochus | free? | 201 | wisdom
    Ты навсегда в ответе за то, что приручил. | You become responsible forever for what you have tamed. | Antoine de Saint-Exupéry | held? | Маленький принц | love friends
    Я никогда не видел, чтобы дикое существо жалело себя. | I never saw a wild thing sorry for itself. | D. H. Lawrence | free? | Жалость к себе | calm worth
    Наша речь — треснувший котёл: бьём в него для медведей, а хотели бы растрогать звёзды. | Language is a cracked kettle on which we beat out tunes for bears, while longing to move the stars. | Gustave Flaubert | free? | Госпожа Бовари | art
    Спячка — это не лень. Это стратегия. | Hibernation isn’t laziness. It’s a strategy. |  | own | | calm night
    Всё хорошее дико и свободно. | All good things are wild and free. | Henry David Thoreau | free? | Прогулка | freedom
    Нужно бежать изо всех сил, чтобы остаться на месте. | It takes all the running you can do, to keep in the same place. | Lewis Carroll | free? | Алиса в Зазеркалье | irony
    Здесь Родос, здесь и прыгай! | Here is Rhodes, jump here! | Aesop | free? | Хвастливый пятиборец | drive
    Мир не оскудеет чудесами. Ему не хватает лишь удивления. | The world will never starve for want of wonders; but only for want of wonder. | G. K. Chesterton | free? | Ужасные мелочи | joy
    Опаздывать можно. Нельзя только опоздать к себе. | You can be late. Just don’t be late for yourself. |  | own | | drive
    Спеши медленно. | Make haste slowly. | Augustus | free? | по Светонию | drive success
    Незачем бежать, нужно вовремя выйти. | There is no use running, you have to set out in time. | Jean de La Fontaine | free? | Заяц и черепаха | drive success
    Живи незаметно. | Live unnoticed. | Epicurus | free? | 551 | wisdom
    Лень путешествует так медленно, что бедность её скоро догоняет. | Laziness travels so slowly, that poverty soon overtakes him. | Benjamin Franklin | free? | Путь к богатству | money
    Как бедны те, у кого нет терпения! | How poor are they that have not patience! | William Shakespeare | free? | Отелло | drive success
    Терпение и время сделают больше, чем сила и ярость. | Patience and time do more than force and rage. | Jean de La Fontaine | free? | Лев и крыса | drive success
    Рынок переносит деньги от суетливых к терпеливым. | The stock market moves money from the active to the patient. | Warren Buffett | held? | письмо акционерам, 1991 | money
    Природа не делает скачков. | Nature makes no leaps. | Gottfried Leibniz | free? | Новые опыты | calm wisdom
    Дом, который всегда с тобой, — это ты. | The home that is always with you is you. |  | own | | calm worth affirm
    Медленно — это тоже скорость. | Slow is a speed, too. |  | own | | calm drive
    Занятой пчеле некогда грустить. | The busy bee has no time for sorrow. | William Blake | free? | Бракосочетание Рая и Ада | drive
    Что вредно улью, вредно и пчеле. | What does not benefit the hive does not benefit the bee. | Marcus Aurelius | free? | VI, 54 | wisdom stoic
    Чтобы сделать прерию, нужны клевер и пчела. Хватит и мечты, если пчёл мало. | To make a prairie it takes a clover and one bee. The revery alone will do, if bees are few. | Emily Dickinson | free? | 1755 | joy
    Слава — это пчела: у неё есть песня, жало и, ах, крыло. | Fame is a bee. It has a song, it has a sting, ah, too, it has a wing. | Emily Dickinson | free? | 1763 | success
    Удача садится на тех, кто не машет руками. | Luck lands on those who don’t wave their arms. |  | own | | joy success
    Мухе безопаснее всего сидеть на мухобойке. | A fly is safest on the fly swatter. | Georg Christoph Lichtenberg | free? | J | irony raw
    Не считай точки. Считай полёты. | Don’t count the dots. Count the flights. |  | own | | joy
    Счастливый случай — это внимательный случай. | A lucky chance is an attentive chance. |  | own | | success
    Чтобы быть собой, летать необязательно. | You don’t have to fly to be yourself. |  | own | | worth freedom
    Фрак носи каждый день. Повод найдётся. | Wear the tailcoat every day. An occasion will turn up. |  | own | | joy
    Походка выдаёт, идёт ли человек своим путём. | One’s walk betrays whether one is walking on one’s own path. | Friedrich Nietzsche | free? | Так говорил Заратустра | worth freedom wisdom nietzsche
    Холодно снаружи — не повод остывать внутри. | Cold outside is no reason to cool down inside. |  | own | | joy calm
    Лучшие души — самые разнообразные и гибкие. | The finest souls are those with the most variety and suppleness. | Michel de Montaigne | free? | III, 3 | worth
    Прекрасное всегда странно. | The beautiful is always strange. | Charles Baudelaire | free? | Всемирная выставка, 1855 | worth art
    Не бойся странных мнений: каждое нынешнее когда-то было странным. | Do not fear to be eccentric in opinion, for every opinion now accepted was once eccentric. | Bertrand Russell | held? | Десять заповедей, 1951 | worth courage
    Нет совершенной красоты без некоторой странности. | There is no excellent beauty that hath not some strangeness in the proportion. | Francis Bacon | free? | О красоте | worth art
    Боком — тоже вперёд, если знаешь куда. | Sideways is also forward, if you know where you’re going. |  | own | | drive
    Во-первых, всё выходит иначе. Во-вторых, чем ты думаешь. | First of all, things turn out differently. Secondly, than you think. | Wilhelm Busch | free? | | wisdom irony
    Панцирь нужен не всегда. Сними его хотя бы на ночь. | You don’t always need the shell. Take it off, at least for the night. |  | own | | calm night
    Кто сказал, что путь должен быть прямым? | Who said the way has to be straight? |  | own | | freedom raw
    Туман приходит на кошачьих лапках. | The fog comes on little cat feet. | Carl Sandburg | held? | Туман | night
    Животные — такие приятные друзья: не задают вопросов и не критикуют. | Animals are such agreeable friends: they ask no questions, they pass no criticisms. | George Eliot | free? | Сцены из жизни духовенства | friends
    Никакая доброта, даже самая малая, не пропадает зря. | No act of kindness, however small, is ever wasted. | Aesop | free? | Лев и мышь | friends joy faith
    Следы остаются не от веса, а от тепла. | Footprints are left not by weight, but by warmth. |  | own | | friends joy worth
    Сверху спокойствие, под водой работа. | Calm on the surface, hard work under the water. |  | own | | calm
    С гуся вода. С тебя — чужие мнения. | Water off a duck’s back. Other people’s opinions off yours. |  | own | | calm worth raw
    Как же ты поживаешь, если не торопиться с ответом? | So how are you, really, if you don’t hurry the answer? |  | own | | calm
    Не каждому утёнку нужно становиться лебедем. | Not every duckling has to become a swan. |  | own | | worth
    Остановка — это тоже движение, только внутрь. | Stopping is movement too, only inwards. |  | own | | calm
    Самый большой страх обычно плавает на мелководье. | The biggest fear usually swims in the shallows. |  | own | | courage
    Человек сильнее всего там, где перестаёт показывать зубы. | People are strongest where they stop showing their teeth. |  | own | | joy courage
    Не плыви на чужую панику. | Don’t swim towards someone else’s panic. |  | own | | calm
    Другие птицы полетят дальше! | Other birds will fly farther! | Friedrich Nietzsche | free? | Утренняя заря, 575 | drive nietzsche
    Теперь я лёгок, теперь я летаю. | Now I am light, now I fly. | Friedrich Nietzsche | free? | Так говорил Заратустра | joy affirm freedom nietzsche
    Я научился ходить; с тех пор я позволяю себе бегать. | I have learned to walk; since then I let myself run. | Friedrich Nietzsche | free? | Так говорил Заратустра | affirm nietzsche
    Зависнуть на месте — тоже высший пилотаж. | Hovering in place is also aerobatics. |  | own | | calm
    Потяни за одну вещь в природе — и увидишь, что она связана со всем миром. | When we try to pick out anything by itself, we find it hitched to everything else in the universe. | John Muir | free? | Моё первое лето в Сьерре | wisdom
    Люби то, что вплела в твою жизнь судьба. | Love only what fate has woven into your life. | Marcus Aurelius | free? | VII, 57 | stoic
    Всё держится на тонких нитях. И ведь держится. | Everything hangs by thin threads. And yet it holds. |  | own | | calm
    Центр — повсюду. | The centre is everywhere. | Friedrich Nietzsche | free? | Так говорил Заратустра | wisdom nietzsche
    Ключ, которым пользуются, всегда блестит. | The used key is always bright. | Benjamin Franklin | free? | Путь к богатству | drive success
    Свобода — это воля отвечать за самого себя. | Freedom is the will to be responsible for oneself. | Friedrich Nietzsche | free? | Сумерки идолов | freedom nietzsche
    Счастье — это свобода, а свобода — это мужество. | Happiness depends on being free, and freedom depends on being courageous. | Pericles | free? | по Фукидиду | joy courage freedom
    Легче попросить прощения, чем разрешения. | It’s easier to ask forgiveness than it is to get permission. | Grace Hopper | held? | | irony raw
    Знай, чем владеешь, и знай, почему. | Know what you own, and know why you own it. | Peter Lynch | held? | | success money
    Ты всё ещё ищешь ключ? Попробуй *толкнуть*. | Still looking for the key? Try *pushing*. |  | own | | drive irony
    Я не доверяю систематикам и обхожу их стороной. | I mistrust all systematisers and avoid them. | Friedrich Nietzsche | free? | Сумерки идолов | nietzsche
    Железо ржавеет без дела, а ум без дела чахнет. | Iron rusts from disuse, and the mind without use withers. | Leonardo da Vinci | free? | записные книжки | drive success wisdom
    Где нет борьбы, там нет и прогресса. | If there is no struggle, there is no progress. | Frederick Douglass | free? | речь, 1857 | drive success
    Система любит *детали*. Будь целым. | The system loves *parts*. Be whole. |  | own | | worth
    Без противоположностей нет движения. | Without Contraries is no progression. | William Blake | free? | Бракосочетание Рая и Ада | wisdom
    Не могу жить ни с тобой, ни без тебя. | I can live neither with you nor without you. | Martial | free? | XII, 46 | love heartbreak
    Каждого влечёт его страсть. | Each is drawn by his own desire. | Virgil | free? | Буколики, II | wisdom
    Нет ничего слишком чудесного, чтобы быть правдой. | Nothing is too wonderful to be true. | Michael Faraday | free? | дневник, 1849 | faith
    Идея, которая не опасна, недостойна называться идеей. | An idea that is not dangerous is unworthy of being called an idea at all. | Oscar Wilde | free? | Критик как художник | art
    Мысль приходит, когда хочет она, а не когда хочу я. | A thought comes when it wants, not when I want. | Friedrich Nietzsche | free? | По ту сторону добра и зла, 17 | nietzsche art
    Великие мысли идут от сердца. | Great thoughts come from the heart. | Luc de Vauvenargues | free? | 127 | wisdom art
    Вторжению армий можно сопротивляться. Вторжению идей — нельзя. | One can resist the invasion of armies. One cannot resist the invasion of ideas. | Victor Hugo | free? | История одного преступления | art
    Нет ничего опаснее идеи, если она у тебя одна. | Nothing is more dangerous than an idea when it is the only one you have. | Alain | free? | Суждения о религии | wisdom
    Не понимаю, почему люди боятся новых идей. Я боюсь старых. | I can’t understand why people are frightened of new ideas. I’m frightened of the old ones. | John Cage | held? | | irony
    Я протянул золотые цепи от звезды к звезде — и танцую. | I stretched golden chains from star to star, and I dance. | Arthur Rimbaud | free? | Озарения | joy affirm
    Не переплачивай за свисток. | Don’t give too much for the whistle. | Benjamin Franklin | free? | Свисток | irony
    Будильник внутри тебя звонит тише. Прислушайся. | The alarm clock inside you rings more quietly. Listen closely. |  | own | | calm night
    Имей собственный звук. Эхо и так хватает. | Have a sound of your own. There are echoes enough. |  | own | | worth
    Лучше быть дураком по своему разумению, чем мудрецом по чужому! | Better to be a fool on one’s own account than a sage by others’ approval! | Friedrich Nietzsche | free? | Так говорил Заратустра | worth nietzsche
    Кто живёт без безумства, не так мудр, как ему кажется. | Whoever lives without folly is not as wise as he thinks. | François de La Rochefoucauld | free? | 209 | wisdom irony
    Приключение — это неудобство, правильно понятое. | An adventure is only an inconvenience rightly considered. | G. K. Chesterton | free? | О погоне за собственной шляпой | irony
    Кто никогда не теряет рассудка, тому нечего терять. | Whoever does not lose their mind over certain things has none to lose. | Gotthold Ephraim Lessing | free? | Эмилия Галотти | wisdom irony
    Корабль в гавани в безопасности. Но не для этого строят корабли. | A ship in harbor is safe, but that is not what ships are built for. | John A. Shedd | free? | Соль с моего чердака | drive courage success
    На том стою и не могу иначе. | Here I stand, I can do no other. | Martin Luther | free? | по преданию, 1521 | affirm courage freedom
    Плыть необходимо. | To sail is necessary. | Pompey | free? | по Плутарху | drive
    Терпи, моё сердце: ты терпело и худшее. | Bear up, my heart: you have borne worse than this. | Homer | free? | Одиссея, XX | heartbreak courage
    Прекрасен, как встреча зонтика и швейной машинки на операционном столе. | Beautiful as the chance meeting of a sewing machine and an umbrella on a dissecting table. | Comte de Lautréamont | free? | Песни Мальдорора | irony
    Пессимизм — от настроения, оптимизм — от воли. | Pessimism comes from mood, optimism from will. | Alain | free? | Суждения о счастье | joy wisdom
    В сердце моём плачет, как над городом дождь. | It weeps in my heart as it rains on the town. | Paul Verlaine | free? | Романсы без слов | heartbreak
    Для чего мы живём, если не облегчать жизнь друг другу? | What do we live for, if it is not to make life less difficult to each other? | George Eliot | free? | Миддлмарч | friends
    Жизнь не коротка. Мы сами делаем её короткой. | Life is not short. We make it short ourselves. | Seneca | free? | О краткости жизни | wisdom stoic
    Вечность влюблена в творения времени. | Eternity is in love with the productions of time. | William Blake | free? | Бракосочетание Рая и Ада | wisdom
    Любишь жизнь? Не трать время: из него она и сделана. | Dost thou love life? Then do not squander time, for that’s the stuff life is made of. | Benjamin Franklin | free? | Альманах бедного Ричарда | drive
    Нельзя убить время, не ранив вечность. | As if you could kill time without injuring eternity. | Henry David Thoreau | free? | Уолден | wisdom
    Решать нам лишь одно: что делать со временем, которое нам дано. | All we have to decide is what to do with the time that is given us. | J. R. R. Tolkien | held? | Властелин колец | drive wisdom
    Лишь послезавтра принадлежит мне. | Only the day after tomorrow belongs to me. | Friedrich Nietzsche | free? | Антихрист, предисловие | drive nietzsche
    Важно не то, на что ты смотришь, а то, что видишь. | The question is not what you look at, but what you see. | Henry David Thoreau | free? | дневник, 1851 | wisdom
    Видеть то, что у тебя перед носом, — это постоянная борьба. | To see what is in front of one’s nose needs a constant struggle. | George Orwell | free? | 1946 | wisdom irony
    Отводить взгляд — пусть это будет моим единственным отрицанием! | Looking away shall be my only negation! | Friedrich Nietzsche | free? | Весёлая наука, 276 | nietzsche
    Искусство быть мудрым — это искусство знать, на что не смотреть. | The art of being wise is the art of knowing what to overlook. | William James | free? | Принципы психологии | wisdom
    У каждой вещи две ручки: за одну её можно нести, за другую — нет. | Everything has two handles: by one it can be carried, by the other it cannot. | Epictetus | free? | Энхиридион, 43 | wisdom stoic
    Я измерил свою жизнь кофейными ложками. | I have measured out my life with coffee spoons. | T. S. Eliot | held? | Пруфрок | wisdom
    От недостатка покоя наша цивилизация впадает в новое варварство. | From lack of repose our civilisation is running into a new barbarism. | Friedrich Nietzsche | free? | Человеческое, слишком человеческое, 285 | nietzsche
    Мир ломает каждого, и многие потом крепче на изломе. | The world breaks every one and afterward many are strong at the broken places. | Ernest Hemingway | held? | Прощай, оружие! | heartbreak
    Нет таких ворот, замка и засова, чтобы запереть свободу моего ума. | There is no gate, no lock, no bolt that you can set upon the freedom of my mind. | Virginia Woolf | free? | Своя комната | affirm freedom
    Крепко свяжи сердце — и дай уму полную свободу. | Bind the heart firmly, and you can give the mind many freedoms. | Friedrich Nietzsche | free? | По ту сторону добра и зла, 87 | freedom wisdom nietzsche
    Кто устережёт самих сторожей? | Who will guard the guards themselves? | Juvenal | free? | Сатиры, VI | wisdom irony
    Клетка отправилась искать птицу. | A cage went in search of a bird. | Franz Kafka | free? | Цюрауские афоризмы | freedom
    Всё можно отнять у человека, кроме последней свободы: выбрать своё отношение. | Everything can be taken from a person but the last of the freedoms: to choose one’s attitude. | Viktor Frankl | held? | Сказать жизни «Да!» | freedom wisdom
    Свобода — это не добрый хозяин. Это когда хозяина нет. | Freedom is not having a just master. It is having none. | Cicero | free? | О государстве | freedom
    Как далеко бросает луч маленькая свеча! | How far that little candle throws his beams! | William Shakespeare | free? | Венецианский купец | joy faith night
    Моя свеча горит с двух концов. Ночи ей не хватит, но какой чудесный свет! | My candle burns at both ends; it will not last the night; it gives a lovely light! | Edna St. Vincent Millay | free? | Первый инжир | night
    Есть два способа нести свет: быть свечой или зеркалом, которое её отражает. | There are two ways of spreading light: to be the candle or the mirror that reflects it. | Edith Wharton | free? | Весалий в Занте | faith
    Жизнь для меня не огарок свечи, а яркий факел. | Life is no “brief candle” for me. It is a sort of splendid torch. | George Bernard Shaw | free? | речь, 1907 | joy
    Ищу человека. | I am looking for a human being. | Diogenes | free? | по Диогену Лаэртскому | friends
    Не пронести факел истины сквозь толпу, не опалив кому-нибудь бороду. | You can hardly carry the torch of truth through a crowd without singeing somebody’s beard. | Georg Christoph Lichtenberg | free? | G | irony raw
    Свобода! Ярче всего ты горишь в темницах. | Brightest in dungeons, Liberty! thou art. | Lord Byron | free? | Сонет к Шильону | freedom
    Посылать свет в глубину сердца — вот призвание художника. | To send light into the depths of the heart: that is the artist’s calling. | Robert Schumann | free? | | art
    Где много света, там сильная тень. | Where there is much light, the shadow is deep. | Johann Wolfgang von Goethe | free? | Гёц фон Берлихинген | wisdom
    Мысли — это тени наших чувств. | Thoughts are the shadows of our feelings. | Friedrich Nietzsche | free? | Весёлая наука, 179 | wisdom nietzsche
    Даже волос отбрасывает тень. | Even a single hair casts its shadow. | Publilius Syrus | free? | | wisdom
    Жизнь — не ряд фонарей, а сияющий ореол. | Life is not a series of gig lamps; life is a luminous halo. | Virginia Woolf | free? | Современная литература | wisdom
    Как можно меньше сидеть! Не верь мысли, которая родилась не на ходу. | Sit as little as possible! Trust no thought that was not born in motion. | Friedrich Nietzsche | free? | Ecce homo | nietzsche
    Все беды человека оттого, что он не умеет спокойно сидеть в своей комнате. | All of humanity’s problems come from being unable to sit quietly in a room. | Blaise Pascal | free? | Мысли | calm wisdom raw
    У меня три стула: один для одиночества, два для дружбы, три для общества. | I had three chairs in my house; one for solitude, two for friendship, three for society. | Henry David Thoreau | free? | Уолден | friends
    Одного не хватает — и весь мир опустел. | One being is missing, and the whole world is empty. | Alphonse de Lamartine | free? | Уединение | heartbreak
    Люди хотят устроиться. Но надежда есть, лишь пока они не устроены. | People wish to be settled; only as far as they are unsettled is there any hope for them. | Ralph Waldo Emerson | free? | Круги | drive freedom
    Сиди тихо и слушай. Мир сам снимет перед тобой маску. | Be still and listen. The world will offer itself to you to be unmasked. | Franz Kafka | free? | Цюрауские афоризмы | calm wisdom
    Кто смотрит наружу, видит сны. Кто смотрит внутрь, просыпается. | Who looks outside, dreams. Who looks inside, awakes. | Carl Jung | held? | письмо, 1916 | wisdom
    Каждый принимает конец своего кругозора за конец света. | Everyone takes the limits of their own vision for the limits of the world. | Arthur Schopenhauer | free? | Парерга и паралипомена | wisdom
    Привычку не выбросишь в окно. Её сводят по лестнице, ступенька за ступенькой. | Habit is not to be flung out of the window, but coaxed downstairs a step at a time. | Mark Twain | free? | Простофиля Вильсон | drive
    Открой *окно*. Мысли тоже дышат. | Open the *window*. Thoughts breathe, too. |  | own | | calm
    Не зная, когда придёт рассвет, я открываю каждую дверь. | Not knowing when the Dawn will come, I open every Door. | Emily Dickinson | free? | 1619 | faith night
    Будь двери восприятия чисты, всё предстало бы как есть — бесконечным. | If the doors of perception were cleansed every thing would appear to man as it is, infinite. | William Blake | free? | Бракосочетание Рая и Ада | wisdom
    Снимите замки с дверей! Снимите сами двери с петель! | Unscrew the locks from the doors! Unscrew the doors themselves from their jambs! | Walt Whitman | free? | Песня о себе, 24 | freedom raw
    Делай что хочешь. | Do what you will. | François Rabelais | free? | устав Телемской обители | freedom
    Когда закрывается одна дверь, открывается другая. | Where one door closes, another opens. | Miguel de Cervantes | free? | Дон Кихот | joy faith
    Лучший выход — всегда насквозь. | The best way out is always through. | Robert Frost | held? | Слуга слуг | heartbreak calm drive
    Один за всех, и все за одного! | All for one, and one for all! | Alexandre Dumas | free? | Три мушкетёра | friends
    В мирное время воин нападает на самого себя. | In times of peace the warlike man attacks himself. | Friedrich Nietzsche | free? | По ту сторону добра и зла, 76 | nietzsche
    Лучший способ отомстить — не стать таким же. | The best revenge is not to become like them. | Marcus Aurelius | free? | VI, 6 | stoic
    Мужество — лучший убийца: оно убивает даже страх высоты. | Courage is the best slayer: it slays even dizziness at the abyss. | Friedrich Nietzsche | free? | Так говорил Заратустра | courage nietzsche
    Никогда не сдавайтесь. Никогда, никогда, никогда. | Never give in. Never, never, never, never. | Winston Churchill | held? | речь в Харроу, 1941 | courage
    Не труслива моя душа. | No coward soul is mine. | Emily Brontë | free? | стихи | affirm courage
    Моя храбрость растёт при каждой попытке меня запугать. | My courage always rises with every attempt to intimidate me. | Jane Austen | free? | Гордость и предубеждение | affirm courage
    Несчастна та страна, которой нужны герои. | Unhappy the land that needs heroes. | Bertolt Brecht | held? | Жизнь Галилея | irony
    Никогда не надевай лучшие брюки, когда идёшь сражаться за свободу и правду. | Never wear your best trousers when you go out to fight for freedom and truth. | Henrik Ibsen | free? | Враг народа | freedom raw
    Будь хотя бы моим врагом! | At least be my enemy! | Friedrich Nietzsche | free? | Так говорил Заратустра | nietzsche
    Гармония натянута в обе стороны, как у лука и лиры. | Harmony is stretched both ways, as in the bow and the lyre. | Heraclitus | free? | B51 | calm wisdom
    Эрос снова терзает меня, сладко-горький неодолимый зверь. | Eros shakes me once again, that sweet-bitter, irresistible creature. | Sappho | free? | 130 | love heartbreak
    Чистота сердца — это желать одного. | Purity of heart is to will one thing. | Søren Kierkegaard | free? | Назидательные речи | faith
    Сначала назад, потом вперёд. Так работает любая тетива. | First back, then forward. That’s how every bowstring works. |  | own | | drive
    Книга должна быть топором для замёрзшего моря внутри нас. | A book must be the axe for the frozen sea within us. | Franz Kafka | free? | письмо, 1904 | art
    Из такого кривого дерева, как человек, ничего прямого не вытешешь. | Out of such crooked timber as man is made of, nothing quite straight can be built. | Immanuel Kant | free? | Идея всеобщей истории | wisdom irony
    Ломай не мебель, а привычки. | Break habits, not furniture. |  | own | | raw
    Точи до, а не вместо. | Sharpen before, not instead. |  | own | | drive
    Станьте тверды! | Become hard! | Friedrich Nietzsche | free? | Так говорил Заратустра | nietzsche raw
    Сломайте, сломайте мне старые скрижали! | Break, break the old tablets for me! | Friedrich Nietzsche | free? | Так говорил Заратустра | nietzsche raw
    Нет добра, пока его не сделаешь. | There is no good unless you do it. | Erich Kästner | held? | Мораль | drive
    Люди стали орудиями своих орудий. | Men have become the tools of their tools. | Henry David Thoreau | free? | Уолден | wisdom
    Упрощай, упрощай. | Simplify, simplify. | Henry David Thoreau | free? | Уолден | calm wisdom
    Краткость — душа остроумия. | Brevity is the soul of wit. | William Shakespeare | free? | Гамлет | art
    Драма — это жизнь, из которой вырезали скучные места. | What is drama but life with the dull bits cut out. | Alfred Hitchcock | held? | | art irony
    Отрежь *лишнее*. Себя оставь. | Cut off the *excess*. Keep yourself. |  | own | | worth
    Кто начал, тот сделал половину. Решись быть мудрым, начни! | To have begun is to be half done. Dare to be wise, begin! | Horace | free? | Послания, I, 2 | drive
    Искусство, как и мораль, в том, чтобы где-то провести черту. | Art, like morality, consists of drawing the line somewhere. | G. K. Chesterton | free? | 1928 | art
    Нужно всего лишь написать одну правдивую фразу. | All you have to do is write one true sentence. | Ernest Hemingway | held? | Праздник, который всегда с тобой | success art
    Если книги, которую ты хочешь прочесть, ещё нет, напиши её сам. | If there’s a book that you want to read, but it hasn’t been written yet, then you must write it. | Toni Morrison | held? | речь, 1981 | drive success art
    Придать стиль своему характеру — великое и редкое искусство! | To give style to one’s character: a great and rare art! | Friedrich Nietzsche | free? | Весёлая наука, 290 | worth nietzsche art
    Душа окрашивается цветом твоих мыслей. | The soul is dyed by the colour of your thoughts. | Marcus Aurelius | free? | V, 16 | calm wisdom stoic
    Чем была бы жизнь, не будь у нас смелости что-то попробовать? | What would life be if we had no courage to attempt anything? | Vincent van Gogh | free? | письмо, 1881 | art
    Всё, что стоит делать, стоит делать и плохо. | If a thing is worth doing, it is worth doing badly. | G. K. Chesterton | free? | Что не так с миром | drive success irony
    Жизнь подражает искусству куда больше, чем искусство — жизни. | Life imitates art far more than art imitates life. | Oscar Wilde | free? | Упадок лжи | art
    Искусство — это ложь, которая помогает понять правду. | Art is a lie that makes us realize truth. | Pablo Picasso | held? | 1923 | art
    Каждый человек — художник. | Everyone is an artist. | Joseph Beuys | held? | | art
    Цвет и я — одно. Я художник. | Colour and I are one. I am a painter. | Paul Klee | free? | дневник, 1914 | art
    Остановись, мгновенье! Ты прекрасно. | Stay a while, moment! You are so beautiful. | Johann Wolfgang von Goethe | free? | Фауст | art
    В будущем каждый будет знаменит пятнадцать минут. | In the future everybody will be world famous for fifteen minutes. | Andy Warhol | held? | каталог, 1968 | art irony
    Фильм — это правда двадцать четыре раза в секунду. | Cinema is truth twenty-four times a second. | Jean-Luc Godard | held? | Маленький солдат | art
    Может быть, однажды и об этом будет приятно вспомнить. | Perhaps one day it will be a pleasure to remember even this. | Virgil | free? | Энеида, I | joy calm wisdom
    Смотри на всё так, будто видишь впервые или в последний раз. | Look at everything always as though you were seeing it either for the first or last time. | Betty Smith | held? | Дерево растёт в Бруклине | joy wisdom
    Не снимай закат. *Побудь* в нём. | Don’t photograph the sunset. *Stay* in it. |  | own | | joy
    Вечность состоит из множества «сейчас». | Forever is composed of Nows. | Emily Dickinson | free? | 624 | joy wisdom
    Пока мы откладываем, жизнь проходит. | While we are postponing, life speeds by. | Seneca | free? | письмо 1 | drive stoic
    Распоряжаться своим временем — высший дивиденд, который платят деньги. | Controlling your time is the highest dividend money pays. | Morgan Housel | held? | Психология денег | money
    Разница между мной и сумасшедшим одна: я не сумасшедший. | There is only one difference between a madman and me: I am not mad. | Salvador Dalí | held? | 1934 | irony raw
    Слово наполовину принадлежит тому, кто говорит, и наполовину тому, кто слушает. | A word belongs half to the one who speaks and half to the one who listens. | Michel de Montaigne | free? | III, 13 | friends wisdom art
    Роскошь есть только одна: роскошь человеческого общения. | There is only one true luxury: that of human relations. | Antoine de Saint-Exupéry | held? | Планета людей | friends money
    Технология, если она достаточно развита, неотличима от магии. | Any sufficiently advanced technology is indistinguishable from magic. | Arthur C. Clarke | held? | третий закон | irony
    Пропущенный вызов иногда и есть ответ. | Sometimes a missed call is the answer. |  | own | | heartbreak
    Если я видел дальше, то потому, что стоял на плечах гигантов. | If I have seen further it is by standing on the shoulders of giants. | Isaac Newton | free? | письмо Гуку, 1675 | success
    И мы вышли снова увидеть звёзды. | And thence we came forth to see again the stars. | Dante Alighieri | free? | Ад, XXXIV | faith night
    Пространством вселенная охватывает меня, а мыслью я охватываю её. | By space the universe encompasses me; by thought I encompass it. | Blaise Pascal | free? | Мысли | wisdom
    Звёздное небо надо мной и моральный закон во мне. | The starry heavens above me and the moral law within me. | Immanuel Kant | free? | Критика практического разума | faith wisdom night
    У меня нет особых талантов. Я просто страстно любопытен. | I have no special talents. I am only passionately curious. | Albert Einstein | free? | письмо, 1952 | joy affirm
    Если долго смотришь в бездну, бездна смотрит и в тебя. | If you gaze long into an abyss, the abyss also gazes into you. | Friedrich Nietzsche | free? | По ту сторону добра и зла, 146 | wisdom nietzsche
    Устав искать, я научился находить. | Since I grew tired of the search, I have learned to find. | Friedrich Nietzsche | free? | Весёлая наука, пролог, 2 | wisdom nietzsche
    Только потерявшись, мы начинаем находить себя. | Not till we are lost do we begin to find ourselves. | Henry David Thoreau | free? | Уолден | wisdom
    Не все, кто блуждает, заблудились. | Not all those who wander are lost. | J. R. R. Tolkien | held? | Властелин колец | wisdom
    Её нет ни на одной карте: настоящие места туда не наносят. | It is not down in any map; true places never are. | Herman Melville | free? | Моби Дик | wisdom
    Я искал самого себя. | I searched for myself. | Heraclitus | free? | B101 | worth wisdom
    Жизнь каждого человека — это путь к самому себе. | Each person’s life is a path toward himself. | Hermann Hesse | held? | Демиан | worth wisdom
    Кто не имеет двух третей дня для себя, тот раб. | Whoever does not have two thirds of the day for himself is a slave. | Friedrich Nietzsche | free? | Человеческое, слишком человеческое, 283 | freedom nietzsche
    Что такое время? Пока не спросят — знаю. Начну объяснять — не знаю. | What is time? If no one asks me, I know. If I want to explain it, I do not. | Augustine of Hippo | free? | Исповедь, XI | wisdom
    Остановленные часы дважды в день показывают верное время. | A stopped clock shows the right time twice a day. | Marie von Ebner-Eschenbach | free? | | irony
    Время — иллюзия. Время обеда — вдвойне. | Time is an illusion. Lunchtime doubly so. | Douglas Adams | held? | Автостопом по галактике | irony
    Я хозяин своей судьбы, я капитан своей души. | I am the master of my fate: I am the captain of my soul. | William Ernest Henley | free? | Invictus | worth affirm drive success
    Я не боюсь бурь: я учусь управлять своим кораблём. | I’m not afraid of storms, for I’m learning how to sail my ship. | Louisa May Alcott | free? | Маленькие женщины | affirm courage
    Держись своего курса. | Stay the course. | John C. Bogle | held? | | drive money
    Воля освобождает. | Willing liberates. | Friedrich Nietzsche | free? | Так говорил Заратустра | freedom nietzsche
    Энергия — это вечный восторг. | Energy is Eternal Delight. | William Blake | free? | Бракосочетание Рая и Ада | joy drive
    Что такое счастье? Чувство, что сила растёт, что преграда преодолена. | What is happiness? The feeling that power grows, that a resistance is overcome. | Friedrich Nietzsche | free? | Антихрист, 2 | joy success nietzsche
    Деньги — это то, на что мы меняем свою жизненную энергию. | Money is something we choose to trade our life energy for. | Vicki Robin | held? | Кошелёк или жизнь | money
    Ты не разрядился. Ты в режиме сна. | You’re not out of battery. You’re in sleep mode. |  | own | | calm night
    Отключиться от сети — не значит погаснуть. | Going offline doesn’t mean going dark. |  | own | | calm night
    Выдерни вилку. Мир продолжит работать без тебя до утра. | Pull the plug. The world will run without you until morning. |  | own | | calm night
    Почти всё снова работает, если на минуту это выключить. Ты тоже. | Almost everything works again if you switch it off for a minute. So do you. |  | own | | calm affirm night
    Подключайся к тому, что даёт свет. | Plug into whatever gives light. |  | own | | joy calm
    Будь собой: человека и так легко подделать. | Be yourself: it’s easy enough to fake a human as it is. |  | own | | worth courage
    Человек — единственное животное, которое краснеет. Или должно. | Man is the Only Animal that Blushes. Or needs to. | Mark Twain | free? | По экватору | irony raw
    Компьютеры бесполезны: они умеют только отвечать. | Computers are useless: they can only give you answers. | Pablo Picasso | held? | 1964 | art irony
    Лучший способ предсказать будущее — изобрести его. | The best way to predict the future is to invent it. | Alan Kay | held? | 1971 | success art
    Мозг: аппарат, которым мы думаем, что мы думаем. | Brain: an apparatus with which we think that we think. | Ambrose Bierce | free? | Словарь Сатаны | irony raw
    Нам нужна не столько умность, сколько доброта. | More than cleverness, we need kindness and gentleness. | Charlie Chaplin | held? | Великий диктатор | friends joy
    Брак — это долгий разговор. | Marriage is a long conversation. | Friedrich Nietzsche | free? | Человеческое, слишком человеческое, 406 | love nietzsche
    Женись — пожалеешь. Не женись — тоже пожалеешь. | Marry, and you will regret it. Don’t marry, and you will also regret it. | Søren Kierkegaard | free? | Или — или | irony
    До свадьбы смотри в оба, после — вполглаза. | Keep your eyes wide open before marriage, half shut afterwards. | Benjamin Franklin | free? | Альманах бедного Ричарда | irony raw
    Лучше любить и потерять, чем не любить совсем. | ’Tis better to have loved and lost than never to have loved at all. | Alfred Tennyson | free? | In Memoriam | love heartbreak
    Я часть всего, что встречал на пути. | I am a part of all that I have met. | Alfred Tennyson | free? | Улисс | friends affirm wisdom
    Дели трудность на столько частей, сколько нужно, чтобы её решить. | Divide each difficulty into as many parts as is needed to resolve it. | René Descartes | free? | Рассуждение о методе | drive success
    У любой сложной проблемы есть простое, ясное и неверное решение. | There is always a well-known solution to every human problem: neat, plausible, and wrong. | H. L. Mencken | held? | | irony
    Важно не то, что сделали из нас, а что мы сами сделали из того, что сделали из нас. | What matters is not what has been made of us, but what we ourselves make of what has been made of us. | Jean-Paul Sartre | held? | Святой Жене | worth wisdom
    Путь вверх и путь вниз — один и тот же. | The way up and the way down are one and the same. | Heraclitus | free? | B60 | wisdom
    Упасть — это половина трюка. | Falling is half of the trick. |  | own | | joy affirm drive
    Вернуться — не значит отступить. | Coming back doesn’t mean backing down. |  | own | | heartbreak
    Всё идёт, всё возвращается. | Everything goes, everything comes back. | Friedrich Nietzsche | free? | Так говорил Заратустра | wisdom nietzsche
    Как отличить танцующего от танца? | How can we know the dancer from the dance? | W. B. Yeats | free? | Среди школьников | wisdom art
    Если бы глупец упорствовал в своей глупости, он стал бы мудрецом. | If the fool would persist in his folly he would become wise. | William Blake | free? | Бракосочетание Рая и Ада | wisdom
    Не падает, пока *кружится*. Узнаёшь себя? | It doesn’t fall as long as it *spins*. Sound familiar? |  | own | | joy
    Реальность — это то, что не исчезает, когда перестаёшь в неё верить. | Reality is that which, when you stop believing in it, doesn’t go away. | Philip K. Dick | held? | речь, 1978 | wisdom
    Вес всех вещей нужно определить заново. | The weight of all things must be determined anew. | Friedrich Nietzsche | free? | Весёлая наука, 269 | wisdom nietzsche
    Человек — мера всех вещей. | Man is the measure of all things. | Protagoras | free? | B1 | wisdom
    Вместо любви, вместо денег, вместо славы дайте мне правду. | Rather than love, than money, than fame, give me truth. | Henry David Thoreau | free? | Уолден | wisdom
    Рынок сначала голосует, а потом взвешивает. | In the short run, the market is a voting machine but in the long run it is a weighing machine. | Benjamin Graham | held? | по Уоррену Баффету | money
    Несправедливость где-либо угрожает справедливости везде. | Injustice anywhere is a threat to justice everywhere. | Martin Luther King Jr. | held? | письмо из Бирмингема | friends
    В борьбе между собой и миром будь на стороне мира. | In the struggle between yourself and the world, side with the world. | Franz Kafka | free? | Цюрауские афоризмы | wisdom
    Ум — не сосуд, который наполняют, а дрова, которые зажигают. | The mind is not a vessel to be filled, but wood to be kindled. | Plutarch | free? | О слушании | wisdom
    Лучше быть пеплом, чем пылью! | I would rather be ashes than dust! | Jack London | free? | | affirm drive success
    Бояться темноты — значит забыть, что у тебя есть спичка. | To fear the dark is to forget that you have a match. |  | own | | courage night
    Одной *искры* достаточно. Остальное сделает ветер. | One *spark* is enough. The wind will do the rest. |  | own | | joy drive
    Не всё то золото, что блестит. | All that glisters is not gold. | William Shakespeare | free? | Венецианский купец | money
    Нажитые деньги или служат, или господствуют. | Money amassed either serves us or rules us. | Horace | free? | Послания, I, 10 | money
    Ослы предпочли бы золоту солому. | Donkeys would choose straw over gold. | Heraclitus | free? | B9 | money wisdom
    Золотое правило: золотых правил нет. | The golden rule is that there are no golden rules. | George Bernard Shaw | free? | Максимы для революционеров | irony raw
    Владеть собой — величайшая власть. | To rule yourself is the greatest power. | Seneca | free? | письмо 113 | worth courage stoic
    Неспокойна голова, на которой корона. | Uneasy lies the head that wears a crown. | William Shakespeare | free? | Генрих IV | success
    А король-то голый! | But the Emperor has nothing on at all! | Hans Christian Andersen | free? | Новый наряд короля | irony raw
    Владею, но мной не владеют. | I possess, but I am not possessed. | Aristippus | free? | по Диогену Лаэртскому | worth affirm
    Над собой, над своим телом и умом человек — сам себе король. | Over himself, over his own body and mind, the individual is sovereign. | John Stuart Mill | free? | О свободе | worth courage
    Не хотел бы быть рабом — потому не хочу быть и господином. | As I would not be a slave, so I would not be a master. | Abraham Lincoln | free? | 1858 | freedom
    Ясность украшает глубокие мысли. | Clarity adorns deep thoughts. | Luc de Vauvenargues | free? | 4 | wisdom
    Изумруд не станет хуже, если его не похвалить. | An emerald does not become worse if it is not praised. | Marcus Aurelius | free? | IV, 20 | worth stoic
    Кто знает, что он глубок, стремится к *ясности*. | Whoever knows they are deep strives for *clarity*. | Friedrich Nietzsche | free? | Весёлая наука, 173 | wisdom nietzsche
    Под давлением становятся собой. Или углём. Выбирать тебе. | Under pressure you become yourself. Or coal. Your choice. |  | own | | worth
    Богатство как морская вода: чем больше пьёшь, тем сильнее жажда. | Wealth is like sea-water: the more we drink, the thirstier we become. | Arthur Schopenhauer | free? | Афоризмы житейской мудрости | money
    Нет богатства, кроме жизни. | There is no wealth but life. | John Ruskin | free? | Последнему, что и первому | money
    Любовь, которую можно сосчитать, нищая. | There’s beggary in the love that can be reckon’d. | William Shakespeare | free? | Антоний и Клеопатра | love
    Лишнее — вещь крайне необходимая. | The superfluous, a very necessary thing. | Voltaire | free? | Светский человек | money irony
    Деньги часто обходятся слишком дорого. | Money often costs too much. | Ralph Waldo Emerson | free? | Богатство | money
    Если деньги не приносят счастья, верните их! | If money does not make you happy, give it back! | Jules Renard | free? | дневник | money irony
    Большой доход — лучший рецепт счастья, о каком я слышала. | A large income is the best recipe for happiness I ever heard of. | Jane Austen | free? | Мэнсфилд-парк | money irony
    Получая и тратя, мы губим свои силы. | Getting and spending, we lay waste our powers. | William Wordsworth | free? | Нам слишком много мира | money
    Накопления — это разрыв между твоим эго и твоим доходом. | Savings is the gap between your ego and your income. | Morgan Housel | held? | Психология денег | money
    Правило первое: никогда не теряй деньги. Правило второе: не забывай первое. | Rule No. 1: Never lose money. Rule No. 2: Never forget Rule No. 1. | Warren Buffett | held? | | money irony
    Все животные равны, но некоторые равнее. | All animals are equal, but some animals are more equal than others. | George Orwell | free? | Скотный двор | irony
    У кого есть терпение, у того будет всё, что он хочет. | He that can have patience, can have what he will. | Benjamin Franklin | free? | Альманах бедного Ричарда | success
    Где сокровище ваше, там будет и сердце ваше. | Where your treasure is, there will your heart be also. | Gospel of Matthew | free? | 6:21 | faith
    Собственность — это кража. | Property is theft. | Pierre-Joseph Proudhon | free? | Что такое собственность? | raw
    Что такое ограбление банка по сравнению с основанием банка? | What is robbing a bank compared with founding a bank? | Bertolt Brecht | held? | Трёхгрошовая опера | money irony raw
    — Как вы разорились? — Двумя способами. Сначала постепенно, потом внезапно. | “How did you go bankrupt?” “Two ways. Gradually and then suddenly.” | Ernest Hemingway | held? | И восходит солнце | irony
    Будь боязлив, когда другие жадны, и жаден, когда другие боятся. | Be fearful when others are greedy and greedy only when others are fearful. | Warren Buffett | held? | письмо акционерам, 1986 | success money
    Октябрь опасен для игры на бирже. Как и остальные одиннадцать месяцев. | October is a dangerous month to speculate in stocks. So are the other eleven. | Mark Twain | free? | Простофиля Вильсон | irony
    Прогнозы в экономике нужны, чтобы астрология выглядела прилично. | The only function of economic forecasting is to make astrology look respectable. | Ezra Solomon | held? | | money irony
    Большие деньги не в покупке и не в продаже, а в ожидании. | The big money is not in the buying and the selling, but in the waiting. | Charlie Munger | held? | | money
    Никогда не работайте. | Never work. | Guy Debord | held? | надпись на стене, 1953 | raw
    Я люблю работу: я могу сидеть и смотреть на неё часами. | I like work: it fascinates me. I can sit and look at it for hours. | Jerome K. Jerome | free? | Трое в лодке, не считая собаки | irony
    Небо, а не душу меняют те, кто бежит за море. | They change their sky, not their soul, who rush across the sea. | Horace | free? | Послания, I, 11 | calm wisdom
    Стремлюсь ли я к счастью? Я стремлюсь к своему делу! | Do I strive for happiness? I strive for my work! | Friedrich Nietzsche | free? | Так говорил Заратустра | drive nietzsche
    Кто побеждает без риска, торжествует без славы. | To conquer without risk is to triumph without glory. | Pierre Corneille | free? | Сид | courage success
    Они могут, потому что верят, что могут. | They can because they think they can. | Virgil | free? | Энеида, V | drive success
    Пришёл, увидел, победил. | I came, I saw, I conquered. | Julius Caesar | free? | по Светонию | courage success
    Успех слаще всего тому, кто его не знал. | Success is counted sweetest by those who ne’er succeed. | Emily Dickinson | free? | 67 | success
    Награда за хорошо сделанное дело — само сделанное дело. | The reward of a thing well done, is to have done it. | Ralph Waldo Emerson | free? | Реформаторы Новой Англии | success
    Каждый — сын своих дел. | Each of us is the child of our own works. | Miguel de Cervantes | free? | Дон Кихот | worth success
    Я воздвиг памятник прочнее меди. | I have built a monument more lasting than bronze. | Horace | free? | Оды, III, 30 | success art
    Медаль за то, что сегодня ты просто выдержал этот день. | A medal for simply getting through this day. |  | own | | calm affirm
    Жребий брошен. | The die is cast. | Julius Caesar | free? | по Светонию | drive success
    Бросок костей никогда не отменит случая. | A throw of the dice will never abolish chance. | Stéphane Mallarmé | free? | поэма, 1897 | wisdom art
    Вечность — дитя, которое играет в кости. | Eternity is a child at play, rolling dice. | Heraclitus | free? | B52 | wisdom
    Отныне я не ищу удачу: я сам удача. | Henceforth I ask not good-fortune, I myself am good-fortune. | Walt Whitman | free? | Песня большой дороги | joy worth affirm
    Игра — это эксперимент со случаем. | To play is to experiment with chance. | Novalis | free? | фрагменты | wisdom
    Рискуй! Рискни чем угодно! Не думай больше о чужом мнении. | Risk! Risk anything! Care no more for the opinions of others. | Katherine Mansfield | free? | дневник, 1922 | drive courage
    Настоящий подарок один: часть тебя самого. | The only gift is a portion of thyself. | Ralph Waldo Emerson | free? | Подарки | friends faith
    Настоящая щедрость к будущему — всё отдать настоящему. | Real generosity toward the future lies in giving all to the present. | Albert Camus | held? | Бунтующий человек | joy
    Кто сделал добро, пусть молчит. Кто получил, пусть расскажет. | Let the one who gave be silent. Let the one who received tell it. | Seneca | free? | О благодеяниях | friends stoic
    Не поступай с другими так, как хочешь, чтобы поступали с тобой: вкусы могут не совпасть. | Do not do unto others as you would that they should do unto you. Their tastes may not be the same. | George Bernard Shaw | free? | Максимы для революционеров | irony raw
    Сильнее всех на свете тот, кто стоит один. | The strongest man in the world is he who stands most alone. | Henrik Ibsen | free? | Враг народа | courage
    Иди прямо, но помни, что доска больше одного хода. | Go straight, but remember that the board is bigger than one move. |  | own | | drive
    Независимость — дело немногих. | Independence is for the very few. | Friedrich Nietzsche | free? | По ту сторону добра и зла, 29 | worth freedom nietzsche
    Защищай не стены, а то, что внутри. | Defend not the walls, but what is inside. |  | own | | worth
    Не все художники — шахматисты, но все шахматисты — художники. | While all artists are not chess players, all chess players are artists. | Marcel Duchamp | held? | речь, 1952 | art
    Решения нет, потому что нет и проблемы. | There is no solution because there is no problem. | Marcel Duchamp | held? | | wisdom
    Ходи так, чтобы тебя не могли предсказать. | Move so that they can’t predict you. |  | own | | success
    Иногда единственный верный ход — вбок. | Sometimes the only right move is sideways. |  | own | | wisdom
    «Ты должен» зовут дракона. Но дух льва говорит: «Я хочу». | “Thou shalt” is the name of the dragon. But the spirit of the lion says “I will”. | Friedrich Nietzsche | free? | Так говорил Заратустра | courage nietzsche
    Наши поступки определяют нас так же, как мы определяем их. | Our deeds determine us, as much as we determine our deeds. | George Eliot | free? | Адам Бид | wisdom
    Маленький шаг не бывает маленьким, если он твой. | A small step is never small if it is yours. |  | own | | affirm drive
    Каждая пешка на полпути к чему-то. | Every pawn is halfway to something. |  | own | | affirm drive
    Судьба тасует карты, а мы играем. | Fate shuffles the cards and we play. | Arthur Schopenhauer | free? | Афоризмы житейской мудрости | wisdom
    Покажи свои карты хотя бы себе. | Show your cards, at least to yourself. |  | own | | worth
    Кто всегда щадит себя, тот в конце концов заболеет от своей бережности. | Whoever always spares himself ends up sickened by so much sparing. | Friedrich Nietzsche | free? | Так говорил Заратустра | drive nietzsche raw
    Кто не ставит на кон жизнь, тот её не выиграет. | If you do not stake your life, you will never win it. | Friedrich Schiller | free? | Лагерь Валленштейна | drive success
    Хочу, чтобы женщины имели власть не над мужчинами, а над собой. | I do not wish women to have power over men, but over themselves. | Mary Wollstonecraft | free? | В защиту прав женщин | worth
    Женщина рождается свободной. | Woman is born free. | Olympe de Gouges | free? | Декларация, 1791 | worth freedom
    Плохая это память, если она работает только назад. | It’s a poor sort of memory that only works backwards. | Lewis Carroll | free? | Алиса в Зазеркалье | wisdom
    Женщиной не рождаются, ею становятся. | One is not born, but rather becomes, a woman. | Simone de Beauvoir | held? | Второй пол | worth
    Люди — это не карты. Не складывай их по мастям. | People aren’t cards. Don’t sort them by suit. |  | own | | irony
    Случай помогает только подготовленному уму. | Chance favours only the prepared mind. | Louis Pasteur | free? | лекция, 1854 | success
    Удача ничего не отнимает, кроме того, что сама дала. | Fortune takes nothing away but what she has given. | Seneca | free? | О постоянстве мудреца | stoic
    У каждой тёмной масти есть сердце, просто перевёрнутое. | Every dark suit has a heart, it’s just upside down. |  | own | | joy worth
    Клевер не знает, что приносит удачу. Он просто растёт. | The clover doesn’t know it brings luck. It simply grows. |  | own | | joy worth affirm
    Своя лужайка лучше чужого стадиона. | Your own small lawn beats someone else’s stadium. |  | own | | worth affirm
    Что самое человечное? Избавить кого-нибудь от стыда. | What is most human? To spare someone shame. | Friedrich Nietzsche | free? | Весёлая наука, 274 | friends nietzsche
    Сорадование, а не сострадание делает другом. | Shared joy, not shared suffering, makes a friend. | Friedrich Nietzsche | free? | Человеческое, слишком человеческое, 499 | friends joy nietzsche
    Формула моего счастья: одно «да», одно «нет», прямая линия, цель. | The formula of my happiness: a Yes, a No, a straight line, a goal. | Friedrich Nietzsche | free? | Сумерки идолов | nietzsche
    Талант попадает в цель, в которую не попадают другие. Гений — в ту, которую не видят. | Talent hits a target no one else can hit. Genius hits a target no one else can see. | Arthur Schopenhauer | free? | Мир как воля и представление | success art
    Я живу кругами, которые растут и растут над вещами. | I live my life in widening circles that reach out over the things. | Rainer Maria Rilke | free? | Часослов | affirm faith
    Вокруг каждого круга можно провести ещё один. | Around every circle another can be drawn. | Ralph Waldo Emerson | free? | Круги | wisdom
    Кто приближается к своей цели, тот танцует. | Whoever nears his goal dances. | Friedrich Nietzsche | free? | Так говорил Заратустра | joy drive success nietzsche
    Целься не в десятку, а в радость. | Don’t aim for the bullseye, aim for joy. |  | own | | joy worth
    Обеда мы ждём не от доброты булочника, а от его заботы о собственной выгоде. | It is not from the benevolence of the baker that we expect our dinner, but from his regard to his own interest. | Adam Smith | free? | Богатство народов | money irony
    Мы редко думаем о том, что имеем, и всегда — о том, чего нет. | We seldom think of what we have, but always of what we lack. | Arthur Schopenhauer | free? | Афоризмы житейской мудрости | wisdom
    Бери столько, сколько унесёшь с улыбкой. | Take as much as you can carry with a smile. |  | own | | joy calm worth
    Покажи мне, чем ты поделился, и я скажу, сколько у тебя есть. | Show me what you shared, and I will tell you how much you have. |  | own | | friends
    Спит песня во всех вещах. | There sleeps a song in all things. | Joseph von Eichendorff | free? | Волшебная лоза | art
    Как мало нужно для счастья! Звук волынки. | How little is needed for happiness! The sound of a bagpipe. | Friedrich Nietzsche | free? | Сумерки идолов | joy nietzsche
    Из больших своих скорбей я делаю маленькие песни. | Out of my great sorrows I make the little songs. | Heinrich Heine | free? | Книга песен | heartbreak art
    Пой! Не говори больше! | Sing! Speak no more! | Friedrich Nietzsche | free? | Так говорил Заратустра | joy nietzsche art
    Музыка выражает то, чего нельзя сказать и о чём нельзя молчать. | Music expresses that which cannot be said and on which it is impossible to be silent. | Victor Hugo | free? | Уильям Шекспир | art
    Любить нужно *учиться*. | One has to *learn* to love. | Friedrich Nietzsche | free? | Весёлая наука, 334 | love nietzsche
    Если музыка — пища любви, играй! | If music be the food of love, play on! | William Shakespeare | free? | Двенадцатая ночь | love art
    Музыка прежде всего. | Music before all else. | Paul Verlaine | free? | Искусство поэзии | art
    Скрытая гармония сильнее явной. | The hidden harmony is stronger than the visible one. | Heraclitus | free? | B54 | wisdom art
    В музыке страсти наслаждаются сами собой. | In music the passions enjoy themselves. | Friedrich Nietzsche | free? | По ту сторону добра и зла, 106 | nietzsche art
    Познай, какой ритм владеет людьми. | Learn what rhythm holds mankind. | Archilochus | free? | 128 | art
    Ты сам гремишь так громко, что я не слышу, что ты говоришь. | What you are thunders so that I cannot hear what you say. | Ralph Waldo Emerson | free? | Общественные цели | worth
    Смелость, ещё раз смелость, всегда смелость! | Daring, more daring, always daring! | Georges Danton | free? | речь, 1792 | drive courage
    Твой пульс — самый старый *ритм*, который ты знаешь. | Your pulse is the oldest *rhythm* you know. |  | own | | calm worth
    Говорить нужно только там, где нельзя молчать. | One should speak only where one may not stay silent. | Friedrich Nietzsche | free? | Странник и его тень | nietzsche art
    Мне нечего сказать, и я это говорю. | I have nothing to say and I am saying it. | John Cage | held? | Лекция о ничто | art
    Твоё молчание тебя не защитит. | Your silence will not protect you. | Audre Lorde | held? | 1977 | courage
    Секрет скуки в том, чтобы сказать всё. | The secret of being a bore is to tell everything. | Voltaire | free? | Рассуждение о человеке | irony raw
    После тишины ближе всего к невыразимому — музыка. | After silence, that which comes nearest to expressing the inexpressible is music. | Aldous Huxley | held? | Музыка в ночи | art
    Слышные напевы сладки, неслышные — слаще. | Heard melodies are sweet, but those unheard are sweeter. | John Keats | free? | Ода греческой вазе | art
    Решение принято — закрой уши даже для лучшего возражения. | Once the decision is made, close your ears even to the best counter-argument. | Friedrich Nietzsche | free? | По ту сторону добра и зла, 107 | drive success nietzsche
    Сделай мир тише. Самое важное говорит шёпотом. | Turn the world down. What matters most speaks in a whisper. |  | own | | calm night
    Музыка — тайная арифметика души, которая не знает, что считает. | Music is a hidden arithmetic of the soul, which does not know that it is counting. | Gottfried Leibniz | free? | письмо, 1712 | art
    Мир можно назвать воплощённой музыкой. | We could just as well call the world embodied music. | Arthur Schopenhauer | free? | Мир как воля и представление | art
    Я схвачу судьбу за горло. | I will seize fate by the throat. | Ludwig van Beethoven | free? | письмо, 1801 | affirm drive success
    Гений — это тот, кто больше всех похож на самого себя. | A genius is the one most like himself. | Thelonious Monk | held? | записано Стивом Лейси, 1960 | worth art
    — Прошлого не повторить? Конечно, повторить! | “Can’t repeat the past? Why of course you can!” | F. Scott Fitzgerald | free? | Великий Гэтсби | love heartbreak
    Кто не помнит прошлого, обречён его повторять. | Those who cannot remember the past are condemned to repeat it. | George Santayana | free? | Жизнь разума | wisdom raw
    — Так это была жизнь? Что ж! Ещё раз! | “Was that life? Well then! Once more!” | Friedrich Nietzsche | free? | Так говорил Заратустра | affirm drive nietzsche
    Царапина — тоже часть мелодии. | A scratch is part of the melody, too. |  | own | | calm
    Показать мухе выход из мухоловки — вот цель философии. | To show the fly the way out of the fly-bottle: that is the aim of philosophy. | Ludwig Wittgenstein | free? | Философские исследования, 309 | wisdom
    Неважно, какой флакон, лишь бы опьянял. | What matters the flask, so long as it intoxicates. | Alfred de Musset | free? | Чаша и уста | money wisdom
    Вода, вода кругом — и ни капли для питья. | Water, water, every where, nor any drop to drink. | Samuel Taylor Coleridge | free? | Старый мореход | heartbreak
    Отправь письмо в будущее. Кто-то там очень ждёт. | Send a letter to the future. Someone there is longing for it. |  | own | | friends
    Порой я до завтрака успевала поверить в шесть невозможных вещей. | Sometimes I’ve believed as many as six impossible things before breakfast. | Lewis Carroll | free? | Алиса в Зазеркалье | irony
    Кто может идти к источнику, не идёт к кувшину. | Whoever can go to the fountain does not go to the water-jar. | Leonardo da Vinci | free? | записные книжки | wisdom
    В жизни веди себя, как на пиру: дошло блюдо — бери понемногу. | Behave in life as at a banquet: when a dish reaches you, take a modest share. | Epictetus | free? | Энхиридион, 15 | wisdom stoic
    Кипеть полезно. Главное — вовремя свистнуть. | Boiling is healthy. Just remember to whistle in time. |  | own | | calm
    Нужно всегда быть пьяным. Вином, поэзией, добродетелью — чем угодно. | One must always be drunk. On wine, on poetry, on virtue, as you wish. | Charles Baudelaire | free? | Опьяняйтесь | raw
    Мой бокал невелик, но я пью из своего. | My glass is not large, but I drink from my own. | Alfred de Musset | free? | Чаша и уста | worth affirm
    Проживи все дни своей жизни! | May you live all the days of your life! | Jonathan Swift | free? | Учтивая беседа | joy
    Примешай к мудрости каплю глупости: вовремя подурачиться приятно. | Mix a little folly with your wisdom: it is sweet to be silly at the right moment. | Horace | free? | Оды, IV, 12 | joy irony
    Никогда не узнаешь, что такое «достаточно», пока не узнаешь, что больше чем достаточно. | You never know what is enough unless you know what is more than enough. | William Blake | free? | Бракосочетание Рая и Ада | success money
    Истина в вине. | In wine there is truth. | Pliny the Elder | free? | Естественная история | irony raw
    Счастлив, кто смог познать причины вещей. | Happy is the one who has come to know the causes of things. | Virgil | free? | Георгики, II | wisdom
    Ничто не теряется, ничто не создаётся, всё превращается. | Nothing is lost, nothing is created, everything is transformed. | Antoine Lavoisier | free? | по Начальному курсу химии | wisdom
    Жди яда от стоячей воды. | Expect poison from the standing water. | William Blake | free? | Бракосочетание Рая и Ада | wisdom
    Ошибся? Отлично. Теперь у тебя есть *данные*. | Made a mistake? Great. Now you have *data*. |  | own | | drive raw
    Плохо пообедав, нельзя ни хорошо думать, ни хорошо любить, ни хорошо спать. | One cannot think well, love well, sleep well, if one has not dined well. | Virginia Woolf | free? | Своя комната | calm
    Есть нужно, чтобы жить, а не жить, чтобы есть. | One should eat to live, and not live to eat. | Molière | free? | Скупой | wisdom irony
    Ещё один год — это не минус. Это ещё одна свеча. | One more year is not a minus. It’s one more candle. |  | own | | joy affirm
    Никакое благо не радует, если им не с кем поделиться. | No good thing is pleasant to possess without someone to share it. | Seneca | free? | письмо 6 | friends stoic
    Дай мне целомудрия и воздержания, но не сейчас. | Give me chastity and continence, but not yet. | Augustine of Hippo | free? | Исповедь, VIII | irony raw
    Одни удовольствия тают. Поэтому ешь сейчас. | Some pleasures melt. So eat now. |  | own | | joy irony raw
    Жизнь слишком важна, чтобы говорить о ней серьёзно. | Life is far too important a thing ever to talk seriously about it. | Oscar Wilde | free? | Веер леди Уиндермир | irony
    Холодная голова, тёплое сердце, липкие пальцы. | Cool head, warm heart, sticky fingers. |  | own | | irony raw
    Никто не серьёзен в семнадцать лет. | No one is serious at seventeen. | Arthur Rimbaud | free? | Роман | irony
    Гений — это детство, обретённое заново по собственной воле. | Genius is childhood recovered at will. | Charles Baudelaire | free? | Художник современной жизни | art
    Все взрослые сначала были детьми, но мало кто об этом помнит. | All grown-ups were once children, but few of them remember it. | Antoine de Saint-Exupéry | held? | Маленький принц | wisdom irony
    Взрослость не обязана быть *горькой*. | Adulthood doesn’t have to be *bitter*. |  | own | | joy
    Изобилие — это красота. | Exuberance is Beauty. | William Blake | free? | Бракосочетание Рая и Ада | wisdom art
    Жизнь сужается или раскрывается соразмерно смелости. | Life shrinks or expands in proportion to one’s courage. | Anaïs Nin | held? | дневник | courage
    Не складывайся, чтобы другим было просторнее. | Don’t fold yourself to give others more room. |  | own | | calm worth
    Лёгкий ветер ты можешь сделать себе сам. | You can make yourself a light breeze. |  | own | | joy calm affirm night
    Радость, прекрасная искра богов! | Joy, beautiful spark of the gods! | Friedrich Schiller | free? | Ода к радости | joy faith
    В каждом начале живёт волшебство. | In every beginning dwells a magic. | Hermann Hesse | held? | Ступени | joy wisdom
    Всё решающее возникает вопреки. | Everything decisive comes into being in spite of. | Friedrich Nietzsche | free? | Ecce homo | wisdom nietzsche
    Счастье не больше искры. Но темноте хватает. | Happiness is no bigger than a spark. But it is enough for the dark. |  | own | | joy
    Не откуда вы идёте, а куда — вот что отныне составит вашу честь! | Not where you come from, but where you are going: let that be your honour from now on! | Friedrich Nietzsche | free? | Так говорил Заратустра | drive success nietzsche
    Ещё не поздно искать новый мир. | ’Tis not too late to seek a newer world. | Alfred Tennyson | free? | Улисс | faith drive
    Желание — отец мысли. | The wish is father to the thought. | William Shakespeare | free? | Генрих IV | wisdom
    Стрелки указывают. Решаешь *ты*. | The hands only point. It’s *you* who decides. |  | own | | worth
    Потому что это был он. Потому что это был я. | Because it was he. Because it was I. | Michel de Montaigne | free? | О дружбе | friends
    Любовь — это когда два одиночества берегут друг друга. | Love is when two solitudes protect each other. | Rainer Maria Rilke | free? | Письма к молодому поэту | love
    Только соединить! | Only connect! | E. M. Forster | held? | Говардс-Энд | friends
    Единственный способ иметь друга — быть им. | The only way to have a friend is to be one. | Ralph Waldo Emerson | free? | Дружба | friends
    Хотеть свободы себе — значит хотеть её и другим. | To will oneself free is also to will others free. | Simone de Beauvoir | held? | К морали двусмысленности | freedom
    Ничто в мире не одиноко. | Nothing in the world is single. | Percy Bysshe Shelley | free? | Философия любви | friends
    Ненавижу цитаты. Скажи мне то, что знаешь сам. | I hate quotations. Tell me what you know. | Ralph Waldo Emerson | free? | дневник, 1849 | irony raw
    Не ставь точку ночью. Запятой достаточно. | Don’t put a full stop at night. A comma will do. |  | own | | calm worth night
    Пауза — это тоже часть фразы. | A pause is also part of the sentence. |  | own | | calm night
    У истории есть начало, середина и конец, но не обязательно в этом порядке. | A story should have a beginning, a middle and an end, but not necessarily in that order. | Jean-Luc Godard | held? | | art
    Искусство не воспроизводит видимое, а делает видимым. | Art does not reproduce the visible, it makes visible. | Paul Klee | free? | Творческая исповедь | art
    Красота вещей живёт в душе того, кто их созерцает. | Beauty exists merely in the mind which contemplates things. | David Hume | free? | О норме вкуса | wisdom art
    Глаз, которым я вижу бога, — тот же глаз, которым бог видит меня. | The eye with which I see God is the same eye with which God sees me. | Meister Eckhart | free? | проповеди | faith wisdom
    Учиться видеть — значит приучить глаз к покою и терпению. | Learning to see means getting the eye used to calm and patience. | Friedrich Nietzsche | free? | Сумерки идолов | calm nietzsche
    Опасны те, кто видит сны днём: они могут исполнить их с открытыми глазами. | The dreamers of the day are dangerous men, for they may act their dream with open eyes. | T. E. Lawrence | free? | Семь столпов мудрости | wisdom night
    В стране слепых и одноглазый — король. | In the land of the blind, the one-eyed man is king. | Erasmus | free? | Адагии | wisdom
    Дай человеку маску, и он скажет тебе правду. | Give a man a mask, and he will tell you the truth. | Oscar Wilde | free? | Критик как художник | art irony
    Мы то, чем притворяемся. Осторожнее с тем, чем ты притворяешься. | We are what we pretend to be, so we must be careful about what we pretend to be. | Kurt Vonnegut | held? | Мать Тьма | wisdom
    Все видят, каким ты кажешься. Немногие чувствуют, какой ты есть. | Everyone sees what you seem to be. Few feel what you are. | Niccolò Machiavelli | free? | Государь, 18 | worth wisdom
    Мы так привыкли притворяться перед другими, что притворяемся и перед собой. | We are so used to disguising ourselves from others that we end up disguised from ourselves. | François de La Rochefoucauld | free? | 119 | wisdom
    Настоящая радость — дело серьёзное. | True joy is a serious matter. | Seneca | free? | письмо 23 | joy stoic
    Если это и неправда, то отлично придумано. | If it is not true, it is very well invented. | Giordano Bruno | free? | О героическом энтузиазме | art
    Не плакать, не смеяться, не проклинать, а понимать. | Not to weep, not to laugh, not to curse, but to understand. | Baruch Spinoza | free? | Политический трактат | wisdom
    Меланхолия — это счастье быть грустным. | Melancholy is the happiness of being sad. | Victor Hugo | free? | Труженики моря | heartbreak night
    Учитесь смеяться над собой! | Learn to laugh at yourselves! | Friedrich Nietzsche | free? | Так говорил Заратустра | joy nietzsche irony
    У всех нас довольно сил, чтобы перенести чужое горе. | We all have strength enough to bear the misfortunes of others. | François de La Rochefoucauld | free? | 19 | irony raw
    Противоположность глубокой истины может быть другой глубокой истиной. | The opposite of a profound truth may well be another profound truth. | Niels Bohr | held? | | wisdom
    Первоклассный ум держит две противоположные идеи сразу и продолжает работать. | A first-rate intelligence can hold two opposed ideas at the same time, and still function. | F. Scott Fitzgerald | free? | Крушение | wisdom
    Ненавижу и люблю. Почему? Не знаю. Но чувствую это и мучаюсь. | I hate and I love. Why? I don’t know. But I feel it, and I am in torment. | Catullus | free? | 85 | love heartbreak
    Мир — комедия для тех, кто думает, и трагедия для тех, кто чувствует. | This world is a comedy to those that think, a tragedy to those that feel. | Horace Walpole | free? | письмо, 1776 | irony
    Обнимитесь, миллионы! | Be embraced, you millions! | Friedrich Schiller | free? | Ода к радости | friends joy
    Если бы все требовали мира, а не второй телевизор, был бы мир. | If everyone demanded peace instead of another television set, then there’d be peace. | John Lennon | held? | | irony
    Ненависть растёт от ответной ненависти и гаснет от любви. | Hatred is increased by being returned, and can be destroyed by love. | Baruch Spinoza | free? | Этика, III | love
    Я рождена любить, а не ненавидеть. | I was born to join in love, not hate. | Sophocles | free? | Антигона | love
    Что я знаю? | What do I know? | Michel de Montaigne | free? | II, 12 | wisdom
    Есть годы, которые задают вопросы, и годы, которые отвечают. | There are years that ask questions and years that answer. | Zora Neale Hurston | held? | Их глаза видели бога | wisdom
    Откуда мы пришли? Кто мы? Куда мы идём? | Where do we come from? What are we? Where are we going? | Paul Gauguin | free? | название картины, 1897 | wisdom
    Ты видишь то, что есть, и спрашиваешь: «Почему?» А я мечтаю и говорю: «Почему бы и нет?» | You see things; and you say “Why?” But I dream things that never were; and I say “Why not?” | George Bernard Shaw | free? | Назад к Мафусаилу | drive
    Вопросы не бывают нескромными. Нескромны иногда ответы. | Questions are never indiscreet. Answers sometimes are. | Oscar Wilde | free? | Идеальный муж | irony
    Сомнение неприятно, но уверенность нелепа. | Doubt is not a pleasant state, but certainty is a ridiculous one. | Voltaire | free? | письмо Фридриху, 1767 | wisdom
    Будьте реалистами — требуйте невозможного! | Be realistic, demand the impossible! | Paris, May 1968 | held? | лозунг | raw
    Запрещено запрещать! | It is forbidden to forbid! | Paris, May 1968 | held? | лозунг | freedom raw
    Не паникуй! | Don’t panic! | Douglas Adams | held? | Автостопом по галактике | calm irony
    Ты должен изменить свою жизнь. | You must change your life. | Rainer Maria Rilke | free? | Архаический торс Аполлона | courage raw
    Границы моего языка — это границы моего мира. | The limits of my language are the limits of my world. | Ludwig Wittgenstein | free? | Логико-философский трактат | wisdom
    Хуже, чем когда о тебе говорят, только когда о тебе не говорят. | There is only one thing in the world worse than being talked about, and that is not being talked about. | Oscar Wilde | free? | Портрет Дориана Грея | irony raw
    Сколько людей, столько и мнений. | As many opinions as there are people. | Terence | free? | Формион | wisdom
    Если это неправда, не говори. | If it is not true, do not say it. | Marcus Aurelius | free? | XII, 17 | stoic
    Есть одна дорога, по которой не пройдёт никто, кроме тебя. Не спрашивай, куда она ведёт. Иди. | There is one path that no one can walk but you. Do not ask where it leads. Walk it. | Friedrich Nietzsche | free? | Шопенгауэр как воспитатель, 1 | drive freedom nietzsche
    Есть цель, но нет пути. То, что мы зовём путём, — колебание. | There is a goal, but no way. What we call the way is hesitation. | Franz Kafka | free? | Цюрауские афоризмы | drive wisdom
    Вижу лучшее и одобряю, а следую худшему. | I see the better and approve it, but I follow the worse. | Ovid | free? | Метаморфозы, VII | wisdom
    Жизнь без праздников — длинная дорога без гостиниц. | A life without feasts is a long road without inns. | Democritus | free? | B230 | joy
    Иди за мной, и пусть люди говорят. | Follow me, and let the people talk. | Dante Alighieri | free? | Чистилище, V | raw
    Одно в нашей власти, другое нет. | Some things are up to us, and some are not. | Epictetus | free? | Энхиридион, 1 | calm wisdom stoic
    То, что теперь доказано, когда-то лишь воображали. | What is now proved was once only imagin’d. | William Blake | free? | Бракосочетание Рая и Ада | success wisdom
    Самое непостижимое в мире — то, что он постижим. | The most incomprehensible thing about the world is that it is comprehensible. | Albert Einstein | free? | Физика и реальность | wisdom
    Из ничего ничего не родится. | Nothing can be born of nothing. | Lucretius | free? | О природе вещей | wisdom
    На самом деле есть только атомы и пустота. | In truth there are only atoms and the void. | Democritus | free? | B125 | wisdom
    Нашли её! Что? Вечность. Это море, слитое с солнцем. | It is found again! What? Eternity. It is the sea gone with the sun. | Arthur Rimbaud | free? | Вечность | joy faith night
    Всякая радость хочет вечности. | All joy wants eternity. | Friedrich Nietzsche | free? | Так говорил Заратустра | joy faith wisdom nietzsche
    Наш любимый срок владения — вечность. | Our favorite holding period is forever. | Warren Buffett | held? | письмо акционерам, 1988 | irony
    Вечность — всего лишь миг, как раз на одну шутку. | Eternity is a mere moment, just long enough for a joke. | Hermann Hesse | held? | Степной волк | wisdom irony
    Нет фрегата лучше книги, чтобы уплыть в далёкие края. | There is no Frigate like a Book to take us Lands away. | Emily Dickinson | free? | 1263 | art
    Рай я всегда представлял себе чем-то вроде библиотеки. | I have always imagined Paradise as a kind of library. | Jorge Luis Borges | held? | Поэма о дарах | art
    Если у тебя есть сад и библиотека, у тебя есть всё, что нужно. | If you have a garden and a library, you have everything you need. | Cicero | free? | письмо Варрону | art
    Книга — это зеркало: если в него смотрится обезьяна, апостол не выглянет. | A book is a mirror: if an ape looks in, no apostle will look out. | Georg Christoph Lichtenberg | free? | F | art irony
    Мы рассказываем себе истории, чтобы жить. | We tell ourselves stories in order to live. | Joan Didion | held? | Белый альбом | art
    Не было горя, которое не рассеял бы час чтения. | I have never known a sorrow that an hour’s reading did not relieve. | Montesquieu | free? | Мои мысли | calm art
    Я написал длинно, потому что не было времени написать короче. | I made this letter longer only because I had no time to make it shorter. | Blaise Pascal | free? | Письма к провинциалу, 16 | art irony
    Ты пронзаешь мне душу. Я наполовину отчаяние, наполовину надежда. | You pierce my soul. I am half agony, half hope. | Jane Austen | free? | Доводы рассудка | love
    Книги — это толстые письма друзьям. | Books are thick letters to friends. | Jean Paul | free? | | friends art
    Письмо не краснеет. | A letter does not blush. | Cicero | free? | письмо Лукцею | art
    Глупец, загляни в своё сердце и пиши. | “Fool,” said my Muse to me, “look in thy heart, and write.” | Philip Sidney | free? | Астрофил и Стелла | art
    Мы хотим быть поэтами своей жизни, и прежде всего — в самом малом. | We want to be the poets of our life, first of all in the smallest things. | Friedrich Nietzsche | free? | Весёлая наука, 299 | nietzsche art
    Сорок лет говорю прозой — и не знал об этом! | For forty years I have been speaking prose without knowing it! | Molière | free? | Мещанин во дворянстве | art irony
    Поэты — непризнанные законодатели мира. | Poets are the unacknowledged legislators of the world. | Percy Bysshe Shelley | free? | Защита поэзии | art
    Что ясно понято, то ясно и сказано. | What is clearly understood is clearly said. | Nicolas Boileau | free? | Поэтическое искусство | art
    Прошлое — это пролог. | What’s past is prologue. | William Shakespeare | free? | Буря | drive
    Старею, но всё время учусь новому. | I grow old, always learning many new things. | Solon | free? | 18 | drive
    Уча, мы учимся. | While we teach, we learn. | Seneca | free? | письмо 7 | wisdom stoic
    Лишь тот достоин жизни и свободы, кто каждый день за них сражается. | Only he deserves freedom and life who must conquer them every day. | Johann Wolfgang von Goethe | free? | Фауст | freedom
    Самый радикальный революционер станет консерватором на следующий день после революции. | The most radical revolutionary will become a conservative on the day after the revolution. | Hannah Arendt | held? | 1970 | irony
    Вся власть воображению! | All power to the imagination! | Paris, May 1968 | held? | лозунг | freedom art
    Твой флаг может быть любого цвета. Даже того, которого ещё нет. | Your flag can be any colour. Even one that doesn’t exist yet. |  | own | | worth
    Будем жить и любить, моя Лесбия! | Let us live and love, my Lesbia! | Catullus | free? | 5 | love
    И да, я сказала да, я хочу да. | And yes I said yes I will Yes. | James Joyce | free? | Улисс | joy
    Любовь так коротка, а забвение так долго. | Love is so short, and forgetting is so long. | Pablo Neruda | held? | Двадцать стихотворений о любви, 20 | love heartbreak
    Кто любил, если не с первого взгляда? | Who ever loved, that loved not at first sight? | Christopher Marlowe | free? | Геро и Леандр | love
    Путник, дороги нет. Дорогу прокладывают, идя. | Traveller, there is no road. The road is made by walking. | Antonio Machado | free? | Притчи и песни | freedom wisdom
    Есть тысяча троп, по которым ещё никто не ходил. | There are a thousand paths that no one has yet walked. | Friedrich Nietzsche | free? | Так говорил Заратустра | wisdom nietzsche
    Пешком, с лёгким сердцем выхожу на большую дорогу. | Afoot and light-hearted I take to the open road. | Walt Whitman | free? | Песня большой дороги | joy freedom
    Маленький шаг для человека, огромный скачок для человечества. | One small step for man, one giant leap for mankind. | Neil Armstrong | held? | 1969 | success
    Только мысли, пришедшие на ходу, чего-то стоят. | Only thoughts reached by walking have value. | Friedrich Nietzsche | free? | Сумерки идолов | wisdom nietzsche
    Пусть всё случится с тобой: красота и ужас. Просто иди. | Let everything happen to you: beauty and terror. Just keep going. | Rainer Maria Rilke | free? | Часослов | faith wisdom
    Я человек, и ничто человеческое мне не чуждо. | I am human, and nothing human is alien to me. | Terence | free? | Сам себя наказывающий | friends
    О дивный новый мир, где есть такие люди! | O brave new world, that has such people in’t! | William Shakespeare | free? | Буря | joy
    Человек есть нечто, что должно превзойти. | Man is something that shall be overcome. | Friedrich Nietzsche | free? | Так говорил Заратустра | nietzsche
    Не отсюда? Хорошо. Значит, видишь то, к чему здесь привыкли. | Not from here? Good. Then you see what everyone here has got used to. |  | own | | worth
    Хорошо завязанный галстук — первый серьёзный шаг в жизни. | A well-tied tie is the first serious step in life. | Oscar Wilde | free? | Женщина, не стоящая внимания | success irony
    Берегись всякого дела, для которого нужна новая одежда. | Beware of all enterprises that require new clothes. | Henry David Thoreau | free? | Уолден | irony raw
    Стиль — это сам человек. | The style is the man himself. | Comte de Buffon | free? | речь, 1753 | worth art
    Ослабь узел. День уже кончился. | Loosen the knot. The day is over. |  | own | | calm night
    Прежде всего: будь верен самому себе. | This above all: to thine own self be true. | William Shakespeare | free? | Гамлет | worth
    Мы себе неизвестны, мы, познающие. | We are unknown to ourselves, we knowers. | Friedrich Nietzsche | free? | К генеалогии морали | nietzsche
    Влюблённый в себя хотя бы может быть спокоен: соперников у него немного. | Whoever is in love with himself has at least this advantage: he won’t have many rivals. | Georg Christoph Lichtenberg | free? | H | irony
    Зеркалам стоило бы подумать, прежде чем отражать. | Mirrors would do well to reflect a little more before sending back images. | Jean Cocteau | held? | Кровь поэта | art irony
    Главное — не обманывать самого себя, а себя обмануть легче всего. | You must not fool yourself, and you are the easiest person to fool. | Richard Feynman | held? | 1974 | raw
    Друг — это второе «я». | A friend is a second self. | Cicero | free? | О дружбе | friends
    Весь мир — театр. | All the world’s a stage. | William Shakespeare | free? | Как вам это понравится | art
    Жизнь как пьеса: важно не сколько она длилась, а хорошо ли сыграна. | Life is like a play: what matters is not how long it is, but how well it is acted. | Seneca | free? | письмо 77 | wisdom stoic
    Помни: ты актёр в пьесе. Твоё дело — хорошо сыграть свою роль. | Remember: you are an actor in a play. Your task is to play your part well. | Epictetus | free? | Энхиридион, 17 | wisdom stoic
    Счастливый ли конец, зависит от того, где остановить историю. | If you want a happy ending, that depends, of course, on where you stop your story. | Orson Welles | held? | | wisdom irony
    Куда мы идём? Всегда домой. | Where are we going? Always home. | Novalis | free? | Генрих фон Офтердинген | affirm faith night
    Нигде человеку не спокойнее, чем в собственной душе. | Nowhere can a person find a quieter retreat than in their own soul. | Marcus Aurelius | free? | IV, 3 | calm wisdom stoic
    «Я» не хозяин в собственном доме. | The ego is not master in its own house. | Sigmund Freud | free? | 1917 | wisdom
    Дом не там, где живёшь, а там, где тебя понимают. | Home is not where you live, but where you are understood. | Christian Morgenstern | free? | | friends
    Не держи в доме ничего, что не считаешь полезным или прекрасным. | Have nothing in your houses that you do not know to be useful, or believe to be beautiful. | William Morris | free? | лекция, 1880 | wisdom
    Лучшее украшение дома — друзья, которые в нём бывают. | The ornament of a house is the friends who frequent it. | Ralph Waldo Emerson | free? | Домашняя жизнь | friends
    Нет больше лестниц? Научись карабкаться по собственной голове. | No more ladders? Then learn to climb on your own head. | Friedrich Nietzsche | free? | Так говорил Заратустра | worth nietzsche
    Мы не знаем своей высоты, пока нас не попросят встать. | We never know how high we are till we are called to rise. | Emily Dickinson | free? | 1176 | drive success
    Нужно тянуться дальше, чем достаёшь. Иначе зачем небо? | A man’s reach should exceed his grasp, or what’s a heaven for? | Robert Browning | free? | Андреа дель Сарто | drive success
    Сделай то, что, как тебе кажется, ты сделать не можешь. | You must do the thing you think you cannot do. | Eleanor Roosevelt | held? | | drive courage
    Ветер поднимается! Нужно попытаться жить. | The wind is rising! We must try to live. | Paul Valéry | free? | Морское кладбище | drive courage
    Кто видел ветер? Ни я, ни ты. | Who has seen the wind? Neither I nor you. | Christina Rossetti | free? | Кто видел ветер? | faith wisdom
    Есть чувство реальности — значит, должно быть и чувство возможности. | If there is a sense of reality, there must also be a sense of possibility. | Robert Musil | free? | Человек без свойств | wisdom art
    Держи нить, но не дёргай. | Hold the string, but don’t tug at it. |  | own | | calm
    Только рискнув зайти слишком далеко, узнаёшь, как далеко можно зайти. | Only those who will risk going too far can possibly find out how far one can go. | T. S. Eliot | held? | 1931 | drive courage success
    Границы возможного находишь, лишь зайдя чуть дальше, в невозможное. | The only way of discovering the limits of the possible is to venture a little way past them into the impossible. | Arthur C. Clarke | held? | второй закон | drive courage
    С какой-то точки возврата уже нет. Её и нужно достичь. | From a certain point on, there is no more turning back. That is the point to reach. | Franz Kafka | free? | Цюрауские афоризмы | drive
    Куда угодно! Лишь бы прочь из этого мира! | Anywhere! So long as it is out of this world! | Charles Baudelaire | free? | Парижский сплин | freedom
    Мы сожгли мосты. Мы взошли на корабль! | We have burned our bridges. We have gone to sea! | Friedrich Nietzsche | free? | Весёлая наука, 124 | drive freedom nietzsche
    И мы плывём вперёд, лодки против течения. | So we beat on, boats against the current. | F. Scott Fitzgerald | free? | Великий Гэтсби | drive
    Новых земель не открыть, если боишься надолго потерять из виду берег. | One does not discover new lands without consenting to lose sight of the shore for a very long time. | André Gide | free? | Фальшивомонетчики | drive courage
    Ветер встал мне поперёк — с тех пор я плыву со всеми ветрами. | Since a wind blew against me, I sail with every wind. | Friedrich Nietzsche | free? | Весёлая наука, пролог, 2 | drive nietzsche
    Маленькая течь потопит большой корабль. | A small leak will sink a great ship. | Benjamin Franklin | free? | Путь к богатству | success
    Нет ничего лучше, чем просто возиться с лодками. | There is nothing half so much worth doing as simply messing about in boats. | Kenneth Grahame | free? | Ветер в ивах | joy
    Твоя истинная суть не глубоко в тебе, а неизмеримо высоко над тобой. | Your true being lies not deep within you, but immeasurably high above you. | Friedrich Nietzsche | free? | Шопенгауэр как воспитатель, 1 | worth wisdom nietzsche
    Хочешь летать — брось то, что тянет вниз. | Wanna fly, you got to give up the shit that weighs you down. | Toni Morrison | held? | Песнь Соломона | freedom raw
    Ум, растянутый новой мыслью, не вернётся к прежнему размеру. | A mind stretched by a new idea never shrinks back to its former dimensions. | Oliver Wendell Holmes Sr. | free? | Самодержец утреннего застолья | wisdom
    Чтобы подняться, не толкай. Отпусти *балласт*. | To rise, don’t push. Let go of the *ballast*. |  | own | | joy calm
    Совершенство — это когда уже нечего убрать. | Perfection is reached when there is nothing left to take away. | Antoine de Saint-Exupéry | held? | Планета людей | success wisdom art
    Обожаю дедлайны. Особенно свист, с которым они пролетают мимо. | I love deadlines. I love the whooshing noise they make as they go by. | Douglas Adams | held? | | irony raw
    Кто научит людей летать, тот сдвинет все пограничные камни. | Whoever one day teaches people to fly will have moved all boundary stones. | Friedrich Nietzsche | free? | Так говорил Заратустра | freedom success nietzsche
    Усомнишься, что умеешь летать, — и навсегда разучишься. | The moment you doubt whether you can fly, you cease for ever to be able to do it. | J. M. Barrie | free? | Белая птичка | freedom
    Воздушные замки? Им там и место. Теперь подведи под них фундамент. | Castles in the air? That is where they should be. Now put the foundations under them. | Henry David Thoreau | free? | Уолден | drive success
    Быть может, драконы нашей жизни — принцессы, которые ждут от нас смелости. | Perhaps all the dragons of our lives are princesses, only waiting to see us brave. | Rainer Maria Rilke | free? | Письма к молодому поэту | courage
    Воображение правит миром. | Imagination rules the world. | Napoleon Bonaparte | free? | | art
    Строй так, чтобы в стенах помещался ветер. | Build so that the walls have room for the wind. |  | own | | wisdom
    Чужих земель нет. Чужой здесь только путешественник. | There is no foreign land. It is the traveller only that is foreign. | Robert Louis Stevenson | free? | Путешествие в Силверадо | wisdom
    Нужно не небо менять, а душу. | You must change your soul, not your sky. | Seneca | free? | письмо 28 | calm wisdom stoic
    Дом — это место, где ты выключаешь фонарик без страха. | Home is the place where you switch off the flashlight without fear. |  | own | | calm night
    Не бери в дорогу то, чем хочешь похвастаться. | Don’t pack what you only want to show off. |  | own | | calm wisdom night
    Дорога — это жизнь. | The road is life. | Jack Kerouac | held? | В дороге | freedom wisdom
    Никого твоя машина не впечатляет так, как тебя самого. | No one is impressed with your possessions as much as you are. | Morgan Housel | held? | Психология денег | money irony raw
    Люди гонятся за удовольствием так быстро, что пробегают мимо. | Most people chase pleasure so fast that they hurry right past it. | Søren Kierkegaard | free? | Или — или | wisdom
    Хвастаться деньгами — самый быстрый способ остаться без них. | Spending money to show people how much money you have is the fastest way to have less money. | Morgan Housel | held? | Психология денег | money irony
    Путешествовать с надеждой лучше, чем прибыть. | To travel hopefully is a better thing than to arrive. | Robert Louis Stevenson | free? | Эльдорадо | wisdom
    Чтобы успеть на поезд, нужно сперва опоздать на предыдущий. | The only way of catching a train is to miss the train before. | G. K. Chesterton | free? | Ужасные мелочи | irony
    Хорошо, когда у пути есть конец. Но в конце важен сам путь. | It is good to have an end to journey towards; but it is the journey that matters, in the end. | Ursula K. Le Guin | held? | Левая рука тьмы | wisdom
    Прошлое — чужая страна: там всё делают иначе. | The past is a foreign country: they do things differently there. | L. P. Hartley | held? | Посредник | wisdom
    Самое прекрасное, что мы можем испытать, — это тайна. | The most beautiful thing we can experience is the mysterious. | Albert Einstein | free? | Мир, каким я его вижу | joy wisdom
    Посмею ли я потревожить вселенную? | Do I dare disturb the universe? | T. S. Eliot | held? | Пруфрок | courage
    Неопознанное — ещё не значит опасное. | Unidentified doesn’t mean dangerous. |  | own | | worth
    Может, это они нас не могут объяснить. | Maybe it’s they who can’t explain us. |  | own | | worth
    — Сэр, я существую! — сказал человек вселенной. | A man said to the universe: “Sir, I exist!” | Stephen Crane | free? | Война добра | worth affirm
    Любить чисто — значит принять расстояние. | To love purely is to consent to distance. | Simone Weil | free? | Тяжесть и благодать | love heartbreak
    Держаться рядом можно и на расстоянии. | You can stay close even at a distance. |  | own | | love friends
    Сигнал идёт долго. Но он *идёт*. | The signal takes long. But it is *coming*. |  | own | | heartbreak drive
    Где опасность, там растёт и спасение. | Where danger is, grows the saving power also. | Friedrich Hölderlin | free? | Патмос | faith
    Прыгай с обрыва и отращивай крылья по пути вниз. | Jump off the cliff and build your wings on the way down. | Ray Bradbury | held? | | drive courage
    Летать просто: нужно промахнуться мимо земли. | The knack of flying is learning how to throw yourself at the ground and miss. | Douglas Adams | held? | Жизнь, вселенная и всё остальное | freedom irony
    Нас радует не столько помощь друзей, сколько уверенность в ней. | It is not so much our friends’ help that helps us as the confidence of their help. | Epicurus | free? | Ватиканские изречения, 34 | friends
    Это не великаны, а ветряные мельницы. | Those are not giants but windmills. | Miguel de Cervantes | free? | Дон Кихот | irony
    Свобода, Санчо, — один из самых драгоценных даров, какие небо дало людям. | Freedom, Sancho, is one of the most precious gifts that heaven gave to men. | Miguel de Cervantes | free? | Дон Кихот | freedom
    Не сражайся с ветром. *Мели* им муку. | Don’t fight the wind. *Grind* your flour with it. |  | own | | calm
    Всё решается не силой ветра, а тем, как стоят крылья. | It’s not the force of the wind that decides, but the set of the sails. |  | own | | drive courage
    Гнев — это короткое безумие. | Anger is a brief madness. | Horace | free? | Послания, I, 2 | calm
    Рожают горы, а родится смешная мышь. | The mountains will labour, and bring forth a ridiculous mouse. | Horace | free? | Наука поэзии | irony raw
    Говорю вам: в вас ещё есть *хаос*. | I tell you: you still have *chaos* in you. | Friedrich Nietzsche | free? | Так говорил Заратустра | nietzsche
    Внутри каждого спокойного человека что-то светится. | Inside every calm person something is glowing. |  | own | | calm affirm night
    Будь нос Клеопатры короче, весь мир выглядел бы иначе. | Had Cleopatra’s nose been shorter, the whole face of the earth would have changed. | Blaise Pascal | free? | Мысли | irony
    Жизнь коротка, искусство долго. | Life is short, art is long. | Hippocrates | free? | Афоризмы | drive wisdom art
    Форма всегда следует за функцией. | Form ever follows function. | Louis Sullivan | free? | 1896 | art
    Вечное строили люди, которые тоже хотели спать. | The eternal was built by people who also wanted to sleep. |  | own | | night
    Познай самого себя. | Know thyself. | Inscription at Delphi | free? | | worth wisdom
    Жизнь без исследования не стоит того, чтобы её жить. | The unexamined life is not worth living. | Socrates | free? | по Платону | wisdom
    О греки! Они умели жить: быть поверхностными — от глубины! | Oh, those Greeks! They knew how to live: superficial out of depth! | Friedrich Nietzsche | free? | Весёлая наука, предисловие | nietzsche
    Красота есть правда, правда — красота. | Beauty is truth, truth beauty. | John Keats | free? | Ода греческой вазе | wisdom
    Где кончается одиночество, там начинается рынок. | Where solitude ends, there the marketplace begins. | Friedrich Nietzsche | free? | Так говорил Заратустра | wisdom nietzsche
    Вполне собой человек бывает, лишь пока он один. | One can be wholly oneself only as long as one is alone. | Arthur Schopenhauer | free? | Афоризмы житейской мудрости | worth wisdom
    Что-то есть, что не любит *стен*. | Something there is that doesn’t love a *wall*. | Robert Frost | held? | Починка стены | heartbreak friends freedom
    Высота — это не место. Это терпение этажей. | Height is not a place. It is the patience of floors. |  | own | | drive success
    Кто достиг своего идеала, тот уже перерос его. | Whoever reaches his ideal thereby goes beyond it. | Friedrich Nietzsche | free? | По ту сторону добра и зла, 73 | drive success nietzsche
    От великого до смешного один шаг. | From the sublime to the ridiculous is but a step. | Napoleon Bonaparte | free? | | wisdom irony
    Долог путь и труден, что из тьмы ведёт к свету. | Long is the way and hard, that out of Hell leads up to light. | John Milton | free? | Потерянный рай | drive
    Отдых на ступеньке — тоже подъём. | Resting on a step is also climbing. |  | own | | calm affirm night
    Ложась спать, скажем радостно: я прожил! | As we go to sleep, let us say with joy: I have lived! | Seneca | free? | письмо 12 | joy stoic night
    Хорошо проведённый день даёт счастливый сон. | A well-spent day brings happy sleep. | Leonardo da Vinci | free? | записные книжки | calm night
    Благословен тот, кто придумал сон: плащ, что укрывает все мысли. | Blessed be he who invented sleep: a cloak that covers all human thoughts. | Miguel de Cervantes | free? | Дон Кихот | calm night
    Когда я танцую, я танцую. Когда я сплю, я сплю. | When I dance, I dance. When I sleep, I sleep. | Michel de Montaigne | free? | III, 13 | night
    Немалое искусство — спать: ради него нужно бодрствовать весь день. | Sleeping is no small art: for its sake one must stay awake all day. | Friedrich Nietzsche | free? | Так говорил Заратустра | nietzsche night
    Вся жизнь — сон, а сны — всего лишь сны. | All of life is a dream, and dreams are only dreams. | Pedro Calderón de la Barca | free? | Жизнь есть сон | wisdom night
    Мы близки к пробуждению, когда нам снится, что мы спим. | We are close to waking when we dream that we are dreaming. | Novalis | free? | Цветочная пыльца, 16 | night
    Мы сделаны из того же, из чего сны. | We are such stuff as dreams are made on. | William Shakespeare | free? | Буря | wisdom night
    Мне снились сны, которые остались со мной навсегда и изменили мои мысли. | I’ve dreamt in my life dreams that have stayed with me ever after, and changed my ideas. | Emily Brontë | free? | Грозовой перевал | night
    Кто видит сны днём, знает то, что ускользает от видящих их лишь ночью. | They who dream by day are cognizant of many things which escape those who dream only by night. | Edgar Allan Poe | free? | Элеонора | night
    Неспокойный ум — беспокойная подушка. | A ruffled mind makes a restless pillow. | Charlotte Brontë | free? | Учитель | calm night
    Я сплю, а сердце моё бодрствует. | I sleep, but my heart is awake. | Song of Songs | free? | 5:2 | love night
    Ни один человек не остров. | No man is an island. | John Donne | free? | Медитация XVII | friends faith wisdom
    Воспоминание — единственный рай, из которого нас не изгнать. | Memory is the only paradise from which we cannot be driven. | Jean Paul | free? | | heartbreak wisdom
    Не спеши. Не блистай. Не будь никем, кроме себя. | No need to hurry. No need to sparkle. No need to be anybody but oneself. | Virginia Woolf | free? | Своя комната | calm worth affirm night
    Иногда нужно отплыть от всех, чтобы увидеть *берег*. | Sometimes you have to sail away from everyone to see the *shore*. |  | own | | calm
    Вечно катится колесо бытия. | Eternally rolls the wheel of being. | Friedrich Nietzsche | free? | Так говорил Заратустра | wisdom nietzsche
    Жизнь как велосипед: чтобы держать равновесие, нужно ехать. | Life is like riding a bicycle: to keep your balance, you must keep moving. | Albert Einstein | free? | письмо сыну, 1930 | drive wisdom
    Так много зависит от красной тачки. | So much depends upon a red wheelbarrow. | William Carlos Williams | held? | Красная тачка | wisdom
    Ты не застрял. Ты внизу *оборота*. | You’re not stuck. You’re at the bottom of the *turn*. |  | own | | heartbreak joy calm affirm drive
    Не хотеть ничего иного: ни впереди, ни позади, ни во всей вечности. | To want nothing to be different: not forward, not backward, not in all eternity. | Friedrich Nietzsche | free? | Ecce homo | wisdom nietzsche
    Дитя — это невинность и забвение, новое начало, игра. | The child is innocence and forgetting, a new beginning, a game. | Friedrich Nietzsche | free? | Так говорил Заратустра | wisdom nietzsche
    Качнуться назад — значит набрать высоту. | To swing back is to gain height. |  | own | | joy drive
    Взрослым тоже можно. Просто никто не проверяет билеты. | Grown-ups may ride too. It’s just that nobody checks the tickets. |  | own | | joy irony
    Я не опаздываю. Я иду своим ходом. | I am not late. I move at my own pace. |  | own |  | affirm
    Мне можно отдыхать до того, как всё сделано. | I may rest before everything is done. |  | own |  | calm affirm
    Я держу больше, чем кажется. И могу что-то отпустить. | I hold more than it looks. And I can let some of it go. |  | own |  | calm affirm
    Моё «нет» не требует справки. | My “no” needs no paperwork. |  | own |  | worth affirm
    Я могу начать заново в любой вторник. | I can start again on any Tuesday. |  | own |  | affirm drive
    Мне хватает места в собственной жизни. | There is room for me in my own life. |  | own |  | worth affirm
    Я учусь, поэтому имею право не уметь. | I am learning, so I am allowed not to know how. |  | own |  | affirm drive
    Я оставляю себе право передумать. | I keep the right to change my mind. |  | own |  | affirm freedom
    Во мне есть тихое место, и я знаю туда дорогу. | There is a quiet place in me, and I know the way. |  | own |  | calm affirm
    Моё спокойствие дороже последнего слова. | My peace is worth more than the last word. |  | own |  | calm affirm
    Я могу хотеть большего и радоваться тому, что есть. | I can want more and still enjoy what is here. |  | own |  | joy affirm
    Я беру этот день таким, какой он есть. | I take this day as it is. |  | own |  | calm affirm
    Я на своей стороне. | I am on my own side. |  | own |  | worth affirm
    Я говорю с собой как с другом. | I speak to myself as to a friend. |  | own |  | worth affirm
    Я расту даже в дни, когда этого не видно. | I grow even on days when it doesn’t show. |  | own |  | worth affirm
    Сегодня меня достаточно. Завтра тоже будет. | Today I am enough. Tomorrow I will be, too. |  | own |  | worth affirm
    Мне не надо заслуживать хорошее. | I don’t have to earn good things. |  | own |  | worth affirm
    Мне не нужно нравиться всем, чтобы быть на месте. | I don’t need everyone to like me to belong. |  | own |  | worth affirm
    Моё тело донесло меня до вечера. Спасибо ему. | My body carried me to this evening. I thank it. |  | own |  | affirm night
    Я выбираю, что уносить с собой из этого дня. | I choose what to carry out of this day. |  | own |  | affirm night
    Я справляюсь по-своему, и это считается. | I manage in my own way, and it counts. |  | own |  | worth affirm
    У меня получится. А если нет, я пойму почему. | It will work out. And if not, I will learn why. |  | own |  | affirm courage
    Никто не придёт. Вставай. | Nobody is coming. Get up. |  | own |  | drive raw
    Тебе не мотивация нужна. Тебе нужно начать. | You don’t need motivation. You need to start. |  | own |  | drive raw
    К чёрту идеально. Сделай. | To hell with perfect. Get it done. |  | own |  | drive raw
    Хватит ждать знака. Вот он, чёрт возьми. | Stop waiting for a sign. Here it is, damn it. |  | own |  | drive raw
    Всем плевать. И это лучшая новость за день. | Nobody gives a damn. That’s the best news today. |  | own |  | freedom raw
    Страшно всем. Остальные просто врут лучше. | Everyone is scared. The others just lie better. |  | own |  | courage raw
    Кто хотел, тот уже написал. Убери телефон. | Whoever wanted to write has written. Put the phone away. |  | own |  | heartbreak raw
    Если это «может быть», то это «нет». | If it’s a “maybe”, it’s a “no”. |  | own |  | heartbreak raw
    Чужое дерьмо не твоя работа. | Other people’s shit is not your job. |  | own |  | worth raw
    Терпеть не подвиг, если можно уйти. | Putting up with it is no feat if you can leave. |  | own |  | freedom raw
    Не «нет времени», а «не хочу». Скажи честно. | Not “no time” but “don’t want to”. Say it straight. |  | own |  | irony raw
    Твои отговорки хорошо написаны. Жаль, что не проект. | Your excuses are well written. Shame about the project. |  | own |  | success irony raw
    Извиняться за своё существование — паршивое хобби. | Apologising for existing is a lousy hobby. |  | own |  | worth raw
    Это не карма. Это твой выбор в пятницу вечером. | It isn’t karma. It’s what you chose on Friday night. |  | own |  | irony raw
    Злись. Потом умойся и иди дальше. | Be angry. Then wash your face and move on. |  | own |  | calm raw
    Половина твоих проблем просто хочет спать. Как и ты. | Half your problems just need some sleep. So do you. |  | own |  | irony raw night
    Сначала болит всё. Потом только вечера. Потом однажды нет. | First everything hurts. Then only the evenings. Then one day it doesn’t. |  | own |  | heartbreak
    Плакать можно и в красивой пижаме. | You may cry in nice pyjamas, too. |  | own |  | heartbreak night
    Сердце для того и создано, чтобы его разбивали. | Hearts are made to be broken. | Oscar Wilde | free? | De Profundis | love heartbreak
    Ты теряешь человека, а не способность любить. | You lose a person, not the ability to love. |  | own |  | love heartbreak
    Прощание — такая сладкая печаль. | Parting is such sweet sorrow. | William Shakespeare | free? | Romeo and Juliet, II.2 | love heartbreak
    Скучать — не значит вернуться. | Missing someone doesn’t mean going back. |  | own |  | heartbreak
    Как встречу я тебя спустя годы? Молчанием и слезами. | If I should meet thee after long years, how should I greet thee? With silence and tears. | Lord Byron | free? | When We Two Parted | love heartbreak
    Удалить номер легко. Дай себе время удалить надежду. | Deleting the number is easy. Take your time with the hope. |  | own |  | heartbreak
    Кто ушёл, тот освободил место у окна. | Whoever left freed up the window seat. |  | own |  | heartbreak irony
    Сердце не разбито. Его открыли не с той стороны. | The heart isn’t broken. It was opened from the wrong side. |  | own |  | heartbreak
    Разлука — всё, что мы знаем о небе, и всё, что нам нужно от ада. | Parting is all we know of heaven, and all we need of hell. | Emily Dickinson | free? | My life closed twice before its close | love heartbreak
    Это не конец любви. Это конец одного адреса. | It’s not the end of love. It’s the end of one address. |  | own |  | love heartbreak
    Путь истинной любви никогда не бывал гладким. | The course of true love never did run smooth. | William Shakespeare | free? | A Midsummer Night’s Dream, I.1 | love heartbreak
    Ничто не делает нас такими большими, как большая боль. | Nothing makes us so great as a great sorrow. | Alfred de Musset | free? | La Nuit de mai | heartbreak courage
    Да будет свет. | Let there be light. | Genesis | free? | 1:3 | faith
    Вечером приходит плач, а утром радость. | Weeping may endure for a night, but joy cometh in the morning. | Psalms | free? | 30:5 | faith night
    Остановись и узнай, что Я Бог. | Be still, and know that I am God. | Psalms | free? | 46:10 | calm faith
    Беспокойно сердце наше, пока не найдёт покоя в Тебе. | Our heart is restless until it rests in Thee. | Augustine of Hippo | free? | Confessiones, I.1 | faith
    Всё будет хорошо, и всякая вещь будет хороша. | All shall be well, and all manner of thing shall be well. | Julian of Norwich | free? | Revelations of Divine Love | joy calm faith
    Просите, и дано будет вам. | Ask, and it shall be given you. | Gospel of Matthew | free? | 7:7 | faith
    Вера — это свет, который включаешь раньше, чем видишь лампу. | Faith is a light you switch on before you can see the lamp. |  | own |  | faith
    Вера — это опора для того, на что надеешься. | Faith is the substance of things hoped for. | Hebrews | free? | 11:1 | faith
    Утешься: ты не искал бы меня, если бы уже не нашёл. | Take comfort: you would not seek me if you had not found me. | Blaise Pascal | free? | Pensées | faith
    Молитва творит больше, чем снится этому миру. | More things are wrought by prayer than this world dreams of. | Alfred Tennyson | free? | Morte d’Arthur | faith
    Теперь остаются вера, надежда, любовь. Но любовь из них больше. | And now abideth faith, hope, charity; but the greatest of these is charity. | Corinthians | free? | I, 13:13 | love faith
    Пусть ничто тебя не тревожит. Всё проходит. | Let nothing disturb you. All things pass. | Teresa of Ávila | free? | Nada te turbe | calm faith
    Всему своё время. | To every thing there is a season. | Ecclesiastes | free? | 3:1 | calm faith
    Можно не знать, кому говоришь спасибо, и всё равно сказать. | You may not know whom you are thanking, and still say thank you. |  | own |  | joy faith
    Без друзей никто не выбрал бы жизнь. | Without friends no one would choose to live. | Aristotle | free? | Ethica Nicomachea, VIII.1 | friends
    Друг помнит тебя, когда ты себя забываешь. | A friend remembers you when you forget yourself. |  | own |  | friends
    Дружба — это когда можно прийти без повода. | Friendship is when you can come by for no reason. |  | own |  | friends
    Друг любит во всякое время. | A friend loveth at all times. | Proverbs | free? | 17:17 | friends faith
    Старым друзьям не нужно предисловие. | Old friends need no preface. |  | own |  | friends
    Друга можно считать шедевром природы. | A friend may well be reckoned the masterpiece of nature. | Ralph Waldo Emerson | free? | Friendship | friends
    Не спеши выбирать друга, а менять не спеши ещё больше. | Be slow in choosing a friend, slower in changing. | Benjamin Franklin | free? | Poor Richard’s Almanack, 1735 | friends
    Кто убирает из жизни дружбу, тот гасит солнце. | They seem to take the sun out of the world who take friendship out of life. | Cicero | free? | Laelius de amicitia, 47 | friends
    Птице гнездо, пауку паутина, человеку дружба. | The bird a nest, the spider a web, man friendship. | William Blake | free? | The Marriage of Heaven and Hell | friends
    Друг — это тишина, в которой не неловко. | A friend is a silence that isn’t awkward. |  | own |  | friends
    Спор — это и есть настоящая дружба. | Opposition is true friendship. | William Blake | free? | The Marriage of Heaven and Hell | friends irony
    Напиши тому, о ком сейчас вспомнилось. | Write to the one who just came to mind. |  | own |  | friends
    Выдох длиннее вдоха. С этого и начни. | Make the breath out longer than the breath in. Start there. |  | own |  | calm night
    Плечи вниз. Челюсть мягче. Вот так. | Shoulders down. Jaw soft. There you go. |  | own |  | calm night
    Тревога громкая, но не всегда права. | Anxiety is loud, but not always right. |  | own |  | calm
    Плохой день не делает плохой всю жизнь. | A bad day does not make a bad life. |  | own |  | calm
    Не всё нужно чинить сегодня. | Not everything needs fixing today. |  | own |  | calm night
    Чувство пройдёт быстрее, если его назвать. | A feeling passes sooner once it has a name. |  | own |  | calm
    Мысль — это гость. Не каждую надо кормить ужином. | A thought is a guest. Not every one needs dinner. |  | own |  | calm
    Сначала вода и сон. Потом выводы. | Water and sleep first. Conclusions later. |  | own |  | calm night
    Просить о помощи — тоже навык. | Asking for help is a skill, too. |  | own |  | calm worth
    Твой темп никого не обгоняет. И не должен. | Your pace isn’t overtaking anyone. It needn’t. |  | own |  | calm worth
    Ты не черновик. | You are not a draft. |  | own |  | worth
    Твоя цена не падает, когда падает настроение. | Your worth doesn’t drop when your mood does. |  | own |  | worth
    Тебя не стало меньше оттого, что кто-то не разглядел. | You are no smaller because someone failed to look. |  | own |  | heartbreak worth
    Уверенность приходит после шага, а не перед ним. | Confidence comes after the step, not before it. |  | own |  | worth courage
    Твоя странность — это подпись. | Your oddness is your signature. |  | own |  | worth
    Голос не обязан быть громким, чтобы быть твоим. | A voice needn’t be loud to be yours. |  | own |  | worth
    Границы — это дверь с ручкой изнутри. | Boundaries are a door with the handle inside. |  | own |  | calm worth
    Сравнивать себя с лентой — мерить рост по облакам. | Comparing yourself to a feed is measuring your height by the clouds. |  | own |  | worth
    Комплимент можно просто взять. | You can simply take the compliment. |  | own |  | joy worth
    У зеркала нет твоей биографии. | The mirror doesn’t know your story. |  | own |  | worth
    Сегодня точно было что-то смешное. Вспомни. | Something was funny today. Remember it. |  | own |  | joy night
    Радость не просит пропуска. | Joy asks for no pass. |  | own |  | joy
    Улыбка — самый короткий отпуск. | A smile is the shortest holiday. |  | own |  | joy
    Жизнь иногда подмигивает. Подмигни в ответ. | Life winks sometimes. Wink back. |  | own |  | joy
    Танцуй на кухне. Там лучший зал. | Dance in the kitchen. It’s the best hall in town. |  | own |  | joy
    Солнце не спрашивает, есть ли у тебя планы. | The sun doesn’t ask if you have plans. |  | own |  | joy calm
    Хорошие новости ходят тихо. Прислушайся. | Good news walks quietly. Listen. |  | own |  | joy
    Всё ещё может стать хорошо. Даже к ужину. | It can still turn out well. Even by dinner. |  | own |  | joy calm
    Луна тоже не всегда целая. И светит. | The moon isn’t always whole either. It still shines. |  | own |  | worth night
    Ночь никого не торопит. | The night hurries no one. |  | own |  | calm night
    День закончен. Он больше ничего от тебя не хочет. | The day is over. It wants nothing more from you. |  | own |  | calm night
    Сон распутывает клубок забот. | Sleep knits up the ravell’d sleave of care. | William Shakespeare | free? | Macbeth, II.2 | night
    Сон — это доверие миру на восемь часов. | Sleep is trusting the world for eight hours. |  | own |  | calm night
    Выключи свет. Звёзды подхватят. | Switch off the light. The stars will take over. |  | own |  | night
    Завтра начнётся само. | Tomorrow will start by itself. |  | own |  | calm night
    Всё, что не успелось, умеет ждать. | Whatever didn’t get done knows how to wait. |  | own |  | calm night
    Оставь одну мысль на подоконнике. Утром заберёшь. | Leave one thought on the windowsill. Pick it up in the morning. |  | own |  | calm night
    Ночь наполнится музыкой, а заботы свернут шатры. | The night shall be filled with music, and the cares shall fold their tents. | Henry Wadsworth Longfellow | free? | The Day is Done | art night
    Гений — это один процент вдохновения и девяносто девять пота. | Genius is one percent inspiration and ninety-nine percent perspiration. | Thomas Edison | free? | Harper’s Monthly, 1932 | drive success
    Успех — это когда утром не хочется сбежать. | Success is when you don’t want to run away in the morning. |  | own |  | joy success
    Секрет успеха — в верности цели. | The secret of success is constancy to purpose. | Benjamin Disraeli | free? | speech, 1872 | drive success
    Готово лучше, чем гениально, но никогда. | Done beats brilliant but never. |  | own |  | drive success irony
    """
}
