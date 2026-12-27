# Task Plan: Lernraum — 原生 macOS Apple 级德语学习软件调研、REA 拆解、设计与实现

## Goal

基于 GitHub 与互联网优质开源德语/语言学习项目调研及 REA（`reverse-engineer-anything`）对原生 macOS 发行包的实证拆解，在本地开发并交付一款具备 Apple 原生高级审美且极低内存占用的 macOS 15+ SwiftUI 德语学习软件（**Lernraum**），完成自动化测试、原生 `.app` 打包与像素级视觉验收，并接入私有 GitHub 仓库实现任务与代码持续备份。

## Next Step

全部 5 个阶段已交付并验收通过，当前已同步至私有 GitHub 仓库 `wshine17/Germanylanguagestudy`，等待用户实机体验并提出下一轮功能迭代需求。

## Current Phase

Phase 5 (Complete)

## Phases

### Phase 1: Open-Source Research & REA Reverse Analysis

- [x] 在 GitHub 与互联网检索开源德语学习项目、词库数据集与原生 macOS 语言学习应用
- [x] 下载代表性原生 macOS 发行包（`Anvi-0.1.0.dmg`、`Melingo-0.3.0.dmg`、`Revu-1.0.dmg`）
- [x] 使用 `rea@6.8.0` 对 `.dmg` 与提取后的 `.app` 执行 `inspect-artifact`、`inspect-plist`、`inspect-macho`、`inspect-signature`、`inspect-asset-catalog`、`inspect-native-dispatch-metadata`
- [x] 将完整调研与 REA Evidence IDs 沉淀至 `findings.md`
- **Status:** complete

### Phase 2: Persistent Planning & GitHub Sync Setup

- [x] 创建 `task_plan.md`、`findings.md`、`progress.md` 与 `.gitignore`
- [x] 初始化本地 Git 仓库并创建私有 GitHub 仓库 `wshine17/Germanylanguagestudy`
- [x] 推送初始规划与调研报告至 GitHub，确保跨会话与防丢失基线建立
- **Status:** complete

### Phase 3: Apple-Grade Design System & Architecture

- [x] 制定 `Lernraum` 视觉设计规范（色彩令牌、Apple 排版层级、4pt 间距网格、Light/Dark 双模式、德语三性无障碍视觉编码）
- [x] 设计 SwiftPM 零外部依赖模块结构（`LernraumKit` + `Lernraum` + `LernraumVerify`）与本地 JSON + 每日自动备份持久化层
- [x] 输出架构与设计文档 `Docs/DESIGN.md`
- **Status:** complete

### Phase 4: Core Engine & Native macOS SwiftUI Implementation

- [x] 实现纯 Swift FSRS-5 间隔重复引擎（稳定度、难度、可提取率、4 档评分与间隔预测、20 步有界撤销历史）
- [x] 构建离线高质量德语核心内容库（8 大场景 130 张 A1–B1 精选词汇卡含性数/IPA/例句/记忆法、6 篇分级互动德语阅读 `Lektüre`、24 个核心动词全变位表、10 章螺旋式德语语法手册与 64 格交互四格矩阵）
- [x] 实现原生 macOS SwiftUI 界面：统一侧边栏 `NavigationSplitView`、今日总览（含 Swift Charts 统计）、FSRS 闪卡复习、Der/Die/Das 词性快训、互动双语阅读器（点击查词 + Inspector + 一键收入词卡）、动词变位与拼写实验、语法手册、全局快速查词（`⌘K`）、原生 `de-DE` 朗读（正常/慢速）
- [x] 集成 macOS 原生能力：全键盘快捷键、`NSServices` 系统划词添加服务、导入/导出 JSON 与 Anki TSV、本地自动每日备份
- **Status:** complete

### Phase 5: Verification, Native App Packaging & Visual Audit

- [x] 编写并运行独立 Swift 自动化测试套件 `LernraumVerify`（9/9 PASS，含分词与误匹配回归用例）
- [x] 编写 CoreGraphics 原生应用图标生成器与 `Scripts/package.sh`，构建并签名 `dist/Lernraum.app`（4.0 MB 原生 Release 二进制 + 1024×1024 标准 `icns`）
- [x] 运行 REA 自检审计（仅链接 8 个 Apple 原生框架、MinOS 15.0、NSServices 与签名完整）
- [x] 实机启动 `dist/Lernraum.app` 实测物理内存（65–72 MB `phys_footprint`，空闲 CPU 0.1%–0.3%）并完成全部核心页面像素级截屏验收，修复 4 处细节后复测通过
- [x] 更新所有文档、提交最终代码并推送至私有 GitHub 仓库 `wshine17/Germanylanguagestudy`
- **Status:** complete

## Key Questions

1. **本机是否具备完整 Xcode.app？** → 已确认仅激活 CommandLineTools（Swift 6.2.3），通过 `Scripts/swift-local.sh` + `LernraumVerify` + `Scripts/package.sh` 实现完全免 Xcode 编译、测试、生成 `icns` 与打包签名。
2. **本机是否内置离线德语发音？** → 已确认系统自带 `Anna (de_DE)` 语音，应用已自动绑定并支持正常/慢速切换。
3. **内存与性能是否达标？** → 已实测 `phys_footprint` 仅 **65–72 MB**（dirty 35–37 MB），空闲 CPU **0.1%–0.3%**，仅链接 8 个 Apple 原生框架，零 Electron/WebView 开销。

## Decisions Made

| Decision | Rationale |
|----------|-----------|
| 产品命名为 **Lernraum**（*Deutsch für macOS*） | 简洁克制、具有 Apple 一方软件气质，无多余营销装饰 |
| 采用纯原生 Swift 6 / SwiftUI + `LazyVStack` + 零后台轮询 | 满足用户极低内存与流畅性能诉求，实测内存仅 65–72 MB |
| 独立可执行验证套件 `LernraumVerify` + 纯 Swift `icns` 生成 | 在无完整 Xcode.app 的 CommandLineTools 环境下也可 100% 沙盒内一键测试与打包 |
| 锁定 `LSMinimumSystemVersion = 15.0` 并接入 `NSServices` | 直接吸收 REA 对 `Revu`（26.0 兼容陷阱）、`Melingo`（系统划词）与 `Anvi`（极简架构）的实证发现 |

## Errors Encountered

| Error | Attempt | Resolution |
|-------|---------|------------|
| `gh` 通过 Shell 变量调用未注入认证 Token | 1 | 改用字面量路径调用插件 `gh` |
| CommandLineTools 不含 Xcode 的 `XCTest`/`Testing` 模块 | 1 | 建立零 Xcode 依赖的 `LernraumVerify` Swift 自动化验证可执行目标（9/9 PASS） |
| 沙盒内 `iconutil` 调用 XPC 报 `Invalid Iconset` | 1 | `Scripts/GenerateIcon.swift` 直接输出标准 Apple `icns` 二进制块，经 `file` 与 `sips` 验证 1024×1024 有效 |
| 视觉验收发现阅读器工具栏挤压、`nach` 误匹配 `Nachbarn`、分段标签竖排、首日空图表 | 1 | 一次性修复 4 处细节并补充回归测试，重新打包并截屏复验全部通过 |
