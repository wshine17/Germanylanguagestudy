import Foundation

/// Curated offline A1–B1 German decks and vocabulary cards with verified gender, plural,
/// IPA pronunciation, natural example sentences, and Chinese + English translations.
public enum CurriculumVocab {
    public static let defaultDecks: [Deck] = [
        Deck(
            id: "alltag",
            name: "日常问候与基础",
            germanTitle: "Alltag & Begrüßung",
            subtitle: "初次见面、时间表达与最核心的高频生存词",
            symbolName: "sun.horizon",
            level: .a1
        ),
        Deck(
            id: "essen",
            name: "咖啡馆与饮食",
            germanTitle: "Kaffee & Küche",
            subtitle: "面包房点单、超市食材与餐厅高频名词",
            symbolName: "cup.and.saucer",
            level: .a1
        ),
        Deck(
            id: "stadt",
            name: "城市与铁路出行",
            germanTitle: "Stadt & Bahn",
            subtitle: "德铁 DB、地铁换乘、问路与城市地标",
            symbolName: "tram",
            level: .a1
        ),
        Deck(
            id: "wohnen",
            name: "租房与居家生活",
            germanTitle: "Wohnung & Zuhause",
            subtitle: "找房看房、家具家电、垃圾分类与物业沟通",
            symbolName: "house",
            level: .a2
        ),
        Deck(
            id: "arbeit",
            name: "学习与职场工程",
            germanTitle: "Studium & Beruf",
            subtitle: "高校科研、会议讨论、简历面试与工程办公",
            symbolName: "laptopcomputer",
            level: .a2
        ),
        Deck(
            id: "gesundheit",
            name: "健康与就医表达",
            germanTitle: "Körper & Gesundheit",
            subtitle: "预约诊所、描述症状、药房购药与身心状态",
            symbolName: "heart.text.square",
            level: .a2
        ),
        Deck(
            id: "verben",
            name: "高频核心动词",
            germanTitle: "Kernverben & Bewegung",
            subtitle: "日常高频动词、可分动词与固定格搭配",
            symbolName: "arrow.triangle.branch",
            level: .a2
        ),
        Deck(
            id: "b1_ausdruck",
            name: "B1 进阶与地道表达",
            germanTitle: "Diskurs & Alltag B1",
            subtitle: "观点论证、从句连接词、职场与德国文化高频词",
            symbolName: "sparkles",
            level: .b1
        ),
        Deck(
            id: "goethe_a1",
            name: "歌德 A1 全频词库",
            germanTitle: "Goethe-Wortschatz A1",
            subtitle: "歌德学院 A1 核心词频全覆盖，每日自动推送新词",
            symbolName: "1.circle",
            level: .a1
        ),
        Deck(
            id: "goethe_a2",
            name: "歌德 A2 全频词库",
            germanTitle: "Goethe-Wortschatz A2",
            subtitle: "歌德学院 A2 进阶高频词汇与例句",
            symbolName: "2.circle",
            level: .a2
        ),
        Deck(
            id: "goethe_b1",
            name: "歌德 B1 考级词库",
            germanTitle: "Goethe-Wortschatz B1",
            subtitle: "约 1,800 词完整歌德 B1 考级与日常流利词库",
            symbolName: "3.circle",
            level: .b1
        ),
        Deck(
            id: "goethe_b2",
            name: "歌德 B2 高阶词库",
            germanTitle: "Goethe-Wortschatz B2",
            subtitle: "约 1,900 词 B2 职场、新闻与专业讨论高频词",
            symbolName: "4.circle",
            level: .b2
        ),
        Deck(
            id: "goethe_c1c2",
            name: "歌德 C1–C2 学术词库",
            germanTitle: "Wortschatz C1–C2",
            subtitle: "675 个高阶学术、论证与母语级德语精词",
            symbolName: "graduationcap",
            level: .c1
        )
    ]

    public static var defaultCards: [VocabCard] {
        let baseDate = Date(timeIntervalSince1970: 1_766_880_000)
        return rawEntries.enumerated().map { idx, e in
            VocabCard(
                id: "core_\(e.deck)_\(String(format: "%03d", idx + 1))",
                deckId: e.deck,
                german: e.de,
                gender: e.gender,
                plural: e.plural,
                partOfSpeech: e.pos,
                ipa: e.ipa,
                chinese: e.zh,
                english: e.en,
                exampleDE: e.exDE,
                exampleZH: e.exZH,
                exampleEN: e.exEN,
                grammarNote: e.note,
                level: e.level,
                tags: e.tags,
                fsrs: FSRSProgress(state: .new, dueDate: baseDate),
                isCustom: false,
                createdAt: baseDate
            )
        }
    }

    private struct RawEntry {
        let deck: String
        let de: String
        let gender: GermanGender
        let plural: String
        let pos: PartOfSpeech
        let ipa: String
        let zh: String
        let en: String
        let exDE: String
        let exZH: String
        let exEN: String
        let note: String
        let level: CEFRLevel
        let tags: [String]
    }

