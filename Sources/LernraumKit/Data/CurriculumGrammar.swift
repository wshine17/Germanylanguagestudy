import Foundation

/// Curated German verb conjugation lab (24 essential A1–B1 verbs),
/// 10-chapter spiral grammar studio, and interactive 4-case declension matrix.
public enum CurriculumGrammar {
    // MARK: - 24 Core German Verbs
    public static let verbs: [VerbEntry] = [
        VerbEntry(
            id: "v_sein", infinitive: "sein", chinese: "是；存在", english: "to be", level: .a1, category: .core,
            auxiliary: "sein", partizipII: "gewesen",
            praesens: VerbForms(ich: "bin", du: "bist", erSieEs: "ist", wir: "sind", ihr: "seid", sieSie: "sind"),
            praeteritum: VerbForms(ich: "war", du: "warst", erSieEs: "war", wir: "waren", ihr: "wart", sieSie: "waren"),
            imperativeDu: "Sei!", imperativeIhr: "Seid!", imperativeSie: "Seien Sie!",
            exampleDE: "Gestern war ich zum ersten Mal in Hamburg.",
            exampleZH: "昨天我第一次去了汉堡。",
            grammarTip: "表过去时口语也优先用 Präteritum（ich war），而非完成时 ich bin gewesen。"
        ),
        VerbEntry(
            id: "v_haben", infinitive: "haben", chinese: "有；拥有", english: "to have", level: .a1, category: .core,
            auxiliary: "haben", partizipII: "gehabt",
            praesens: VerbForms(ich: "habe", du: "hast", erSieEs: "hat", wir: "haben", ihr: "habt", sieSie: "haben"),
            praeteritum: VerbForms(ich: "hatte", du: "hattest", erSieEs: "hatte", wir: "hatten", ihr: "hattet", sieSie: "hatten"),
            imperativeDu: "Hab!", imperativeIhr: "Habt!", imperativeSie: "Haben Sie!",
            exampleDE: "Am Montag hatte ich leider keine Zeit.",
            exampleZH: "周一我遗憾没有时间。",
            grammarTip: "与 sein 一样，口语谈过去更常用 ich hatte，并接第四格宾语（einen Termin）。"
        ),
        VerbEntry(
            id: "v_werden", infinitive: "werden", chinese: "变成；成为", english: "to become", level: .a2, category: .core,
            auxiliary: "sein", partizipII: "geworden",
            praesens: VerbForms(ich: "werde", du: "wirst", erSieEs: "wird", wir: "werden", ihr: "werdet", sieSie: "werden"),
            praeteritum: VerbForms(ich: "wurde", du: "wurdest", erSieEs: "wurde", wir: "wurden", ihr: "wurdet", sieSie: "wurden"),
            imperativeDu: "Werde!", imperativeIhr: "Werdet!", imperativeSie: "Werden Sie!",
            exampleDE: "Mit jedem Monat wird mein Deutsch sicherer.",
            exampleZH: "随着每个月过去，我的德语越来越稳健。",
            grammarTip: "注意 du wirst / er wird 没有 d 且词尾特殊；完成时用 sein + geworden。"
        ),
        VerbEntry(
            id: "v_machen", infinitive: "machen", chinese: "做；制作", english: "to make / do", level: .a1, category: .regular,
            auxiliary: "haben", partizipII: "gemacht",
            praesens: VerbForms(ich: "mache", du: "machst", erSieEs: "macht", wir: "machen", ihr: "macht", sieSie: "machen"),
            praeteritum: VerbForms(ich: "machte", du: "machtest", erSieEs: "machte", wir: "machten", ihr: "machtet", sieSie: "machten"),
            imperativeDu: "Mach!", imperativeIhr: "Macht!", imperativeSie: "Machen Sie!",
            exampleDE: "Wir haben am Sonntag eine lange Wanderung gemacht.",
            exampleZH: "周日我们进行了一次长途徒步。",
            grammarTip: "标准规则动词模版：词干 + -e / -st / -t / -en / -t / -en。"
        ),
        VerbEntry(
            id: "v_lernen", infinitive: "lernen", chinese: "学习", english: "to learn", level: .a1, category: .regular,
            auxiliary: "haben", partizipII: "gelernt",
            praesens: VerbForms(ich: "lerne", du: "lernst", erSieEs: "lernt", wir: "lernen", ihr: "lernt", sieSie: "lernen"),
            praeteritum: VerbForms(ich: "lernte", du: "lerntest", erSieEs: "lernte", wir: "lernten", ihr: "lerntet", sieSie: "lernten"),
            imperativeDu: "Lern!", imperativeIhr: "Lernt!", imperativeSie: "Lernen Sie!",
            exampleDE: "Seit drei Monaten lerne ich jeden Morgen zwanzig Minuten Deutsch.",
            exampleZH: "三个月来我每天早上学二十分钟德语。",
            grammarTip: "区分 lernen（学习技能/语言）与 studieren（在大学攻读某专业）。"
        ),
        VerbEntry(
            id: "v_arbeiten", infinitive: "arbeiten", chinese: "工作", english: "to work", level: .a1, category: .regular,
            auxiliary: "haben", partizipII: "gearbeitet",
            praesens: VerbForms(ich: "arbeite", du: "arbeitest", erSieEs: "arbeitet", wir: "arbeiten", ihr: "arbeitet", sieSie: "arbeiten"),
            praeteritum: VerbForms(ich: "arbeitete", du: "arbeitetest", erSieEs: "arbeitete", wir: "arbeiteten", ihr: "arbeitetet", sieSie: "arbeiteten"),
            imperativeDu: "Arbeite!", imperativeIhr: "Arbeitet!", imperativeSie: "Arbeiten Sie!",
            exampleDE: "Er arbeitet als Entwicklungsingenieur in München.",
            exampleZH: "他在慕尼黑担任研发工程师。",
            grammarTip: "词干以 -t/-d 结尾的规则动词，在 -st / -t 前插入过渡元音 -e-（arbeitest, arbeitet）。"
        ),
        VerbEntry(
            id: "v_sprechen", infinitive: "sprechen", chinese: "说；交谈", english: "to speak", level: .a1, category: .stemChanging,
            auxiliary: "haben", partizipII: "gesprochen",
            praesens: VerbForms(ich: "spreche", du: "sprichst", erSieEs: "spricht", wir: "sprechen", ihr: "sprecht", sieSie: "sprechen"),
            praeteritum: VerbForms(ich: "sprach", du: "sprachst", erSieEs: "sprach", wir: "sprachen", ihr: "spracht", sieSie: "sprachen"),
            imperativeDu: "Sprich!", imperativeIhr: "Sprecht!", imperativeSie: "Sprechen Sie!",
            exampleDE: "Wir haben lange über das neue Projekt gesprochen.",
            exampleZH: "我们就这个新项目深入聊了很久。",
            grammarTip: "元音变化仅发生在单数第二、三人称（du/er）及 du 命令式（Sprich!）。"
        ),
        VerbEntry(
            id: "v_fahren", infinitive: "fahren", chinese: "乘车；驾驶；前往", english: "to drive / go", level: .a1, category: .stemChanging,
            auxiliary: "sein", partizipII: "gefahren",
            praesens: VerbForms(ich: "fahre", du: "fährst", erSieEs: "fährt", wir: "fahren", ihr: "fahrt", sieSie: "fahren"),
            praeteritum: VerbForms(ich: "fuhr", du: "fuhrst", erSieEs: "fuhr", wir: "fuhren", ihr: "fuhrt", sieSie: "fuhren"),
            imperativeDu: "Fahr!", imperativeIhr: "Fahrt!", imperativeSie: "Fahren Sie!",
            exampleDE: "Letztes Wochenende sind wir mit dem Zug nach Dresden gefahren.",
            exampleZH: "上周末我们坐火车去了德累斯顿。",
            grammarTip: "表位移用 sein 作完成时助动词；du fährst / er fährt 发生 a → ä 变音。"
        ),
        VerbEntry(
            id: "v_lesen", infinitive: "lesen", chinese: "阅读", english: "to read", level: .a1, category: .stemChanging,
            auxiliary: "haben", partizipII: "gelesen",
            praesens: VerbForms(ich: "lese", du: "liest", erSieEs: "liest", wir: "lesen", ihr: "lest", sieSie: "lesen"),
            praeteritum: VerbForms(ich: "las", du: "lasest", erSieEs: "las", wir: "lasen", ihr: "last", sieSie: "lasen"),
            imperativeDu: "Lies!", imperativeIhr: "Lest!", imperativeSie: "Lesen Sie!",
            exampleDE: "Abends liest sie gern Artikel auf Deutsch.",
            exampleZH: "晚上她喜欢读德语文章。",
            grammarTip: "e → ie 变音，且词干以 s 结尾，因此 du 与 er/sie/es 均为 liest。"
        ),
        VerbEntry(
            id: "v_nehmen", infinitive: "nehmen", chinese: "拿；点餐；搭乘", english: "to take", level: .a1, category: .stemChanging,
            auxiliary: "haben", partizipII: "genommen",
            praesens: VerbForms(ich: "nehme", du: "nimmst", erSieEs: "nimmt", wir: "nehmen", ihr: "nehmt", sieSie: "nehmen"),
            praeteritum: VerbForms(ich: "nahm", du: "nahmst", erSieEs: "nahm", wir: "nahmen", ihr: "nahmt", sieSie: "nahmen"),
            imperativeDu: "Nimm!", imperativeIhr: "Nehmt!", imperativeSie: "Nehmen Sie!",
            exampleDE: "Ich habe die nächste S-Bahn genommen.",
            exampleZH: "我坐了下一班城铁。",
            grammarTip: "词干 eh → imm（du nimmst, er nimmt, Nimm!），极高频必背。"
        ),
        VerbEntry(
            id: "v_geben", infinitive: "geben", chinese: "给；存在（es gibt）", english: "to give", level: .a1, category: .stemChanging,
            auxiliary: "haben", partizipII: "gegeben",
            praesens: VerbForms(ich: "gebe", du: "gibst", erSieEs: "gibt", wir: "geben", ihr: "gebt", sieSie: "geben"),
            praeteritum: VerbForms(ich: "gab", du: "gabst", erSieEs: "gab", wir: "gaben", ihr: "gabt", sieSie: "gaben"),
            imperativeDu: "Gib!", imperativeIhr: "Gebt!", imperativeSie: "Geben Sie!",
            exampleDE: "In der Nähe gibt es einen sehr ruhigen Park.",
            exampleZH: "附近有一座非常安静的公园。",
            grammarTip: "es gibt 永远接第四格 Akkusativ（einen Park），无论名词单复数均用 gibt。"
        ),
        VerbEntry(
            id: "v_sehen", infinitive: "sehen", chinese: "看见；观看", english: "to see", level: .a1, category: .stemChanging,
            auxiliary: "haben", partizipII: "gesehen",
            praesens: VerbForms(ich: "sehe", du: "siehst", erSieEs: "sieht", wir: "sehen", ihr: "seht", sieSie: "sehen"),
            praeteritum: VerbForms(ich: "sah", du: "sahst", erSieEs: "sah", wir: "sahen", ihr: "saht", sieSie: "sahen"),
            imperativeDu: "Sieh!", imperativeIhr: "Seht!", imperativeSie: "Sehen Sie!",
            exampleDE: "Hast du diesen neuen Film schon gesehen?",
            exampleZH: "你已经看过这部新电影了吗？",
            grammarTip: "e → ie 变音（du siehst, er sieht）。"
        ),
        VerbEntry(
            id: "v_helfen", infinitive: "helfen", chinese: "帮助", english: "to help", level: .a1, category: .stemChanging,
            auxiliary: "haben", partizipII: "geholfen",
            praesens: VerbForms(ich: "helfe", du: "hilfst", erSieEs: "hilft", wir: "helfen", ihr: "helft", sieSie: "helfen"),
            praeteritum: VerbForms(ich: "half", du: "halfst", erSieEs: "half", wir: "halfen", ihr: "halft", sieSie: "halfen"),
            imperativeDu: "Hilf!", imperativeIhr: "Helft!", imperativeSie: "Helfen Sie!",
            exampleDE: "Danke, deine Erklärung hat mir wirklich geholfen!",
            exampleZH: "谢谢，你的解释真的帮到我了！",
            grammarTip: "支配第三格 Dativ（mir / dir / ihm / ihr / uns / Ihnen）。"
        ),
        VerbEntry(
            id: "v_gehen", infinitive: "gehen", chinese: "走；去", english: "to go / walk", level: .a1, category: .irregular,
            auxiliary: "sein", partizipII: "gegangen",
            praesens: VerbForms(ich: "gehe", du: "gehst", erSieEs: "geht", wir: "gehen", ihr: "geht", sieSie: "gehen"),
            praeteritum: VerbForms(ich: "ging", du: "gingst", erSieEs: "ging", wir: "gingen", ihr: "gingt", sieSie: "gingen"),
            imperativeDu: "Geh!", imperativeIhr: "Geht!", imperativeSie: "Gehen Sie!",
            exampleDE: "Nach dem Mittagessen sind wir kurz spazieren gegangen.",
            exampleZH: "午饭后我们去散了会儿步。",
            grammarTip: "位移完成时用 sein：ich bin gegangen；问好 Wie geht es dir? 亦源于此。"
        ),
        VerbEntry(
            id: "v_kommen", infinitive: "kommen", chinese: "来；来自", english: "to come", level: .a1, category: .irregular,
            auxiliary: "sein", partizipII: "gekommen",
            praesens: VerbForms(ich: "komme", du: "kommst", erSieEs: "kommt", wir: "kommen", ihr: "kommt", sieSie: "kommen"),
            praeteritum: VerbForms(ich: "kam", du: "kamst", erSieEs: "kam", wir: "kamen", ihr: "kamt", sieSie: "kamen"),
            imperativeDu: "Komm!", imperativeIhr: "Kommt!", imperativeSie: "Kommen Sie!",
            exampleDE: "Der Zug ist heute genau pünktlich angekommen.",
            exampleZH: "火车今天分秒不差地准点到达了。",
            grammarTip: "位移完成时用 sein；aus + 国家/城市表示来自某地。"
        ),
        VerbEntry(
            id: "v_koennen", infinitive: "können", chinese: "能够；会", english: "can / be able to", level: .a1, category: .modal,
            auxiliary: "haben", partizipII: "gekonnt",
            praesens: VerbForms(ich: "kann", du: "kannst", erSieEs: "kann", wir: "können", ihr: "könnt", sieSie: "können"),
            praeteritum: VerbForms(ich: "konnte", du: "konntest", erSieEs: "konnte", wir: "konnten", ihr: "konntet", sieSie: "konnten"),
            imperativeDu: "—", imperativeIhr: "—", imperativeSie: "—",
            exampleDE: "Ich kann diese Anleitung schon ohne Wörterbuch verstehen.",
            exampleZH: "我已经可以不用词典看懂这份说明了。",
            grammarTip: "情态动词句框铁律：情态动词变位在第二位，实义动词原形放句尾！"
        ),
        VerbEntry(
            id: "v_muessen", infinitive: "müssen", chinese: "必须；不得不", english: "must / have to", level: .a1, category: .modal,
            auxiliary: "haben", partizipII: "gemusst",
            praesens: VerbForms(ich: "muss", du: "musst", erSieEs: "muss", wir: "müssen", ihr: "müsst", sieSie: "müssen"),
            praeteritum: VerbForms(ich: "musste", du: "musstest", erSieEs: "musste", wir: "mussten", ihr: "musstet", sieSie: "mussten"),
            imperativeDu: "—", imperativeIhr: "—", imperativeSie: "—",
            exampleDE: "Ich muss morgen früh meinen Reisepass abholen.",
            exampleZH: "我明早必须去取护照。",
            grammarTip: "重要避坑：nicht müssen = 不必（don't have to），表“禁止”要用 nicht dürfen！"
        ),
        VerbEntry(
            id: "v_wollen", infinitive: "wollen", chinese: "想要；打算", english: "to want", level: .a1, category: .modal,
            auxiliary: "haben", partizipII: "gewollt",
            praesens: VerbForms(ich: "will", du: "willst", erSieEs: "will", wir: "wollen", ihr: "wollt", sieSie: "wollen"),
            praeteritum: VerbForms(ich: "wollte", du: "wolltest", erSieEs: "wollte", wir: "wollten", ihr: "wolltet", sieSie: "wollten"),
            imperativeDu: "—", imperativeIhr: "—", imperativeSie: "—",
            exampleDE: "Nächstes Jahr will ich die B1-Prüfung ablegen.",
            exampleZH: "明年我打算参加 B1 考试。",
            grammarTip: "ich will 语气较直接坚定；点餐或向陌生人请求时请用 ich möchte。"
        ),
        VerbEntry(
            id: "v_duerfen", infinitive: "dürfen", chinese: "被允许；可以", english: "may / be allowed to", level: .a1, category: .modal,
            auxiliary: "haben", partizipII: "gedurft",
            praesens: VerbForms(ich: "darf", du: "darfst", erSieEs: "darf", wir: "dürfen", ihr: "dürft", sieSie: "dürfen"),
            praeteritum: VerbForms(ich: "durfte", du: "durftest", erSieEs: "durfte", wir: "durften", ihr: "durftet", sieSie: "durften"),
            imperativeDu: "—", imperativeIhr: "—", imperativeSie: "—",
            exampleDE: "Darf ich hier kurz das Fenster öffnen?",
            exampleZH: "请问我可以在这里稍微开一下窗吗？",
            grammarTip: "礼貌征询许可首选 Darf ich...；nicht dürfen 表示严格禁止。"
        ),
        VerbEntry(
            id: "v_sollen", infinitive: "sollen", chinese: "应该（受委托/建议）", english: "should / supposed to", level: .a2, category: .modal,
            auxiliary: "haben", partizipII: "gesollt",
            praesens: VerbForms(ich: "soll", du: "sollst", erSieEs: "soll", wir: "sollen", ihr: "sollt", sieSie: "sollen"),
            praeteritum: VerbForms(ich: "sollte", du: "solltest", erSieEs: "sollte", wir: "sollten", ihr: "solltet", sieSie: "sollten"),
            imperativeDu: "—", imperativeIhr: "—", imperativeSie: "—",
            exampleDE: "Der Arzt sagt, ich soll viel Wasser trinken und mich ausruhen.",
            exampleZH: "医生说我应该多喝水并好好休息。",
            grammarTip: "建议某人做某事更礼貌的说法用虚拟式 sollte：Du solltest mehr schlafen。"
        ),
        VerbEntry(
            id: "v_einkaufen", infinitive: "einkaufen", chinese: "购物；买菜", english: "to shop", level: .a1, category: .separable,
            auxiliary: "haben", partizipII: "eingekauft",
            praesens: VerbForms(ich: "kaufe ... ein", du: "kaufst ... ein", erSieEs: "kauft ... ein", wir: "kaufen ... ein", ihr: "kauft ... ein", sieSie: "kaufen ... ein"),
            praeteritum: VerbForms(ich: "kaufte ... ein", du: "kauftest ... ein", erSieEs: "kaufte ... ein", wir: "kauften ... ein", ihr: "kauftet ... ein", sieSie: "kauften ... ein"),
            imperativeDu: "Kauf ein!", imperativeIhr: "Kauft ein!", imperativeSie: "Kaufen Sie ein!",
            exampleDE: "Wir kaufen heute Nachmittag für das Abendessen ein.",
            exampleZH: "我们今天下午去买晚饭食材。",
            grammarTip: "可分动词完成时将 -ge- 夹在前缀与词干之间：ein + ge + kauft。"
        ),
        VerbEntry(
            id: "v_aufstehen", infinitive: "aufstehen", chinese: "起床", english: "to get up", level: .a1, category: .separable,
            auxiliary: "sein", partizipII: "aufgestanden",
            praesens: VerbForms(ich: "stehe ... auf", du: "stehst ... auf", erSieEs: "steht ... auf", wir: "stehen ... auf", ihr: "steht ... auf", sieSie: "stehen ... auf"),
            praeteritum: VerbForms(ich: "stand ... auf", du: "standst ... auf", erSieEs: "stand ... auf", wir: "standen ... auf", ihr: "standet ... auf", sieSie: "standen ... auf"),
            imperativeDu: "Steh auf!", imperativeIhr: "Steht auf!", imperativeSie: "Stehen Sie auf!",
            exampleDE: "Am Sonntag bin ich erst um neun Uhr aufgestanden.",
            exampleZH: "周日我九点才起床。",
            grammarTip: "表身体姿态变化，完成时使用 sein（bin aufgestanden）。"
        ),
        VerbEntry(
            id: "v_anrufen", infinitive: "anrufen", chinese: "打电话给", english: "to call (phone)", level: .a1, category: .separable,
            auxiliary: "haben", partizipII: "angerufen",
            praesens: VerbForms(ich: "rufe ... an", du: "rufst ... an", erSieEs: "ruft ... an", wir: "rufen ... an", ihr: "ruft ... an", sieSie: "rufen ... an"),
            praeteritum: VerbForms(ich: "rief ... an", du: "riefst ... an", erSieEs: "rief ... an", wir: "riefen ... an", ihr: "rieft ... an", sieSie: "riefen ... an"),
            imperativeDu: "Ruf an!", imperativeIhr: "Ruft an!", imperativeSie: "Rufen Sie an!",
            exampleDE: "Ich rufe dich heute Abend kurz an.",
            exampleZH: "我今晚给你打个简短的电话。",
            grammarTip: "注意：anrufen 接第四格 Akkusativ（dich / ihn / Sie），不要受中文“给”干扰误用第三格！"
        ),
        VerbEntry(
            id: "v_wissen", infinitive: "wissen", chinese: "知道（事实）", english: "to know (a fact)", level: .a2, category: .irregular,
            auxiliary: "haben", partizipII: "gewusst",
            praesens: VerbForms(ich: "weiß", du: "weißt", erSieEs: "weiß", wir: "wissen", ihr: "wisst", sieSie: "wissen"),
            praeteritum: VerbForms(ich: "wusste", du: "wusstest", erSieEs: "wusste", wir: "wussten", ihr: "wusstet", sieSie: "wussten"),
            imperativeDu: "Wisse!", imperativeIhr: "Wisst!", imperativeSie: "Wissen Sie!",
            exampleDE: "Weißt du, wann der nächste Zug nach Köln abfährt?",
            exampleZH: "你知道下一班去科隆的火车几点发车吗？",
            grammarTip: "单数变位类似情态动词（ich/er weiß 无词尾）；区分 wissen（事实/从句）vs kennen（人/城市/书籍）。"
        )
    ]

