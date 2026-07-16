# TokenBar in-app i18n (zh-Hans) + multi-theme design

**Status:** approved for planning  
**Date:** 2026-07-16  
**Scope:** Swift app (`Sources/TokenBar`), settings + popover presentation  
**Out of scope:** landing site i18n expansion, Rust/FFI error strings, custom color pickers, Traditional Chinese

---

## 1. Goals and non-goals

### Goals

- In-app language: **System / English / Simplified Chinese (zh-Hans)**
- Full **design-token** theming: window background, card surface, text hierarchy, accent, border, glass/material tint
- **Six mainstream theme styles**, each with **Light + Dark** token sets
- Appearance independent of theme: **System / Light / Dark**
- Settings apply immediately; Live preview tracks changes

### Non-goals (this work)

- Expand landing site locales (already has en / zh-tw)
- Arbitrary color pickers or user-imported themes
- Traditional Chinese (zh-Hant)
- Full translation of Rust/FFI error strings
- Redesign provider/model chart palettes (keep existing business hex colors)

### Defaults (preserve current feel)

| Preference | Default |
|---|---|
| Language | `system` |
| Appearance | `system` |
| Theme | `systemGlass` |

With all defaults, behavior should stay close to the current Liquid Glass / system semantic UI.

---

## 2. Architecture

```text
Settings (UserDefaults / @AppStorage)
  tokenbar.language    = system | en | zh-Hans
  tokenbar.appearance  = system | light | dark
  tokenbar.theme       = systemGlass | midnight | slate | forest | sunset | highContrast
           │
           ▼
AppPreferences (resolved values for Environment)
  resolved Locale?
  forced ColorScheme?   // nil when appearance == system
  AppThemeTokens        // theme × resolved scheme
           │
     ┌─────┴──────┐
     ▼            ▼
PopoverView   SettingsWindowView
  .environment(\.locale, ...)          // when not system
  .environment(\.colorScheme, ...)     // when not system
  .environment(\.appTheme, tokens)
```

### Layers

| Layer | Responsibility |
|---|---|
| `AppLanguage`, `AppAppearance`, `AppThemeID` | Enums, storage keys, display names |
| `AppThemeTokens` | Semantic colors + material parameters for one (theme, scheme) pair |
| `AppThemeCatalog` | Six themes × light/dark token tables |
| String Catalog + thin `L10n` helpers | UI copy keys (en + zh-Hans) |
| Views | Read environment; avoid new hard-coded English / ad-hoc colors on themed surfaces |

Storage continues the existing `@AppStorage` / `UserDefaults` pattern used by tray mode, limits, and client visibility.

---

## 3. Internationalization

### 3.1 Mechanism

- **String Catalog** at `Sources/TokenBar/Resources/Localizable.xcstrings`
- Package: set `defaultLocalization: "en"` and include the catalog in the executable target resources
- Access: `String(localized: String.LocalizationValue(...))` or a thin `L10n` namespace of key constants
- In-app override: inject on popover and settings roots
  - `system` → do not force locale (follow macOS)
  - `en` / `zh-Hans` → `.environment(\.locale, Locale(identifier: ...))`
- If a forced locale fails to refresh accessory-app UI, re-key the root view with the language raw value so SwiftUI rebuilds the tree

### 3.2 Coverage (first ship)

| Area | Treatment |
|---|---|
| Settings sections, toggles, hints, buttons | Full keys |
| Dashboard tabs / view switch (Overview, Stats, …) | Full keys |
| Card titles, empty states, Loading, primary actions | Full keys |
| Tray mode / icon style / appearance labels | Full keys |
| Window title (`TokenBar Settings`) | Localized |
| Date / number display formatting | Prefer resolved locale where display-only; keep `en_US_POSIX` (or equivalent) for machine-stable parse/format paths |
| Client brand names (Claude, Codex, …) | Do **not** translate |
| Provider/API window labels | Prefer source text |
| SelfTest / Smoke / debug | Keep English |

Missing keys fall back to English source strings.

### 3.3 Language UX

New Settings section **Language** (near the top):

- Follow System
- English
- 简体中文

Apply immediately to Settings + popover; no restart required.

---

## 4. Theme and appearance

### 4.1 User preferences

| Key | Values | UI |
|---|---|---|
| `tokenbar.theme` | six theme ids | Grid or list with localized name + swatches |
| `tokenbar.appearance` | `system` / `light` / `dark` | Radio group |

### 4.2 Token model

```swift
struct AppThemeTokens: Equatable {
    // Surfaces
    var windowBackground: Color
    var cardFill: Color
    var cardFillOpacity: Double
    var elevatedFill: Color
    var border: Color
    var borderOpacity: Double

    // Text
    var textPrimary: Color
    var textSecondary: Color
    var textTertiary: Color

    // Accent & status
    var accent: Color
    var warning: Color
    var danger: Color
    var success: Color

    // Material
    var prefersGlass: Bool
    var visualEffectMaterial: NSVisualEffectView.Material
    var glassScrim: Color
}
```

Resolution:

```text
scheme = appearance.forcedScheme ?? environment.colorScheme
tokens = AppThemeCatalog.tokens(id: themeID, scheme: scheme)
```

