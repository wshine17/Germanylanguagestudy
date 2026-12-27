import Foundation

// MARK: - Beginner Teacher Studio Models

public struct LearningStageStep: Identifiable, Hashable, Sendable {
    public let id: String
    public let stageBadge: String
    public let title: String
    public let durationHint: String
    public let vocabTarget: String
    public let teacherSummary: String
    public let dailyRoutine: String
    public let checklist: [String]
    public let recommendedDestination: SidebarDestination
    public let recommendedActionLabel: String
}

public struct PhonicsExample: Identifiable, Hashable, Sendable {
    public var id: String { german }
    public let german: String
    public let ipa: String
    public let meaningZH: String
}

public struct PhonicsRule: Identifiable, Hashable, Sendable {
    public let id: String
    public let symbol: String
    public let category: String // "特殊字母" or "高频字母组合" or "核心拼读规律"
    public let headlineZH: String
    public let mouthGuideZH: String
    public let contrastHint: String
    public let examples: [PhonicsExample]
}

public struct TenseTransformation: Identifiable, Hashable, Sendable {
    public let id: String
    public let nameDE: String
    public let nameZH: String
    public let level: CEFRLevel
    public let priorityLabel: String
    public let frequencyStars: Int
    public let formula: String
    public let sentenceDE: String
    public let sentenceZH: String
    public let sentenceEN: String
    public let teacherNote: String
}

public struct TenseScenario: Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let verbInfo: String
    public let forms: [TenseTransformation]
}

public struct TeacherMicroLesson: Identifiable, Hashable, Sendable {
    public let id: String
    public let number: Int
    public let title: String
    public let subtitleDE: String
    public let durationMinutes: Int
    public let teacherOpening: String
    public let analogyBlock: String
    public let coreFormula: String
    public let spokenExamples: [(de: String, zh: String, highlight: String)]
    public let quickCheckQuestion: String
    public let quickCheckOptions: [String]
    public let quickCheckAnswerIndex: Int
    public let quickCheckExplanation: String