    // MARK: - 10 Spiral A1–B1 Grammar Modules
    public static let topics: [GrammarTopic] = [
        GrammarTopic(
            id: "g01_genus", chapterNumber: 1, titleDE: "Genus & Plural", titleZH: "名词三性与复数铁律", level: .a1,
            summary: "德语每个名词都天生带有语法性别：阳性（der）、阴性（die）或中性（das）。记名词时永远连同定冠词作为整体记忆，并活用高频后缀铁律快速判断。",
            keyTakeaways: [
                "阴性 die 100% 铁律后缀：-ung, -heit, -keit, -schaft, -tät, -ion, -in（女性职业）",
                "中性 das 强规律后缀：-chen, -lein（100%）, -ment, -um, -ma，以及动词名词化（das Lesen）",
                "阳性 der 高频规律：星期、月份、四季、天气现象，以及 -ling, -ismus, -ig, -or",
                "复合名词的词性永远由最后一个词决定：die Arbeit + das Zimmer → das Arbeitszimmer"
            ],
            tables: [
                GrammarTable(
                    title: "高频名词后缀速查表",
                    headers: ["词性", "定冠词", "核心后缀 / 类别", "典型例词"],
                    rows: [
                        ["阳性 Maskulinum", "der", "-ling, -ismus, -or, -ig, 星期/四季/天气", "der Frühling, der Motor, der Montag"],
                        ["阴性 Femininum", "die", "-ung, -heit, -keit, -schaft, -tät, -ion, -ei", "die Wohnung, die Gesundheit, die Universität"],
                        ["中性 Neutrum", "das", "-chen, -lein, -um, -ment, Ge-..., 动词名词化", "das Brötchen, das Studium, das Lernen"]
                    ]
                )
            ],
            examples: [
                GrammarExample(german: "Die Wohnung hat ein kleines Arbeitszimmer.", highlight: "Die Wohnung / ein kleines Arbeitszimmer", chinese: "这套公寓有一间小书房。", note: "-ung 必阴性；复合词词性看末尾 Zimmer（das）"),
                GrammarExample(german: "Das Brötchen aus der Bäckerei schmeckt frisch.", highlight: "Das Brötchen / der Bäckerei", chinese: "面包房买的小面包尝起来很新鲜。", note: "-chen 必中性；-ei 必阴性，aus 后接第三格 der")
            ],
            commonPitfall: "切忌只背单词不背冠词！不要记「Tisch = 桌子」，要直接建立语音反射「der Tisch, die Tische」。"
        ),
        GrammarTopic(
            id: "g02_v2", chapterNumber: 2, titleDE: "Wortstellung & V2-Regel", titleZH: "德语语序铁律：动词第二位与句框", level: .a1,
            summary: "德语陈述句有一条不可动摇的黄金法则：变位动词永远站在整个句子的第 2 个语法成分位置（V2），而非第 2 个单词。",
            keyTakeaways: [
                "陈述句标准语序：主语 + 变位动词(V2) + 其他成分",
                "时间/地点状语提前强调时，主语自动退到动词后面（倒装），动词牢牢锁死在 V2",
                "一般疑问句（Ja/Nein）变位动词移至第一位（V1）；特殊疑问句（W-Frage）疑问词占第一位、动词占第二位",
                "情态动词、完成时和可分动词会形成「句框（Satzklammer）」：变位部分在 V2，另一半锁定在句尾"
            ],
            tables: [
                GrammarTable(
                    title: "三大基础句型语序对比",
                    headers: ["句型", "位置 1 (Vorfeld)", "位置 2 (V2 动词)", "中场 (Mittelfeld)", "句尾 (Satzende)"],
                    rows: [
                        ["陈述句（常规）", "Ich", "lerne", "heute Abend", "Deutsch."],
                        ["陈述句（时间提前）", "Heute Abend", "lerne", "ich", "Deutsch."],
                        ["情态动词句框", "Ich", "möchte", "morgen nach Berlin", "fahren."],
                        ["可分动词句框", "Der Zug", "fährt", "um acht Uhr", "ab."]
                    ]
                )
            ],
            examples: [
                GrammarExample(german: "Am Wochenende fahre ich mit dem ICE nach Hamburg.", highlight: "Am Wochenende fahre ich", chinese: "周末我乘 ICE 去汉堡。", note: "Am Wochenende 整体占位置 1，fahre 紧跟在位置 2"),
                GrammarExample(german: "Morgen muss ich leider sehr früh aufstehen.", highlight: "muss ... aufstehen", chinese: "明天我遗憾必须起得很早。", note: "情态动词 muss 在 V2，可分动词原形合体放句尾")
            ],
            commonPitfall: "中文母语者最常把时间放句首后仍写「Heute ich lerne...」——记住德语绝不允许两个成分挤在动词前面，必须倒装成「Heute lerne ich...」。"
        ),
        GrammarTopic(
            id: "g03_akkusativ", chapterNumber: 3, titleDE: "Nominativ & Akkusativ", titleZH: "第一格与第四格：阳性唯一变形法则", level: .a1,
            summary: "第一格（Nominativ）标示主语“谁在做”，第四格（Akkusativ）标示直接宾语“作用在谁身上”。最让人安心的规律是：从第一格到第四格，只有阳性单数发生变化（der → den / ein → einen）！",
            keyTakeaways: [
                "仅阳性单数变化：der → den, ein → einen, kein → keinen, mein → meinen",
                "阴性（die / eine）、中性（das / ein）与复数（die）在第一、四格完全同形",
                "必接第四格的高频结构：haben, brauchen, suchen, nehmen, kaufen, es gibt",
                "必接第四格的 5 个核心介词（口诀 FUDGO）：für, um, durch, gegen, ohne"
            ],
            tables: [
                GrammarTable(
                    title: "Nominativ vs. Akkusativ 速览",
                    headers: ["词性", "Nominativ (主语)", "Akkusativ (直接宾语)", "例句片段"],
                    rows: [
                        ["阳性 (m)", "der / ein / kein", "den / einen / keinen", "Ich trinke einen Kaffee."],
                        ["阴性 (f)", "die / eine / keine", "die / eine / keine", "Ich lese eine Zeitung."],
                        ["中性 (n)", "das / ein / kein", "das / ein / kein", "Ich nehme das Brötchen."],
                        ["复数 (Pl.)", "die / — / keine", "die / — / keine", "Ich lerne neue Wörter."]
                    ]
                )
            ],
            examples: [
                GrammarExample(german: "Ich suche einen ruhigen Platz für meinen Laptop.", highlight: "einen ruhigen Platz / für meinen Laptop", chinese: "我在找一个安静的位置放我的笔记本电脑。", note: "suchen 与介词 für 均要求第四格"),
                GrammarExample(german: "Ohne einen gültigen Fahrschein darf man nicht mitfahren.", highlight: "Ohne einen gültigen Fahrschein", chinese: "没有有效车票不允许乘车。", note: "ohne 永远接第四格")
            ],
            commonPitfall: "动词 sein 和 werden 的表语仍是第一格（Er ist ein guter Ingenieur），切勿误用成第四格 einen！"
        ),
        GrammarTopic(
            id: "g04_dativ", chapterNumber: 4, titleDE: "Der Dativ", titleZH: "第三格：对象、感受与高频介词", level: .a2,
            summary: "第三格（Dativ）用于表示动作的间接对象（给谁/帮谁）、感受主体（我觉得怎样）以及所有静态位置。核心变形记忆口诀：「m-r-m-n」（dem, der, dem, den + 复数名词词尾加 -n）。",
            keyTakeaways: [
                "定冠词第三格：阳性 dem、阴性 der、中性 dem、复数 den（且复数名词末尾加 -n）",
                "必背第三格动词：helfen, danken, gefallen, gehören, passen, schmecken, wehtun",
                "必接第三格的 8 个核心介词：aus, bei, mit, nach, seit, von, zu, gegenüber",
                "高频缩合形式：zu dem = zum, zu der = zur, bei dem = beim, von dem = vom"
            ],
            tables: [
                GrammarTable(
                    title: "第三格冠词与人称代词一览",
                    headers: ["类别", "阳性", "阴性", "中性", "复数"],
                    rows: [
                        ["定冠词", "dem", "der", "dem", "den (+n)"],
                        ["不定冠词", "einem", "einer", "einem", "—"],
                        ["人称代词", "mir (我) / dir (你)", "ihm (他/它) / ihr (她)", "uns (我们) / euch (你们)", "ihnen (他们) / Ihnen (您)"]
                    ]
                )
            ],
            examples: [
                GrammarExample(german: "Ich fahre jeden Morgen mit der U-Bahn zur Arbeit.", highlight: "mit der U-Bahn / zur Arbeit", chinese: "我每天早上乘地铁去上班。", note: "mit 与 zu 均支配第三格；die U-Bahn → der U-Bahn"),
                GrammarExample(german: "Kannst du mir bei dieser Aufgabe kurz helfen?", highlight: "mir / bei dieser Aufgabe", chinese: "你能在这项任务上帮我一下吗？", note: "helfen 与 bei 均支配第三格")
            ],
            commonPitfall: "阴性第三格变成 der（如 mit der Bahn），初学者容易误以为那是阳性，其实要结合介词和句子成分判断！"
        ),
        GrammarTopic(
            id: "g05_wechsel", chapterNumber: 5, titleDE: "Wechselpräpositionen", titleZH: "静三动四：九大双向方位介词", level: .a2,
            summary: "九个表示空间关系的介词（in, an, auf, unter, über, vor, hinter, neben, zwischen）既可接第三格也可接第四格：问「在哪里 Wo?」用第三格，问「去哪里 Wohin?」用第四格。",
            keyTakeaways: [
                "静态位置（Wo?）：stehen, liegen, sitzen, hängen, sein → 第三格 Dativ",
                "方向移动（Wohin?）：stellen, legen, setzen, hängen, gehen, fahren → 第四格 Akkusativ",
                "常用缩合：in dem = im, an dem = am；in das = ins, an das = ans",
                "空间关系精析：in（内部）、auf（水平表面接触）、an（垂直面接触或紧邻边缘，如窗户/墙/海边）"
            ],
            tables: [
                GrammarTable(
                    title: "静三动四黄金动词对",
                    headers: ["动作 (Wohin? + Akk.)", "状态 (Wo? + Dat.)", "中文对照"],
                    rows: [
                        ["stellen (竖着放)", "stehen (立着)", "Ich stelle die Tasse auf den Tisch. → Sie steht auf dem Tisch."],
                        ["legen (平着放)", "liegen (躺着/放着)", "Ich lege das Buch auf das Bett. → Es liegt auf dem Bett."],
                        ["setzen (坐下/放置)", "sitzen (坐着)", "Ich setze mich auf den Stuhl. → Ich sitze auf dem Stuhl."]
                    ]
                )
            ],
            examples: [
                GrammarExample(german: "Er stellt den Schreibtisch ans Fenster.", highlight: "ans (= an das) Fenster", chinese: "他把书桌摆到窗边。", note: "Wohin? 动态放置 → 第四格"),
                GrammarExample(german: "Der Schreibtisch steht jetzt am Fenster.", highlight: "am (= an dem) Fenster", chinese: "书桌现在立在窗边。", note: "Wo? 静态位置 → 第三格")
            ],
            commonPitfall: "并不是句子里有动作就用第四格！例如「Ich gehe im Park spazieren」（我在公园里散步），没有跨越边界进入新位置，依然是在公园内部（Wo?），所以用第三格 im Park。"
        ),
        GrammarTopic(
            id: "g06_perfekt", chapterNumber: 6, titleDE: "Das Perfekt", titleZH: "现在完成时：口语讲过去的主力时态", level: .a2,
            summary: "德语日常口语谈论过去发生的事，90% 使用现在完成时（Perfekt）：由助动词 haben 或 sein（位于 V2）+ 句尾的第二分词（Partizip II）构成句框。",
            keyTakeaways: [
                "什么时候用 sein？① 空间位移（gehen, fahren, fliegen, kommen, umsteigen）；② 状态变化（aufwachen, einschlafen, werden）；③ 特例 sein, bleiben, passieren",
                "其余绝大多数动词（特别是带第四格宾语的及物动词）均使用 haben",
                "规则分词：ge- + 词干 + -t（gemacht, gelernt）；不可分前缀（be-, er-, ver-, ent-）及 -ieren 结尾不加 ge-（verstanden, studiert）",
                "情态动词、sein（war）、haben（hatte）和 es gab 在口语中习惯直接用过去时 Präteritum"
            ],
            tables: [
                GrammarTable(
                    title: "第二分词（Partizip II）构成速查",
                    headers: ["类型", "构成方式", "例词"],
                    rows: [
                        ["规则动词", "ge + 词干 + t", "machen → gemacht, kaufen → gekauft"],
                        ["可分动词", "前缀 + ge + 词干 + t/en", "einkaufen → eingekauft, aufstehen → aufgestanden"],
                        ["不可分动词", "无 ge-（前缀 be-/ver-/er-/ent-）", "verstehen → verstanden, erklären → erklärt"],
                        ["-ieren 动词", "无 ge-，结尾 -t", "studieren → studiert, reservieren → reserviert"]
                    ]
                )
            ],
            examples: [
                GrammarExample(german: "Gestern bin ich früh aufgestanden und habe ein Kapitel gelesen.", highlight: "bin ... aufgestanden / habe ... gelesen", chinese: "昨天我起得很早，还读了一章书。", note: "aufstehen 用 sein，lesen 用 haben"),
                GrammarExample(german: "Wir haben schon einen Tisch für acht Uhr reserviert.", highlight: "haben ... reserviert", chinese: "我们已经预订了八点的餐桌。", note: "-ieren 动词不加 ge-")
            ],
            commonPitfall: "切记把 Partizip II 坚定地放到整个句子的最末尾，不要像英语一样紧跟在 haben 后面！"
        ),
        GrammarTopic(
            id: "g07_nebensatz", chapterNumber: 7, titleDE: "Nebensätze (V-letzt)", titleZH: "从句语序：变位动词移至句尾", level: .a2,
            summary: "由 weil（因为）、dass（……这件事）、wenn（如果/当）、ob（是否）、obwohl（尽管）引导的从句遵循一条铁律：主句与从句之间必须打逗号，且从句的变位动词移至最末尾！",
            keyTakeaways: [
                "从句结构：连词 + 主语 + 其他成分 + 变位动词（V-letzt）",
                "如果从句放在主句前面，整个从句充当位置 1，逗号后紧跟主句的变位动词（动词贴逗号！）",
                "可分动词在从句中不再拆分，重新合并放在句尾（... weil der Zug pünktlich abfährt）",
                "注意区分：denn / aber / und / oder 是并列连词（ADUSO），后面保持普通 V2 语序，动词不放句尾！"
            ],
            tables: [
                GrammarTable(
                    title: "常见从句连词一览",
                    headers: ["连词", "含义", "例句"],
                    rows: [
                        ["weil / da", "因为", "Ich lerne Deutsch, weil ich in München arbeiten möchte."],
                        ["dass", "……（宾语/主语从句）", "Ich finde es toll, dass die App offline läuft."],
                        ["wenn", "如果；每当", "Wenn es regnet, nehme ich die U-Bahn."],
                        ["ob", "是否（间接疑问）", "Ich weiß nicht, ob das Geschäft noch geöffnet ist."],
                        ["obwohl", "尽管；虽然", "Er joggt im Park, obwohl es sehr kalt ist."]
                    ]
                )
            ],
            examples: [
                GrammarExample(german: "Obwohl die Grammatik am Anfang komplex wirkt, folgt sie klaren Regeln.", highlight: "Obwohl ... wirkt, folgt sie", chinese: "尽管语法起初显得复杂，但它遵循清晰的规律。", note: "从句前置时形成“动词, 动词”的经典德语结构"),
                GrammarExample(german: "Ich lerne jeden Tag ein wenig, weil Kontinuität am wichtigsten ist.", highlight: "weil ... ist", chinese: "我每天学一点，因为持之以恒最重要。", note: "weil 从句变位动词 ist 置尾")
            ],
            commonPitfall: "千万别把 weil（动词置尾）和 denn（正常 V2 语序）混用：weil ich Zeit habe ✓ vs denn ich habe Zeit ✓。"
        ),
        GrammarTopic(
            id: "g08_adjektiv", chapterNumber: 8, titleDE: "Adjektivdeklination", titleZH: "形容词词尾三步法则", level: .b1,
            summary: "德语形容词作定语（放在名词前）需要加词尾。不必死记 48 个格子——抓住“信号清晰度原则”：前面冠词已经把性数格表达清楚时形容词偷懒用 -e/-en；否则由形容词自己补上强词尾！",
            keyTakeaways: [
                "定冠词（der/die/das）后：只有 5 个“手枪区域”格子用 -e（三性单数一格 + 阴中单数四格），其余全部 -en！",
                "不定冠词（ein/kein/mein）后：单数一格与阴中四格因为 ein 看不出词性，形容词必须显性标出 -er / -e / -es；其余全部 -en！",
                "无冠词时：形容词直接借用定冠词的末尾字母（如 guter Kaffee, frisches Brot, mit kaltem Wasser）",
                "形容词作表语（在 sein/werden 后）永远不加词尾：Der Kaffee ist heiß。"
            ],
            tables: [
                GrammarTable(
                    title: "定冠词后形容词词尾（极简记忆法）",
                    headers: ["格", "阳性 (der)", "阴性 (die)", "中性 (das)", "复数 (die)"],
                    rows: [
                        ["Nominativ", "der gute Kaffee", "die gute Idee", "das gute Brot", "die guten Wörter"],
                        ["Akkusativ", "den guten Kaffee", "die gute Idee", "das gute Brot", "die guten Wörter"],
                        ["Dativ", "dem guten Kaffee", "der guten Idee", "dem guten Brot", "den guten Wörtern"],
                        ["Genitiv", "des guten Kaffees", "der guten Idee", "des guten Brotes", "der guten Wörter"]
                    ]
                )
            ],
            examples: [
                GrammarExample(german: "Ich trinke morgens gern einen starken Kaffee.", highlight: "einen starken Kaffee", chinese: "我早晨喜欢喝一杯浓咖啡。", note: "阳性第四格 einen 已给出信号，形容词加 -en"),
                GrammarExample(german: "Das ist ein sehr übersichtliches Design.", highlight: "ein sehr übersichtliches Design", chinese: "这是一个非常清晰明了的设计。", note: "中性第一格 ein 信号不足，形容词补上 -es")
            ],
            commonPitfall: "记住：第三格（Dativ）和复数在有冠词的情况下，形容词词尾 100% 都是 -en，几乎零出错！"
        ),
        GrammarTopic(
            id: "g09_konjunktiv2", chapterNumber: 9, titleDE: "Konjunktiv II", titleZH: "第二虚拟式：礼貌请求与委婉建议", level: .b1,
            summary: "第二虚拟式是让德语从“生硬直译”升级为“得体优雅”的关键：用于礼貌请求、温和建议以及非现实假设。",
            keyTakeaways: [
                "高频核心词直接用专属虚拟式：wäre（sein）、hätte（haben）、könnte（können）、würde（werden）、sollte（sollen）",
                "其余绝大多数动词使用「würde + 句尾动词原形」结构，简洁地道",
                "礼貌升级：Kannst du...? → Könntest du bitte...?；Ich will... → Ich hätte gern... / Ich würde gern..."
            ],
            tables: [
                GrammarTable(
                    title: "高频第二虚拟式变位",
                    headers: ["人称", "sein → wäre", "haben → hätte", "können → könnte", "werden → würde"],
                    rows: [
                        ["ich", "wäre", "hätte", "könnte", "würde"],
                        ["du", "wärst", "hättest", "könntest", "würdest"],
                        ["er/sie/es", "wäre", "hätte", "könnte", "würde"],
                        ["wir / sie / Sie", "wären", "hätten", "könnten", "würden"]
                    ]
                )
            ],
            examples: [
                GrammarExample(german: "Könnten Sie mir bitte die Unterlagen per E-Mail schicken?", highlight: "Könnten ... schicken", chinese: "请问您能把资料通过邮件发给我吗？", note: "职场最得体的礼貌请求"),
                GrammarExample(german: "Wenn ich mehr Zeit hätte, würde ich jeden Tag ein Kapitel lesen.", highlight: "hätte / würde ... lesen", chinese: "如果我有更多时间，我每天都会读一章。", note: "非现实条件句：从句 hätte，主句 würde + 原形")
            ],
            commonPitfall: "不要说 würde sein 或 würde haben——对 sein、haben 和情态动词，德国人几乎永远直接用 wäre / hätte / könnte！"
        ),
        GrammarTopic(
            id: "g10_genitiv", chapterNumber: 10, titleDE: "Der Genitiv", titleZH: "第二格：所属关系与书面高级介词", level: .b1,
            summary: "第二格（Genitiv）主要用于书面语、新闻、技术文档及正式沟通，表达“……的”所属关系，并与 wegen / während / trotz / statt 等高效介词连用。",
            keyTakeaways: [
                "定冠词第二格：阳性/中性 des（单音节名词常加 -es，多音节加 -s）；阴性/复数 der",
                "四大 B1 高频第二格介词：wegen（因为）、während（在……期间）、trotz（尽管）、statt（代替）",
                "口语中也常见用 von + Dativ 替代所属关系（die Farbe von dem Auto），但书面语与 B1 写作推荐规范使用 Genitiv"
            ],
            tables: [
                GrammarTable(
                    title: "第二格核心形式",
                    headers: ["词性", "定冠词", "不定冠词", "典型短语"],
                    rows: [
                        ["阳性 (m)", "des (+s/es)", "eines (+s/es)", "trotz des starken Regens"],
                        ["阴性 (f)", "der", "einer", "während der Besprechung"],
                        ["中性 (n)", "des (+s/es)", "eines (+s/es)", "am Ende des Tages"],
                        ["复数 (Pl.)", "der", "—", "wegen der neuen Regeln"]
                    ]
                )
            ],
            examples: [
                GrammarExample(german: "Wegen des starken Regens blieben wir im Museum.", highlight: "Wegen des starken Regens", chinese: "由于下大雨，我们留在了博物馆里。", note: "wegen + Genitiv，阳性名词 Regen 加词尾 -s"),
                GrammarExample(german: "Während der Besprechung machen wir kurze Notizen.", highlight: "Während der Besprechung", chinese: "开会期间我们做简短笔记。", note: "阴性名词 Besprechung 变为 der Besprechung")
            ],
            commonPitfall: "使用 des/eines 时，别忘了给后面的阳性或中性名词本身也加上 -s 或 -es（如 des Tages、des Projekts）！"
        )
    ]

