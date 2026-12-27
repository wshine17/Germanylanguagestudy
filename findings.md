# Findings & Decisions — 开源德语学习软件调研与 REA 实证拆解

> 调研日期：2026-12-28 | 目标平台：macOS 15.8.1 (Apple Silicon `arm64`, Swift 6.2.3)

## Requirements

- 在互联网与 GitHub 上系统搜索高质量开源德语学习与语言学习软件项目。
- 使用 `REA`（`reverse-engineer-anything`, `rea@6.8.0`）对代表性原生 macOS 发行包进行实证拆解，吸收架构、框架选型与交互设计经验。
- 在当前 Mac 上设计并构建一款**Apple 原生级高审美**的德语学习桌面软件（**Lernraum**）。
- 接入 GitHub（私有仓库）持续同步文档、任务进度与代码，确保任务不丢失并支持后续验收。

## Research Findings

### 1. GitHub 与互联网优质开源项目精选

#### A. 原生 macOS / SwiftUI 标杆项目（重点学习审美与原生体验）

| 项目 | Stars | 协议 | 技术栈 | 核心亮点与借鉴点 |
|------|-------|------|--------|------------------|
| [JuliusBrussee/revu-swift](https://github.com/JuliusBrussee/revu-swift) | 394★ | GPL-3.0 | Swift 6 / SwiftUI / SQLite / Charts | 标杆级 **Token 化 DesignSystem**（4 层 Surface 层级、4pt 间距网格、克制语义字体）、FSRS 复习、Swift Charts 学习脉搏与留存预测、键盘驱动交互。 |
| [W1ght/Niratan](https://github.com/W1ght/Niratan) | 80★ | GPL-3.0 | Swift / macOS | 多窗口沉浸式语言学习套件：阅读器弹窗查词、字幕学习、跨应用全局划词与 Anki 联动。 |
| [timurverevkin/Melingo](https://github.com/timurverevkin/Melingo) | 8★ | Apache-2.0 | Swift 6 / SwiftUI / macOS 15+ | **“阅读优先（Read first）”**理念极其优雅：从文章出发点词查词、听发音、一键加入 FSRS 词卡；支持 macOS `NSServices` 系统划词添加。 |
| [cauerast/anvi-MacOS](https://github.com/cauerast/anvi-MacOS) | 3★ | GPL-3.0 | Swift 6 / SwiftUI / macOS 15+ | 极致安静克制的 Apple 原生闪卡体验：仅链接 6 个系统框架、FSRS-6 算法、纯 JSON 本地透明存储 + 7 天自动每日备份、全键盘流（`Space` / `1-4` / `⌘Z`）。 |
| [open-spaced-repetition/swift-fsrs](https://github.com/open-spaced-repetition/swift-fsrs) | 109★ | MIT | Swift | 官方 FSRS 算法 Swift 实现参考（稳定度、难度、可提取率数学模型）。 |
| [ecomunick/GenauTapi](https://github.com/ecomunick/GenauTapi) | 10★ | — | SwiftUI + FastAPI | 结合语音交互与长期记忆的德语学习助手思路。 |

#### B. 德语专项开源软件与教学法标杆（重点学习德语学科设计）

| 项目 | Stars | 技术栈 | 核心亮点与借鉴点 |
|------|-------|--------|------------------|
| [willianpaixao/awesome-german](https://github.com/willianpaixao/awesome-german) | 503★ | Curated | 最全德语开源资源与工具总目录。 |
| [lightsongjs/DW-Nicos-Weg](https://github.com/lightsongjs/DW-Nicos-Weg) | 48★ | Python | 德国之声《Nicos Weg》情景剧学习脚本库。 |
| [HughYau/learn_german](https://github.com/HughYau/learn_german)（DailyGerman） | 29★ | JS / HTML | 面向中文母语者的 A1–B1 极佳教学法蓝图：**i+1 可理解输入、任务型学习、语法融入场景、螺旋式复现**（Nominativ → Akkusativ → Dativ → 两格介词 → Perfekt → 形容词词尾 → Genitiv）。 |
| [Mohith-akash/german-frequency-deck](https://github.com/Mohith-akash/german-frequency-deck) | 23★ | Python / Anki | 5,009 词歌德 A1–C1 高频词库结构：强调词性、复数、完整动词变位、词族与 CEFR 等级标识。 |
| [sjelodari/DeutschPath](https://github.com/sjelodari/DeutschPath) | 20★ | Next.js + FastAPI + SQLite | 本地优先德语综合学习台：阅读标注、SRS 复习、A1→C2 语法路线图、情景对话与写作批改。 |
| [aolingge/deutsch-lernen](https://github.com/aolingge/deutsch-lernen) | 15★ | Astro | 面向中文学习者的 A1–C1 德语学习路线地图与歌德考试体系。 |
| [slom216/deulern](https://github.com/slom216/deulern) & `cbjcamus/Sievers-Study-Hall` | — | Web | 模块化德语语法与介词/变格专项强化训练思路。 |
| `ankitects/anki`、`jzohrab/lute-v3`、`FreeLanguageTools/vocabsieve`、`mengxi-ream/read-frog` (10.8k★) | 1k–10.8k★ | Rust/Py/TS | 行业黄金组合：阅读沉浸（Lute/Read Frog）→ 采句制卡（VocabSieve）→ FSRS 复习（Anki）。我们的目标是将其在 macOS 上**合而为一、极致优雅**。 |

---

### 2. REA（`rea@6.8.0`）实证拆解报告

对三款开源原生 macOS 学习软件的真实发行 `.dmg` 及提取 `.app` 执行静态包与二进制分析（全部原始 Evidence JSON 保存在本次会话 scratch 目录）：

| 应用 | 发行包与 SHA-256（前12位） | 关键 REA Evidence IDs | 实证观察（Observed Facts） | 对 Lernraum 设计的启示 |
|------|---------------------------|----------------------|---------------------------|------------------------|
| **Anvi.app** (`0.1.0`) | `Anvi-0.1.0.dmg` (`42e2bfee0216`) | Artifact: `ev_df668f4e...`<br>Plist: `ev_a7143be5...`<br>Mach-O: `ev_1f78ede3...`<br>Assets: `ev_d45c9ad4...`<br>Dispatch: `ev_25b5c329...` | • `LSMinimumSystemVersion = 15.0`，通用架构（`arm64` + `x86_64`），仅 2.2 MB。<br>• 极简依赖：仅链接 **6 个 Apple 原生框架**（`SwiftUI`、`AppKit`、`Foundation`、`CoreGraphics`、`CoreFoundation`、`CoreTransferable`）。<br>• Swift 类型清单（94 decls）：`RootView`、`SidebarView`、`TodayView`、`DeckView`、`CardTable`、`ReviewView`、`CardFaceView`、`FSRSAlgorithm`、`LibraryStore`。 | 证明 Apple 级轻快体验来自克制的依赖与清晰状态边界；采用纯 JSON + 自动每日备份作为本地存储可零故障、透明可移植。 |
| **Melingo.app** (`0.3.0`) | `Melingo-0.3.0.dmg` (`43cf18b66757`) | Artifact: `ev_fbab5ff2...`<br>Plist: `ev_19344af8...`<br>Mach-O: `ev_6dfd5aec...`<br>Assets: `ev_feb9dbcf...`<br>Dispatch: `ev_839bdca6...` | • `LSMinimumSystemVersion = 15.0`，链接 **25 个原生框架**（含 `AVFoundation`、`AVFAudio`、`NaturalLanguage`、`Translation`、`PDFKit`、`Vision`、`SwiftData`、`Symbols`）。<br>• **`Info.plist` 注册了 `NSServices`**（`Add Card to Melingo` / `添加到 Melingo 卡片`，接收 `public.utf8-plain-text`）。<br>• Swift 类型清单：`WorkspaceChrome.StatCard`、`LibraryView`、`ReaderView`、`PackDetailView`、`PackInspector`、`ShortcutsHelpView`。 | **关键收获**：在 `Info.plist` 中注册原生 macOS `NSServices`，即可让用户在 Safari/PDF/Mail 任意处选中德语文本右键直接送入 **Lernraum**；结合 `AVFoundation` + `NaturalLanguage` 可实现纯离线德语分词与发音。 |
| **Revu.app** (`1.0`) | `Revu-1.0.dmg` | Plist: `ev_e70760cd...`<br>Mach-O: `ev_3b354658...`<br>Sig: `ev_01d90887...` | • **实证发现兼容陷阱**：虽然 README 宣称支持 macOS 14+，但实际发行二进制 `build_metadata` 与 `Info.plist` 锁定了 **`LSMinimumSystemVersion = 26.0`**（macOS 26 Tahoe），无法在当前 macOS 15.8.1 直接启动！<br>• 链接 15 个框架，亮点包含 `Charts`、`PDFKit`、`Speech`、`libsqlite3.dylib`，并声明了自定义 `UTExportedTypeDeclarations`。 | 明确我们必须严格将 `Package.swift` 与 `Info.plist` 锁定在 **macOS 15.0**，并采用原生 `Charts` 框架呈现学习留存与活动曲线。 |

> **REA 局限说明**：以上分析全部为静态包/Plist/Mach-O/Swift 元数据实证观察，未运行第三方未公证二进制文件；所有结论严格区分“静态实证观察”与“Lernraum 原创设计决策”。

---

## Technical Decisions

| Decision | Rationale |
|----------|-----------|
| **Apple HIG 原生三段式/双栏+检查器布局** | 使用 `NavigationSplitView` + 统一透明标题栏 + 可折叠右侧 Inspector（阅读器查词面板），遵循 Apple Books / Notes / Things 3 的桌面交互语言。 |
| **德语三性（Genus）语义色系** | 精心调校适配 Light/Dark 的低饱和高级语义色：`der`（北欧蓝）、`die`（玫瑰陶红）、`das`（森林冷绿），且所有徽章均附带 `der`/`die`/`das` 文字标签，满足 WCAG 对比度与色觉无障碍规范。 |
| **排版组合：SF Pro + New York Serif** | 界面 Chrome 与词卡使用 SF Pro（`.default` + `.rounded` 数字 + `.monospaced` IPA/快捷键）；`Lektüre` 德语沉浸阅读区使用 Apple New York 衬线体（`.serif`）+ 宽松行距与 68ch 最佳阅读宽度，打造 Apple Books 级阅读质感。 |
| **纯 Swift FSRS-5 引擎** | 内置确定性、零依赖的 FSRS 调度核心，支持 4 档评分与精确间隔预测，支持 `⌘Z` 撤销，便于通过 `swift test` 100% 单元测试验证。 |
| **原生离线德语语音** | 实测本机已安装 `Anna (de_DE)` 系统语音，通过 `AVSpeechSynthesizer` 封装正常语速（`0.48`）与慢速精听（`0.34`）朗读服务，点击单词、例句或按 `R` 键即时发声。 |
| **本地透明存储 + 每日自动备份 + 导出** | 持久化至 `~/Library/Application Support/Lernraum/`（`state.json` + `backups/YYYY-MM-DD.json`），同时支持一键导出标准 JSON 与 Anki 兼容 TSV 文件。 |

## Issues Encountered

| Issue | Resolution |
|-------|------------|
| 本机无完整 Xcode.app，仅有 CommandLineTools（Swift 6.2.3） | 采用 SwiftPM (`Package.swift`) + 沙盒兼容包装脚本 `Scripts/swift-local.sh` + 原生 `.app` 打包脚本 `Scripts/package.sh`，已验证兼容 macOS 15.8.1。 |
| 技能发现（`find-skills`）调研结果 | 在 `skills.sh` 生态检索到 `apple-hig`（`AyushRajSinghParihar/apple-human-interface-skills`）与 `swiftui-expert-skill`（`AvDLee/SwiftUI-Agent-Skill`）等参考技能；同时注意到社区安全提示（审计来源后再安装），将在最终报告中向用户说明用途与安装方式，不擅自安装。 |

## Resources

- `JuliusBrussee/revu-swift` — https://github.com/JuliusBrussee/revu-swift
- `timurverevkin/Melingo` — https://github.com/timurverevkin/Melingo
- `cauerast/anvi-MacOS` — https://github.com/cauerast/anvi-MacOS
- `W1ght/Niratan` — https://github.com/W1ght/Niratan
- `HughYau/learn_german` — https://github.com/HughYau/learn_german
- `sjelodari/DeutschPath` — https://github.com/sjelodari/DeutschPath
- `Mohith-akash/german-frequency-deck` — https://github.com/Mohith-akash/german-frequency-deck
- `open-spaced-repetition/swift-fsrs` — https://github.com/open-spaced-repetition/swift-fsrs
