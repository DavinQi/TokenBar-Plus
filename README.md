<h1 align="center">TokenBar</h1>

<p align="center">
  <strong>AI token usage &amp; quota monitor for the macOS menu bar — native Swift, Liquid Glass.</strong><br>
  <strong>macOS 菜单栏 AI Token 用量与配额监视器 — 原生 Swift，Liquid Glass。</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/endpoint?url=https://raw.githubusercontent.com/Nanako0129/TokenBar/badges/install-count.json&style=flat-square" alt="Total installs">
  <img src="https://img.shields.io/badge/License-MIT-yellow.svg?style=flat-square" alt="MIT Licence">
  <img src="https://img.shields.io/badge/macOS-14%2B-black?style=flat-square&logo=apple" alt="macOS 14+">
  <img src="https://img.shields.io/badge/Apple%20Silicon-arm64-success?style=flat-square" alt="Apple Silicon">
  <img src="https://img.shields.io/badge/Swift-6-F05138?style=flat-square&logo=swift&logoColor=white" alt="Swift 6">
  <img src="https://img.shields.io/badge/Liquid%20Glass-macOS%2026-7c6cff?style=flat-square" alt="Liquid Glass">
  <img src="https://img.shields.io/badge/i18n-en%20%7C%20zh--Hans-blue?style=flat-square" alt="i18n">
  <img src="https://img.shields.io/badge/Themes-6%20%C3%97%20Light%2FDark-informational?style=flat-square" alt="Themes">
</p>

<br>

**English.** TokenBar sits in your menu bar and shows what you're spending across
**25+ AI coding agents** — Claude Code, Codex, Cursor, OpenCode, Gemini CLI and
more — read on-device from your local session logs. No Dock icon, no telemetry,
no account.

**中文。** TokenBar 常驻 macOS 菜单栏，在本地读取会话日志，汇总 **25+ AI 编程
Agent**（Claude Code、Codex、Cursor、OpenCode、Gemini CLI 等）的 Token 用量与
费用。无 Dock 图标、无遥测、无需账号。

<p align="center">
  <img src="docs/screenshots/popover-dark.png" alt="TokenBar popover in Liquid Glass over the desktop wallpaper" width="400">
</p>

