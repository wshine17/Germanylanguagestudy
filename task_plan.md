# Task Plan: Lernraum — 原生 macOS Apple 级德语学习软件调研、REA 拆解、设计与实现

## Goal

基于 GitHub 与互联网优质开源德语/语言学习项目调研及 REA（`reverse-engineer-anything`）对原生 macOS 发行包的实证拆解，在本地开发并交付一款具备 Apple 原生高级审美的 macOS 15+ SwiftUI 德语学习软件（**Lernraum**），完成自动化测试、原生 `.app` 打包与视觉验收，并接入私有 GitHub 仓库实现任务与代码持续备份。

## Next Step

初始化 Git 仓库并创建私有 GitHub 仓库 `wshine17/Germanylanguagestudy`，将调研记录与规划文档完成首次推送，随后进入架构设计与编码阶段。

## Current Phase

Phase 2

## Phases

### Phase 1: Open-Source Research & REA Reverse Analysis

- [x] 在 GitHub 与互联网检索开源德语学习项目、词库数据集与原生 macOS 语言学习应用
- [x] 下载代表性原生 macOS 发行包（`Anvi-0.1.0.dmg`、`Melingo-0.3.0.dmg`、`Revu-1.0.dmg`）
- [x] 使用 `rea@6.8.0` 对 `.dmg` 与提取后的 `.app` 执行 `inspect-artifact`、`inspect-plist`、`inspect-macho`、`inspect-signature`、`inspect-asset-catalog`、`inspect-native-dispatch-metadata`
- [x] 将完整调研与 REA Evidence IDs 沉淀至 `findings.md`
- **Status:** complete

### Phase 2: Persistent Planning & GitHub Sync Setup

- [x] 创建 `task_plan.md`、`findings.md`、`progress.md` 与 `.gitignore`
- [ ] 初始化本地 Git 仓库并创建私有 GitHub 仓库 `wshine17/Germanylanguagestudy`
- [ ] 推送初始规划与调研报告至 GitHub，确保跨会话与防丢失基线建立
- **Status:** in_progress

### Phase 3: Apple-Grade Design System & Architecture

- [ ] 制定 `Lernraum` 视觉设计规范（色彩令牌、Apple 排版层级、4pt 间距网格、Light/Dark 双模式、德语三性无障碍视觉编码）
- [ ] 设计 SwiftPM 模块结构（`DesignSystem`、`Models`、`SRS`、`Data`、`Services`、`Views`、`App`）与本地 JSON + 自动备份持久化层
- [ ] 输出架构与设计文档 `Docs/DESIGN.md`
- **Status:** pending

### Phase 4: Core Engine & Native macOS SwiftUI Implementation

- [ ] 实现纯 Swift FSRS-5 间隔重复引擎（稳定度、难度、可提取率、4 档评分与间隔预测、撤销历史）
- [ ] 构建离线高质量德语核心内容库（A1–B1 180+ 精选词汇卡含性数/IPA/例句/记忆法、6 篇分级互动德语阅读 `Lektüre`、24 个核心动词全变位表、10 章螺旋式德语语法手册）
- [ ] 实现原生 macOS SwiftUI 界面：统一侧边栏 `NavigationSplitView`、今日总览（含 Swift Charts 统计）、FSRS 闪卡复习、Der/Die/Das 词性快训、互动双语阅读器（点击查词 + Inspector + 一键收入词卡）、语法与动词实验室、全局快速查词（`⌘K`）、原生 `de-DE` 朗读（正常/慢速）
- [ ] 集成 macOS 原生能力：键盘快捷键、`NSServices` 系统划词添加服务、导入/导出 JSON 与 Anki TSV、本地自动每日备份
- **Status:** pending

### Phase 5: Verification, Native App Packaging & Visual Audit

- [ ] 编写并运行完整 `swift test` 单元测试（FSRS 算法、词性规则、文本分词、数据完整性、持久化往返）
- [ ] 编写 CoreGraphics 原生应用图标生成器与 `Scripts/package.sh`，构建并签名 `dist/Lernraum.app`
- [ ] 启动 `Lernraum.app` 并执行实际界面/功能检查与视觉验收，修复发现的任何缺陷
- [ ] 更新所有文档、提交最终代码并推送至私有 GitHub 仓库
- **Status:** pending

## Key Questions

1. **本机是否具备完整 Xcode.app？** → 已确认：本机激活目录为 CommandLineTools，配备 Apple Swift 6.2.3（`arm64-apple-macosx15.0`），采用 SwiftPM（`Package.swift` + 本地缓存包装脚本 + `Scripts/package.sh`）可直接构建并签名原生 macOS 15+ `.app`，无需依赖 Xcode GUI。
2. **本机是否内置离线德语发音？** → 已确认：macOS 系统已内置 `Anna (de_DE)` 语音，可通过 `AVSpeechSynthesizer` 完全离线朗读，支持正常/慢速切换。
3. **GitHub 仓库可见性如何设定？** → 遵循最小权限原则，创建私有仓库 `wshine17/Germanylanguagestudy`（`--private`），确保任务与代码持续备份且不公开泄露。

## Decisions Made

| Decision | Rationale |
|----------|-----------|
| 产品命名为 **Lernraum**（*Deutsch für macOS*） | 德语原意“学习空间”，简洁克制、具 Apple 一方应用气质，契合安静专注的桌面沉浸学习定位 |
| 采用原生 Swift 6 / SwiftUI / AppKit + SwiftPM | REA 拆解证明 `Anvi`、`Melingo`、`Revu` 均为纯 SwiftUI 原生架构；零外部包依赖可保证在 macOS 15.8.1 上极速编译与稳定运行 |
| 锁定 `LSMinimumSystemVersion = 15.0` | REA 实证发现 `Revu-1.0.dmg` 锁定 macOS 26.0 导致无法在当前 macOS 15.8.1 运行；锁定 15.0 确保完全兼容本机 |
| 采用 FSRS 算法 + 本地 JSON/自动备份 + `NSServices` | 融合 `Revu`（FSRS + Charts + DesignSystem）、`Anvi`（极简 JSON + 每日自动备份 + 键盘优先）、`Melingo`（阅读优先 + `NSServices` 系统划词）、`DailyGerman`（面向中文学习者的 A1–B1 螺旋课程）之所长 |

## Errors Encountered

| Error | Attempt | Resolution |
|-------|---------|------------|
| `gh` 通过 Shell 变量 `"$GH"` 调用时未注入插件认证 Token | 1 | 改为直接使用字面量路径 `/Users/lucian/.gemini/config/plugins/github/skills/github/scripts/gh`，认证与搜索立即成功 |
| 沙盒内执行 `rea` 找不到 `~/.local/opt/node/bin/node` | 1 | 仅对 `rea` 拆解命令启用受控外置执行，其余解析、开发与编译均保留在沙盒内执行 |
| `rea inspect-asset-catalog` 直接传入 `Assets.car` 返回 unsupported | 1 | 传入 `.app` Bundle 目录路径后成功获取完整 Asset Catalog Evidence |

## Notes

- 所有代码与内容均为原创编写，仅从开源项目与 REA 证据中吸收架构、交互与教学法设计，不复制非宽松许可代码。
- 每次阶段完成均更新本文件 `## Next Step` 与 `progress.md`，并同步提交推送至私有 GitHub 仓库。