    private static let rawEntries: [RawEntry] = [
        // MARK: - 1. Alltag & Begrüßung (A1)
        RawEntry(deck: "alltag", de: "Tag", gender: .masculine, plural: "die Tage", pos: .noun, ipa: "/taːk/", zh: "天；白昼", en: "day", exDE: "Guten Tag! Wie geht es Ihnen heute?", exZH: "您好！您今天过得怎么样？", exEN: "Good day! How are you today?", note: "时间类名词大多为阳性 der；问候用第四格 Guten Tag。", level: .a1, tags: ["时间", "问候"]),
        RawEntry(deck: "alltag", de: "Morgen", gender: .masculine, plural: "die Morgen", pos: .noun, ipa: "/ˈmɔʁɡn̩/", zh: "早晨；上午", en: "morning", exDE: "Am Morgen trinke ich zuerst einen starken Kaffee.", exZH: "早晨我先喝一杯浓咖啡。", exEN: "In the morning I first drink a strong coffee.", note: "一日时段（Morgen, Mittag, Abend）均为阳性，但 die Nacht 是阴性！", level: .a1, tags: ["时间"]),
        RawEntry(deck: "alltag", de: "Abend", gender: .masculine, plural: "die Abende", pos: .noun, ipa: "/ˈaːbn̩t/", zh: "晚上；傍晚", en: "evening", exDE: "Heute Abend kochen wir zusammen Pasta.", exZH: "今天晚上我们一起煮意面。", exEN: "Tonight we are cooking pasta together.", note: "am Abend（在晚上），heute Abend（今晚）。", level: .a1, tags: ["时间"]),
        RawEntry(deck: "alltag", de: "Nacht", gender: .feminine, plural: "die Nächte", pos: .noun, ipa: "/naxt/", zh: "夜晚", en: "night", exDE: "In der Nacht ist die Straße sehr ruhig.", exZH: "夜里街道非常安静。", exEN: "At night the street is very quiet.", note: "经典例外：Morgen/Abend 用 am，唯有 Nacht 用 in der Nacht。", level: .a1, tags: ["时间", "高频例外"]),
        RawEntry(deck: "alltag", de: "Zeit", gender: .feminine, plural: "die Zeiten", pos: .noun, ipa: "/tsaɪ̯t/", zh: "时间", en: "time", exDE: "Hast du morgen Nachmittag kurz Zeit?", exZH: "你明天下午有一点时间吗？", exEN: "Do you have a moment tomorrow afternoon?", note: "固定搭配：Zeit haben（有时间）、keine Zeit haben（没时间）。", level: .a1, tags: ["时间"]),
        RawEntry(deck: "alltag", de: "Woche", gender: .feminine, plural: "die Wochen", pos: .noun, ipa: "/ˈvɔxə/", zh: "周；星期", en: "week", exDE: "Nächste Woche fahre ich für drei Tage nach Berlin.", exZH: "下周我去柏林待三天。", exEN: "Next week I am going to Berlin for three days.", note: "-e 结尾名词多为阴性 die；nächste Woche 不需要介词。", level: .a1, tags: ["时间"]),
        RawEntry(deck: "alltag", de: "Wochenende", gender: .neuter, plural: "die Wochenenden", pos: .noun, ipa: "/ˈvɔxn̩ˌʔɛndə/", zh: "周末", en: "weekend", exDE: "Am Wochenende machen wir einen Ausflug an den See.", exZH: "周末我们去湖边郊游。", exEN: "On the weekend we are taking a trip to the lake.", note: "复合名词词性由最后一个词决定：das Ende → das Wochenende。", level: .a1, tags: ["复合词", "时间"]),
        RawEntry(deck: "alltag", de: "Name", gender: .masculine, plural: "die Namen", pos: .noun, ipa: "/ˈnaːmə/", zh: "名字；姓名", en: "name", exDE: "Mein Name ist Lukas, und wie heißen Sie?", exZH: "我叫卢卡斯，请问您怎么称呼？", exEN: "My name is Lukas, and what is your name?", note: "弱变化名词（n-Deklination）：单数第四/三格加 -n（den Namen）。", level: .a1, tags: ["自我介绍"]),
        RawEntry(deck: "alltag", de: "Sprache", gender: .feminine, plural: "die Sprachen", pos: .noun, ipa: "/ˈʃpʁaːxə/", zh: "语言", en: "language", exDE: "Deutsch ist eine sehr logische Sprache.", exZH: "德语是一门非常讲逻辑的语言。", exEN: "German is a very logical language.", note: "搭配动词 sprechen（说某种语言）：Ich spreche Deutsch und Englisch。", level: .a1, tags: ["学习"]),
        RawEntry(deck: "alltag", de: "Wort", gender: .neuter, plural: "die Wörter / die Worte", pos: .noun, ipa: "/vɔʁt/", zh: "单词；话语", en: "word", exDE: "Ich lerne jeden Tag fünfzehn neue Wörter.", exZH: "我每天学习十五个新单词。", exEN: "I learn fifteen new words every day.", note: "复数区分：die Wörter 指孤立单词，die Worte 指成段话语。", level: .a1, tags: ["学习"]),
        RawEntry(deck: "alltag", de: "Frage", gender: .feminine, plural: "die Fragen", pos: .noun, ipa: "/ˈfʁaːɡə/", zh: "问题；疑问", en: "question", exDE: "Entschuldigung, ich habe eine kurze Frage.", exZH: "打扰一下，我有一个简短的问题。", exEN: "Excuse me, I have a quick question.", note: "常用搭配：eine Frage stellen（提出一个问题）。", level: .a1, tags: ["沟通"]),
        RawEntry(deck: "alltag", de: "Antwort", gender: .feminine, plural: "die Antworten", pos: .noun, ipa: "/ˈantvɔʁt/", zh: "回答；答复", en: "answer", exDE: "Vielen Dank für Ihre schnelle Antwort!", exZH: "非常感谢您的迅速回复！", exEN: "Many thanks for your quick reply!", note: "虽含 Wort（das），但 Antwort 是阴性 die，邮件结尾高频。", level: .a1, tags: ["沟通", "邮件"]),
        RawEntry(deck: "alltag", de: "Termin", gender: .masculine, plural: "die Termine", pos: .noun, ipa: "/tɛʁˈmiːn/", zh: "预约；日程", en: "appointment", exDE: "Ich möchte gern einen Termin für Dienstag vereinbaren.", exZH: "我想预约周二的时间。", exEN: "I would like to schedule an appointment for Tuesday.", note: "德国生活绝对核心词：einen Termin vereinbaren / absagen（预约/取消）。", level: .a1, tags: ["办事", "核心词"]),
        RawEntry(deck: "alltag", de: "Freund", gender: .masculine, plural: "die Freunde", pos: .noun, ipa: "/fʁɔʏ̯nt/", zh: "朋友；男朋友", en: "friend / boyfriend", exDE: "Ein Freund von mir wohnt in München.", exZH: "我的一个朋友住在慕尼黑。", exEN: "A friend of mine lives in Munich.", note: "注意区分：mein Freund 常指男朋友，普通朋友常说 ein Freund von mir。", level: .a1, tags: ["社交"]),
        RawEntry(deck: "alltag", de: "Freundin", gender: .feminine, plural: "die Freundinnen", pos: .noun, ipa: "/ˈfʁɔʏ̯ndɪn/", zh: "女性朋友；女朋友", en: "female friend / girlfriend", exDE: "Meine Freundin lernt ebenfalls Deutsch.", exZH: "我的女朋友也在学德语。", exEN: "My girlfriend is also learning German.", note: "-in 结尾阴性名词复数统一变 -innen。", level: .a1, tags: ["社交"]),
        RawEntry(deck: "alltag", de: "Entschuldigung", gender: .feminine, plural: "die Entschuldigungen", pos: .noun, ipa: "/ɛntˈʃʊldɪɡʊŋ/", zh: "抱歉；打扰一下", en: "excuse me / apology", exDE: "Entschuldigung, ist dieser Platz noch frei?", exZH: "不好意思，这个座位还空着吗？", exEN: "Excuse me, is this seat still free?", note: "-ung 结尾 100% 为阴性 die；日常问路、搭话万能起手式。", level: .a1, tags: ["礼貌", "-ung铁律"]),
        RawEntry(deck: "alltag", de: "gern", gender: .none, plural: "", pos: .adverb, ipa: "/ɡɛʁn/", zh: "乐意；喜欢（做某事）", en: "gladly / like to", exDE: "Ich lese abends sehr gern deutsche Kurzgeschichten.", exZH: "我晚上非常喜欢读德语短篇故事。", exEN: "I very much enjoy reading German short stories in the evening.", note: "德语表达“喜欢做某事”用 动词 + gern（比较级 lieber，最高级 am liebsten）。", level: .a1, tags: ["高频副词"]),
        RawEntry(deck: "alltag", de: "natürlich", gender: .none, plural: "", pos: .adverb, ipa: "/naˈtyːɐ̯lɪç/", zh: "当然；自然地", en: "of course / naturally", exDE: "Kannst du mir kurz helfen? — Ja, natürlich!", exZH: "你能帮我一下吗？——好的，当然！", exEN: "Can you help me briefly? — Yes, of course!", note: "口语中与 klar、selbstverständlich 同为高情商肯定回应。", level: .a1, tags: ["口语"]),
        RawEntry(deck: "alltag", de: "vielleicht", gender: .none, plural: "", pos: .adverb, ipa: "/fiˈlaɪ̯çt/", zh: "也许；可能", en: "maybe / perhaps", exDE: "Vielleicht regnet es am Nachmittag.", exZH: "下午也许会下雨。", exEN: "Maybe it will rain in the afternoon.", note: "放句首时动词紧跟在第二位（V2 语序）：Vielleicht regnet es。", level: .a1, tags: ["语序"]),
        RawEntry(deck: "alltag", de: "genau", gender: .none, plural: "", pos: .adverb, ipa: "/ɡəˈnaʊ̯/", zh: "正是；准确地", en: "exactly / precise", exDE: "Genau, das meinte ich!", exZH: "没错，我就是这个意思！", exEN: "Exactly, that is what I meant!", note: "德国人日常对话最高频附和词，相当于英语的 Exactly / Right。", level: .a1, tags: ["口语"]),

        // MARK: - 2. Kaffee & Küche (A1)
        RawEntry(deck: "essen", de: "Brot", gender: .neuter, plural: "die Brote", pos: .noun, ipa: "/bʁoːt/", zh: "面包", en: "bread", exDE: "In Deutschland gibt es über dreihundert Sorten Brot.", exZH: "德国有三百多种面包。", exEN: "In Germany there are over three hundred kinds of bread.", note: "德国饮食灵魂：Vollkornbrot（全麦面包）、Sauerteigbrot（酸面包）。", level: .a1, tags: ["饮食", "文化"]),
        RawEntry(deck: "essen", de: "Brötchen", gender: .neuter, plural: "die Brötchen", pos: .noun, ipa: "/ˈbʁøːtçən/", zh: "小圆面包", en: "bread roll", exDE: "Ich hätte gern zwei knusprige Brötchen zum Mitnehmen.", exZH: "我想要两个酥脆的小面包带走。", exEN: "I would like two crispy bread rolls to go.", note: "-chen 指小后缀 100% 中性 das，单复数同形！", level: .a1, tags: ["-chen铁律", "点单"]),
        RawEntry(deck: "essen", de: "Bäckerei", gender: .feminine, plural: "die Bäckereien", pos: .noun, ipa: "/bɛkəˈʁaɪ̯/", zh: "面包房", en: "bakery", exDE: "Die Bäckerei an der Ecke öffnet schon um sechs Uhr.", exZH: "街角的面包房六点就开门了。", exEN: "The bakery on the corner opens as early as six o'clock.", note: "-ei 结尾表示店铺/场所的名词均为阴性 die。", level: .a1, tags: ["-ei规律", "点单"]),
        RawEntry(deck: "essen", de: "Kaffee", gender: .masculine, plural: "die Kaffees", pos: .noun, ipa: "/ˈkafe/", zh: "咖啡", en: "coffee", exDE: "Einen Kaffee mit Hafermilch, bitte.", exZH: "请来一杯燕麦奶咖啡。", exEN: "One coffee with oat milk, please.", note: "大多数热饮/酒类为阳性 der（der Kaffee, der Tee, der Wein），例外：das Bier, das Wasser。", level: .a1, tags: ["饮品", "点单"]),
        RawEntry(deck: "essen", de: "Wasser", gender: .neuter, plural: "die Wässer", pos: .noun, ipa: "/ˈvasɐ/", zh: "水", en: "water", exDE: "Ein stilles Wasser oder mit Kohlensäure?", exZH: "要无气水还是气泡水？", exEN: "Still water or sparkling?", note: "德国餐厅点水必问：still（无气）还是 mit Sprudel / Kohlensäure（带气）。", level: .a1, tags: ["饮品", "点单"]),
        RawEntry(deck: "essen", de: "Milch", gender: .feminine, plural: "—", pos: .noun, ipa: "/mɪlç/", zh: "牛奶", en: "milk", exDE: "Wir müssen noch frische Milch kaufen.", exZH: "我们还需要买新鲜牛奶。", exEN: "We still need to buy fresh milk.", note: "不可数名词；Hafermilch（燕麦奶）、Vollmilch（全脂奶）。", level: .a1, tags: ["超市"]),
        RawEntry(deck: "essen", de: "Käse", gender: .masculine, plural: "die Käse", pos: .noun, ipa: "/ˈkɛːzə/", zh: "奶酪", en: "cheese", exDE: "Ein Brötchen mit Käse und Tomate, bitte.", exZH: "请来一个奶酪番茄小面包。", exEN: "A roll with cheese and tomato, please.", note: "虽以 -e 结尾，但 Käse 是经典阳性例外（der Käse）。", level: .a1, tags: ["高频例外", "饮食"]),
        RawEntry(deck: "essen", de: "Apfel", gender: .masculine, plural: "die Äpfel", pos: .noun, ipa: "/ˈapfl̩/", zh: "苹果", en: "apple", exDE: "Die roten Äpfel aus der Region schmecken besonders süß.", exZH: "本地产的红苹果味道格外甜。", exEN: "The red apples from the region taste especially sweet.", note: "复数变音：a → ä（die Äpfel）。", level: .a1, tags: ["超市"]),
        RawEntry(deck: "essen", de: "Gemüse", gender: .neuter, plural: "—", pos: .noun, ipa: "/ɡəˈmyːzə/", zh: "蔬菜（总称）", en: "vegetables", exDE: "Auf dem Wochenmarkt kaufe ich immer frisches Gemüse.", exZH: "我总在集市上买新鲜蔬菜。", exEN: "At the weekly market I always buy fresh vegetables.", note: "Ge- 开头的集合名词常为中性 das（如 das Gemüse, das Gebäck）。", level: .a1, tags: ["Ge-规律", "超市"]),
        RawEntry(deck: "essen", de: "Obst", gender: .neuter, plural: "—", pos: .noun, ipa: "/oːpst/", zh: "水果（总称）", en: "fruit", exDE: "Zum Frühstück esse ich gern Joghurt mit Obst.", exZH: "早餐我喜欢吃酸奶配水果。", exEN: "For breakfast I like eating yogurt with fruit.", note: "集合不可数名词，永远用单数中性 das Obst。", level: .a1, tags: ["超市"]),
        RawEntry(deck: "essen", de: "Frühstück", gender: .neuter, plural: "die Frühstücke", pos: .noun, ipa: "/ˈfʁyːʃtʏk/", zh: "早餐", en: "breakfast", exDE: "Das Frühstück ist im Hotelpreis inbegriffen.", exZH: "早餐已包含在酒店房费中。", exEN: "Breakfast is included in the hotel price.", note: "三餐皆中性：das Frühstück, das Mittagessen, das Abendessen。", level: .a1, tags: ["饮食"]),
        RawEntry(deck: "essen", de: "Speisekarte", gender: .feminine, plural: "die Speisekarten", pos: .noun, ipa: "/ˈʃpaɪ̯zəˌkaʁtə/", zh: "菜单", en: "menu", exDE: "Könnten wir bitte die Speisekarte haben?", exZH: "请问可以给我们看一下菜单吗？", exEN: "Could we please have the menu?", note: "复合词：die Speise（菜肴）+ die Karte（卡片）→ 阴性 die。", level: .a1, tags: ["餐厅"]),
        RawEntry(deck: "essen", de: "Rechnung", gender: .feminine, plural: "die Rechnungen", pos: .noun, ipa: "/ˈʁɛçnʊŋ/", zh: "账单；发票", en: "bill / invoice", exDE: "Zahlen, bitte! Die Rechnung geht heute auf mich.", exZH: "麻烦结账！今天的账单我来付。", exEN: "Check, please! The bill is on me today.", note: "-ung 结尾 100% 阴性；德国结账常被问 Zusammen oder getrennt?（合付还是分开付）。", level: .a1, tags: ["-ung铁律", "餐厅"]),
        RawEntry(deck: "essen", de: "Trinkgeld", gender: .neuter, plural: "die Trinkgelder", pos: .noun, ipa: "/ˈtʁɪŋkˌɡɛlt/", zh: "小费", en: "tip", exDE: "Machen wir fünfundzwanzig Euro — stimmt so!", exZH: "凑整二十五欧吧——不用找了！", exEN: "Let's make it twenty-five euros — keep the change!", note: "das Geld → das Trinkgeld；德国餐厅通常给 5%–10% 并直接报凑整金额。", level: .a2, tags: ["文化", "餐厅"]),
        RawEntry(deck: "essen", de: "Kasse", gender: .feminine, plural: "die Kassen", pos: .noun, ipa: "/ˈkasə/", zh: "收银台", en: "checkout / register", exDE: "An der Kasse kann man auch kontaktlos mit Karte zahlen.", exZH: "在收银台也可以非接触刷卡支付。", exEN: "At the checkout you can also pay contactless by card.", note: "超市高频：Kasse zwei öffnet gleich（二号收银台马上开放）。", level: .a1, tags: ["超市"]),
        RawEntry(deck: "essen", de: "Tüte", gender: .feminine, plural: "die Tüten", pos: .noun, ipa: "/ˈtyːtə/", zh: "购物袋", en: "shopping bag", exDE: "Brauchen Sie eine Tüte? — Nein danke, ich habe meinen Rucksack.", exZH: "您需要袋子吗？——不用谢谢，我带了双肩包。", exEN: "Do you need a bag? — No thanks, I have my backpack.", note: "德国超市购物袋需另付费，自带布袋（Stoffbeutel）非常普遍。", level: .a1, tags: ["超市"]),
        RawEntry(deck: "essen", de: "Pfand", gender: .neuter, plural: "die Pfänder", pos: .noun, ipa: "/pfant/", zh: "瓶子押金（回收制度）", en: "bottle deposit", exDE: "Vergiss nicht, die leeren Flaschen am Pfandautomaten abzugeben.", exZH: "别忘了把空瓶子放到超市回收机里退押金。", exEN: "Don't forget to return the empty bottles at the deposit machine.", note: "德国生活必备概念：塑料瓶一般 0.25€ 押金，玻璃啤酒瓶 0.08€。", level: .a2, tags: ["文化", "超市"]),
        RawEntry(deck: "essen", de: "lecker", gender: .none, plural: "", pos: .adjective, ipa: "/ˈlɛkɐ/", zh: "美味的；好吃的", en: "delicious", exDE: "Der Apfelkuchen hier ist unglaublich lecker.", exZH: "这里的苹果派好吃极了。", exEN: "The apple cake here is unbelievably delicious.", note: "可作表语（Das schmeckt lecker）或定语（ein leckerer Kuchen）。", level: .a1, tags: ["饮食"]),

        // MARK: - 3. Stadt & Bahn (A1–A2)
        RawEntry(deck: "stadt", de: "Bahnhof", gender: .masculine, plural: "die Bahnhöfe", pos: .noun, ipa: "/ˈbaːnˌhoːf/", zh: "火车站", en: "train station", exDE: "Der Hauptbahnhof liegt nur zehn Minuten zu Fuß entfernt.", exZH: "中央火车站步行只需十分钟。", exEN: "The main train station is only ten minutes away on foot.", note: "der Hof → der Bahnhof；Hauptbahnhof 缩写为 Hbf。", level: .a1, tags: ["德铁", "出行"]),
        RawEntry(deck: "stadt", de: "Zug", gender: .masculine, plural: "die Züge", pos: .noun, ipa: "/tsuːk/", zh: "火车；列车", en: "train", exDE: "Unser Zug nach Frankfurt fährt pünktlich von Gleis vier ab.", exZH: "我们去法兰克福的火车准点从四号站台发车。", exEN: "Our train to Frankfurt departs on time from platform four.", note: "复数变音 u → ü；搭配：mit dem Zug fahren（乘火车）。", level: .a1, tags: ["德铁"]),
        RawEntry(deck: "stadt", de: "Gleis", gender: .neuter, plural: "die Gleise", pos: .noun, ipa: "/ɡlaɪ̯s/", zh: "铁轨；站台轨道号", en: "platform / track", exDE: "Achtung! Der ICE nach Köln fährt heute von Gleis zwölf.", exZH: "请注意！开往科隆的 ICE 今日改在十二号站台发车。", exEN: "Attention! The ICE to Cologne departs from track twelve today.", note: "德国车站广播最高频词，注意 Gleiswechsel（临时换站台）。", level: .a1, tags: ["德铁", "听力高频"]),
        RawEntry(deck: "stadt", de: "Fahrkarte", gender: .feminine, plural: "die Fahrkarten", pos: .noun, ipa: "/ˈfaːɐ̯ˌkaʁtə/", zh: "车票", en: "ticket", exDE: "Die Fahrkarten, bitte! — Hier ist mein Deutschlandticket.", exZH: "请出示车票！——这是我的德国通票。", exEN: "Tickets, please! — Here is my Deutschlandticket.", note: "口语中也常用 das Ticket。", level: .a1, tags: ["德铁"]),
        RawEntry(deck: "stadt", de: "Verspätung", gender: .feminine, plural: "die Verspätungen", pos: .noun, ipa: "/fɛɐ̯ˈʃpɛːtʊŋ/", zh: "晚点；延误", en: "delay", exDE: "Der Zug hat voraussichtlich fünfzehn Minuten Verspätung.", exZH: "这趟列车预计晚点十五分钟。", exEN: "The train is expected to have a fifteen-minute delay.", note: "-ung 结尾 100% 阴性；乘坐德铁必听广播词。", level: .a2, tags: ["-ung铁律", "德铁"]),
        RawEntry(deck: "stadt", de: "Anschluss", gender: .masculine, plural: "die Anschlüsse", pos: .noun, ipa: "/ˈanʃlʊs/", zh: "换乘衔接班次；接口", en: "connection", exDE: "Erreichen wir unseren Anschluss in Mannheim noch?", exZH: "我们在曼海姆还能赶上换乘列车吗？", exEN: "Will we still catch our connection in Mannheim?", note: "搭配：den Anschluss verpassen（错过换乘）、Anschlusszug（接驳列车）。", level: .b1, tags: ["德铁"]),
        RawEntry(deck: "stadt", de: "Haltestelle", gender: .feminine, plural: "die Haltestellen", pos: .noun, ipa: "/ˈhaltəˌʃtɛlə/", zh: "公交/电车站", en: "bus / tram stop", exDE: "Die nächste Haltestelle ist direkt vor der Universität.", exZH: "下一站就在大学正门前。", exEN: "The next stop is right in front of the university.", note: "公交/电车用 die Haltestelle，火车用 der Bahnhof。", level: .a1, tags: ["出行"]),
        RawEntry(deck: "stadt", de: "U-Bahn", gender: .feminine, plural: "die U-Bahnen", pos: .noun, ipa: "/ˈuːˌbaːn/", zh: "地铁", en: "subway / underground", exDE: "Mit der U-Bahn brauche ich nur zwölf Minuten ins Zentrum.", exZH: "坐地铁到市中心我只需要十二分钟。", exEN: "By subway I only need twelve minutes to the city center.", note: "Untergrundbahn 缩写；同理 S-Bahn（城铁）、Straßenbahn（有轨电车）均为阴性 die。", level: .a1, tags: ["出行"]),
        RawEntry(deck: "stadt", de: "Fahrrad", gender: .neuter, plural: "die Fahrräder", pos: .noun, ipa: "/ˈfaːɐ̯ˌʁaːt/", zh: "自行车", en: "bicycle", exDE: "Viele Studierende fahren das ganze Jahr über mit dem Fahrrad.", exZH: "很多大学生一整年都骑自行车通勤。", exEN: "Many students ride a bicycle all year round.", note: "das Rad → das Fahrrad；注意城市里的 Fahrradweg（自行车道）切勿误走！", level: .a1, tags: ["出行", "文化"]),
        RawEntry(deck: "stadt", de: "Straße", gender: .feminine, plural: "die Straßen", pos: .noun, ipa: "/ˈʃtʁaːsə/", zh: "街道；马路", en: "street", exDE: "Gehen Sie diese Straße geradeaus und dann links.", exZH: "您沿着这条街直走，然后向左拐。", exEN: "Go straight down this street and then left.", note: "长元音 a 后使用 ß（而非 ss），地址中常缩写为 Str.。", level: .a1, tags: ["问路"]),
        RawEntry(deck: "stadt", de: "Ampel", gender: .feminine, plural: "die Ampeln", pos: .noun, ipa: "/ˈampl̩/", zh: "红绿灯", en: "traffic light", exDE: "An der zweiten Ampel biegen Sie bitte rechts ab.", exZH: "请在第二个红绿灯处右转。", exEN: "At the second traffic light please turn right.", note: "德国人极遵守行人红绿灯，哪怕无车也会等绿灯。", level: .a1, tags: ["问路", "文化"]),
        RawEntry(deck: "stadt", de: "Brücke", gender: .feminine, plural: "die Brücken", pos: .noun, ipa: "/ˈbʁʏkə/", zh: "桥", en: "bridge", exDE: "Über die Brücke gelangt man direkt in die Altstadt.", exZH: "过了桥就能直接进入老城区。", exEN: "Across the bridge you get straight into the old town.", note: "搭配两格介词 über：über die Brücke（穿过桥，第四格动态）。", level: .a2, tags: ["问路"]),
        RawEntry(deck: "stadt", de: "Flughafen", gender: .masculine, plural: "die Flughäfen", pos: .noun, ipa: "/ˈfluːkˌhaːfn̩/", zh: "机场", en: "airport", exDE: "Die S-Bahn fährt direkt zum Flughafen.", exZH: "城铁直达机场。", exEN: "The S-Bahn goes directly to the airport.", note: "der Hafen（港口）→ der Flughafen（空港）。", level: .a1, tags: ["出行"]),
        RawEntry(deck: "stadt", de: "Ausgang", gender: .masculine, plural: "die Ausgänge", pos: .noun, ipa: "/ˈaʊ̯sˌɡaŋ/", zh: "出口", en: "exit", exDE: "Der Ausgang Richtung Marktplatz ist auf der linken Seite.", exZH: "通往集市广场方向的出口在左侧。", exEN: "The exit toward the market square is on the left side.", note: "反义词：der Eingang（入口）；Notausgang（紧急出口）。", level: .a1, tags: ["标识"]),
        RawEntry(deck: "stadt", de: "Richtung", gender: .feminine, plural: "die Richtungen", pos: .noun, ipa: "/ˈʁɪçtʊŋ/", zh: "方向", en: "direction", exDE: "Fährt dieser Bus in Richtung Hauptbahnhof?", exZH: "这班公交车是开往中央火车站方向的吗？", exEN: "Does this bus go in the direction of the main station?", note: "-ung 结尾 100% 阴性；问路万能句型：in Richtung + 地点。", level: .a2, tags: ["-ung铁律", "问路"]),
        RawEntry(deck: "stadt", de: "geradeaus", gender: .none, plural: "", pos: .adverb, ipa: "/ɡəˈʁaːdəˌaʊ̯s/", zh: "笔直向前", en: "straight ahead", exDE: "Immer geradeaus, bis Sie die Kirche sehen.", exZH: "一直往前走，直到看到教堂。", exEN: "Keep going straight until you see the church.", note: "问路三件套：geradeaus（直行）、links（左）、rechts（右）。", level: .a1, tags: ["问路"]),

        // MARK: - 4. Wohnung & Zuhause (A2)
        RawEntry(deck: "wohnen", de: "Wohnung", gender: .feminine, plural: "die Wohnungen", pos: .noun, ipa: "/ˈvoːnʊŋ/", zh: "公寓；住房", en: "apartment", exDE: "Unsere Wohnung hat zwei helle Zimmer und einen kleinen Balkon.", exZH: "我们的公寓有两间明亮的房间和一个小阳台。", exEN: "Our apartment has two bright rooms and a small balcony.", note: "-ung 结尾 100% 阴性；找房常见 WG（Wohngemeinschaft 合租）。", level: .a1, tags: ["-ung铁律", "租房"]),
        RawEntry(deck: "wohnen", de: "Miete", gender: .feminine, plural: "die Mieten", pos: .noun, ipa: "/ˈmiːtə/", zh: "房租", en: "rent", exDE: "Die Warmmiete beträgt achthundertfünfzig Euro im Monat.", exZH: "暖租（含暖气水电物业）为每月 850 欧元。", exEN: "The warm rent is eight hundred fifty euros per month.", note: "德国租房关键区分：Kaltmiete（冷租/净房租）vs Warmmiete（暖租）。", level: .a2, tags: ["租房"]),
        RawEntry(deck: "wohnen", de: "Nebenkosten", gender: .plural, plural: "die Nebenkosten", pos: .noun, ipa: "/ˈneːbn̩ˌkɔstn̩/", zh: "附加杂费（水暖物业）", en: "utility costs", exDE: "Sind Heizung und Wasser in den Nebenkosten enthalten?", exZH: "暖气和水费包含在杂费里吗？", exEN: "Are heating and water included in the utility costs?", note: "只用复数形式 die Nebenkosten。", level: .a2, tags: ["租房"]),
        RawEntry(deck: "wohnen", de: "Kaution", gender: .feminine, plural: "die Kautionen", pos: .noun, ipa: "/kaʊ̯ˈtsi̯oːn/", zh: "押金", en: "security deposit", exDE: "Die Kaution beträgt in der Regel zwei bis drei Kaltmieten.", exZH: "押金通常为两到三个月的冷租。", exEN: "The security deposit is usually two to three months' cold rent.", note: "-ion 结尾 100% 阴性 die。", level: .b1, tags: ["-ion铁律", "租房"]),
        RawEntry(deck: "wohnen", de: "Schlüssel", gender: .masculine, plural: "die Schlüssel", pos: .noun, ipa: "/ˈʃlʏsl̩/", zh: "钥匙", en: "key", exDE: "Hast du den Wohnungsschlüssel eingesteckt?", exZH: "你把公寓钥匙装进兜里了吗？", exEN: "Did you put the apartment key in your pocket?", note: "单复数同形（der Schlüssel / die Schlüssel）。", level: .a1, tags: ["居家"]),
        RawEntry(deck: "wohnen", de: "Küche", gender: .feminine, plural: "die Küchen", pos: .noun, ipa: "/ˈkʏçə/", zh: "厨房", en: "kitchen", exDE: "In der Küche steht ein großer Holztisch.", exZH: "厨房里摆着一张大木桌。", exEN: "In the kitchen there is a large wooden table.", note: "德国租房注意 EBK（Einbauküche 整体厨房），不少空房不带厨房！", level: .a1, tags: ["租房", "居家"]),
        RawEntry(deck: "wohnen", de: "Zimmer", gender: .neuter, plural: "die Zimmer", pos: .noun, ipa: "/ˈtsɪmɐ/", zh: "房间", en: "room", exDE: "Das Arbeitszimmer hat viel Tageslicht.", exZH: "书房自然采光非常充足。", exEN: "The study has plenty of daylight.", note: "单复数同形；Wohnzimmer（客厅）、Schlafzimmer（卧室）、Badezimmer（浴室）。", level: .a1, tags: ["居家"]),
        RawEntry(deck: "wohnen", de: "Fenster", gender: .neuter, plural: "die Fenster", pos: .noun, ipa: "/ˈfɛnstɐ/", zh: "窗户", en: "window", exDE: "Mach bitte kurz das Fenster auf, es ist warm hier.", exZH: "请把窗户开一会儿，这里有点热。", exEN: "Please open the window briefly, it's warm in here.", note: "德国窗户多支持两种开法：ganz öffnen（全开）和 kippen（内倒透气）。", level: .a1, tags: ["居家", "文化"]),
        RawEntry(deck: "wohnen", de: "Heizung", gender: .feminine, plural: "die Heizungen", pos: .noun, ipa: "/ˈhaɪ̯tsʊŋ/", zh: "暖气", en: "heating", exDE: "Im Winter drehen wir die Heizung auf Stufe drei.", exZH: "冬天我们把暖气调到三档。", exEN: "In winter we turn the heating to level three.", note: "-ung 结尾 100% 阴性 die。", level: .a2, tags: ["-ung铁律", "居家"]),
        RawEntry(deck: "wohnen", de: "Nachbar", gender: .masculine, plural: "die Nachbarn", pos: .noun, ipa: "/ˈnaxbaːɐ̯/", zh: "邻居", en: "neighbor", exDE: "Unser Nachbar nimmt oft Pakete für uns an.", exZH: "我们的邻居经常帮我们代收快递。", exEN: "Our neighbor often accepts packages for us.", note: "在德国网购不在家时，快递常交由 Nachbar 代收；阴性为 die Nachbarin。", level: .a2, tags: ["居家", "文化"]),
        RawEntry(deck: "wohnen", de: "Müll", gender: .masculine, plural: "—", pos: .noun, ipa: "/mʏl/", zh: "垃圾", en: "trash / waste", exDE: "In Deutschland trennt man den Müll in Papier, Bio, Restmüll und Gelben Sack.", exZH: "在德国人们将垃圾分为纸类、厨余、残余垃圾与可回收包装。", exEN: "In Germany people sort waste into paper, organic, residual, and yellow bag.", note: "高频搭配：den Müll rausbringen（倒垃圾）、Mülltrennung（垃圾分类）。", level: .a2, tags: ["文化", "居家"]),
        RawEntry(deck: "wohnen", de: "Anmeldung", gender: .feminine, plural: "die Anmeldungen", pos: .noun, ipa: "/ˈanˌmɛldʊŋ/", zh: "落户登记；注册报名", en: "registration", exDE: "Nach dem Umzug muss man innerhalb von zwei Wochen die Anmeldung machen.", exZH: "搬家后必须在两周内到市政厅办理落户登记。", exEN: "After moving, one must complete address registration within two weeks.", note: "赴德第一要务！办理银行卡、税号均需 Anmeldebestätigung。", level: .a2, tags: ["-ung铁律", "办事"]),
        RawEntry(deck: "wohnen", de: "Vertrag", gender: .masculine, plural: "die Verträge", pos: .noun, ipa: "/fɛɐ̯ˈtʁaːk/", zh: "合同；协议", en: "contract", exDE: "Lies den Mietvertrag vor der Unterschrift sorgfältig durch.", exZH: "签字前请仔细通读租房合同。", exEN: "Read through the rental contract carefully before signing.", note: "复数变音 a → ä；Mietvertrag（租房合同）、Arbeitsvertrag（劳动合同）。", level: .a2, tags: ["租房", "办事"]),
        RawEntry(deck: "wohnen", de: "gemütlich", gender: .none, plural: "", pos: .adjective, ipa: "/ɡəˈmyːtlɪç/", zh: "温馨舒适的；惬意的", en: "cozy / comfortable", exDE: "Das kleine Café am Kanal ist wirklich gemütlich.", exZH: "运河边那家小咖啡馆真的很惬意。", exEN: "The little café by the canal is really cozy.", note: "德语极具文化代表性的形容词，对应名词 die Gemütlichkeit。", level: .a2, tags: ["文化"]),

        // MARK: - 5. Studium & Beruf (A2–B1)
        RawEntry(deck: "arbeit", de: "Universität", gender: .feminine, plural: "die Universitäten", pos: .noun, ipa: "/univɛʁziˈtɛːt/", zh: "大学", en: "university", exDE: "Sie studiert Maschinenbau an der Technischen Universität.", exZH: "她在工业大学攻读机械工程。", exEN: "She studies mechanical engineering at the Technical University.", note: "-tät 结尾 100% 阴性 die；口语常简称 die Uni。", level: .a1, tags: ["-tät铁律", "留学"]),
        RawEntry(deck: "arbeit", de: "Studium", gender: .neuter, plural: "die Studien", pos: .noun, ipa: "/ˈʃtuːdi̯ʊm/", zh: "大学学业；攻读阶段", en: "university studies", exDE: "Nach dem Studium möchte er im Bereich KI arbeiten.", exZH: "毕业后他想从事人工智能领域的工作。", exEN: "After his studies he wants to work in the field of AI.", note: "-um 结尾学术名词多为中性 das，复数去 -um 加 -en。", level: .a2, tags: ["-um规律", "留学"]),
        RawEntry(deck: "arbeit", de: "Bibliothek", gender: .feminine, plural: "die Bibliotheken", pos: .noun, ipa: "/biblioˈteːk/", zh: "图书馆", en: "library", exDE: "In der Bibliothek kann ich mich am besten konzentrieren.", exZH: "在图书馆里我最能集中注意力。", exEN: "In the library I can concentrate best.", note: "学生口语常简称 die Bib。", level: .a1, tags: ["留学"]),
        RawEntry(deck: "arbeit", de: "Prüfung", gender: .feminine, plural: "die Prüfungen", pos: .noun, ipa: "/ˈpʁyːfʊŋ/", zh: "考试；检验", en: "exam / test", exDE: "Ich bereite mich intensiv auf die Goethe-B1-Prüfung vor.", exZH: "我正在认真备考歌德 B1 考试。", exEN: "I am preparing intensively for the Goethe B1 exam.", note: "固定搭配：eine Prüfung bestehen（通过考试）、durchfallen（挂科）。", level: .a2, tags: ["-ung铁律", "考试"]),
        RawEntry(deck: "arbeit", de: "Beruf", gender: .masculine, plural: "die Berufe", pos: .noun, ipa: "/bəˈʁuːf/", zh: "职业", en: "profession / occupation", exDE: "Was sind Sie von Beruf? — Ich bin Softwareentwickler.", exZH: "您是做什么职业的？——我是软件开发工程师。", exEN: "What is your profession? — I am a software developer.", note: "介绍职业时，德语在 sein 后不加不定冠词（Ich bin Ingenieur）。", level: .a1, tags: ["职场"]),
        RawEntry(deck: "arbeit", de: "Büro", gender: .neuter, plural: "die Büros", pos: .noun, ipa: "/byˈʁoː/", zh: "办公室", en: "office", exDE: "Zwei Tage pro Woche arbeite ich im Büro, drei im Homeoffice.", exZH: "我每周两天在办公室上班，三天居家办公。", exEN: "Two days a week I work in the office, three from home.", note: "外来词以元音结尾常直接加 -s 构成复数。", level: .a1, tags: ["职场"]),
        RawEntry(deck: "arbeit", de: "Kollege", gender: .masculine, plural: "die Kollegen", pos: .noun, ipa: "/kɔˈleːɡə/", zh: "男同事", en: "colleague (male)", exDE: "Mein Kollege erklärt mir gerade die neue Architektur.", exZH: "我的同事正在给我讲解新架构。", exEN: "My colleague is explaining the new architecture to me.", note: "弱变化名词：den/dem/des Kollegen；女同事为 die Kollegin。", level: .a1, tags: ["职场"]),
        RawEntry(deck: "arbeit", de: "Besprechung", gender: .feminine, plural: "die Besprechungen", pos: .noun, ipa: "/bəˈʃpʁɛçʊŋ/", zh: "会议；讨论会", en: "meeting", exDE: "Die wöchentliche Besprechung beginnt um zehn Uhr.", exZH: "每周例会十点开始。", exEN: "The weekly meeting starts at ten o'clock.", note: "科技团队口语也常用 das Meeting，正式书面用 die Besprechung。", level: .a2, tags: ["-ung铁律", "职场"]),
        RawEntry(deck: "arbeit", de: "Aufgabe", gender: .feminine, plural: "die Aufgaben", pos: .noun, ipa: "/ˈaʊ̯fˌɡaːbə/", zh: "任务；作业", en: "task / assignment", exDE: "Diese Aufgabe hat heute höchste Priorität.", exZH: "这项任务今天拥有最高优先级。", exEN: "This task has the highest priority today.", note: "eine Aufgabe erledigen（完成一项任务）。", level: .a2, tags: ["职场"]),
        RawEntry(deck: "arbeit", de: "Lösung", gender: .feminine, plural: "die Lösungen", pos: .noun, ipa: "/ˈløːzʊŋ/", zh: "解决方案；答案", en: "solution", exDE: "Gemeinsam finden wir bestimmt eine elegante Lösung.", exZH: "齐心协力我们一定能找到优雅的解决方案。", exEN: "Together we will surely find an elegant solution.", note: "-ung 结尾 100% 阴性 die。", level: .a2, tags: ["-ung铁律", "工程"]),
        RawEntry(deck: "arbeit", de: "Erfahrung", gender: .feminine, plural: "die Erfahrungen", pos: .noun, ipa: "/ɛɐ̯ˈfaːʁʊŋ/", zh: "经验；经历", en: "experience", exDE: "Sie bringt viel Erfahrung in der Produktentwicklung mit.", exZH: "她在产品研发方面拥有丰富经验。", exEN: "She brings a lot of experience in product development.", note: "搭配：Erfahrungen sammeln（积累经验）。", level: .b1, tags: ["-ung铁律", "求职"]),
        RawEntry(deck: "arbeit", de: "Lebenslauf", gender: .masculine, plural: "die Lebensläufe", pos: .noun, ipa: "/ˈleːbn̩sˌlaʊ̯f/", zh: "个人简历", en: "resume / CV", exDE: "Im Anhang sende ich Ihnen meinen aktuellen Lebenslauf.", exZH: "附件中向您发送我最新的个人简历。", exEN: "Attached I am sending you my current resume.", note: "求职邮件金句必备；Bewerbung（求职申请）。", level: .b1, tags: ["求职", "邮件"]),
        RawEntry(deck: "arbeit", de: "Vorstellungsgespräch", gender: .neuter, plural: "die Vorstellungsgespräche", pos: .noun, ipa: "/ˈfoːɐ̯ʃtɛlʊŋsɡəˌʃpʁɛːç/", zh: "求职面试", en: "job interview", exDE: "Vielen Dank für die Einladung zum Vorstellungsgespräch.", exZH: "非常感谢您邀请我参加面试。", exEN: "Thank you very much for the invitation to the job interview.", note: "复合词拆解：Vorstellung（自我介绍）+ s + das Gespräch（谈话）→ 中性 das。", level: .b1, tags: ["复合词", "求职"]),
        RawEntry(deck: "arbeit", de: "Entwicklung", gender: .feminine, plural: "die Entwicklungen", pos: .noun, ipa: "/ɛntˈvɪklʊŋ/", zh: "开发；发展", en: "development", exDE: "Die Entwicklung lokaler KI-Werkzeuge schreitet schnell voran.", exZH: "本地人工智能工具的发展正迅速推进。", exEN: "The development of local AI tools is progressing rapidly.", note: "Softwareentwicklung（软件开发）、Maschinenbau（机械工程）。", level: .b1, tags: ["-ung铁律", "工程"]),
        RawEntry(deck: "arbeit", de: "Qualität", gender: .feminine, plural: "die Qualitäten", pos: .noun, ipa: "/kvaliˈtɛːt/", zh: "质量；品质", en: "quality", exDE: "Uns ist eine hohe Qualität im Detail besonders wichtig.", exZH: "对我们而言，细节上的高品质尤为重要。", exEN: "High quality in detail is especially important to us.", note: "-tät 结尾 100% 阴性 die。", level: .b1, tags: ["-tät铁律", "工程"]),
        RawEntry(deck: "arbeit", de: "pünktlich", gender: .none, plural: "", pos: .adjective, ipa: "/ˈpʏŋktlɪç/", zh: "准时的", en: "punctual / on time", exDE: "Wir beginnen das Gespräch pünktlich um neun Uhr.", exZH: "我们九点整准时开始会谈。", exEN: "We start the conversation punctually at nine o'clock.", note: "德国职场核心美德：die Pünktlichkeit（准时，-keit 阴性）。", level: .a2, tags: ["文化", "职场"]),

        // MARK: - 6. Körper & Gesundheit (A2)
        RawEntry(deck: "gesundheit", de: "Gesundheit", gender: .feminine, plural: "—", pos: .noun, ipa: "/ɡəˈzʊnthaɪ̯t/", zh: "健康；（打喷嚏时）祝您健康", en: "health / bless you", exDE: "Gesundheit ist das Wichtigste im Leben.", exZH: "健康是生命中最重要的事。", exEN: "Health is the most important thing in life.", note: "-heit 结尾 100% 阴性 die；别人打喷嚏时直接说 Gesundheit!。", level: .a2, tags: ["-heit铁律", "文化"]),
        RawEntry(deck: "gesundheit", de: "Arzt", gender: .masculine, plural: "die Ärzte", pos: .noun, ipa: "/aːɐ̯tst/", zh: "男医生", en: "doctor", exDE: "Ich muss heute Nachmittag noch zum Arzt gehen.", exZH: "我今天下午还得去看医生。", exEN: "I still have to go to the doctor this afternoon.", note: "去诊所用 zum Arzt（zu dem）；女医生为 die Ärztin；Hausarzt（家庭医生）。", level: .a1, tags: ["就医"]),
        RawEntry(deck: "gesundheit", de: "Apotheke", gender: .feminine, plural: "die Apotheken", pos: .noun, ipa: "/apoˈteːkə/", zh: "药房", en: "pharmacy", exDE: "Dieses Medikament bekommen Sie nur in der Apotheke.", exZH: "这种药您只能在药房买到。", exEN: "You can only get this medication at the pharmacy.", note: "德国街头醒目的红色哥特体“A”标志就是药房。", level: .a2, tags: ["就医"]),
        RawEntry(deck: "gesundheit", de: "Kopf", gender: .masculine, plural: "die Köpfe", pos: .noun, ipa: "/kɔpf/", zh: "头；头部", en: "head", exDE: "Mein Kopf tut mir heute ein bisschen weh.", exZH: "我今天头有点疼。", exEN: "My head hurts a little today.", note: "wehtun（疼痛）搭配第三格 Dativ：Der Kopf tut mir weh。", level: .a1, tags: ["就医", "Dativ"]),
        RawEntry(deck: "gesundheit", de: "Schmerz", gender: .masculine, plural: "die Schmerzen", pos: .noun, ipa: "/ʃmɛʁts/", zh: "疼痛", en: "pain", exDE: "Haben Sie starke Schmerzen im Rücken?", exZH: "您背部疼得厉害吗？", exEN: "Do you have strong pain in your back?", note: "日常几乎总用复数：Kopfschmerzen（头痛）、Halsschmerzen（喉咙痛）。", level: .a2, tags: ["就医"]),
        RawEntry(deck: "gesundheit", de: "Erkältung", gender: .feminine, plural: "die Erkältungen", pos: .noun, ipa: "/ɛɐ̯ˈkɛltʊŋ/", zh: "感冒", en: "common cold", exDE: "Bei einer Erkältung helfen viel Ruhe und heißer Tee.", exZH: "感冒时多休息和喝热茶很有帮助。", exEN: "With a cold, plenty of rest and hot tea help.", note: "-ung 结尾 100% 阴性；形容词 erkältet（感冒了的）。", level: .a2, tags: ["-ung铁律", "就医"]),
        RawEntry(deck: "gesundheit", de: "Krankenkasse", gender: .feminine, plural: "die Krankenkassen", pos: .noun, ipa: "/ˈkʁaŋkn̩ˌkasə/", zh: "医疗保险公司", en: "health insurance", exDE: "Bitte bringen Sie Ihre Karte von der Krankenkasse mit.", exZH: "请随身携带您的医保卡。", exEN: "Please bring your health insurance card with you.", note: "德国看病必带 Versichertenkarte（医保卡）。", level: .a2, tags: ["就医", "办事"]),
        RawEntry(deck: "gesundheit", de: "Bewegung", gender: .feminine, plural: "die Bewegungen", pos: .noun, ipa: "/bəˈveːɡʊŋ/", zh: "运动；移动", en: "movement / exercise", exDE: "Tägliche Bewegung an der frischen Luft tut gut.", exZH: "每天到新鲜空气里活动一下对身体很好。", exEN: "Daily movement in the fresh air does you good.", note: "-ung 结尾 100% 阴性 die。", level: .a2, tags: ["-ung铁律", "健康"]),
        RawEntry(deck: "gesundheit", de: "Ruhe", gender: .feminine, plural: "—", pos: .noun, ipa: "/ˈʁuːə/", zh: "安静；休息", en: "calm / rest", exDE: "Nach einer langen Woche brauche ich einfach ein bisschen Ruhe.", exZH: "忙碌了一周后，我只想静静休息一下。", exEN: "After a long week I simply need a little peace and quiet.", note: "德国社区重要概念：Ruhezeit（安静时段，如周日全天和晚 22 点后）。", level: .a2, tags: ["文化", "健康"]),
        RawEntry(deck: "gesundheit", de: "müde", gender: .none, plural: "", pos: .adjective, ipa: "/ˈmyːdə/", zh: "疲倦的；困的", en: "tired", exDE: "Ich bin heute ziemlich müde und gehe früh schlafen.", exZH: "我今天相当累，准备早点睡觉。", exEN: "I am pretty tired today and going to sleep early.", note: "常与副词 ziemlich（相当）、total（非常）连用。", level: .a1, tags: ["状态"]),

        // MARK: - 7. Kernverben & Bewegung (A1–B1)
        RawEntry(deck: "verben", de: "sein", gender: .none, plural: "", pos: .verb, ipa: "/zaɪ̯n/", zh: "是；在", en: "to be", exDE: "Ich bin neu in der Stadt und entdecke gern Cafés.", exZH: "我刚来这座城市，喜欢探索咖啡馆。", exEN: "I am new in the city and like exploring cafés.", note: "变位完全不规则：bin / bist / ist / sind / seid / sind；过去时 war。", level: .a1, tags: ["核心动词"]),
        RawEntry(deck: "verben", de: "haben", gender: .none, plural: "", pos: .verb, ipa: "/ˈhaːbn̩/", zh: "有；拥有", en: "to have", exDE: "Wir haben heute Abend einen Tisch reserviert.", exZH: "我们今晚预订了一张餐桌。", exEN: "We have reserved a table for tonight.", note: "接第四格 Akkusativ；也是绝大多数动词完成时的助动词。", level: .a1, tags: ["核心动词"]),
        RawEntry(deck: "verben", de: "werden", gender: .none, plural: "", pos: .verb, ipa: "/ˈveːɐ̯dn̩/", zh: "变成；成为；将要", en: "to become / will", exDE: "Es wird draußen langsam dunkel.", exZH: "外面天色渐渐暗下来了。", exEN: "It is slowly getting dark outside.", note: "三大功能：表“变成”、构成将来时 Futur I、构成被动态 Passiv。", level: .a2, tags: ["核心动词"]),
        RawEntry(deck: "verben", de: "verstehen", gender: .none, plural: "", pos: .verb, ipa: "/fɛɐ̯ˈʃteːən/", zh: "理解；听懂", en: "to understand", exDE: "Könnten Sie das bitte etwas langsamer sagen? Ich habe es nicht ganz verstanden.", exZH: "请问您能说慢一点吗？我没完全听懂。", exEN: "Could you say that a bit slower please? I didn't quite understand.", note: "不可分前缀 ver-，完成时不加 ge-：hat verstanden。", level: .a1, tags: ["不可分动词"]),
        RawEntry(deck: "verben", de: "sprechen", gender: .none, plural: "", pos: .verb, ipa: "/ˈʃpʁɛçn̩/", zh: "说话；讲（语言）", en: "to speak", exDE: "Sprichst du schon ein wenig Deutsch?", exZH: "你已经会说一点德语了吗？", exEN: "Do you already speak a little German?", note: "元音变化 e → i（du sprichst, er spricht）；搭配 über + Akk.（谈论某事）。", level: .a1, tags: ["元音变化"]),
        RawEntry(deck: "verben", de: "nehmen", gender: .none, plural: "", pos: .verb, ipa: "/ˈneːmən/", zh: "拿；点（餐）；乘（车）", en: "to take", exDE: "Ich nehme den Cappuccino und ein Croissant.", exZH: "我要一杯卡布奇诺和一个牛角包。", exEN: "I'll take the cappuccino and a croissant.", note: "强变化：du nimmst, er nimmt；完成时 hat genommen。", level: .a1, tags: ["点单", "强变化"]),
        RawEntry(deck: "verben", de: "helfen", gender: .none, plural: "", pos: .verb, ipa: "/ˈhɛlfn̩/", zh: "帮助", en: "to help", exDE: "Kann ich Ihnen helfen? — Ja, das hilft mir sehr!", exZH: "我能帮您吗？——是的，这对我帮助很大！", exEN: "Can I help you? — Yes, that helps me a lot!", note: "必背第三格动词（Dativ）：helfen + Dativ（mir / dir / Ihnen）。", level: .a1, tags: ["Dativ动词"]),
        RawEntry(deck: "verben", de: "gefallen", gender: .none, plural: "", pos: .verb, ipa: "/ɡəˈfalən/", zh: "使……喜欢；合意", en: "to please / like", exDE: "Die Stadt gefällt mir wirklich gut.", exZH: "我真的很喜欢这座城市。", exEN: "I really like the city.", note: "主语是被喜欢的事物，人是第三格 Dativ：Es gefällt mir。", level: .a2, tags: ["Dativ动词"]),
        RawEntry(deck: "verben", de: "einkaufen", gender: .none, plural: "", pos: .verb, ipa: "/ˈaɪ̯nˌkaʊ̯fn̩/", zh: "采购；买菜", en: "to go shopping", exDE: "Nach der Arbeit kaufe ich noch schnell im Supermarkt ein.", exZH: "下班后我再去超市快速买点东西。", exEN: "After work I'll quickly shop at the supermarket.", note: "可分动词：现在时前缀 ein 甩到句尾；完成时 eingekauft。", level: .a1, tags: ["可分动词"]),
        RawEntry(deck: "verben", de: "aufstehen", gender: .none, plural: "", pos: .verb, ipa: "/ˈaʊ̯fˌʃteːən/", zh: "起床；站起", en: "to get up", exDE: "Unter der Woche stehe ich um sieben Uhr auf.", exZH: "工作日我七点起床。", exEN: "During the week I get up at seven o'clock.", note: "可分动词且表状态变化，完成时用 sein：Ich bin früh aufgestanden。", level: .a1, tags: ["可分动词", "sein完成时"]),
        RawEntry(deck: "verben", de: "umsteigen", gender: .none, plural: "", pos: .verb, ipa: "/ˈʊmˌʃtaɪ̯ɡn̩/", zh: "换乘（车）", en: "to transfer / change trains", exDE: "In Hannover müssen wir in den ICE nach Berlin umsteigen.", exZH: "在汉诺威我们必须换乘开往柏林的 ICE。", exEN: "In Hanover we have to transfer to the ICE to Berlin.", note: "与情态动词连用时，可分动词重新合体放句尾！", level: .a2, tags: ["可分动词", "德铁"]),
        RawEntry(deck: "verben", de: "anfangen", gender: .none, plural: "", pos: .verb, ipa: "/ˈanˌfaŋən/", zh: "开始", en: "to begin / start", exDE: "Der Kurs fängt nächste Woche Montag an.", exZH: "课程下周一正式开始。", exEN: "The course starts next Monday.", note: "可分 + 元音变音（du fängst an, er fängt an）；同义词 beginnen。", level: .a2, tags: ["可分动词"]),
        RawEntry(deck: "verben", de: "mitbringen", gender: .none, plural: "", pos: .verb, ipa: "/ˈmɪtˌbʁɪŋən/", zh: "随身带来", en: "to bring along", exDE: "Soll ich etwas zu essen oder zu trinken mitbringen?", exZH: "我需要带点吃的或喝的吗？", exEN: "Should I bring something to eat or drink?", note: "去德国朋友家做客必问高频礼貌句；完成时 hat mitgebracht。", level: .a2, tags: ["可分动词", "社交"]),
        RawEntry(deck: "verben", de: "vorbereiten", gender: .none, plural: "", pos: .verb, ipa: "/ˈfoːɐ̯bəˌʁaɪ̯tn̩/", zh: "准备", en: "to prepare", exDE: "Ich bereite mich auf die Präsentation vor.", exZH: "我正在为这次演示做准备。", exEN: "I am preparing for the presentation.", note: "固定搭配：sich auf + Akk. vorbereiten（为……做准备）。", level: .b1, tags: ["可分动词", "固定搭配"]),
        RawEntry(deck: "verben", de: "entscheiden", gender: .none, plural: "", pos: .verb, ipa: "/ɛntˈʃaɪ̯dn̩/", zh: "决定", en: "to decide", exDE: "Wir müssen uns bis Freitag entscheiden.", exZH: "我们必须在周五前做出决定。", exEN: "We have to decide by Friday.", note: "反身用法 sich entscheiden für + Akk.（决定选择……）；名词 die Entscheidung。", level: .b1, tags: ["反身动词"]),
        RawEntry(deck: "verben", de: "erklären", gender: .none, plural: "", pos: .verb, ipa: "/ɛɐ̯ˈklɛːʁən/", zh: "解释；说明", en: "to explain", exDE: "Kannst du mir diese Regel noch einmal kurz erklären?", exZH: "你能再给我简短解释一下这条规则吗？", exEN: "Can you briefly explain this rule to me once more?", note: "双宾语结构：jemandem (Dat.) etwas (Akk.) erklären。", level: .a2, tags: ["不可分动词"]),
        RawEntry(deck: "verben", de: "überlegen", gender: .none, plural: "", pos: .verb, ipa: "/yːbɐˈleːɡn̩/", zh: "考虑；思索", en: "to consider / think over", exDE: "Ich muss mir das in Ruhe überlegen.", exZH: "我得静下心来好好考虑一下这件事。", exEN: "I need to think that over calmly.", note: "常带第三格反身代词 mir/dir：Ich überlege mir etwas。", level: .b1, tags: ["高频动词"]),
        RawEntry(deck: "verben", de: "vergessen", gender: .none, plural: "", pos: .verb, ipa: "/fɛɐ̯ˈɡɛsn̩/", zh: "忘记", en: "to forget", exDE: "Ich habe meinen Regenschirm im Büro vergessen.", exZH: "我把雨伞忘在办公室了。", exEN: "I left my umbrella in the office.", note: "元音变化 e → i（du vergisst, er vergisst）；完成时 hat vergessen。", level: .a2, tags: ["不可分动词"]),

        // MARK: - 8. B1 Diskurs & Alltag
        RawEntry(deck: "b1_ausdruck", de: "Möglichkeit", gender: .feminine, plural: "die Möglichkeiten", pos: .noun, ipa: "/ˈmøːklɪçkaɪ̯t/", zh: "可能性；机会", en: "possibility / opportunity", exDE: "Es gibt mehrere Möglichkeiten, das Problem sauber zu lösen.", exZH: "有好几种办法可以漂亮地解决这个问题。", exEN: "There are several ways to solve the problem cleanly.", note: "-keit 结尾 100% 阴性 die；B1 写作口语高频词。", level: .b1, tags: ["-keit铁律", "写作"]),
        RawEntry(deck: "b1_ausdruck", de: "Unterschied", gender: .masculine, plural: "die Unterschiede", pos: .noun, ipa: "/ˈʊntɐˌʃiːt/", zh: "区别；差异", en: "difference", exDE: "Was ist der Unterschied zwischen „kennen“ und „wissen“?", exZH: "kennen 和 wissen 之间有什么区别？", exEN: "What is the difference between 'kennen' and 'wissen'?", note: "对比论证黄金词：im Unterschied zu + Dat.（与……不同）。", level: .b1, tags: ["对比"]),
        RawEntry(deck: "b1_ausdruck", de: "Meinung", gender: .feminine, plural: "die Meinungen", pos: .noun, ipa: "/ˈmaɪ̯nʊŋ/", zh: "观点；看法", en: "opinion", exDE: "Meiner Meinung nach ist tägliches Lesen der effektivste Weg.", exZH: "在我看来，每天阅读是最有效的方法。", exEN: "In my opinion, daily reading is the most effective way.", note: "B1 口语满分起手式：Meiner Meinung nach + 动词（V2 语序）！", level: .b1, tags: ["-ung铁律", "口语"]),
        RawEntry(deck: "b1_ausdruck", de: "Vorteil", gender: .masculine, plural: "die Vorteile", pos: .noun, ipa: "/ˈfoːɐ̯ˌtaɪ̯l/", zh: "优点；优势", en: "advantage", exDE: "Ein großer Vorteil dieser App ist, dass sie vollständig offline funktioniert.", exZH: "这款应用的一大优势是可以完全离线运行。", exEN: "A major advantage of this app is that it works completely offline.", note: "反义词：der Nachteil（缺点）；搭配：einen Vorteil haben。", level: .b1, tags: ["论证"]),
        RawEntry(deck: "b1_ausdruck", de: "Nachteil", gender: .masculine, plural: "die Nachteile", pos: .noun, ipa: "/ˈnaːxˌtaɪ̯l/", zh: "缺点；不利之处", en: "disadvantage", exDE: "Jede Lösung hat sowohl Vorteile als auch Nachteile.", exZH: "每个方案都既有优点也有缺点。", exEN: "Every solution has both advantages and disadvantages.", note: "搭配双连词 sowohl ... als auch ...（既……又……）。", level: .b1, tags: ["论证"]),
        RawEntry(deck: "b1_ausdruck", de: "Zusammenhang", gender: .masculine, plural: "die Zusammenhänge", pos: .noun, ipa: "/tsuˈzamənˌhaŋ/", zh: "上下文；关联", en: "context / connection", exDE: "Man versteht neue Wörter viel besser im Zusammenhang.", exZH: "在上下文语境中理解新词会容易得多。", exEN: "You understand new words much better in context.", note: "固定短语：in diesem Zusammenhang（在这方面/在此背景下）。", level: .b1, tags: ["阅读"]),
        RawEntry(deck: "b1_ausdruck", de: "Gewohnheit", gender: .feminine, plural: "die Gewohnheiten", pos: .noun, ipa: "/ɡəˈvoːnhaɪ̯t/", zh: "习惯", en: "habit", exDE: "Zehn Minuten Deutsch am Morgen sind eine gute Gewohnheit.", exZH: "每天早晨学十分钟德语是个好习惯。", exEN: "Ten minutes of German in the morning is a good habit.", note: "-heit 结尾 100% 阴性 die。", level: .b1, tags: ["-heit铁律"]),
        RawEntry(deck: "b1_ausdruck", de: "Fortschritt", gender: .masculine, plural: "die Fortschritte", pos: .noun, ipa: "/ˈfɔʁtˌʃʁɪt/", zh: "进步；进展", en: "progress", exDE: "Nach drei Monaten merkt man deutliche Fortschritte.", exZH: "三个月后就能感受到明显的进步。", exEN: "After three months you notice clear progress.", note: "常用复数搭配：Fortschritte machen（取得进步）。", level: .b1, tags: ["学习"]),
        RawEntry(deck: "b1_ausdruck", de: "obwohl", gender: .none, plural: "", pos: .conjunction, ipa: "/ɔpˈvoːl/", zh: "尽管；虽然", en: "although", exDE: "Ich gehe spazieren, obwohl es leicht regnet.", exZH: "虽然下着小雨，我还是出去散步。", exEN: "I am going for a walk although it is raining lightly.", note: "从句连词：引导 Nebensatz，变位动词必须移至句尾！", level: .b1, tags: ["从句", "V-letzt"]),
        RawEntry(deck: "b1_ausdruck", de: "trotzdem", gender: .none, plural: "", pos: .adverb, ipa: "/ˈtʁɔtsdeːm/", zh: "尽管如此；仍然", en: "nevertheless / still", exDE: "Es regnet leicht; trotzdem gehe ich spazieren.", exZH: "下着小雨；尽管如此我还是去散步。", exEN: "It is raining lightly; nevertheless I am going for a walk.", note: "连接副词（非从句连词），后接标准主句 V2 语序：trotzdem gehe ich。", level: .b1, tags: ["语序"]),
        RawEntry(deck: "b1_ausdruck", de: "deshalb", gender: .none, plural: "", pos: .adverb, ipa: "/ˈdɛshalp/", zh: "因此；所以", en: "therefore", exDE: "Ich möchte in Deutschland arbeiten, deshalb lerne ich intensiv Deutsch.", exZH: "我想去德国工作，因此正在认真学德语。", exEN: "I want to work in Germany, therefore I study German intensively.", note: "连接副词：占据第一位，动词紧跟在第二位（deshalb lerne ich）。", level: .a2, tags: ["语序"]),
        RawEntry(deck: "b1_ausdruck", de: "allerdings", gender: .none, plural: "", pos: .adverb, ipa: "/ˈalɐdɪŋs/", zh: "不过；诚然（礼貌转折）", en: "however / admittedly", exDE: "Die Wohnung ist sehr zentral, allerdings etwas klein.", exZH: "这套公寓位置非常居中，不过稍微小了一点。", exEN: "The apartment is very central, though somewhat small.", note: "比 aber 更细腻高级的德式委婉转折副词。", level: .b1, tags: ["写作", "口语"]),
        RawEntry(deck: "b1_ausdruck", de: "eigentlich", gender: .none, plural: "", pos: .adverb, ipa: "/ˈaɪ̯ɡn̩tlɪç/", zh: "其实；本来（情态小品词）", en: "actually / really", exDE: "Woher kommst du eigentlich?", exZH: "说起来，你本来是哪里人呀？", exEN: "Where are you actually from?", note: "德国人最爱的情态小品词（Modalpartikel），能让问句变得自然柔和。", level: .a2, tags: ["口语", "小品词"]),
        RawEntry(deck: "b1_ausdruck", de: "selbstverständlich", gender: .none, plural: "", pos: .adjective, ipa: "/ˈzɛlpstfɛɐ̯ˌʃtɛntlɪç/", zh: "理所当然的；当然可以", en: "self-evident / of course", exDE: "Selbstverständlich schicke ich Ihnen die Unterlagen noch heute.", exZH: "我当然今天就把资料发给您。", exEN: "Of course I will send you the documents today.", note: "职场与正式场合的高质感肯定答复。", level: .b1, tags: ["职场"]),
        RawEntry(deck: "b1_ausdruck", de: "zuverlässig", gender: .none, plural: "", pos: .adjective, ipa: "/ˈtsuːfɛɐ̯ˌlɛsɪç/", zh: "可靠的；值得信赖的", en: "reliable", exDE: "Eine zuverlässige Dokumentation spart dem gesamten Team viel Zeit.", exZH: "可靠的文档能为整个团队节省大量时间。", exEN: "Reliable documentation saves the whole team a lot of time.", note: "德语评价人、系统与工程品质的最高频褒义词。", level: .b1, tags: ["工程", "职场"]),
        RawEntry(deck: "b1_ausdruck", de: "übersichtlich", gender: .none, plural: "", pos: .adjective, ipa: "/ˈyːbɐˌzɪçtlɪç/", zh: "清晰明了的；一目了然的", en: "clear / well-structured", exDE: "Die Benutzeroberfläche ist angenehm ruhig und sehr übersichtlich.", exZH: "这个用户界面令人感到宁静舒适、一目了然。", exEN: "The user interface is pleasantly calm and very clear.", note: "评价设计、软件与文章排版的地道德语词！", level: .b1, tags: ["设计", "工程"]),
        RawEntry(deck: "b1_ausdruck", de: "Es kommt darauf an", gender: .none, plural: "", pos: .phrase, ipa: "/ɛs kɔmt daˈʁaʊ̯f an/", zh: "这要视情况而定", en: "It depends", exDE: "Ist Deutsch schwer? — Es kommt darauf an, wie man es lernt.", exZH: "德语难吗？——这要看你怎么学。", exEN: "Is German difficult? — It depends on how you learn it.", note: "ankommen auf + Akk.；极其地道的 B1 讨论高频短语。", level: .b1, tags: ["惯用语"]),
        RawEntry(deck: "b1_ausdruck", de: "auf jeden Fall", gender: .none, plural: "", pos: .phrase, ipa: "/aʊ̯f ˈjeːdn̩ fal/", zh: "无论如何；绝对要", en: "definitely / in any case", exDE: "Wenn du in München bist, besuch auf jeden Fall den Englischen Garten.", exZH: "如果你在慕尼黑，一定要去逛逛英国花园。", exEN: "When you are in Munich, definitely visit the English Garden.", note: "反义表达：auf keinen Fall（绝对不要）。", level: .a2, tags: ["惯用语", "口语"])
    ]
}