    // MARK: - Interactive 4-Case Matrix Data
    public static let determinerTypes: [String] = ["定冠词 (der/die/das)", "不定冠词 (ein/eine)", "否定冠词 (kein)", "物主冠词 (mein)"]
    public static let caseNames: [String] = ["Nominativ", "Akkusativ", "Dativ", "Genitiv"]
    public static let genderColumns: [(key: String, title: String, gender: GermanGender)] = [
        ("m", "Maskulinum (阳)", .masculine),
        ("f", "Femininum (阴)", .feminine),
        ("n", "Neutrum (中)", .neuter),
        ("pl", "Plural (复)", .plural)
    ]

    public static func matrixCell(determiner: String, caseName: String, genderKey: String) -> CaseMatrixExample {
        let map: [String: [String: (form: String, de: String, zh: String, note: String)]] = [
            "定冠词 (der/die/das)": [
                "Nominativ_m": ("der", "Der Kaffee ist noch warm.", "咖啡还是温热的。", "主语位置使用第一格阳性 der。"),
                "Nominativ_f": ("die", "Die Wohnung ist sehr hell.", "这套公寓非常明亮。", "主语位置使用第一格阴性 die。"),
                "Nominativ_n": ("das", "Das Buch liegt auf dem Tisch.", "书放在桌子上。", "主语位置使用第一格中性 das。"),
                "Nominativ_pl": ("die", "Die Züge fahren pünktlich.", "火车准点发车。", "复数第一格统一为 die。"),
                "Akkusativ_m": ("den", "Ich nehme den Kaffee zum Mitnehmen.", "我把这杯咖啡打包带走。", "第四格仅阳性变形：der → den！"),
                "Akkusativ_f": ("die", "Wir besichtigen heute die Wohnung.", "我们今天去看那套公寓。", "阴性第四格与第一格同形 die。"),
                "Akkusativ_n": ("das", "Ich lese gerade das neue Buch.", "我正在读这本新书。", "中性第四格与第一格同形 das。"),
                "Akkusativ_pl": ("die", "Ich wiederhole die Wörter jeden Tag.", "我每天复习这些单词。", "复数第四格与第一格同形 die。"),
                "Dativ_m": ("dem", "Ich arbeite gern an dem Schreibtisch.", "我喜欢在这张书桌前工作。", "阳性第三格变为 dem（an dem 可缩合为 am）。"),
                "Dativ_f": ("der", "Wir fahren mit der U-Bahn ins Zentrum.", "我们坐地铁去市中心。", "阴性第三格变为 der（高频考点！）。"),
                "Dativ_n": ("dem", "Die Tasse steht neben dem Laptop.", "杯子放在笔记本电脑旁边。", "中性第三格与阳性相同，均为 dem。"),
                "Dativ_pl": ("den (+n)", "Ich spreche mit den Kollegen über das Ziel.", "我和同事们讨论目标。", "复数第三格为 den，且名词末尾补 -n（若原词非 -n/-s 结尾）。"),
                "Genitiv_m": ("des (+s)", "Trotz des Regens gehen wir spazieren.", "尽管下着雨，我们还是去散步。", "阳性第二格 des，名词末尾加 -s/-es。"),
                "Genitiv_f": ("der", "Während der Besprechung ist es ruhig.", "开会期间室内很安静。", "阴性第二格为 der，名词不加词尾。"),
                "Genitiv_n": ("des (+es)", "Am Ende des Tages schließe ich meine Karten ab.", "一天结束时我清空今日词卡。", "中性第二格 des，单音节名词常加 -es。"),
                "Genitiv_pl": ("der", "Die Qualität der Ergebnisse überzeugt uns.", "这些结果的质量令我们信服。", "复数第二格统一为 der。")
            ],
            "不定冠词 (ein/eine)": [
                "Nominativ_m": ("ein", "Hier steht ein ruhiger Tisch.", "这里有一张安静的桌子。", "阳性第一格不定冠词 ein。"),
                "Nominativ_f": ("eine", "Das ist eine sehr gute Frage.", "这是一个非常好的问题。", "阴性第一格不定冠词 eine。"),
                "Nominativ_n": ("ein", "Ein kleines Brötchen reicht mir.", "一个小面包我就够了。", "中性第一格不定冠词 ein。"),
                "Nominativ_pl": ("—", "Gute Gewohnheiten brauchen Geduld.", "好习惯需要耐心。", "德语复数没有不定冠词，直接使用零冠词。"),
                "Akkusativ_m": ("einen", "Ich hätte gern einen Kaffee, bitte.", "请给我来一杯咖啡。", "第四格仅阳性变化：ein → einen！"),
                "Akkusativ_f": ("eine", "Ich habe eine neue Wohnung gefunden.", "我找到了一套新公寓。", "阴性第四格保持 eine。"),
                "Akkusativ_n": ("ein", "Er schreibt ein deutsches Tagebuch.", "他在写一本德语日记。", "中性第四格保持 ein。"),
                "Akkusativ_pl": ("—", "Ich kaufe frische Äpfel und Tomaten.", "我买了新鲜苹果和番茄。", "复数无不定冠词。"),
                "Dativ_m": ("einem", "Ich komme aus einem kleinen Dorf.", "我来自一个小村庄。", "阳性第三格 einem。"),
                "Dativ_f": ("einer", "Nach einer Woche merkt man Fortschritte.", "一周之后就能感受到进步。", "阴性第三格 einer。"),
                "Dativ_n": ("einem", "Wir treffen uns in einem Café.", "我们在一家咖啡馆见面。", "中性第三格 einem。"),
                "Dativ_pl": ("— (+n)", "Mit guten Freunden vergeht die Zeit schnell.", "和好朋友在一起时光飞逝。", "复数零冠词，第三格名词仍需加 -n。"),
                "Genitiv_m": ("eines (+s)", "Die Lösung eines Problems braucht Klarheit.", "解决一个问题需要清晰思路。", "阳性第二格 eines + 名词词尾 -s。"),
                "Genitiv_f": ("einer", "Während einer Pause trinke ich Tee.", "休息期间我喝茶。", "阴性第二格 einer。"),
                "Genitiv_n": ("eines (+es)", "Der Titel eines Buches weckt Interesse.", "一本书的标题能激起兴趣。", "中性第二格 eines + 名词词尾 -s/-es。"),
                "Genitiv_pl": ("—", "Der Vorteil lokaler Werkzeuge ist Tempo.", "本地工具的优势在于速度。", "复数零冠词，由形容词体现强词尾 -er。")
            ],
            "否定冠词 (kein)": [
                "Nominativ_m": ("kein", "Heute fährt leider kein Zug.", "今天遗憾没有火车运行。", "kein 用来否定带不定冠词或零冠词的名词。"),
                "Nominativ_f": ("keine", "Das ist keine schwere Regel.", "这不是一条难掌握的规则。", "阴性第一格 keine。"),
                "Nominativ_n": ("kein", "Kein Problem, sehr gern!", "没问题，非常乐意！", "中性第一格 kein。"),
                "Nominativ_pl": ("keine", "Heute gibt es keine Termine.", "今天没有任何预约。", "复数第一格 keine（unlike ein, kein 有复数！）。"),
                "Akkusativ_m": ("keinen", "Abends trinke ich keinen Kaffee mehr.", "晚上我不再喝咖啡了。", "阳性第四格 keinen。"),
                "Akkusativ_f": ("keine", "Ich habe gerade keine Zeit.", "我现在没有时间。", "阴性第四格 keine。"),
                "Akkusativ_n": ("kein", "Wir brauchen kein Auto in der Stadt.", "我们在城里不需要汽车。", "中性第四格 kein。"),
                "Akkusativ_pl": ("keine", "Das Programm macht keine Fehler.", "这个程序没有出错。", "复数第四格 keine。"),
                "Dativ_m": ("keinem", "Er stimmt keinem Vorschlag ohne Grund zu.", "他不会无缘无故同意某个提议。", "阳性第三格 keinem。"),
                "Dativ_f": ("keiner", "In keiner Stadt habe ich so viele Radwege gesehen.", "我在任何城市都没见过这么多自行车道。", "阴性第三格 keiner。"),
                "Dativ_n": ("keinem", "Bei keinem Wetter bleibt er den ganzen Tag drinnen.", "无论什么天气他都不会整天宅在室内。", "中性第三格 keinem。"),
                "Dativ_pl": ("keinen (+n)", "Er geht mit keinen Vorurteilen ins Gespräch.", "他不带任何偏见进入交谈。", "复数第三格 keinen + 名词加 -n。"),
                "Genitiv_m": ("keines (+s)", "Aufgrund keines bekannten Fehlers wurde abgebrochen.", "未因已知错误而中断。", "阳性第二格 keines。"),
                "Genitiv_f": ("keiner", "Es bedarf keiner weiteren Erklärung.", "无需进一步解释。", "阴性第二格 keiner。"),
                "Genitiv_n": ("keines (+s)", "Keines dieser Wörter war mir fremd.", "这些词中没有一个让我陌生。", "中性第二格 keines。"),
                "Genitiv_pl": ("keiner", "Die Regel duldet keiner Ausnahmen.", "该规则不容例外。", "复数第二格 keiner。")
            ],
            "物主冠词 (mein)": [
                "Nominativ_m": ("mein", "Mein Schreibtisch steht am Fenster.", "我的书桌立在窗边。", "物主冠词（mein/dein/sein/ihr/unser/euer）变格与 kein 完全一致！"),
                "Nominativ_f": ("meine", "Meine Aussprache wird immer natürlicher.", "我的发音越来越自然了。", "阴性第一格 meine。"),
                "Nominativ_n": ("mein", "Mein Ziel ist flüssiges B1-Deutsch.", "我的目标是流利的 B1 德语。", "中性第一格 mein。"),
                "Nominativ_pl": ("meine", "Meine Karten sind heute alle erledigt.", "我今天的词卡全部完成了。", "复数第一格 meine。"),
                "Akkusativ_m": ("meinen", "Ich nehme meinen Rucksack mit.", "我随身带上我的双肩包。", "阳性第四格 meinen。"),
                "Akkusativ_f": ("meine", "Ich wiederhole meine Vokabeln morgens.", "我早上复习我的词汇。", "阴性第四格 meine。"),
                "Akkusativ_n": ("mein", "Ich öffne mein Lernbuch auf dem Mac.", "我在 Mac 上打开我的学习本。", "中性第四格 mein。"),
                "Akkusativ_pl": ("meine", "Ich speichere meine Fortschritte lokal.", "我将学习进度保存在本地。", "复数第四格 meine。"),
                "Dativ_m": ("meinem", "Ich spreche mit meinem Kollegen auf Deutsch.", "我用德语和同事交流。", "阳性第三格 meinem。"),
                "Dativ_f": ("meiner", "Meiner Meinung nach hilft tägliches Lesen am meisten.", "在我看来每天阅读帮助最大。", "阴性第三格 meiner（B1 高频短语！）。"),
                "Dativ_n": ("meinem", "In meinem Zimmer ist es angenehm ruhig.", "我房间里非常安静舒适。", "中性第三格 meinem。"),
                "Dativ_pl": ("meinen (+n)", "Ich lerne zusammen mit meinen Freunden.", "我和朋友们一起学习。", "复数第三格 meinen + 名词词尾 -n。"),
                "Genitiv_m": ("meines (+s)", "Die Empfehlung meines Arztes war hilfreich.", "我医生的建议很有帮助。", "阳性第二格 meines + -s。"),
                "Genitiv_f": ("meiner", "Am Anfang meiner Reise sprach ich kaum Deutsch.", "旅程开始时我几乎不会说德语。", "阴性第二格 meiner。"),
                "Genitiv_n": ("meines (+s)", "Während meines Studiums lebte ich in England.", "攻读学位期间我住在英国。", "中性第二格 meines + -s。"),
                "Genitiv_pl": ("meiner", "Trotz meiner vielen Aufgaben nehme ich mir Zeit.", "尽管任务繁多，我依然抽出时间学习。", "复数第二格 meiner。")
            ]
        ]

        let key = "\(caseName)_\(genderKey)"
        let entry = map[determiner]?[key] ?? ("—", "", "", "")
        return CaseMatrixExample(
            caseName: caseName,
            genderKey: genderKey,
            determinerType: determiner,
            form: entry.form,
            exampleDE: entry.de,
            exampleZH: entry.zh,
            explanation: entry.note
        )
    }
}