**EN.** The menu-bar title shows today's tokens, cost, live tokens/min, or **how much
subscription quota is left** — as signal bars, a ring, or a popsicle that melts
as your window drains. And the **cat sprints faster the more you burn**, tracing
back to [RunCat](https://kyome.io/runcat/) by Takuto Nakamura.

**中文。** 菜单栏标题可显示今日 Token、费用、实时 tokens/min，或以信号格、圆环、
「融化冰棒」呈现 **订阅配额剩余**。用量越高，**小猫跑得越快**——灵感来自
[RunCat](https://kyome.io/runcat/)（Takuto Nakamura）。

> **This repository / 本仓库**  
> **EN.** Community fork of [Nanako0129/TokenBar](https://github.com/Nanako0129/TokenBar)
> with in-app **Simplified Chinese localization** and a **multi-theme design-token
> system**. Upstream product, install channels, and credits remain attributed to
> the original project.  
> **中文。** 本仓库是 [Nanako0129/TokenBar](https://github.com/Nanako0129/TokenBar)
> 的社区分支（fork），在上游原生 App 之上增加了 **应用内简体中文** 与 **多主题
> 设计令牌**。产品本体、安装渠道与致谢仍归上游项目。

---

## Contents / 目录

- [The dashboard / 仪表盘](#the-dashboard--仪表盘)
- [Language (i18n) / 汉化与语言](#language-i18n--汉化与语言)
- [Themes & appearance / 主题与外观](#themes--appearance--主题与外观)
- [Lineage & git history / 血统与 Git 沿革](#lineage--git-history--血统与-git-沿革)
- [Install / 安装](#install--安装)
- [How it works / 工作原理](#how-it-works--工作原理)
- [Contributing / 贡献](#contributing--贡献)
- [Credits / 致谢](#credits--致谢)

---

## The dashboard / 仪表盘

**EN.** Click the icon and a Liquid Glass popover opens. A row of **app tabs** filters
_which_ agents you're looking at; a **view switch** picks _how_ that data is
broken down — six lenses, plus the same year of usage as an orbitable 3D graph.

**中文。** 点击图标打开 Liquid Glass 弹出层。上方 **App 标签** 筛选要看的 Agent；
**视图切换** 决定数据拆分方式——六个分析视角，外加可旋转的 3D 贡献图。

<p align="center">
  <img src="docs/screenshots/graph-3d.png" alt="Interactive 3D contribution graph" width="400">
</p>

<table>
  <tr>
    <td align="center" width="50%"><img src="docs/screenshots/models.png" alt="Models view" width="300"><br><sub><b>Models / 模型</b> — ranked by cost / 按费用排序</sub></td>
    <td align="center" width="50%"><img src="docs/screenshots/daily.png" alt="Daily view" width="300"><br><sub><b>Daily / 按日</b> — active days &amp; drill-down / 活跃日与下钻</sub></td>
  </tr>
  <tr>
    <td align="center" width="50%"><img src="docs/screenshots/hourly.png" alt="Hourly view" width="300"><br><sub><b>Hourly / 按小时</b> — when you burn tokens / 一天内消耗时段</sub></td>
    <td align="center" width="50%"><img src="docs/screenshots/stats.png" alt="Stats view" width="300"><br><sub><b>Stats / 统计</b> — summary &amp; streaks / 汇总与连续记录</sub></td>
  </tr>
  <tr>
    <td align="center" width="50%"><img src="docs/screenshots/agents.png" alt="Agents view" width="300"><br><sub><b>Agents / 子代理</b> — ranked by cost / 按费用排序</sub></td>
    <td align="center" width="50%"><img src="docs/screenshots/settings.png" alt="Settings" width="300"><br><sub><b>Settings / 设置</b> — title, icon, quota, language, theme</sub></td>
  </tr>
</table>

**EN.** Plus OAuth quota cards with pace projections, a live session trace, streaks,
and full keyboard control (⌘1–9 tabs, ⌘G chart toggle, ⌘, settings). A failed
refresh never blanks a reading — the last known value stays until a fresh one
lands.

**中文。** 另有 OAuth 配额卡片与消耗节奏预估、实时会话轨迹、连续使用记录，以及完整
键盘操作（⌘1–9 切换标签，⌘G 图表，⌘, 设置）。刷新失败不会清空读数——会保留上次
有效值直到新数据到达。

---

## Language (i18n) / 汉化与语言

**EN.** This fork adds **in-app language switching** so the popover and Settings can
follow the system, force English, or use **Simplified Chinese (zh-Hans)** without
restarting the app.

**中文。** 本分支增加了 **应用内语言切换**：弹出层与设置页可跟随系统、强制英文，或
使用 **简体中文（zh-Hans）**，无需重启。

### What you can choose / 可选语言

| Preference / 选项 | Value / 存储值 | Behavior / 行为 |
|---|---|---|
| Follow System / 跟随系统 | `system` (default) | macOS locale / 跟随系统区域 |
| English | `en` | Force English UI / 强制英文界面 |
| 简体中文 | `zh-Hans` | Force Simplified Chinese / 强制简体中文 |

Open **Settings → Language** (near the top). Changes apply immediately to Settings
and the menu-bar popover.

设置路径：**设置 → 语言**（靠上位置）。修改后立即作用于设置窗与菜单栏弹出层。

### How localization works / 汉化实现方式

| Layer / 层次 | Path / 路径 | Role / 职责 |
|---|---|---|
| Language preference | `Sources/TokenBar/Localization/AppLanguage.swift` | `UserDefaults` key `tokenbar.language`; resolves locale |
| Lookup helper | `Sources/TokenBar/Localization/L10n.swift` | `L10n.tr(_:)` key-based lookup |
| String catalog | `Sources/TokenBar/Resources/Localizable.xcstrings` | Source of truth for **en** + **zh-Hans** (~100+ UI keys) |
| Root injection | `Sources/TokenBar/Theme/ThemeEnvironment.swift` (`TokenBarChrome`) | Injects `.environment(\.locale, …)` and rebuilds chrome on change |

**EN — lookup order.** `L10n.tr` resolves strings in this order so SwiftPM resource
bundles stay reliable even when `.lproj` tables are not compiled out of the catalog:

1. Explicit `.lproj` tables in `Bundle.tokenBarResources` (when present)
2. System String Catalog APIs (`String(localized:bundle:locale:)`)
3. Direct parse of `Localizable.xcstrings` (SPM fallback)
4. English source string, then the raw key

**中文 — 查找顺序。** `L10n.tr` 按下列顺序解析，确保在 SwiftPM 未把 catalog 编译成
`.lproj` 时仍能正确出字：

1. 资源包内已有的 `.lproj` 表
2. 系统 String Catalog API
3. 直接读取 `Localizable.xcstrings`（SPM 回退）
4. 英文源文案，最后退回 key 本身

### Coverage rules / 覆盖范围

| Area / 区域 | Treatment / 处理 |
|---|---|
| Settings sections, toggles, hints, buttons | Fully localized / 完整汉化 |
| Dashboard tabs & view switch | Fully localized / 完整汉化 |
| Card titles, empty states, primary actions | Fully localized / 完整汉化 |
| Tray mode / icon style / appearance labels | Fully localized / 完整汉化 |
| Window title (`TokenBar Settings`) | Localized / 本地化 |
| Client brand names (Claude, Codex, …) | **Not** translated / **不**翻译品牌名 |
| SelfTest / Smoke / debug | English only / 仅英文 |
| Landing site | Upstream en + `zh-tw` (separate from in-app zh-Hans) / 站点仍为上游 en + 繁中 |

**Design notes / 设计说明：** see
[`docs/superpowers/specs/2026-07-16-i18n-themes-design.md`](docs/superpowers/specs/2026-07-16-i18n-themes-design.md)
and the implementation plan
[`docs/superpowers/plans/2026-07-16-i18n-themes.md`](docs/superpowers/plans/2026-07-16-i18n-themes.md).

Traditional Chinese (zh-Hant) and Rust/FFI error strings are intentionally out of
scope for the first ship.

首版有意不做繁体中文（zh-Hant）与 Rust/FFI 错误串的全量翻译。

---

## Themes & appearance / 主题与外观

**EN.** Appearance (light/dark) and **theme presets** are independent. Themes are
full **design-token** packs: window background, card surface, text hierarchy,
accent, border, and glass/material behavior — each with **Light + Dark** sets.

**中文。** **外观**（浅色/深色）与 **主题预设** 相互独立。主题是完整的 **设计令牌**
集合：窗口背景、卡片表面、文字层级、强调色、边框、玻璃/材质表现——每套主题均有
**浅色 + 深色** 两套 token。

### Preferences / 偏好项

| Preference / 偏好 | Storage key / 键 | Values / 取值 | Default / 默认 |
|---|---|---|---|
| Appearance / 外观 | `tokenbar.appearance` | `system` · `light` · `dark` | `system` |
| Theme / 主题 | `tokenbar.theme` | six theme IDs below | `systemGlass` |

Settings path: **Settings → Appearance / Theme** (top of the window). Live preview
on the right tracks changes immediately.

设置路径：**设置 → 外观 / 主题**（窗口上方）。右侧实时预览即时反映变更。

### Theme catalog (v1) / 主题目录（v1）

| ID | EN name | 中文名 | Positioning / 定位 | Accent / 强调色 |
|---|---|---|---|---|
| `systemGlass` | System Glass | 系统玻璃 | Default; closest to current Liquid Glass | Neutral / system blue |
| `midnight` | Midnight | 午夜 | Deep blue-black developer look | Cool blue |
| `slate` | Slate | 石板 | Professional cool gray-blue | Steel blue |
| `forest` | Forest | 森林 | Low-saturation natural green | Moss green |
| `sunset` | Sunset | 日落 | Warm gray + amber | Amber / orange |
| `highContrast` | High Contrast | 高对比 | Readability first; stronger fills, weaker blur | High-contrast accent |

### Architecture / 架构

```text
Settings (UserDefaults / @AppStorage)
  tokenbar.language    = system | en | zh-Hans
  tokenbar.appearance  = system | light | dark
  tokenbar.theme       = systemGlass | midnight | slate | forest | sunset | highContrast
           │
           ▼
TokenBarChrome (ThemeEnvironment)
  resolved Locale
  forced ColorScheme?     // nil when appearance == system
  AppThemeTokens          // theme × resolved scheme
           │
     ┌─────┴──────┐
     ▼            ▼
PopoverView   SettingsWindowView
  .environment(\.locale, …)
  .environment(\.colorScheme, …)   // when forced
  .environment(\.appTheme, tokens)
```

| File / 文件 | Responsibility / 职责 |
|---|---|
| `Sources/TokenBar/Theme/AppAppearance.swift` | Appearance enum + forced `ColorScheme` |
| `Sources/TokenBar/Theme/AppTheme.swift` | Theme IDs, `AppThemeTokens`, six-theme catalog |
| `Sources/TokenBar/Theme/ThemeEnvironment.swift` | Root chrome: locale + scheme + tokens |
| `GlassBackground.swift` / `Views/Cards.swift` | Theme-aware backdrop and card chrome |

**EN.** With all defaults (`system` language, `system` appearance, `systemGlass`
theme), the UI stays close to upstream Liquid Glass. Chart model hex colors and
client brand palettes are **not** remapped by themes.

**中文。** 全部使用默认值时，观感贴近上游 Liquid Glass。图表业务色与客户端品牌色
**不会**随主题重映射。

---

## Lineage & git history / 血统与 Git 沿革

### Product lineage / 产品血统

TokenBar did not appear from nowhere. The form factor, data engine, and native
rewrite each have a clear ancestor.

TokenBar 并非凭空出现：菜单栏形态、数据引擎与原生重写都有明确祖先。

```text
RunCat (Takuto Nakamura)          tokscale (Junho Yeo)
  spinning-cat menu-bar idea        session parse / dedup / pricing / TUI lenses
           \                              /
            \                            /
             v                          v
          tokcat (handlecusion) — original Tauri menu-bar monitor on tokscale
                      |
                      v
          TokenBar-Tauri (legacy) — product line on Tauri + webview
                      |
                      v
          TokenBar native (Nanako0129/TokenBar)
            ground-up SwiftUI + AppKit rewrite
            Rust tokscale-core (vendored) → C ABI → Swift shell
            Liquid Glass, Sparkle, Homebrew cask
                      |
                      v
          This fork / 本分支 (e.g. TokenBar-Plus)
            + in-app i18n (en / zh-Hans)
            + multi-theme design tokens (6 × light/dark)
```

| Stage / 阶段 | Repository / 仓库 | What it contributed / 贡献 |
|---|---|---|
| Engine / 引擎 | [junhoyeo/tokscale](https://github.com/junhoyeo/tokscale) | Parsing, dedup, pricing, multi-agent sources, TUI lens model |
| Menu-bar form / 菜单栏形态 | [handlecusion/tokcat](https://github.com/handlecusion/tokcat) | First Tauri menu-bar monitor on tokscale; cat signature |
| Legacy app / 旧版 | [Nanako0129/TokenBar-Tauri](https://github.com/Nanako0129/TokenBar-Tauri) | Product packaging on Tauri (archived / legacy installs) |
| Native rewrite / 原生重写 | [Nanako0129/TokenBar](https://github.com/Nanako0129/TokenBar) | SwiftUI shell, C-ABI FFI, Liquid Glass, Sparkle, maintenance knowledge base |
| This fork / 本分支 | community fork of the above | App language switch + theme catalog on top of native baseline |

**EN.** The native app is a **ground-up rewrite**: it carries **no tokcat source
code**, but keeps the menu-bar form and spinning-cat signature. Rust remains the
data owner via vendored `tokscale-core`; Swift owns UI, status item, and updates.

**中文。** 原生版是 **从零重写**：不包含 tokcat 源码，但保留菜单栏形态与转猫签名。
数据层仍由 vendored `tokscale-core`（Rust）负责；Swift 负责界面、状态栏项与更新。

### Upstream git baseline (before this fork) / Fork 之前的上游 Git 基线

**EN.** Before the fork’s own commits, this tree tracks upstream
`Nanako0129/TokenBar` `main`. Highlights from that history (newest first among
recent maintenance, then major product arcs):

**中文。** 在本分支自有提交之前，代码树对齐上游 `Nanako0129/TokenBar` 的 `main`。
以下摘录上游历史上的重要节点（近期维护优先，并回看产品主线）：

#### Recent maintenance baseline / 近期维护基线（upstream）

| Area / 领域 | Examples in upstream history / 上游历史示例 |
|---|---|
| Vendor correctness | Codex non-overlapping durations, parser dependency tracking, Roo-family freshness, Hermes profiles, Copilot hierarchy / cache |
| Client sources | Hermes, Cline, jcode, Antigravity CLI, Synthetic, and other local log sources |
| Knowledge & workflow | `docs/knowledge/*` canonical base, `CONTRIBUTING.md`, agent routing (`AGENTS.md`) |
| Releases | Sparkle appcast, Homebrew cask, stable/beta channels (e.g. v1.4.0 line) |
| Product UX | Demo mode, tray animations (cat / parrot), 3D contribution graph, settings for hidden clients |

#### Native rewrite arc / 原生重写主线（historical）

Upstream native history roughly moved through:

上游原生仓库大致经历了：

1. **Bootstrap** — SwiftPM + `tb_core_ffi` skeleton over vendored `tokscale-core`
2. **FFI** — Tauri-era backend modules re-exposed as C-ABI JSON entry points
3. **Swift core** — models, `TBCore` facade, smoke / self-test harness
4. **Shell** — `NSStatusItem`, popover, Liquid Glass backdrop
5. **Dashboard lenses** — Overview, Models, Daily, Hourly, Stats, Agents
6. **Release chain** — bundling, Sparkle, beta migration, landing site, Homebrew
7. **Maintenance** — selective tokscale alignment (not wholesale vendor replace)

See also:

- [`docs/knowledge/history/native-rewrite.md`](docs/knowledge/history/native-rewrite.md) — rewrite shape and decisions  
- [`docs/knowledge/architecture.md`](docs/knowledge/architecture.md) — Rust → C ABI → Swift  
- [`vendor/README.md`](vendor/README.md) — vendored tokscale baseline and local patches  
- [`docs/knowledge/decisions/0003-selective-upstream-alignment.md`](docs/knowledge/decisions/0003-selective-upstream-alignment.md) — selective upstream policy  

### Commits introduced by this fork / 本分支新增提交

**EN.** On top of upstream, this fork adds the i18n + theme workstream (design →
foundations → wiring → polish). Typical commit series:

**中文。** 在上游之上，本分支增加 i18n + 主题工作流（设计 → 基础 → 接线 → 打磨）。
典型提交序列：

| Commit theme / 主题 | Description / 说明 |
|---|---|
| Design docs | `docs/superpowers/specs/2026-07-16-i18n-themes-design.md` + plan |
| Foundations | `AppLanguage`, `AppAppearance`, `AppTheme` / catalog, self-tests |
| String Catalog | `Localizable.xcstrings` (en + zh-Hans) + `L10n` helper |
| SPM fallback | Resolve strings from xcstrings when `.lproj` is missing |
| Wiring | Settings preferences, `TokenBarChrome`, themed glass/cards, localized UI |
| Polish | Theme accent on bars/cards; pre-macOS-26 SDK build fixes |

**Suggested remotes / 建议的 remote 命名：**

```sh
# Upstream original / 上游原版
git remote add upstream https://github.com/Nanako0129/TokenBar.git

# This fork (example) / 本分支示例
git remote add origin https://github.com/DavinQi/TokenBar-Plus.git
```

Sync selectively from upstream; do **not** wholesale replace `vendor/tokscale-core`
files that carry local streaming, cache, or FFI adaptations. Follow
[`docs/knowledge/vendor-tokscale.md`](docs/knowledge/vendor-tokscale.md).

从上游同步时请做选择性合并；**不要**整文件覆盖带有本地 streaming / cache / FFI
适配的 `vendor/tokscale-core`。详见 vendor 文档。

---

## Install / 安装

### Upstream stable (Homebrew) / 上游稳定版

```sh
brew install --cask nanako0129/tokenbar/tokenbar
```

**EN.** In-app updates arrive via Sparkle; betas ride an opt-in channel
(Settings → "Receive beta updates"). The app is ad-hoc signed (not notarized) —
the cask clears the quarantine attribute on install, as disclosed. Requires an
Apple Silicon Mac on macOS 14+ (Liquid Glass needs macOS 26; earlier systems get
a vibrancy fallback). Still on macOS 11–13? The final Tauri build stays as
[`tokenbar@legacy`](https://github.com/Nanako0129/TokenBar-Tauri).

**中文。** 应用内更新走 Sparkle；测试通道在设置中可选（Settings → “Receive beta
updates”）。应用为 ad-hoc 签名（未公证）——cask 安装时会清除隔离属性（已披露）。
需要 Apple Silicon + macOS 14+（Liquid Glass 需 macOS 26；更早系统使用 vibrancy
回退）。若仍使用 macOS 11–13，可安装最终 Tauri 版
[`tokenbar@legacy`](https://github.com/Nanako0129/TokenBar-Tauri)。

### This fork from source / 从本分支源码构建

Language and multi-theme features live in this fork’s tree. Build on Apple Silicon:

语言切换与多主题在本分支代码树中。请在 Apple Silicon 上构建：

```sh
make                        # cargo build --release, then swift build
make run                    # build + launch TokenBar
swift run TokenBar --smoke  # FFI smoke test
swift run TokenBar --selftest  # preference / theme / localization self-tests
```

> Run `swift build` from the **repo root** — the linker's `-L target/release` path
> in `Package.swift` is relative.  
> 请在**仓库根目录**执行 `swift build`——`Package.swift` 中的 `-L target/release` 是相对路径。

---

## How it works / 工作原理

**EN.** Rust owns the data — session parsing, aggregation, pricing, quota fetching — via
the vendored [tokscale-core](https://github.com/junhoyeo/tokscale), exposed to
Swift as a C-ABI staticlib (`crates/tb_core_ffi`). Swift owns the rest: SwiftUI
views, the `NSStatusItem` shell, Sparkle updates, and (in this fork) language +
theme chrome.

**中文。** 数据层由 Rust 负责——会话解析、聚合、计价、配额拉取——通过 vendored
[tokscale-core](https://github.com/junhoyeo/tokscale)，以 C-ABI 静态库
（`crates/tb_core_ffi`）暴露给 Swift。Swift 负责其余：SwiftUI 视图、`NSStatusItem`
外壳、Sparkle 更新，以及本分支的语言与主题外壳。

```sh
make                        # cargo build --release, then swift build
make run                    # build + launch TokenBar
swift run TokenBar --smoke  # run the FFI smoke test
```

The [project knowledge base](docs/knowledge/README.md) is the canonical guide to the
Rust-to-Swift architecture, verification gates, vendor boundary, release chain,
and maintenance state.

[项目知识库](docs/knowledge/README.md) 是架构、验证门槛、vendor 边界、发版链与维护
状态的权威说明。

---

## Contributing / 贡献

See [CONTRIBUTING.md](CONTRIBUTING.md) for setup, change-specific guardrails,
verification, and pull-request requirements.

贡献前请阅读 [CONTRIBUTING.md](CONTRIBUTING.md)：环境、变更护栏、验证与 PR 要求。

When changing copy or themes in this fork:

在本分支修改文案或主题时：

1. Add keys to `Sources/TokenBar/Resources/Localizable.xcstrings` (**en** + **zh-Hans**)
2. Call them through `L10n.tr("…")` — avoid new hard-coded user-facing English
3. Read colors from `AppThemeTokens` / `\.appTheme` on themed surfaces
4. Run `swift run TokenBar --selftest` after preference or catalog changes

---

## Credits / 致谢

TokenBar is built on **[tokscale](https://github.com/junhoyeo/tokscale)** by
Junho Yeo. Its vendored `tokscale-core` crate does the session parsing, dedup,
and pricing across 25+ agents — and its interactive TUI is the blueprint for the
whole dashboard: the six lenses (Overview, Models, Daily, Hourly, Stats, Agents)
and their `In · Out · CR · CW` column breakdown are modeled on it.

TokenBar 构建于 Junho Yeo 的 **[tokscale](https://github.com/junhoyeo/tokscale)**。
vendored `tokscale-core` 负责 25+ Agent 的会话解析、去重与计价；其交互式 TUI 是
整套仪表盘的蓝本：六个视角（Overview、Models、Daily、Hourly、Stats、Agents）及
`In · Out · CR · CW` 列划分均沿用该模型。

The product line began as a fork of
[tokcat](https://github.com/handlecusion/tokcat) by handlecusion — the original
Tauri menu-bar monitor (itself built on tokscale). This native app is a
ground-up Swift rewrite that carries no tokcat code, but the menu-bar form and
the spinning-cat signature are theirs; the cat traces back to
[RunCat](https://kyome.io/runcat/) by Takuto Nakamura. The quota-pace cards
reference [CodexBar](https://github.com/steipete/CodexBar) by Peter Steinberger.

产品线始于 handlecusion 的 [tokcat](https://github.com/handlecusion/tokcat)——
基于 tokscale 的原始 Tauri 菜单栏监视器。当前原生 App 为 Swift 从零重写，不含
tokcat 代码，但菜单栏形态与转猫签名归功于他们；猫动画可追溯到 Takuto Nakamura 的
[RunCat](https://kyome.io/runcat/)。配额节奏卡片参考 Peter Steinberger 的
[CodexBar](https://github.com/steipete/CodexBar)。

**Upstream native maintainer / 上游原生维护者：**
[Nanako0129/TokenBar](https://github.com/Nanako0129/TokenBar).

**This fork / 本分支：** in-app Simplified Chinese localization and multi-theme
design tokens on top of that native baseline.

**本分支：** 在原生基线之上提供应用内简体中文与多主题设计令牌。

All MIT. Licensed under [MIT](LICENSE).
