# Lernraum · Deutsch für macOS

> **静谧、轻量、符合 Apple 原生审美的 macOS 德语学习工作台**  
> 专为 macOS 15 Sequoia 及以上系统打造 · 纯 Swift 6 / SwiftUI / AppKit · 零 Electron · 零云端依赖

## 设计与研发背景

本项目综合调研了 GitHub 与互联网上最优秀的开源德语学习与原生 macOS 语言学习项目（`Revu`、`Melingo`、`Anvi`、`Niratan`、`DailyGerman`、`DeutschPath`、`german-frequency-deck` 等），并通过 **REA（`reverse-engineer-anything`）** 对多款原生 macOS 发行包（`.dmg`/`.app`）进行实证拆解，最终完全原创打造出兼具 **Apple 一方应用审美** 与 **低内存高性能** 的德语专属学习软件。

完整调研与 REA 证据链详见 [findings.md](findings.md)，架构与设计系统详见 [Docs/DESIGN.md](Docs/DESIGN.md)。

---

## 核心功能

- **新手导师课（Start A0 · 零基础专属）**：面向完全新手的 5 大沉浸式互动教学模块——① A0→B2 五阶段学习路线图与每日 25 分钟处方（可勾选里程碑并一键跳转模块）；② 德语发音拼读课（`ä/ö/ü/ß` 与 12 组高频组合大白话口型 + 正常/慢速德语示范）；③ 德语六大时态全景对比器（3 套情景一键横向对照全部 6 种时态与老师重点点评）；④ 6 节大白话核心规则微课（含随堂即时检验）；⑤ 12 道新手综合小测验（逐题原句朗读与错因解析）。
- **今日概览（Heute）**：时间感知德语问候、**每日零点自动刷新新词**状态与可持续学习天数提示、**今日新词预览（Heute neu）**、一键「今日多学 +10 新词」、Swift Charts 原生 14 天学习节律柱状图、歌德 **A1–C2** 掌握度进度条。
- **FSRS-5 科学间隔重复（Wiederholen）**：纯 Swift 实现 FSRS-5 调度核心，内置 **5,707 词完整德语词库（130 精选场景入门词 + 5,577 歌德 A1–C2 全频词库）**，支持 4 档评分（`1` Nochmal / `2` Schwer / `3` Gut / `4` Einfach）与精确下次复习时间预测、全键盘流（`Space` 翻面、`R` 朗读、`⌘Z` 撤销）、可选隐藏冠词自测。
- **Der · Die · Das 词性快训**：覆盖 **2,940 个带验证词性与复数的德语名词（A1–C2）**，键盘 `1 / 2 / 3` 极速建立名词三性反射，即时展示高频后缀铁律（如 `-ung` / `-heit` / `-chen`），错题自动聚焦并回流复习队列。
- **Lektüre Apple Books 级沉浸阅读器**：New York 衬线排版、内置 6 篇 A1–B1 真实德国生活与工程职场短文，支持粘贴导入任意德语文章；点击文中任意单词即通过 O(1) 离线索引检索全量 5,707 词词库，在右侧 Inspector 显示词性、复数、音标、中英释义与语法提示，支持德语朗读与**一键加入 FSRS 复习队列**；可开关词性着色与双语对照。
- **Konjugation 动词变位实验室**：24 个德语核心动词全时态变位（Präsens / Präteritum / Perfekt 助动词 `haben`/`sein` / 命令式）+ 主动拼写训练（自带 `ä ö ü ß` 辅助输入键与变音容错提示）。
- **Grammatik 语法手册与四格交互矩阵**：交互式 `Nominativ / Akkusativ / Dativ / Genitiv` 四格变格表（点击任意格即时展示例句与朗读）+ 10 章 A1–B1 螺旋式语法精讲。
- **原生 macOS 能力与低内存架构**：
  - 全离线 macOS 原生 `de-DE` 语音朗读（支持正常 `1.0×` 与慢速精听 `0.72×`）。
  - 注册 macOS `NSServices` 系统服务：在 Safari / PDF / 邮件中选中德语词句右键即可送入 Lernraum 查词并收卡。
  - 纯原生 SwiftUI + Lazy 渲染，零 WebView / 零 Electron / 零后台轮询。
  - 透明本地 JSON 持久化（`~/Library/Application Support/Lernraum/`），自动保留 10 天每日快照，支持一键导出 JSON 备份与 Anki 兼容 `.tsv`。

---

## 本地构建与打包

无需完整 Xcode，使用 macOS Command Line Tools（Swift 5.10+ / 6.x）即可一键测试与打包：

```bash
# 运行全部单元测试（FSRS 算法、德语分词/词性规则、词库完整性、持久化往返）
./Scripts/swift-local.sh run LernraumVerify

# 构建并签名原生 macOS 应用 dist/Lernraum.app
./Scripts/package.sh

# 启动应用
open dist/Lernraum.app
```

---

## 快捷键一览

| 功能 | 快捷键 |
|------|--------|
| 导航切换（今日 / 复习 / 词性 / 阅读 / 动词 / 语法 / 词库） | `⌘1` – `⌘7` |
| 全局快速查词 | `⌘K` |
| 新建德语词卡 | `⌘N` |
| 开始今日复习 | `⌘↩` |
| 闪卡翻面 / 下一题 | `Space` |
| FSRS 评分（重来 / 困难 / 良好 / 简单） | `1` / `2` / `3` / `4` |
| Der · Die · Das 快训选择 | `1` / `2` / `3` |
| 朗读当前德语词 | `R` |
| 撤销上次评分 | `⌘Z` |
| 设置与备份 | `⌘,` |
