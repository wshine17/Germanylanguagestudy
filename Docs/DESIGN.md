# Lernraum — Apple 级原生 macOS 德语学习软件架构与视觉设计规范

> **产品名**：Lernraum（德语：学习空间）· *Deutsch für macOS*  
> **平台**：macOS 15.0+ (Sequoia, Apple Silicon & Intel), Swift 6 / SwiftUI / AppKit / Charts / AVFoundation / NaturalLanguage  
> **设计哲学**：Apple Books 的静谧阅读 × Things 3 的克制层次 × Anki/FSRS 的科学记忆 × 面向中文/英语母语者的德语学科深度

---

## 1. 视觉与交互设计系统（Apple HIG）

### 1.1 四层表面层级（Adaptive Light & Dark）

严格避免同层级卡片嵌套和廉价高饱和渐变，遵循 macOS 原生材质与克制层次：

| 层级 | 浅色模式 (Light) | 深色模式 (Dark) | 用途 |
|------|-----------------|----------------|------|
| **Sidebar** | macOS 原生 `.sidebar` 半透明毛玻璃 | macOS 原生 `.sidebar` 深色毛玻璃 | 左侧导航栏（`NavigationSplitView`） |
| **Canvas** | `#F5F5F7` | `#161618` | 主工作区底板 |
| **Elevated Surface** | `#FFFFFF` + 0.5pt 发丝描边 | `#222225` + 0.5pt 发丝描边 | 词卡、仪表盘卡片、语法卡片 |
| **Inspector / Sub-surface** | `#FAFAFC` | `#1C1C1F` | 阅读器右侧查词面板、次级分组 |

### 1.2 色彩令牌与德语三性（Genus）语义编码

大胆用色只留给真正承载语言学信息的元素——德语名词三性（且始终伴随 `der` / `die` / `das` 文本徽章，满足色觉无障碍要求）：

- **主交互强调色（Berlin Cobalt）**：Light `#1D5FD6` / Dark `#4F8BFF`
- **`der`（Maskulinum 阳性）**：Light `#1E5FAF` / Dark `#63A4FF`（配合 10% 柔色胶囊背景）
- **`die`（Femininum 阴性）**：Light `#BF2C52` / Dark `#FF6B8B`（配合 10% 柔色胶囊背景）
- **`das`（Neutrum 中性）**：Light `#1C7C54` / Dark `#4ADE80`（配合 10% 柔色胶囊背景）
- **动词/表达（Warm Ochre）**：Light `#A45B12` / Dark `#F5B041`

### 1.3 排版系统（Typography）

- **界面与词卡**：Apple SF Pro（`.default`），清晰建立 `hero (30pt Bold)` → `title (22pt Semibold)` → `section (16pt Semibold)` → `body (14pt Regular)` → `caption (12pt Medium)` 级差。
- **统计数字**：SF Pro Rounded（`.rounded`）搭配 `.monospacedDigit()` 防止复习计数抖动。
- **Lektüre 德语阅读正文**：Apple New York Serif（`19pt .serif`），宽松行距（`lineSpacing: 10`）与 `680pt` 最佳单栏阅读宽度。
- **音标 IPA 与快捷键键帽**：SF Mono（`12pt .monospaced`）。

### 1.4 间距与圆角

- 严格遵守 4pt 网格：`xxs(4)`、`xs(8)`、`sm(12)`、`md(16)`、`lg(24)`、`xl(32)`。
- 全面采用 Apple 连续曲率圆角（`.rect(cornerRadius: ..., style: .continuous)`）：控件 `8pt`、面板 `12pt`、主卡片 `16pt`、闪卡纸面 `20pt`。

---

## 2. 模块架构（SwiftPM 零外部依赖）

```text
Sources/Lernraum/
├── App/
│   ├── LernraumApp.swift           # @main SwiftUI App, 窗口配置, 菜单快捷键, NSServices 代理
│   └── AppState.swift              # @Observable @MainActor 全局状态, FSRS 调度协调, 持久化触发
├── DesignSystem/
│   └── DesignTokens.swift          # 颜色/字体/间距/圆角令牌, 通用 Apple 风格基础组件
├── Models/
│   └── Models.swift                # VocabCard, Deck, FSRSState, ReadingPassage, VerbEntry, GrammarTopic, UserProgress
├── SRS/
│   └── FSRSEngine.swift            # 纯函数 FSRS-5 算法引擎（可提取率、难度、稳定度、4档间隔预测）
├── Services/
│   ├── SpeechService.swift         # AVSpeechSynthesizer 离线 de-DE 朗读（正常 1.0x / 慢速 0.72x）
│   ├── StorageService.swift        # 原子 JSON 持久化 + 每日自动备份 + JSON/Anki TSV 导入导出
│   └── GermanAnalyzer.swift        # 德语分词、词形还原匹配、名词词性后缀规则引擎
├── Data/
│   ├── CurriculumVocab.swift       # A1–B1 180+ 高频德语词库（8 场景词组，含性数/IPA/例句/记忆法）
│   ├── CurriculumReadings.swift    # 6 篇分级互动阅读 Lektüre（带双语对照与词典标注）
│   └── CurriculumGrammar.swift     # 24 核心动词全变位 + 10 章螺旋语法手册 + 四格交互矩阵
└── Views/
    ├── RootWorkspaceView.swift     # NavigationSplitView 主框架 + 工具栏 + 全局搜索 ⌘K
    ├── TodayDashboardView.swift    # 今日学习总览 + Swift Charts 14天柱状图 & CEFR 掌握度
    ├── FlashcardReviewView.swift   # 沉浸式 FSRS 闪卡复习（Space/1-4/R/⌘Z 全键盘流）
    ├── GenderTrainerView.swift     # Der/Die/Das 词性快训（1/2/3 键盘流 + 后缀规律即时解析）
    ├── ReaderWorkspaceView.swift   # Apple Books 风格互动阅读器 + 右侧词典 Inspector + 自定义导入
    ├── VerbLabView.swift           # 动词变位实验室 + 主动输入拼写练习（含 ä ö ü ß 辅助键）
    ├── GrammarStudioView.swift     # 螺旋式语法手册 + 互动四格变格矩阵
    ├── VocabularyLibraryView.swift # 词汇库管理 + 多维筛选 + 新建/编辑词卡 + 导入导出
    └── QuickLookupSheet.swift      # ⌘K 全局即时德语词典 & 设置面板
```

---

## 3. 原生 macOS 特性（源自 REA 实证洞察）

1. **严格锁定 `macOS 15.0+`**：避开 `Revu-1.0.dmg` 锁定 macOS 26.0 的兼容坑。
2. **原生 `NSServices` 系统划词接入**（源自 `Melingo.app` REA 实证）：在 `Info.plist` 注册“添加到 Lernraum 词卡 / Add to Lernraum”，任意 macOS 应用选中德语词句右键即可送入 Lernraum 查词并制卡。
3. **透明 JSON 存储 + 自动每日备份**（源自 `Anvi.app` REA 实证）：数据位于 `~/Library/Application Support/Lernraum/`，自动保留近 7 天快照，并支持一键导出 Anki TSV 或完整 JSON 备份。
4. **原生 Swift Charts 可视化**（源自 `Revu.app` REA 实证）：无第三方图表库，直接使用系统 `Charts` 框架绘制复习节律与留存分布。
