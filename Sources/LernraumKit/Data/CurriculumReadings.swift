import Foundation

/// Curated graded A1–B1 interactive German reading passages (Lektüre)
/// with bilingual sentence alignment and word-level linguistic glosses.
public enum CurriculumReadings {
    public static let defaultPassages: [ReadingPassage] = [
        // 1. A1 — Berliner Bäckerei
        ReadingPassage(
            id: "reading_a1_baeckerei",
            title: "Ein Morgen in einer Berliner Bäckerei",
            subtitle: "柏林面包房的清晨 · 点单、礼貌虚拟式与高频饮食词",
            level: .a1,
            category: "日常生活",
            readingMinutes: 2,
            sentences: [
                ReadingSentence(
                    id: "r1_s1",
                    german: "Es ist sieben Uhr dreißig, und die Sonne scheint über den Dächern von Berlin.",
                    chinese: "现在是七点半，阳光洒在柏林的屋顶上。",
                    english: "It is seven thirty, and the sun is shining over the roofs of Berlin."
                ),
                ReadingSentence(
                    id: "r1_s2",
                    german: "Die kleine Bäckerei an der Ecke duftet nach frischem Brot und warmem Kaffee.",
                    chinese: "街角的小面包房飘出新鲜面包和热咖啡的香气。",
                    english: "The small bakery on the corner smells of fresh bread and warm coffee."
                ),
                ReadingSentence(
                    id: "r1_s3",
                    german: "Lukas öffnet die Tür und lächelt freundlich: „Guten Morgen! Ich hätte gern zwei knusprige Brötchen und einen Kaffee mit Hafermilch.“",
                    chinese: "卢卡斯推开门，友善地微笑说：“早上好！我想要两个酥脆的小圆面包和一杯燕麦奶咖啡。”",
                    english: "Lukas opens the door and smiles warmly: 'Good morning! I would like two crispy rolls and a coffee with oat milk.'"
                ),
                ReadingSentence(
                    id: "r1_s4",
                    german: "Die Verkäuferin fragt: „Möchten Sie hier essen oder zum Mitnehmen?“",
                    chinese: "店员问：“您是在这里吃还是带走？”",
                    english: "The clerk asks: 'Would you like to eat here or to go?'"
                ),
                ReadingSentence(
                    id: "r1_s5",
                    german: "„Zum Mitnehmen, bitte. Kann ich mit Karte zahlen?“ — „Ja, natürlich! Das macht zusammen fünf Euro zwanzig.“",
                    chinese: "“请打包带走。我可以刷卡吗？”——“当然可以！一共五欧二十。”",
                    english: "'To go, please. Can I pay by card?' — 'Yes, of course! That comes to five euros twenty.'"
                ),
                ReadingSentence(
                    id: "r1_s6",
                    german: "Mit seiner warmen Papiertüte geht Lukas langsam Richtung U-Bahn und freut sich auf den Tag.",
                    chinese: "拎着温热的纸袋，卢卡斯慢慢走向地铁站，满怀期待地迎接这一天。",
                    english: "With his warm paper bag, Lukas walks slowly toward the subway and looks forward to the day."
                )
            ],
            glosses: [
                ReadingTokenGloss(surface: "Sonne", lemma: "Sonne", gender: .feminine, plural: "die Sonnen", partOfSpeech: .noun, ipa: "/ˈzɔnə/", chinese: "太阳；阳光", english: "sun", grammarNote: "-e 结尾阴性名词"),
                ReadingTokenGloss(surface: "Dächern", lemma: "Dach", gender: .neuter, plural: "die Dächer", partOfSpeech: .noun, ipa: "/dax/", chinese: "屋顶", english: "roof", grammarNote: "复数第三格（über + Dat. 表静态位置）词尾加 -n"),
                ReadingTokenGloss(surface: "duftet", lemma: "duften", partOfSpeech: .verb, ipa: "/ˈdʊftn̩/", chinese: "散发香气", english: "to smell fragrant", grammarNote: "固定搭配：duften nach + Dativ"),
                ReadingTokenGloss(surface: "Tür", lemma: "Tür", gender: .feminine, plural: "die Türen", partOfSpeech: .noun, ipa: "/tyːɐ̯/", chinese: "门", english: "door", grammarNote: "阴性名词 die Tür"),
                ReadingTokenGloss(surface: "lächelt", lemma: "lächeln", partOfSpeech: .verb, ipa: "/ˈlɛçl̩n/", chinese: "微笑", english: "to smile", grammarNote: "第三人称单数现在时"),
                ReadingTokenGloss(surface: "hätte", lemma: "haben", partOfSpeech: .verb, ipa: "/ˈhɛtə/", chinese: "想要（礼貌虚拟式）", english: "would like", grammarNote: "Ich hätte gern... 是德语点单最礼貌地道的句型"),
                ReadingTokenGloss(surface: "knusprige", lemma: "knusprig", partOfSpeech: .adjective, ipa: "/ˈknʊspʁɪç/", chinese: "酥脆的", english: "crispy", grammarNote: "形容词无冠词复数第四格词尾 -e"),
                ReadingTokenGloss(surface: "Verkäuferin", lemma: "Verkäuferin", gender: .feminine, plural: "die Verkäuferinnen", partOfSpeech: .noun, ipa: "/fɛɐ̯ˈkɔʏ̯fəʁɪn/", chinese: "女店员", english: "saleswoman", grammarNote: "-in 结尾女性职业 100% 为阴性 die"),
                ReadingTokenGloss(surface: "Mitnehmen", lemma: "Mitnehmen", gender: .neuter, plural: "—", partOfSpeech: .noun, ipa: "/ˈmɪtˌneːmən/", chinese: "外带；带走", english: "takeaway", grammarNote: "动词名词化一律为中性 das；zum = zu dem"),
                ReadingTokenGloss(surface: "Papiertüte", lemma: "Papiertüte", gender: .feminine, plural: "die Papiertüten", partOfSpeech: .noun, ipa: "/paˈpiːɐ̯ˌtyːtə/", chinese: "纸袋", english: "paper bag", grammarNote: "复合词：das Papier + die Tüte → die Papiertüte"),
                ReadingTokenGloss(surface: "freut", lemma: "sich freuen", partOfSpeech: .verb, ipa: "/ˈfʁɔʏ̯ən/", chinese: "期待；感到高兴", english: "to look forward to", grammarNote: "sich freuen auf + Akk. 表期待尚未发生的事")
            ]
        ),

        // 2. A1 — Im Supermarkt
        ReadingPassage(
            id: "reading_a1_supermarkt",
            title: "Samstagmorgen im Supermarkt",
            subtitle: "周六上午逛超市 · 购物高频词、Pfand 押金与收银对话",
            level: .a1,
            category: "生活购物",
            readingMinutes: 2,
            sentences: [
                ReadingSentence(
                    id: "r2_s1",
                    german: "In Deutschland sind fast alle Supermärkte am Sonntag geschlossen.",
                    chinese: "在德国，几乎所有超市周日都不营业。",
                    english: "In Germany, almost all supermarkets are closed on Sunday."
                ),
                ReadingSentence(
                    id: "r2_s2",
                    german: "Deshalb kauft Mia schon am Samstagmorgen für das ganze Wochenende ein.",
                    chinese: "因此，米娅周六早上就把整个周末的食材都买齐了。",
                    english: "Therefore, Mia already shops on Saturday morning for the whole weekend."
                ),
                ReadingSentence(
                    id: "r2_s3",
                    german: "Zuerst gibt sie vier leere Wasserflaschen am Pfandautomaten ab und bekommt einen Bon über einen Euro.",
                    chinese: "她先在回收机退了四个空水瓶，拿到一张一欧元的抵扣小票。",
                    english: "First she returns four empty water bottles at the deposit machine and gets a voucher for one euro."
                ),
                ReadingSentence(
                    id: "r2_s4",
                    german: "Dann legt sie frisches Gemüse, rote Äpfel, Käse und Hafermilch in ihren Korb.",
                    chinese: "接着她把新鲜蔬菜、红苹果、奶酪和燕麦奶放进购物篮里。",
                    english: "Then she puts fresh vegetables, red apples, cheese, and oat milk into her basket."
                ),
                ReadingSentence(
                    id: "r2_s5",
                    german: "An der Kasse packt sie alles zügig in ihren Stoffbeutel, denn hinter ihr warten schon andere Kunden.",
                    chinese: "在收银台她麻利地把东西装进布袋，因为后面已经有其他顾客在排队。",
                    english: "At the checkout she quickly packs everything into her cloth bag, because other customers are already waiting behind her."
                )
            ],
            glosses: [
                ReadingTokenGloss(surface: "Supermärkte", lemma: "Supermarkt", gender: .masculine, plural: "die Supermärkte", partOfSpeech: .noun, ipa: "/ˈzuːpɐˌmaʁkt/", chinese: "超市", english: "supermarket", grammarNote: "复数变音 a → ä"),
                ReadingTokenGloss(surface: "geschlossen", lemma: "geschlossen", partOfSpeech: .adjective, ipa: "/ɡəˈʃlɔsn̩/", chinese: "关闭的；歇业的", english: "closed", grammarNote: "反义词：geöffnet（营业中）"),
                ReadingTokenGloss(surface: "Pfandautomaten", lemma: "Pfandautomat", gender: .masculine, plural: "die Pfandautomaten", partOfSpeech: .noun, ipa: "/ˈpfantʔaʊ̯toˌmaːt/", chinese: "瓶子押金回收机", english: "bottle return machine", grammarNote: "弱变化名词，am = an dem"),
                ReadingTokenGloss(surface: "Bon", lemma: "Bon", gender: .masculine, plural: "die Bons", partOfSpeech: .noun, ipa: "/bɔ̃ː/", chinese: "小票；凭条", english: "receipt / voucher", grammarNote: "结账时直接交给收银员即可抵扣现金"),
                ReadingTokenGloss(surface: "Korb", lemma: "Korb", gender: .masculine, plural: "die Körbe", partOfSpeech: .noun, ipa: "/kɔʁp/", chinese: "篮子；购物篮", english: "basket", grammarNote: "in ihren Korb 表放进动作（第四格 Akkusativ）"),
                ReadingTokenGloss(surface: "zügig", lemma: "zügig", partOfSpeech: .adjective, ipa: "/ˈtsyːɡɪç/", chinese: "迅速利落的", english: "brisk / quick", grammarNote: "德国超市收银节奏极快，习惯边扫码边装袋"),
                ReadingTokenGloss(surface: "Stoffbeutel", lemma: "Stoffbeutel", gender: .masculine, plural: "die Stoffbeutel", partOfSpeech: .noun, ipa: "/ˈʃtɔfˌbɔʏ̯tl̩/", chinese: "环保布袋", english: "cloth tote bag", grammarNote: "der Beutel → der Stoffbeutel"),
                ReadingTokenGloss(surface: "Kunden", lemma: "Kunde", gender: .masculine, plural: "die Kunden", partOfSpeech: .noun, ipa: "/ˈkʊndə/", chinese: "顾客", english: "customer", grammarNote: "弱变化阳性名词")
            ]
        ),

        // 3. A2 — Mit dem ICE
        ReadingPassage(
            id: "reading_a2_ice",
            title: "Mit dem ICE von München nach Hamburg",
            subtitle: "乘 ICE 高铁横穿德国 · 铁路广播、换乘与时间介词",
            level: .a2,
            category: "铁路出行",
            readingMinutes: 3,
            sentences: [
                ReadingSentence(
                    id: "r3_s1",
                    german: "Schon zwanzig Minuten vor der Abfahrt steht Jonas am Münchener Hauptbahnhof auf Gleis achtzehn.",
                    chinese: "发车前二十分钟，约纳斯就已经站在慕尼黑中央火车站的十八号站台上了。",
                    english: "Twenty minutes before departure, Jonas is already standing on platform eighteen at Munich Main Station."
                ),
                ReadingSentence(
                    id: "r3_s2",
                    german: "Plötzlich ertönt eine Durchsage: „Sehr geehrte Fahrgäste, der ICE nach Hamburg hat heute zehn Minuten Verspätung.“",
                    chinese: "突然响起一条广播：“尊敬的各位旅客，开往汉堡的 ICE 列车今日晚点十分钟。”",
                    english: "Suddenly an announcement sounds: 'Dear passengers, the ICE to Hamburg has a ten-minute delay today.'"
                ),
                ReadingSentence(
                    id: "r3_s3",
                    german: "Jonas bleibt entspannt, holt sich einen heißen Tee und schaut in der App nach seinem Wagenabschnitt.",
                    chinese: "约纳斯保持淡定，去买了杯热茶，并在手机应用里确认自己的车厢候车区段。",
                    english: "Jonas stays relaxed, grabs a hot tea, and checks his coach section in the app."
                ),
                ReadingSentence(
                    id: "r3_s4",
                    german: "Im Ruhebereich des Zuges klappt er seinen Laptop auf, setzt seine Kopfhörer auf und schaut aus dem Fenster.",
                    chinese: "在列车的静音车厢里，他打开笔记本电脑，戴上耳机，望向窗外。",
                    english: "In the quiet zone of the train, he opens his laptop, puts on his headphones, and looks out the window."
                ),
                ReadingSentence(
                    id: "r3_s5",
                    german: "Draußen ziehen grüne Hügel, kleine Dörfer und Windräder vorbei, während der Zug ruhig durch die Landschaft gleitet.",
                    chinese: "窗外绿色的山丘、小村庄和风力发电机掠过，列车平稳地滑行在田野之间。",
                    english: "Outside, green hills, small villages, and wind turbines pass by while the train glides smoothly through the landscape."
                )
            ],
            glosses: [
                ReadingTokenGloss(surface: "Abfahrt", lemma: "Abfahrt", gender: .feminine, plural: "die Abfahrten", partOfSpeech: .noun, ipa: "/ˈapˌfaːɐ̯t/", chinese: "发车；出发", english: "departure", grammarNote: "反义词：die Ankunft（到达）"),
                ReadingTokenGloss(surface: "Durchsage", lemma: "Durchsage", gender: .feminine, plural: "die Durchsagen", partOfSpeech: .noun, ipa: "/ˈdʊʁçˌzaːɡə/", chinese: "车站广播通知", english: "announcement", grammarNote: "车站必备词汇"),
                ReadingTokenGloss(surface: "Fahrgäste", lemma: "Fahrgast", gender: .masculine, plural: "die Fahrgäste", partOfSpeech: .noun, ipa: "/ˈfaːɐ̯ˌɡast/", chinese: "乘客；旅客", english: "passenger", grammarNote: "复数变音 a → ä"),
                ReadingTokenGloss(surface: "entspannt", lemma: "entspannt", partOfSpeech: .adjective, ipa: "/ɛntˈʃpant/", chinese: "放松的；淡定的", english: "relaxed", grammarNote: "动词 entspannen 的第二分词作形容词"),
                ReadingTokenGloss(surface: "Ruhebereich", lemma: "Ruhebereich", gender: .masculine, plural: "die Ruhebereiche", partOfSpeech: .noun, ipa: "/ˈʁuːəbəˌʁaɪ̯ç/", chinese: "静音车厢区域", english: "quiet zone", grammarNote: "ICE 列车特色区域，禁止大声通话"),
                ReadingTokenGloss(surface: "Kopfhörer", lemma: "Kopfhörer", gender: .masculine, plural: "die Kopfhörer", partOfSpeech: .noun, ipa: "/ˈkɔpfˌhøːʁɐ/", chinese: "耳机", english: "headphones", grammarNote: "搭配可分动词 aufsetzen（戴上）"),
                ReadingTokenGloss(surface: "Windräder", lemma: "Windrad", gender: .neuter, plural: "die Windräder", partOfSpeech: .noun, ipa: "/ˈvɪntˌʁaːt/", chinese: "风力发电机", english: "wind turbine", grammarNote: "das Rad → das Windrad"),
                ReadingTokenGloss(surface: "Landschaft", lemma: "Landschaft", gender: .feminine, plural: "die Landschaften", partOfSpeech: .noun, ipa: "/ˈlantʃaft/", chinese: "风景；地貌", english: "landscape", grammarNote: "-schaft 结尾 100% 阴性 die")
            ]
        ),

        // 4. A2 — Neue Wohnung in Leipzig
        ReadingPassage(
            id: "reading_a2_wohnung",
            title: "Eine helle Wohnung in Leipzig",
            subtitle: "在莱比锡安家 · 两格介词（Wo + Dativ / Wohin + Akkusativ）实战",
            level: .a2,
            category: "居家租房",
            readingMinutes: 3,
            sentences: [
                ReadingSentence(
                    id: "r4_s1",
                    german: "Nach drei Wochen Suche hat Daniel endlich eine ruhige Zweizimmerwohnung in Leipzig gefunden.",
                    chinese: "找了三周房子后，丹尼尔终于在莱比锡找到了一套安静的两室公寓。",
                    english: "After three weeks of searching, Daniel finally found a quiet two-room apartment in Leipzig."
                ),
                ReadingSentence(
                    id: "r4_s2",
                    german: "Die Altbauwohnung hat hohe Decken, alte Holzdielen und einen sonnigen Balkon zum Innenhof.",
                    chinese: "这套老建筑公寓有着高挑的天花板、复古木地板和面向内院的阳光阳台。",
                    english: "The historic building apartment has high ceilings, old wooden floorboards, and a sunny balcony facing the courtyard."
                ),
                ReadingSentence(
                    id: "r4_s3",
                    german: "Heute richtet er sein Arbeitszimmer ein: Er stellt den Schreibtisch direkt ans Fenster.",
                    chinese: "今天他在布置书房：他把书桌直接摆到了窗边。",
                    english: "Today he is furnishing his study: he places the desk directly by the window."
                ),
                ReadingSentence(
                    id: "r4_s4",
                    german: "Jetzt steht der Schreibtisch am Fenster, und auf dem Tisch liegen schon sein MacBook und ein deutsches Notizbuch.",
                    chinese: "现在书桌稳稳立在窗边，桌面上已经放着他的 MacBook 和一本德语笔记本。",
                    english: "Now the desk stands by the window, and on the table already lie his MacBook and a German notebook."
                ),
                ReadingSentence(
                    id: "r4_s5",
                    german: "Am Nachmittag klingelt eine freundliche Nachbarin mit selbstgebackenem Kuchen und heißt ihn im Haus willkommen.",
                    chinese: "下午，一位热心的女邻居带着自制蛋糕按响门铃，欢迎他搬进这栋楼。",
                    english: "In the afternoon, a friendly neighbor rings the bell with homemade cake and welcomes him to the building."
                )
            ],
            glosses: [
                ReadingTokenGloss(surface: "Altbauwohnung", lemma: "Altbauwohnung", gender: .feminine, plural: "die Altbauwohnungen", partOfSpeech: .noun, ipa: "/ˈaltbaʊ̯ˌvoːnʊŋ/", chinese: "老建筑公寓", english: "period apartment", grammarNote: "德国极受欢迎的战前高挑老建筑户型"),
                ReadingTokenGloss(surface: "Decken", lemma: "Decke", gender: .feminine, plural: "die Decken", partOfSpeech: .noun, ipa: "/ˈdɛkə/", chinese: "天花板；毯子", english: "ceiling / blanket", grammarNote: "一词双义，依语境区分"),
                ReadingTokenGloss(surface: "Innenhof", lemma: "Innenhof", gender: .masculine, plural: "die Innenhöfe", partOfSpeech: .noun, ipa: "/ˈɪnənˌhoːf/", chinese: "内院；中庭", english: "inner courtyard", grammarNote: "der Hof → der Innenhof"),
                ReadingTokenGloss(surface: "richtet", lemma: "einrichten", partOfSpeech: .verb, ipa: "/ˈaɪ̯nˌʁɪçtn̩/", chinese: "布置；装修", english: "to furnish / set up", grammarNote: "可分动词，ein 位于句尾"),
                ReadingTokenGloss(surface: "stellt", lemma: "stellen", partOfSpeech: .verb, ipa: "/ˈʃtɛlən/", chinese: "竖放（动态，配第四格）", english: "to place upright", grammarNote: "Wohin? + Akkusativ：ans (= an das) Fenster"),
                ReadingTokenGloss(surface: "steht", lemma: "stehen", partOfSpeech: .verb, ipa: "/ˈʃteːən/", chinese: "立着（静态，配第三格）", english: "to stand", grammarNote: "Wo? + Dativ：am (= an dem) Fenster"),
                ReadingTokenGloss(surface: "Schreibtisch", lemma: "Schreibtisch", gender: .masculine, plural: "die Schreibtische", partOfSpeech: .noun, ipa: "/ˈʃʁaɪ̯pˌtɪʃ/", chinese: "书桌；办公桌", english: "desk", grammarNote: "der Tisch → der Schreibtisch"),
                ReadingTokenGloss(surface: "willkommen", lemma: "willkommen heißen", partOfSpeech: .phrase, ipa: "/vɪlˈkɔmən/", chinese: "欢迎某人", english: "to welcome", grammarNote: "地道表达：jemanden willkommen heißen")
            ]
        ),

        // 5. B1 — Stoßlüften
        ReadingPassage(
            id: "reading_b1_lueften",
            title: "Die Kunst des Stoßlüftens",
            subtitle: "德国的开窗通风文化 · B1 从句（obwohl / weil / damit）与文化洞察",
            level: .b1,
            category: "德国文化",
            readingMinutes: 3,
            sentences: [
                ReadingSentence(
                    id: "r5_s1",
                    german: "Wer zum ersten Mal in Deutschland lebt, wundert sich oft über eine besondere Alltagsgewohnheit: das Stoßlüften.",
                    chinese: "初次在德国生活的人，往往会对一种特别的日常习惯感到惊讶：短时大力通风。",
                    english: "Anyone living in Germany for the first time is often surprised by a particular everyday habit: shock ventilation."
                ),
                ReadingSentence(
                    id: "r5_s2",
                    german: "Selbst im tiefsten Winter öffnen viele Menschen morgens und abends alle Fenster für fünf Minuten weit, obwohl es draußen minus fünf Grad kalt ist.",
                    chinese: "哪怕在隆冬季节，尽管窗外零下五度，许多人依然会在早晚把所有窗户大开五分钟。",
                    english: "Even in the depths of winter, many people open all windows wide for five minutes in the morning and evening, although it is minus five degrees outside."
                ),
                ReadingSentence(
                    id: "r5_s3",
                    german: "Dahinter steckt jedoch keine bloße Marotte, sondern reine Bauphysik.",
                    chinese: "但这背后并不是什么怪癖，而是纯粹的建筑物理学。",
                    english: "Behind this, however, lies no mere quirk, but pure building physics."
                ),
                ReadingSentence(
                    id: "r5_s4",
                    german: "Da deutsche Häuser sehr gut gedämmt sind, bleibt die Luftfeuchtigkeit im Raum, wenn man nicht regelmäßig lüftet.",
                    chinese: "由于德国房屋的保温密闭性极好，如果不定期通风，室内湿气就会滞留。",
                    english: "Because German houses are very well insulated, humidity stays in the room if one does not ventilate regularly."
                ),
                ReadingSentence(
                    id: "r5_s5",
                    german: "Durch kurzes, intensives Lüften tauscht man die verbrauchte Luft schnell aus, ohne dass die Wände auskühlen — so verhindert man Schimmel und spart gleichzeitig Energie.",
                    chinese: "通过短时强通风可以迅速置换污浊空气，同时墙体不会失温——这样既能防霉又能节省供暖能耗。",
                    english: "Through short, intensive ventilation, stale air is exchanged quickly without the walls cooling down — thus preventing mold while saving energy."
                )
            ],
            glosses: [
                ReadingTokenGloss(surface: "Stoßlüften", lemma: "Stoßlüften", gender: .neuter, plural: "—", partOfSpeech: .noun, ipa: "/ˈʃtoːsˌlʏftn̩/", chinese: "短时全开式强通风", english: "shock ventilation", grammarNote: "德国租房合同里甚至常明文要求定期 Stoßlüften！"),
                ReadingTokenGloss(surface: "wundert", lemma: "sich wundern", partOfSpeech: .verb, ipa: "/ˈvʊndɐn/", chinese: "感到惊讶", english: "to be surprised", grammarNote: "sich wundern über + Akk."),
                ReadingTokenGloss(surface: "Alltagsgewohnheit", lemma: "Alltagsgewohnheit", gender: .feminine, plural: "die Alltagsgewohnheiten", partOfSpeech: .noun, ipa: "/ˈaltaːksɡəˌvoːnhaɪ̯t/", chinese: "日常习惯", english: "everyday habit", grammarNote: "-heit 结尾 100% 阴性 die"),
                ReadingTokenGloss(surface: "Bauphysik", lemma: "Bauphysik", gender: .feminine, plural: "—", partOfSpeech: .noun, ipa: "/ˈbaʊ̯fyˌziːk/", chinese: "建筑物理学", english: "building physics", grammarNote: "-ik 结尾学科名词为阴性 die"),
                ReadingTokenGloss(surface: "gedämmt", lemma: "dämmen", partOfSpeech: .verb, ipa: "/ˈdɛmən/", chinese: "做保温隔热处理的", english: "insulated", grammarNote: "状态被动态：sind gedämmt"),
                ReadingTokenGloss(surface: "Luftfeuchtigkeit", lemma: "Luftfeuchtigkeit", gender: .feminine, plural: "—", partOfSpeech: .noun, ipa: "/ˈlʊftˌfɔʏ̯çtɪçkaɪ̯t/", chinese: "空气湿度", english: "air humidity", grammarNote: "-keit 结尾 100% 阴性 die"),
                ReadingTokenGloss(surface: "auskühlen", lemma: "auskühlen", partOfSpeech: .verb, ipa: "/ˈaʊ̯sˌkyːlən/", chinese: "彻底变冷失温", english: "to cool down", grammarNote: "ohne dass 引导否定伴随从句，动词置尾"),
                ReadingTokenGloss(surface: "Schimmel", lemma: "Schimmel", gender: .masculine, plural: "—", partOfSpeech: .noun, ipa: "/ˈʃɪml̩/", chinese: "霉菌；发霉", english: "mold", grammarNote: "德国租客最重视防范的房屋问题之一")
            ]
        ),

        // 6. B1 — Ingenieurbüro
        ReadingPassage(
            id: "reading_b1_ingenieur",
            title: "Der erste Arbeitstag im Ingenieurteam",
            subtitle: "德国工程团队的第一天 · 职场协作、敬称文化与技术德语",
            level: .b1,
            category: "职场与工程",
            readingMinutes: 3,
            sentences: [
                ReadingSentence(
                    id: "r6_s1",
                    german: "Um neun Uhr betritt Lin das helle Büro eines mittelständischen Maschinenbau- und Softwareunternehmens in Stuttgart.",
                    chinese: "上午九点，林走进斯图加特一家中型机械与软件企业明亮的办公室。",
                    english: "At nine o'clock, Lin enters the bright office of a mid-sized mechanical engineering and software company in Stuttgart."
                ),
                ReadingSentence(
                    id: "r6_s2",
                    german: "Die Teamleiterin Frau Weber begrüßt ihn herzlich und bietet ihm sofort das „Du“ an: „Bei uns im Team duzen wir uns alle — ich bin Katrin.“",
                    chinese: "团队负责人韦伯女士热情地迎接他，并立刻提议用“你”相称：“我们团队里大家都互称 Du——我叫卡特琳。”",
                    english: "Team lead Ms. Weber welcomes him warmly and immediately offers the informal 'Du': 'In our team we all use Du — I'm Katrin.'"
                ),
                ReadingSentence(
                    id: "r6_s3",
                    german: "In der ersten Besprechung geht es um ein neues Werkzeug, das Messdaten automatisch auswertet und verständlich visualisiert.",
                    chinese: "在第一次会议中，大家讨论一款能够自动分析并清晰可视化测量数据的新工具。",
                    english: "The first meeting is about a new tool that automatically evaluates measurement data and visualizes it clearly."
                ),
                ReadingSentence(
                    id: "r6_s4",
                    german: "Lin schätzt die sachliche Atmosphäre: Kritik richtet sich niemals gegen Personen, sondern immer auf eine bessere technische Lösung.",
                    chinese: "林很欣赏这里务实的氛围：讨论中的批评从不对人，而始终聚焦于更出色的技术方案。",
                    english: "Lin appreciates the matter-of-fact atmosphere: criticism is never directed at people, but always toward a better technical solution."
                ),
                ReadingSentence(
                    id: "r6_s5",
                    german: "Am Ende des Tages notiert er fünf neue Fachbegriffe in seinem Lernraum, damit sie beim nächsten Termin ganz selbstverständlich sitzen.",
                    chinese: "一天结束时，他在自己的 Lernraum 里记下五个新的专业术语，好让下次开会时脱口而出。",
                    english: "At the end of the day, he notes five new technical terms in his Lernraum so they come effortlessly at the next meeting."
                )
            ],
            glosses: [
                ReadingTokenGloss(surface: "mittelständischen", lemma: "mittelständisch", partOfSpeech: .adjective, ipa: "/ˈmɪtl̩ˌʃtɛndɪʃ/", chinese: "中小型企业的（德国制造支柱）", english: "mid-sized (Mittelstand)", grammarNote: "der Mittelstand 是德国工程经济的中坚力量"),
                ReadingTokenGloss(surface: "Teamleiterin", lemma: "Teamleiterin", gender: .feminine, plural: "die Teamleiterinnen", partOfSpeech: .noun, ipa: "/ˈtiːmˌlaɪ̯təʁɪn/", chinese: "团队负责人（女）", english: "team lead", grammarNote: "-in 结尾阴性名词"),
                ReadingTokenGloss(surface: "duzen", lemma: "duzen", partOfSpeech: .verb, ipa: "/ˈduːtsn̩/", chinese: "用“Du（你）”称呼", english: "to address informally as Du", grammarNote: "反义词：siezen（用敬称 Sie）；职场应由上级或年长者先提议改称 Du"),
                ReadingTokenGloss(surface: "Werkzeug", lemma: "Werkzeug", gender: .neuter, plural: "die Werkzeuge", partOfSpeech: .noun, ipa: "/ˈvɛʁkˌtsɔʏ̯k/", chinese: "工具", english: "tool", grammarNote: "-zeug 结尾词多为中性 das（das Flugzeug, das Fahrzeug）"),
                ReadingTokenGloss(surface: "auswertet", lemma: "auswerten", partOfSpeech: .verb, ipa: "/ˈaʊ̯sˌveːɐ̯tn̩/", chinese: "评估；分析（数据）", english: "to evaluate / analyze", grammarNote: "在关系从句中可分动词不拆分，置句尾"),
                ReadingTokenGloss(surface: "sachliche", lemma: "sachlich", partOfSpeech: .adjective, ipa: "/ˈzaxlɪç/", chinese: "就事论事的；客观务实的", english: "objective / matter-of-fact", grammarNote: "德国职场极高赞誉，形容讨论理性不情绪化"),
                ReadingTokenGloss(surface: "Fachbegriffe", lemma: "Fachbegriff", gender: .masculine, plural: "die Fachbegriffe", partOfSpeech: .noun, ipa: "/ˈfaxbəˌɡʁɪf/", chinese: "专业术语", english: "technical term", grammarNote: "der Begriff → der Fachbegriff"),
                ReadingTokenGloss(surface: "sitzen", lemma: "sitzen", partOfSpeech: .verb, ipa: "/ˈzɪtsn̩/", chinese: "（知识）扎牢掌握；坐", english: "to stick / sit firmly", grammarNote: "口语地道用法：Das sitzt!（这个彻底掌握了！）")
            ]
        )
    ]
}