    public static func == (lhs: TeacherMicroLesson, rhs: TeacherMicroLesson) -> Bool {
        lhs.id == rhs.id
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

public struct BeginnerQuizQuestion: Identifiable, Hashable, Sendable {
    public let id: String
    public let category: String
    public let prompt: String
    public let options: [String]
    public let correctIndex: Int
    public let spokenSentenceDE: String
    public let teacherFeedback: String
}

// MARK: - Curated A0 German Teacher Content

public enum CurriculumTeacher {
    // MARK: 1. A0 -> B2 Roadmap
    public static let roadmapStages: [LearningStageStep] = [
        LearningStageStep(
            id: "stage_a0",
            stageBadge: "第 0 步 · A0",
            title: "发音破冰：掌握“见词能读”的德语拼读规则",
            durationHint: "约 3–7 天",
            vocabTarget: "30 个高频声音例词",
            teacherSummary: "德语不是英语那种“看字猜音”的语言——德语拼写和发音高度对应。先花几天把 4 个特殊字母（ä ö ü ß）和 12 组核心组合摸熟，以后背单词、听朗读效率直接翻倍。",
            dailyRoutine: "每天 15 分钟：在「发音拼读课」逐个点听标准/慢速发音并大声跟读 3 遍。",
            checklist: [
                "能分清长短元音，会发 ä / ö / ü / ß 四个德语特色字母",
                "绝不混淆 ei（读“爱”）与 ie（读长“衣”）",
                "掌握 ch 软硬双音、sch、词首 sp/st 与 z 的读法"
            ],
            recommendedDestination: .teacher,
            recommendedActionLabel: "先学发音规则"
        ),
        LearningStageStep(
            id: "stage_a1",
            stageBadge: "第 1 步 · A1",
            title: "生存入门：核心高频词 + 名词三性 + V2 语序",
            durationHint: "约 1.5–2 个月",
            vocabTarget: "约 650 词（歌德 A1）",
            teacherSummary: "建立最关键的两个德语底层习惯：① 记名词永远连同 der/die/das 一起读；② 陈述句变位动词永远稳坐第 2 位。搞定日常打招呼、点咖啡、买菜、问路与时间表达。",
            dailyRoutine: "每天 25 分钟：15 分钟 FSRS 复习新旧词（15–20 新词/天）+ 5 分钟 Der·Die·Das 快训 + 5 分钟看一节核心微课。",
            checklist: [
                "完成 8 个日常场景词组（130 核心入门词）首轮学习",
                "掌握现在时规则变位及 sein / haben / 情态动词句框",
                "熟悉第一格（主语）与第四格（der→den / ein→einen）",
                "无压力读完 Lektüre 中 2 篇 A1 短文并跟读语音"
            ],
            recommendedDestination: .review,
            recommendedActionLabel: "开始 A1 词卡复习"
        ),
        LearningStageStep(
            id: "stage_a2",
            stageBadge: "第 2 步 · A2",
            title: "日常对话：完成时讲过去 + 第三格 + 沉浸阅读",
            durationHint: "约 2–3 个月",
            vocabTarget: "累计 ~1,300 词（歌德 A2）",
            teacherSummary: "从“只能说现在”跨入“能完整讲述经历”。重点攻克德语口语讲过去的主力时态 Perfekt（haben/sein + 句尾分词）、第三格 Dativ、静三动四介词，以及 weil/dass 基础从句。",
            dailyRoutine: "每天 30 分钟：清空 FSRS 到期队列 + 精读 1 篇 A2 分级阅读（点词查词并收卡）+ 5 分钟动词变位拼写。",
            checklist: [
                "能自然区分 haben 与 sein 构成口语完成时（Perfekt）",
                "掌握静三动四（Wo + Dativ / Wohin + Akkusativ）",
                "读完 2 篇 A2 分级阅读，并能听懂慢速整篇朗读"
            ],
            recommendedDestination: .reader,
            recommendedActionLabel: "打开 Lektüre 阅读"
        ),
        LearningStageStep(
            id: "stage_b1",
            stageBadge: "第 3 步 · B1",
            title: "独立表达：长句架构 + 礼貌虚拟式 + 真实语料",
            durationHint: "约 3–4 个月",
            vocabTarget: "累计 ~3,000 词（歌德 B1）",
            teacherSummary: "跨过语言分水岭：开始能清楚表达观点、对比利弊、读懂德国生活与职场文章。重点攻克形容词词尾三步法、第二虚拟式礼貌请求（könnte/hätte/würde）以及 obwohl/trotzdem 逻辑连接。",
            dailyRoutine: "每天 30–40 分钟：FSRS 稳步推进歌德 B1 词库 + 导入真实德语文章到 Lektüre 泛读采词。",
            checklist: [
                "掌握形容词词尾“信号清晰度原则”与第二虚拟式",
                "完成 2 篇 B1 德国文化与工程职场阅读并能口头复述",
                "Der·Die·Das 词性快训 B1 正确率稳定在 85% 以上"
            ],
            recommendedDestination: .grammar,
            recommendedActionLabel: "攻克 B1 语法体系"
        ),
        LearningStageStep(
            id: "stage_b2",
            stageBadge: "第 4 步 · B2–C1",
            title: "职场与学术流利：导入真实新闻/文档持续进化",
            durationHint: "持续沉浸",
            vocabTarget: "5,000–5,700+ 词（A1–C2）",
            teacherSummary: "进入母语级语料输入阶段：利用 Lernraum 内置的 5,707 词离线词典与系统右键划词（NSServices），把日常网页、德语文档和新闻里的生词直接收入 FSRS 长期记忆库。",
            dailyRoutine: "日常随手划词收卡 + 保持 FSRS 到期队列清零，让词汇自然滚雪球。",
            checklist: [
                "熟练掌握第二格 Genitiv 书面介词（wegen / während / trotz）",
                "尝试导入真实德语新闻或专业资料到 Lektüre 进行无痛阅读"
            ],
            recommendedDestination: .vocabulary,
            recommendedActionLabel: "探索 5,707 词全库"
        )
    ]

    // MARK: 2. Phonics & Pronunciation (Aussprache)
    public static let phonicsRules: [PhonicsRule] = [
        PhonicsRule(
            id: "ph_ae", symbol: "ä / Ä", category: "4 个特色字母",
            headlineZH: "嘴巴张大一点的“诶”",
            mouthGuideZH: "长音接近英语 care 里的 air，短音像英语 bed 里的 e。键盘打不出来时可以临时写作 ae。",
            contrastHint: "对比 a（阿）→ ä（诶）：der Mann（男人）→ die Männer（男人们）",
            examples: [
                PhonicsExample(german: "die Bäckerei", ipa: "/bɛkəˈʁaɪ̯/", meaningZH: "面包房"),
                PhonicsExample(german: "spät", ipa: "/ʃpɛːt/", meaningZH: "晚的"),
                PhonicsExample(german: "die Äpfel", ipa: "/ˈɛpfl̩/", meaningZH: "苹果（复数）")
            ]
        ),
        PhonicsRule(
            id: "ph_oe", symbol: "ö / Ö", category: "4 个特色字母",
            headlineZH: "唇形画圆发“额”",
            mouthGuideZH: "先准备发 e 的舌位，然后把嘴唇向前撮成一个紧致的小圆圈（像发 o 一样）——不要发成中文的“欧”！替代拼写：oe。",
            contrastHint: "对比 o → ö：schon（已经）vs schön（美丽的）",
            examples: [
                PhonicsExample(german: "schön", ipa: "/ʃøːn/", meaningZH: "美丽的"),
                PhonicsExample(german: "das Brötchen", ipa: "/ˈbʁøːtçən/", meaningZH: "小圆面包"),
                PhonicsExample(german: "können", ipa: "/ˈkœnən/", meaningZH: "能够")
            ]
        ),
        PhonicsRule(
            id: "ph_ue", symbol: "ü / Ü", category: "4 个特色字母",
            headlineZH: "非常像汉语拼音的 ü（鱼）！",
            mouthGuideZH: "中国学习者的天生福利！发长音时几乎就是汉语拼音“迂/鱼”（嘴唇撮圆绷紧）；发短音时更短促放松。替代拼写：ue。",
            contrastHint: "对比 u（乌）→ ü（迂）：müssen（必须）vs Mutter（母亲）",
            examples: [
                PhonicsExample(german: "die Tür", ipa: "/tyːɐ̯/", meaningZH: "门"),
                PhonicsExample(german: "müde", ipa: "/ˈmyːdə/", meaningZH: "疲倦的"),
                PhonicsExample(german: "fünf", ipa: "/fʏnf/", meaningZH: "五")
            ]
        ),
        PhonicsRule(
            id: "ph_eszett", symbol: "ß", category: "4 个特色字母",
            headlineZH: "清脆的“嘶”（永远是清辅音 s）",
            mouthGuideZH: "叫 Eszett 或 scharfes S，发音和清脆的 ss 完全一样（绝不浊化！），专门出现在长元音或双元音后面。",
            contrastHint: "注意：它不是希腊字母 β，也不是 B！比如 Straße 读“施特拉瑟”。",
            examples: [
                PhonicsExample(german: "die Straße", ipa: "/ˈʃtʁaːsə/", meaningZH: "街道"),
                PhonicsExample(german: "groß", ipa: "/ɡʁoːs/", meaningZH: "大的"),
                PhonicsExample(german: "heißen", ipa: "/ˈhaɪ̯sn̩/", meaningZH: "名叫")
            ]
        ),
        PhonicsRule(
            id: "ph_ei", symbol: "ei / ai", category: "高频字母组合",
            headlineZH: "统一读作“爱”（像英语 eye）",
            mouthGuideZH: "新手最容易受英语干扰读成“诶”，一定要记住：德语里看到 ei 永远读“爱”！顺口溜：看到后面那个字母读出声（e-i 看 i → 英语字母 I 的音“爱”）。",
            contrastHint: "黄金易混组：ei 读“爱” vs ie 读“衣” → mein（我的）vs Wien（维也纳）",
            examples: [
                PhonicsExample(german: "eins, zwei, drei", ipa: "/aɪ̯ns tsvaɪ̯ dʁaɪ̯/", meaningZH: "一、二、三"),
                PhonicsExample(german: "die Zeit", ipa: "/tsaɪ̯t/", meaningZH: "时间"),
                PhonicsExample(german: "arbeiten", ipa: "/ˈaʁbaɪ̯tn̩/", meaningZH: "工作")
            ]
        ),
        PhonicsRule(
            id: "ph_ie", symbol: "ie", category: "高频字母组合",
            headlineZH: "长音“衣”（像英语 see）",
            mouthGuideZH: "德语里 e 放在 i 后面不发音，专门用来把 i 拉长成清晰饱满的长音 /iː/。",
            contrastHint: "记住“看后一个字母”：ie 看 e（英语字母 E 的读音“衣”），绝不读“爱”！",
            examples: [
                PhonicsExample(german: "viel", ipa: "/fiːl/", meaningZH: "很多"),
                PhonicsExample(german: "die Miete", ipa: "/ˈmiːtə/", meaningZH: "房租"),
                PhonicsExample(german: "fliegen", ipa: "/ˈfliːɡn̩/", meaningZH: "飞；乘飞机")
            ]
        ),
        PhonicsRule(
            id: "ph_eu", symbol: "eu / äu", category: "高频字母组合",
            headlineZH: "读作“奥伊”（像英语 boy）",
            mouthGuideZH: "从圆唇的 o 快速滑向 i，和英语 toy / boy 里的 oy 高度一致。",
            contrastHint: "Euro 德语读“奥伊罗”（不是英语的“优罗”）！Deutsch 读“多伊奇”。",
            examples: [
                PhonicsExample(german: "Deutsch", ipa: "/dɔʏ̯tʃ/", meaningZH: "德语"),
                PhonicsExample(german: "heute", ipa: "/ˈhɔʏ̯tə/", meaningZH: "今天"),
                PhonicsExample(german: "die Häuser", ipa: "/ˈhɔʏ̯zɐ/", meaningZH: "房子（复数）")
            ]
        ),
        PhonicsRule(
            id: "ph_ch", symbol: "ch（双面音）", category: "高频字母组合",
            headlineZH: "前元音后轻“希”，后元音后喉音“赫”",
            mouthGuideZH: "① 在 a / o / u / au 后面发类似汉语“喝”但略靠后摩擦的 /x/（如 Buch, Nacht）；② 在 i / e / ä / ö / ü / ei / eu 和辅音后发轻柔的“希” /ç/（如 ich, nicht, Milch）。",
            contrastHint: "别把 ich 读成“伊克”或“伊什”——舌面抬起像发英语 huge 开头的气流声！",
            examples: [
                PhonicsExample(german: "ich möchte", ipa: "/ɪç ˈmœçtə/", meaningZH: "我想要（轻软音）"),
                PhonicsExample(german: "das Buch", ipa: "/buːx/", meaningZH: "书（后喉音）"),
                PhonicsExample(german: "die Sprache", ipa: "/ˈʃpʁaːxə/", meaningZH: "语言（后喉音）")
            ]
        ),
        PhonicsRule(
            id: "ph_sch", symbol: "sch / sp- / st-", category: "高频字母组合",
            headlineZH: "统一发圆唇“施”（像英语 sh）",
            mouthGuideZH: "sch 永远读“施”；更关键的是：词首或词干开头的 sp- / st- 也要自动读成“施普 / 施特”（Straße, sprechen, stehen），但在词中/词尾读回普通 st（ist, Gast）。",
            contrastHint: "Student 读“施图登特”，Sport 读“施波特”——开口立马德味十足！",
            examples: [
                PhonicsExample(german: "die Schule", ipa: "/ˈʃuːlə/", meaningZH: "学校"),
                PhonicsExample(german: "sprechen", ipa: "/ˈʃpʁɛçn̩/", meaningZH: "说话"),
                PhonicsExample(german: "stehen", ipa: "/ˈʃteːən/", meaningZH: "站立")
            ]
        ),
        PhonicsRule(
            id: "ph_zvw", symbol: "z · v · w · j", category: "核心拼读规律",
            headlineZH: "四个最容易按英语读错的辅音",
            mouthGuideZH: "• z 永远读“茨”/ts/（Zug, Zeit）\n• v 在本土词里读“夫”/f/（Vater, viel），外来词读 /v/\n• w 永远读咬唇“夫（浊音）”/v/（Wasser, wie），绝不读英语的 w！\n• j 永远读“耶”/j/（ja, Jahr）",
            contrastHint: "Volkswagen（大众汽车）德语正宗读法是“福克斯瓦根”，正好同时检验 v 和 w！",
            examples: [
                PhonicsExample(german: "der Zug", ipa: "/tsuːk/", meaningZH: "火车 (z=/ts/)"),
                PhonicsExample(german: "viel Wasser", ipa: "/fiːl ˈvasɐ/", meaningZH: "很多水 (v=/f/, w=/v/)"),
                PhonicsExample(german: "jedes Jahr", ipa: "/ˈjeːdəs jaːɐ̯/", meaningZH: "每一年 (j=/j/)")
            ]
        ),
        PhonicsRule(
            id: "ph_s_er", symbol: "词首 s · 词尾 -er", category: "核心拼读规律",
            headlineZH: "元音前 s 浊化读 /z/，词尾 -er 放松读“阿”",
            mouthGuideZH: "• s 在元音前（如 Sonne, sein, sieben）声带振动读 /z/；\n• 词尾的 -er 不用使劲卷舌，直接放松成轻短的“阿”/ɐ/（Wasser, Lehrer, aber）。",
            contrastHint: "这也是为什么你听德国人说 Wasser / super 末尾听起来像“瓦萨 / 苏帕”。",
            examples: [
                PhonicsExample(german: "die Sonne", ipa: "/ˈzɔnə/", meaningZH: "太阳"),
                PhonicsExample(german: "der Lehrer", ipa: "/ˈleːʁɐ/", meaningZH: "老师"),
                PhonicsExample(german: "immer wieder", ipa: "/ˈɪmɐ ˈviːdɐ/", meaningZH: "一再；反复")
            ]
        ),
        PhonicsRule(
            id: "ph_len", symbol: "长元音 vs 短元音", category: "核心拼读规律",
            headlineZH: "双写辅音必短，带 h 或双元音必长",
            mouthGuideZH: "德语用拼写直接标出了元音长短：① 元音后面跟两个相同辅音（Kaffee, kommen, essen）→ 短促有力；② 元音后跟不发音的 h（fahren, wohnen, Uhr）或双写元音（Staat, Boot）→ 拉长饱满。",
            contrastHint: "例：Staat（国家，长 a）vs Stadt（城市，短 a）。",
            examples: [
                PhonicsExample(german: "wohnen", ipa: "/ˈvoːnən/", meaningZH: "居住（h 拉长 o）"),
                PhonicsExample(german: "kommen", ipa: "/ˈkɔmən/", meaningZH: "来（mm 缩短 o）"),
                PhonicsExample(german: "die Uhr", ipa: "/uːɐ̯/", meaningZH: "钟表；点钟")
            ]
        )
    ]

    // MARK: 3. All 6 German Tenses Interactive Comparator
    public static let tenseScenarios: [TenseScenario] = [
        TenseScenario(
            id: "ts_lernen",
            title: "我学习德语",
            verbInfo: "lernen（规则动词 · 完成时用 haben）",
            forms: [
                TenseTransformation(
                    id: "l_praes", nameDE: "Präsens", nameZH: "现在时", level: .a1, priorityLabel: "必学核心", frequencyStars: 5,
                    formula: "主语 + 动词现在时变位 (V2)",
                    sentenceDE: "Ich lerne jeden Tag Deutsch.",
                    sentenceZH: "我每天学习德语。（加时间词也可直接表将来：Morgen lerne ich Deutsch.）",
                    sentenceEN: "I learn German every day.",
                    teacherNote: "零基础第一天就用它！德语现在时身兼三职：正在做、日常习惯、以及带时间词的将来计划。"
                ),
                TenseTransformation(
                    id: "l_perf", nameDE: "Perfekt", nameZH: "现在完成时", level: .a1, priorityLabel: "口语过去主力", frequencyStars: 5,
                    formula: "haben / sein (V2) + ... + 句尾 Partizip II",
                    sentenceDE: "Gestern habe ich dreißig Minuten Deutsch gelernt.",
                    sentenceZH: "昨天我学了三十分钟德语。",
                    sentenceEN: "Yesterday I studied German for thirty minutes.",
                    teacherNote: "极其重要！跟德国朋友聊天说昨天/上周发生的事，90% 都用 Perfekt。记住把 gelernt 坚定放到句尾！"
                ),
                TenseTransformation(
                    id: "l_praet", nameDE: "Präteritum", nameZH: "一般过去时", level: .a2, priorityLabel: "书面/新闻主力", frequencyStars: 4,
                    formula: "主语 + 动词过去时形式 (V2)",
                    sentenceDE: "Damals lernte ich meine ersten deutschen Wörter.",
                    sentenceZH: "那时我学了自己最初的一批德语单词。",
                    sentenceEN: "Back then I learned my first German words.",
                    teacherNote: "小说、新闻、历史叙述的主力；但在日常口语里，普通动词较少用它，只有 sein (war)、haben (hatte) 和情态动词高频使用。"
                ),
                TenseTransformation(
                    id: "l_fut1", nameDE: "Futur I", nameZH: "第一将来时", level: .a2, priorityLabel: "计划与推测", frequencyStars: 3,
                    formula: "werden (V2) + ... + 句尾动词原形",
                    sentenceDE: "Nächstes Jahr werde ich fließend Deutsch sprechen und weiter lernen.",
                    sentenceZH: "明年我将流利说德语并继续深造。",
                    sentenceEN: "Next year I will speak German fluently and keep learning.",
                    teacherNote: "语气比现在时更郑重（承诺、决心或对现在的猜测）。日常口语若已有 morgen/nächste Woche 等时间词，直接用现在时更自然。"
                ),
                TenseTransformation(
                    id: "l_plusq", nameDE: "Plusquamperfekt", nameZH: "过去完成时", level: .b1, priorityLabel: "过去的过去", frequencyStars: 2,
                    formula: "hatte / war (V2) + ... + 句尾 Partizip II",
                    sentenceDE: "Bevor ich nach Berlin zog, hatte ich schon ein Jahr Deutsch gelernt.",
                    sentenceZH: "在搬去柏林之前，我已经学了一年德语。",
                    sentenceEN: "Before I moved to Berlin, I had already studied German for a year.",
                    teacherNote: "结构超级好记：就是把 Perfekt 里的 habe/bin 换成过去时 hatte/war，用来交代“两件过去的事里更早发生的那件”。"
                ),
                TenseTransformation(
                    id: "l_fut2", nameDE: "Futur II", nameZH: "第二将来时", level: .b2, priorityLabel: "高阶了解即可", frequencyStars: 1,
                    formula: "werden (V2) + ... + Partizip II + haben/sein",
                    sentenceDE: "Bis zum Sommer werde ich alle A1-Wörter gelernt haben.",
                    sentenceZH: "到夏天之前，我将已经学完所有 A1 词汇。",
                    sentenceEN: "By summer I will have learned all A1 words.",
                    teacherNote: "新手阶段完全不用背！只需在 B2 阅读中认出它表示“到将来某刻已完成”或“大概已经发生”。"
                )
            ]
        ),
        TenseScenario(
            id: "ts_fahren",
            title: "我乘火车去柏林",
            verbInfo: "fahren（元音变化 + 位移动词 → 完成时用 sein！）",
            forms: [
                TenseTransformation(
                    id: "f_praes", nameDE: "Präsens", nameZH: "现在时", level: .a1, priorityLabel: "必学核心", frequencyStars: 5,
                    formula: "ich fahre / du fährst / er fährt",
                    sentenceDE: "Am Wochenende fahre ich mit dem ICE nach Berlin.",
                    sentenceZH: "周末我乘 ICE 去柏林。",
                    sentenceEN: "On the weekend I am taking the ICE to Berlin.",
                    teacherNote: "注意虽然说的是“周末（将来）”，德国人直接用现在时即可；且时间提前后主语 ich 退到动词后面！"
                ),
                TenseTransformation(
                    id: "f_perf", nameDE: "Perfekt", nameZH: "现在完成时", level: .a1, priorityLabel: "口语过去主力", frequencyStars: 5,
                    formula: "sein (V2) + ... + gefahren",
                    sentenceDE: "Letzten Freitag bin ich mit dem ICE nach Berlin gefahren.",
                    sentenceZH: "上周五我坐 ICE 去了柏林。",
                    sentenceEN: "Last Friday I took the ICE to Berlin.",
                    teacherNote: "经典考点：fahren 表示从 A 地移动到 B 地，完成时助动词必须用 sein（ich bin gefahren），不能用 habe！"
                ),
                TenseTransformation(
                    id: "f_praet", nameDE: "Präteritum", nameZH: "一般过去时", level: .a2, priorityLabel: "书面/新闻主力", frequencyStars: 4,
                    formula: "ich fuhr（强变化不规则过去式）",
                    sentenceDE: "Im Herbst fuhr ich zum ersten Mal allein nach Berlin.",
                    sentenceZH: "那年秋天我第一次独自去了柏林。",
                    sentenceEN: "In autumn I traveled to Berlin alone for the first time.",
                    teacherNote: "写游记、故事或看新闻时会频繁遇到 fuhr / ging / kam 这类强变化过去时。"
                ),
                TenseTransformation(
                    id: "f_fut1", nameDE: "Futur I", nameZH: "第一将来时", level: .a2, priorityLabel: "计划与推测", frequencyStars: 3,
                    formula: "werde (V2) + ... + fahren",
                    sentenceDE: "Im nächsten Monat werde ich sicher wieder nach Berlin fahren.",
                    sentenceZH: "下个月我一定会再去一趟柏林。",
                    sentenceEN: "Next month I will surely travel to Berlin again.",
                    teacherNote: "werden 放在 V2，原形 fahren 留在句尾，构成清晰的句框。"
                ),
                TenseTransformation(
                    id: "f_plusq", nameDE: "Plusquamperfekt", nameZH: "过去完成时", level: .b1, priorityLabel: "过去的过去", frequencyStars: 2,
                    formula: "war (V2) + ... + gefahren",
                    sentenceDE: "Ich war schon zweimal nach Berlin gefahren, bevor ich dort arbeitete.",
                    sentenceZH: "在去那里工作之前，我已经去过两次柏林了。",
                    sentenceEN: "I had already been to Berlin twice before I worked there.",
                    teacherNote: "位移动词同样用 war（sein 的过去式）+ gefahren。"
                ),
                TenseTransformation(
                    id: "f_fut2", nameDE: "Futur II", nameZH: "第二将来时", level: .b2, priorityLabel: "高阶了解即可", frequencyStars: 1,
                    formula: "werde + ... + gefahren sein",
                    sentenceDE: "Er wird wohl schon nach Berlin gefahren sein.",
                    sentenceZH: "他这会儿大概已经动身去柏林了吧。",
                    sentenceEN: "He will probably already have left for Berlin.",
                    teacherNote: "口语中 Futur II 偶尔配合 wohl（大概）表达对过去事情的推测。"
                )
            ]
        ),
        TenseScenario(
            id: "ts_kaffee",
            title: "在咖啡馆喝一杯咖啡",
            verbInfo: "trinken（强变化动词 · 及物用 haben）",
            forms: [
                TenseTransformation(
                    id: "k_praes", nameDE: "Präsens", nameZH: "现在时", level: .a1, priorityLabel: "必学核心", frequencyStars: 5,
                    formula: "主语 + trinke + 第四格宾语",
                    sentenceDE: "Morgens trinke ich einen Kaffee mit Hafermilch.",
                    sentenceZH: "早上我喝一杯燕麦奶咖啡。",
                    sentenceEN: "In the morning I drink a coffee with oat milk.",
                    teacherNote: "注意阳性名词 der Kaffee 作宾语变成第四格 einen Kaffee！"
                ),
                TenseTransformation(
                    id: "k_perf", nameDE: "Perfekt", nameZH: "现在完成时", level: .a1, priorityLabel: "口语过去主力", frequencyStars: 5,
                    formula: "habe (V2) + ... + getrunken",
                    sentenceDE: "Heute Morgen habe ich schon einen Kaffee getrunken.",
                    sentenceZH: "今天早上我已经喝过一杯咖啡了。",
                    sentenceEN: "This morning I already drank a coffee.",
                    teacherNote: "带第四格直接宾语的及物动词几乎 100% 使用 haben 作助动词。"
                ),
                TenseTransformation(
                    id: "k_praet", nameDE: "Präteritum", nameZH: "一般过去时", level: .a2, priorityLabel: "书面/新闻主力", frequencyStars: 4,
                    formula: "ich trank（强变化 i → a → u）",
                    sentenceDE: "Sie saß am Fenster und trank langsam ihren Kaffee.",
                    sentenceZH: "她坐在窗边，慢慢喝着她的咖啡。",
                    sentenceEN: "She sat by the window and slowly drank her coffee.",
                    teacherNote: "像英语 drink–drank–drunk 一样，德语 trinken–trank–getrunken 同源，英语好的人记德语强变化事半功倍！"
                ),
                TenseTransformation(
                    id: "k_fut1", nameDE: "Futur I", nameZH: "第一将来时", level: .a2, priorityLabel: "计划与推测", frequencyStars: 3,
                    formula: "werde + ... + trinken",
                    sentenceDE: "Nach der Besprechung werde ich in Ruhe einen Kaffee trinken.",
                    sentenceZH: "散会后我要安安静静喝一杯咖啡。",
                    sentenceEN: "After the meeting I will drink a coffee in peace.",
                    teacherNote: "记住结构：werden 变位在第 2 位，实义动词原形放句尾。"
                ),
                TenseTransformation(
                    id: "k_plusq", nameDE: "Plusquamperfekt", nameZH: "过去完成时", level: .b1, priorityLabel: "过去的过去", frequencyStars: 2,
                    formula: "hatte + ... + getrunken",
                    sentenceDE: "Nachdem ich meinen Kaffee getrunken hatte, begann ich mit der Arbeit.",
                    sentenceZH: "喝完咖啡之后，我便开始工作了。",
                    sentenceEN: "After I had drunk my coffee, I started working.",
                    teacherNote: "连词 nachdem（在……之后）最常和 Plusquamperfekt 搭档。"
                ),
                TenseTransformation(
                    id: "k_fut2", nameDE: "Futur II", nameZH: "第二将来时", level: .b2, priorityLabel: "高阶了解即可", frequencyStars: 1,
                    formula: "werde + ... + getrunken haben",
                    sentenceDE: "Bis neun Uhr werde ich meinen Kaffee längst getrunken haben.",
                    sentenceZH: "到九点时我早就把咖啡喝完了。",
                    sentenceEN: "By nine o'clock I will long since have finished my coffee.",
                    teacherNote: "句尾两个动词：先过去分词 getrunken，最后助动词原形 haben。"
                )
            ]
        )
    ]

    // MARK: 4. 6 Zero-Beginner Conversational Teacher Micro-Lessons
    public static let microLessons: [TeacherMicroLesson] = [
        TeacherMicroLesson(
            id: "ml_01_gender", number: 1,
            title: "为什么每个名词都要分 der / die / das？",
            subtitleDE: "Das Geheimnis der drei Artikel",
            durationMinutes: 3,
            teacherOpening: "很多新手第一天最崩溃的就是：“为什么桌子是男的（der Tisch），太阳是女的（die Sonne），小女孩反而是中性的（das Mädchen）？”其实把它们想象成编程语言里的 3 种数据类型（Type A / Type B / Type C），和生物性别无关，心里就一下子顺畅了！",
            analogyBlock: "记住 3 条新手保命秘籍：① 永远把冠词和名词当成一个词背（背“der Kaffee”，不单独背“Kaffee”）；② 靠后缀秒杀一大片：-ung / -heit / -keit / -schaft / -tät / -ion 100% 是 die，-chen / -lein 100% 是 das；③ 复合词词性永远看最后一个词（das Arbeits+zimmer = das Zimmer）。",
            coreFormula: "名词 = [der / die / das] + 大写名词 + 复数（所有德语名词首字母一律大写！）",
            spokenExamples: [
                ("Die Wohnung ist sehr ruhig.", "这套公寓非常安静。", "-ung 铁律 → 100% die"),
                ("Das Brötchen ist noch warm.", "这个小圆面包还是温热的。", "-chen 指小后缀 → 100% das"),
                ("Der Montag beginnt um neun Uhr.", "周一九点开始。", "星期/月份/四季 → 100% der")
            ],
            quickCheckQuestion: "看到一个你从未见过的新词「Freiheit（自由）」，根据后缀规律它的定冠词一定是？",
            quickCheckOptions: ["der Freiheit", "die Freiheit", "das Freiheit"],
            quickCheckAnswerIndex: 1,
            quickCheckExplanation: "答对了！凡是以 -heit 或 -keit 结尾的名词 100% 是阴性 die（如 die Freiheit、die Gesundheit、die Möglichkeit）。"
        ),
        TeacherMicroLesson(
            id: "ml_02_v2", number: 2,
            title: "德语语序第一铁律：动词永远霸占第 2 位（V2）",
            subtitleDE: "Die V2-Regel einfach erklärt",
            durationMinutes: 3,
            teacherOpening: "如果德语句子是一辆列车，第 2 节车厢永远焊死留给“变位动词”。不管你把主语、时间还是地点放到第 1 节车厢，动词一步都不会挪！",
            analogyBlock: "中英文习惯说「今天 我 学 德语」（Today I study German），动词排在第 3 位；但德语绝不允许两个成分挤在动词前面，一旦把 Heute（今天）放句首，主语 ich 就自动让座退到动词后面：Heute lerne ich Deutsch。",
            coreFormula: "[任意 1 个强调成分] + [变位动词 V2] + [主语（若不在1位）] + [其余信息]",
            spokenExamples: [
                ("Ich lerne heute Deutsch.", "我今天学德语。", "主语在第 1 位，动词 lerne 在第 2 位"),
                ("Heute lerne ich Deutsch.", "今天我学德语。", "时间提前到第 1 位，lerne 牢牢锁死第 2 位"),
                ("Lernst du heute Deutsch?", "你今天学德语吗？", "一般疑问句把动词移到第 1 位！")
            ],
            quickCheckQuestion: "想表达「明天我去柏林」，哪一句完全符合德语 V2 铁律？",
            quickCheckOptions: ["Morgen ich fahre nach Berlin.", "Morgen fahre ich nach Berlin.", "Ich morgen fahre nach Berlin."],
            quickCheckAnswerIndex: 1,
            quickCheckExplanation: "Morgen 占了第 1 位，变位动词 fahre 必须紧跟在第 2 位，主语 ich 自动退到第 3 位！"
        ),
        TeacherMicroLesson(
            id: "ml_03_verbs", number: 3,
            title: "动词变位怎么记？6 个尾标搞定 90% 动词",
            subtitleDE: "Konjugation im Präsens",
            durationMinutes: 4,
            teacherOpening: "德语动词原形几乎都以 -en 结尾（如 lernen, machen, wohnen）。去掉 -en 得到词干（lern-），再按“谁在做”贴上固定尾标就行了。",
            analogyBlock: "背一条超顺口的 6 字口诀：「e - st - t - en - t - en」：\n• ich lern-e（我）\n• du lern-st（你）\n• er / sie / es lern-t（他/她/它）\n• wir lern-en（我们）\n• ihr lern-t（你们）\n• sie / Sie lern-en（他们 / 您）\n你会发现 wir 和 sie/Sie 永远直接等于原形，不用变！",
            coreFormula: "动词原形去 -en + 尾标：ich -e | du -st | er -t | wir -en | ihr -t | sie/Sie -en",
            spokenExamples: [
                ("Ich wohne in München.", "我住在慕尼黑。", "wohn + e"),
                ("Wo wohnst du eigentlich?", "话说你住在哪里呀？", "wohn + st"),
                ("Wir wohnen seit einem Jahr hier.", "我们在这里住了一年了。", "wir 直接用原形 wohnen")
            ],
            quickCheckQuestion: "规则动词 machen（做），搭配人称「du（你）」应该怎么变位？",
            quickCheckOptions: ["du mache", "du machst", "du macht"],
            quickCheckAnswerIndex: 1,
            quickCheckExplanation: "去掉 -en 得词干 mach-，du 固定配尾标 -st → du machst！"
        ),
        TeacherMicroLesson(
            id: "ml_04_cases", number: 4,
            title: "3 分钟彻底搞懂德语“四格”（不再恐惧格变化）",
            subtitleDE: "Die 4 Fälle ohne Kopfzerbrechen",
            durationMinutes: 4,
            teacherOpening: "中文靠词序分清“狗咬人”和“人咬狗”；德语允许把重点词挪到句首，所以它给名词前面的冠词贴了一个“语法角色标签”——这就是所谓的“格（Kasus）”。",
            analogyBlock: "新手前期只要记住最核心的 2 件事，就能应对 85% 的句子：\n1. 第四格 Akkusativ（直接动作对象，如喝咖啡、找房子）：只有阳性单数会变！der → den，ein → einen；die 和 das 原封不动！\n2. 第三格 Dativ（给谁/帮谁/在哪儿，以及 mit/aus/zu/bei 后）：记住 4 个尾字母「m - r - m - n」→ dem（阳）, der（阴）, dem（中）, den（复数）。",
            coreFormula: "Nom（谁做）→ Akk（阳性 der→den）→ Dat（m-r-m-n: dem/der/dem/den）→ Gen（……的）",
            spokenExamples: [
                ("Der Kaffee ist heiß.", "咖啡很烫。", "一格 Nominativ：主语 der Kaffee"),
                ("Ich trinke einen Kaffee.", "我喝一杯咖啡。", "四格 Akkusativ：阳性 ein → einen"),
                ("Ich fahre mit der U-Bahn.", "我乘地铁出行。", "三格 Dativ：mit 后阴性 die → der")
            ],
            quickCheckQuestion: "“咖啡”是阳性 der Kaffee。想在咖啡馆说「我想要一杯咖啡」，哪个正确？",
            quickCheckOptions: ["Ich hätte gern ein Kaffee.", "Ich hätte gern einen Kaffee.", "Ich hätte gern einem Kaffee."],
            quickCheckAnswerIndex: 1,
            quickCheckExplanation: "咖啡在这里是直接宾语（第四格 Akkusativ），阳性不定冠词 ein 必须变成 einen！"
        ),
        TeacherMicroLesson(
            id: "ml_05_neg_sie", number: 5,
            title: "新手最常混淆：du 还是 Sie？kein 还是 nicht？",
            subtitleDE: "Höflichkeit & Verneinung",
            durationMinutes: 3,
            teacherOpening: "开口说德语最怕两件事：一是怕称呼没礼貌，二是不知否定该用 kein 还是 nicht。两条简单规则帮你一次分清！",
            analogyBlock: "• 称呼礼仪：对陌生人、店员、医生、教授一律用大写敬称 Sie（动词用原形，如 Wie heißen Sie?）；对朋友、同学、孩子或主动说“我们可以 duzen”的同事用 du。\n• 否定分工：否定“带不定冠词或无冠词的名词”一律用 kein（Ich habe keine Zeit / keinen Kaffee）；否定动词、形容词、副词或带定冠词/物主代词的名词用 nicht（Ich arbeite heute nicht / Das ist nicht teuer）。",
            coreFormula: "否定名词（没有某物）→ kein/keine/keinen | 否定动作/形容词/特定物 → nicht",
            spokenExamples: [
                ("Ich habe heute leider keine Zeit.", "我今天遗憾没有时间。", "Zeit 是无冠词阴性名词 → keine"),
                ("Der Kaffee ist heute nicht heiß.", "这杯咖啡今天不烫。", "否定形容词 heiß → nicht"),
                ("Entschuldigung, können Sie mir helfen?", "打扰一下，您能帮我吗？", "对陌生人使用敬称 Sie")
            ],
            quickCheckQuestion: "想表达「我没有车（das Auto）」，应该怎么说？",
            quickCheckOptions: ["Ich habe nicht Auto.", "Ich habe kein Auto.", "Ich habe keine Auto."],
            quickCheckAnswerIndex: 1,
            quickCheckExplanation: "Auto 是中性名词（das Auto），否定“没有一辆车”必须用否定冠词 kein（第四格中性仍是 kein）！"
        ),
        TeacherMicroLesson(
            id: "ml_06_klammer", number: 6,
            title: "德语积木美学：句框（Satzklammer）与从句动词置尾",
            subtitleDE: "Satzklammer & Nebensätze",
            durationMinutes: 4,
            teacherOpening: "很多人觉得德语长句像“要听到最后一个词才知道对方要干嘛”——那正是德语最迷人的结构设计：**句框（Satzklammer）**！把主动词拆成左右两扇门，把时间、地点、方式全都整齐包在中间。",
            analogyBlock: "三大句框结构完全共用同一套逻辑：\n1. 情态动词：Ich [kann] heute gut Deutsch [sprechen].\n2. 完成时：Ich [habe] gestern ein Buch [gelesen].\n3. 可分动词：Der Zug [fährt] um acht Uhr [ab].\n而进入 weil（因为）/ dass / wenn / obwohl 引导的从句时，只需记住一句话：逗号后连词打头，变位动词一路走到句尾站岗！",
            coreFormula: "主句句框：[变位动词 V2] + 中间信息 + [原形/分词/前缀] | 从句：, weil + 主语 + ... + [变位动词]",
            spokenExamples: [
                ("Ich möchte morgen ein neues Kapitel lesen.", "我明天想读新的一章。", "情态动词 möchte 在 V2，原形 lesen 守句尾"),
                ("Ich lerne Deutsch, weil die Sprache logisch ist.", "我学德语，因为这门语言很有逻辑。", "weil 引导从句，变位动词 ist 置句尾"),
                ("Morgen stehe ich um sieben Uhr auf.", "我明天七点起床。", "可分动词 aufstehen：stehe 在 V2，auf 甩句尾")
            ],
            quickCheckQuestion: "想用 weil（因为）说「我买咖啡，因为我很累（müde）」，哪句语序正确？",
            quickCheckOptions: ["Ich kaufe Kaffee, weil ich bin müde.", "Ich kaufe Kaffee, weil bin ich müde.", "Ich kaufe Kaffee, weil ich müde bin."],
            quickCheckAnswerIndex: 2,
            quickCheckExplanation: "满分！weil 是从句连词，引导 Nebensatz 时变位动词 bin 必须移到整个从句的最末尾！"
        )
    ]

    // MARK: 5. 12-Question Zero-Beginner Interactive Quiz
    public static let quizQuestions: [BeginnerQuizQuestion] = [
        BeginnerQuizQuestion(
            id: "q01", category: "发音拼读",
            prompt: "德语单词「die Zeit（时间）」里的字母组合 ei 应该怎么读？",
            options: ["像中文“爱”（/aɪ̯/）", "像中文长“衣”（/iː/）", "像英文“诶”（/eɪ/）"],
            correctIndex: 0,
            spokenSentenceDE: "die Zeit — Ich habe heute Zeit.",
            teacherFeedback: "记住口诀：ei 读“爱”（Zeit, mein, eins），ie 才读长“衣”（Wien, viel, Miete）！"
        ),
        BeginnerQuizQuestion(
            id: "q02", category: "发音拼读",
            prompt: "德语里看到词首的 st- 或 sp-（如 Straße、sprechen），正宗读法是？",
            options: ["像英语直接读 s-t / s-p", "读成圆唇“施特 / 施普”（/ʃt/ /ʃp/）", "只读 t / p，s 不发音"],
            correctIndex: 1,
            spokenSentenceDE: "Ich spreche Deutsch auf der Straße.",
            teacherFeedback: "词首或词干开头的 st-/sp- 读“施特/施普”是德语最具辨识度的发音特征之一！"
        ),
        BeginnerQuizQuestion(
            id: "q03", category: "名词词性",
            prompt: "根据高频后缀铁律，名词「Rechnung（账单）」的定冠词是？",
            options: ["der Rechnung", "die Rechnung", "das Rechnung"],
            correctIndex: 1,
            spokenSentenceDE: "Die Rechnung, bitte!",
            teacherFeedback: "所有以 -ung 结尾的名词 100% 是阴性 die（die Wohnung, die Rechnung, die Übung）！"
        ),
        BeginnerQuizQuestion(
            id: "q04", category: "名词词性",
            prompt: "「Mädchen（女孩）」和「Brötchen（小圆面包）」都以 -chen 结尾，它们的词性是？",
            options: ["全是阳性 der", "全是阴性 die", "全是中性 das"],
            correctIndex: 2,
            spokenSentenceDE: "Das Brötchen ist frisch und knusprig.",
            teacherFeedback: "-chen 和 -lein 是指小后缀，语法上 100% 强制归为中性 das，且单复数同形。"
        ),
        BeginnerQuizQuestion(
            id: "q05", category: "V2 语序",
            prompt: "把时间状语「Am Abend（在晚上）」放到句首时，哪句正确？",
            options: ["Am Abend ich lese ein Buch.", "Am Abend lese ich ein Buch.", "Am Abend ein Buch lese ich."],
            correctIndex: 1,
            spokenSentenceDE: "Am Abend lese ich ein Buch.",
            teacherFeedback: "V2 铁律：Am Abend 占了第 1 位，变位动词 lese 必须紧跟在第 2 位！"
        ),
        BeginnerQuizQuestion(
            id: "q06", category: "动词变位",
            prompt: "在咖啡馆问新朋友「你喝什么？（trinken）」，该怎么说？",
            options: ["Was trinke du?", "Was trinkst du?", "Was trinkt du?"],
            correctIndex: 1,
            spokenSentenceDE: "Was trinkst du gern?",
            teacherFeedback: "人称 du 固定搭配尾标 -st（trink + st = trinkst）。"
        ),
        BeginnerQuizQuestion(
            id: "q07", category: "四格入门",
            prompt: "「Tisch（桌子）」是阳性 der Tisch。想说「我在找一张桌子（suchen + 第四格）」，选哪句？",
            options: ["Ich suche ein Tisch.", "Ich suche einen Tisch.", "Ich suche einem Tisch."],
            correctIndex: 1,
            spokenSentenceDE: "Ich suche einen Tisch am Fenster.",
            teacherFeedback: "第四格（直接宾语）只有阳性单数变化：der → den、ein → einen。"
        ),
        BeginnerQuizQuestion(
            id: "q08", category: "否定规则",
            prompt: "想说「我没有时间（die Zeit）」，哪个表达自然地道？",
            options: ["Ich habe nicht Zeit.", "Ich habe kein Zeit.", "Ich habe keine Zeit."],
            correctIndex: 2,
            spokenSentenceDE: "Tut mir leid, ich habe gerade keine Zeit.",
            teacherFeedback: "否定无冠词名词必须用 kein；Zeit 是阴性 die，所以加词尾 -e 变成 keine Zeit。"
        ),
        BeginnerQuizQuestion(
            id: "q09", category: "德语时态",
            prompt: "和德国朋友闲聊「我昨天去了柏林」，口语里最地道最常用的时态是？",
            options: ["Perfekt：Gestern bin ich nach Berlin gefahren.", "Futur II：Gestern werde ich gefahren sein.", "Präsens：Gestern fahre ich nach Berlin."],
            correctIndex: 0,
            spokenSentenceDE: "Gestern bin ich nach Berlin gefahren.",
            teacherFeedback: "德语日常口语讲过去 90% 用 Perfekt；fahren 表位移所以助动词选 sein（bin ... gefahren）！"
        ),
        BeginnerQuizQuestion(
            id: "q10", category: "德语时态",
            prompt: "想告诉同事「我明天乘火车去慕尼黑」，德国人日常最常怎么说？",
            options: ["必须用 Futur I，绝不能用现在时", "直接用现在时加时间词：Morgen fahre ich nach München.", "用过去完成时"],
            correctIndex: 1,
            spokenSentenceDE: "Morgen fahre ich mit dem Zug nach München.",
            teacherFeedback: "大惊喜！只要句中有 morgen / nächste Woche 这类将来时间词，直接用现在时就是最地道的德语！"
        ),
        BeginnerQuizQuestion(
            id: "q11", category: "情态动词句框",
            prompt: "想礼貌说「我想学好德语（möchte + lernen）」，正确语序是？",
            options: ["Ich möchte lernen gut Deutsch.", "Ich möchte gut Deutsch lernen.", "Ich gut Deutsch möchte lernen."],
            correctIndex: 1,
            spokenSentenceDE: "Ich möchte gut Deutsch lernen.",
            teacherFeedback: "情态动词句框：möchte 在第 2 位，实义动词原形 lernen 放在句尾收框！"
        ),
        BeginnerQuizQuestion(
            id: "q12", category: "从句语序",
            prompt: "用从句连词 dass 造句「我很高兴今天有阳光」，哪句正确？",
            options: ["Ich freue mich, dass die Sonne heute scheint.", "Ich freue mich, dass scheint die Sonne heute.", "Ich freue mich, dass die Sonne scheint heute."],
            correctIndex: 0,
            spokenSentenceDE: "Ich freue mich, dass die Sonne heute scheint.",
            teacherFeedback: "dass 引导从句（Nebensatz），变位动词 scheint 必须放到从句最后一位！"
        )
    ]
}