### 4.3 Theme catalog (v1)

| ID | EN name | ZH name | Positioning | Accent direction |
|---|---|---|---|---|
| `systemGlass` | System Glass | 系统玻璃 | Default; closest to current glass | System / neutral tint |
| `midnight` | Midnight | 午夜 | Deep blue-black developer look | Cool blue |
| `slate` | Slate | 石板 | Professional cool gray-blue | Steel blue |
| `forest` | Forest | 森林 | Low-saturation natural green | Moss green |
| `sunset` | Sunset | 日落 | Warm gray + amber | Amber / orange |
| `highContrast` | High Contrast | 高对比 | Readability first | High-contrast accent; stronger solid fills, weaker blur |

Each row has independent **light** and **dark** token sets.

### 4.4 Wiring into existing UI

| Current surface | Themed behavior |
|---|---|
| `PopoverBackdrop` / `GlassBackground` | Read `appTheme`; glass themes keep material/glass; others may tint or use solid fills |
| `GlassCardBackground` | Scrim from `cardFill` / `glassScrim`; when `prefersGlass == false`, use solid rounded cards |
| `.primary` / `.secondary` / `.tertiary` | Primary themed paths use `textPrimary` / `textSecondary` / `textTertiary` |
| `Color.accentColor` on key controls | Prefer `theme.accent` |
| Chart model colors (hex) | Unchanged |

**Progressive adoption:** ship end-to-end for **window background + cards + settings chrome + main text hierarchy** first. Residual system semantic colors remain acceptable if readable under the forced scheme; continue migrating view-by-view if needed.

### 4.5 Settings UI placement

Place near the top of Settings (before or just after existing menubar sections; prefer **first**):

1. **Language** — System / English / 简体中文  
2. **Appearance** — System / Light / Dark  
3. **Theme** — six swatches (bg / card / accent / text) + localized names  

Right-hand Live preview must reflect theme and appearance changes for backdrop and cards. Existing dark/light menu-bar mocks remain.

---

## 5. Implementation file plan

| Path | Change |
|---|---|
| `Package.swift` | `defaultLocalization`; process/copy `Localizable.xcstrings` |
| `Sources/TokenBar/Localization/` | Language enum + `L10n` key helpers |
| `Sources/TokenBar/Resources/Localizable.xcstrings` | en + zh-Hans entries |
| `Sources/TokenBar/Theme/AppTheme.swift` | Theme IDs, tokens, catalog |
| `Sources/TokenBar/Theme/AppPreferences.swift` | Resolve language / appearance / tokens |
| `Sources/TokenBar/GlassBackground.swift` | Theme-aware backdrop |
| `Sources/TokenBar/Views/Cards.swift` | Theme-aware card chrome |
| `Sources/TokenBar/Views/SettingsPanel.swift` | New sections + localized copy |
| `Sources/TokenBar/Views/SettingsWindowView.swift` | Inject environment; localized preview labels |
| `Sources/TokenBar/PopoverView.swift` | Inject environment |
| `Sources/TokenBar/SettingsWindowController.swift` | Localized window title; environment root |
| Primary dashboard views | Replace user-visible English with keys (batch) |
| Light tests / SelfTest hooks | Token + preference resolution; default = current-like |

No Rust, C ABI, or `TokenBarCore` aggregate math changes.

---

## 6. Risks and constraints

| Risk | Mitigation |
|---|---|
| Forced locale may not refresh menu-bar accessory UI | Root `id` tied to language raw; rebuild hosting root if needed |
| Liquid Glass only on newer macOS | Keep existing availability splits; non-glass fallbacks use material or solid tokens |
| Incomplete string coverage | English fallback; prioritize Settings + main navigation + empty states |
| Maintenance posture avoids large unsolicited UI rewrites | Defaults preserve current look; feature is opt-in preferences, not a forced redesign |
| Cross-language data correctness | Do not alter FFI payloads, pricing, or client IDs |

Authorization: this design authorizes implementation planning and local implementation only. Push, merge, tag, or release still requires a separate explicit user instruction.

---

## 7. Acceptance criteria

1. Switching language to **简体中文** immediately localizes Settings and main popover labels / empty states.  
2. **English** and **System** language modes behave correctly relative to macOS locale.  
3. All **six themes** show a perceptible difference for light and dark; default `systemGlass` remains close to current appearance.  
4. Appearance System / Light / Dark works independently of theme choice.  
5. Tray title modes, quota selection, client hide/order, and refresh behavior remain unchanged.  
6. Project build and relevant smoke/self-test paths pass.

---

## 8. Decisions locked

| Decision | Choice |
|---|---|
| Chinese variant | Simplified only (`zh-Hans`) |
| Language control | In-app override + system option |
| Theme model | Design tokens, not only background color |
| Theme count | Six named presets |
| Light/Dark | Per-theme pairs + separate appearance preference |
| Implementation style | String Catalog + Environment tokens (Scheme 1) |
| Landing / vendor / FFI | Out of scope |

---

## 9. Next step

After this spec is reviewed in-repo, create an implementation plan under `docs/superpowers/plans/` and implement against that plan (frontend/settings first, then string sweep, then verification).
