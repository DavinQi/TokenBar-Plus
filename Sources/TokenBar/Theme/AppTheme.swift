import SwiftUI

// MARK: - Theme identity

enum AppThemeID: String, CaseIterable, Identifiable {
    case systemGlass
    case midnight
    case slate
    case forest
    case sunset
    case highContrast

    static let storageKey = "tokenbar.theme"

    var id: String { rawValue }

    static var current: AppThemeID {
        UserDefaults.standard.string(forKey: storageKey)
            .flatMap(AppThemeID.init(rawValue:)) ?? .systemGlass
    }
}

// MARK: - RGBA token (testable without AppKit layout)

struct ThemeRGBA: Equatable {
    var r: Double
    var g: Double
    var b: Double
    var a: Double

    var color: Color {
        Color(red: r, green: g, blue: b, opacity: a)
    }
}

struct AppThemeTokens: Equatable {
    // Surfaces
    var windowBackground: ThemeRGBA
    var cardFill: ThemeRGBA
    var cardFillOpacity: Double
    var elevatedFill: ThemeRGBA
    var border: ThemeRGBA
    var borderOpacity: Double

    // Text
    var textPrimary: ThemeRGBA
    var textSecondary: ThemeRGBA
    var textTertiary: ThemeRGBA

    // Accent & status
    var accent: ThemeRGBA
    var warning: ThemeRGBA
    var danger: ThemeRGBA
    var success: ThemeRGBA

    // Material
    var prefersGlass: Bool
    /// true for systemGlass (existing `.hudWindow` / popover path); false → solid window fill
    var usesHudMaterial: Bool
    var glassScrim: ThemeRGBA
}

extension AppThemeTokens {
    /// Convenience Color accessors used by views.
    var windowBackgroundColor: Color { windowBackground.color }
    var cardFillColor: Color { cardFill.color.opacity(cardFillOpacity) }
    var textPrimaryColor: Color { textPrimary.color }
    var textSecondaryColor: Color { textSecondary.color }
    var textTertiaryColor: Color { textTertiary.color }
    var accentColor: Color { accent.color }
    var glassScrimColor: Color { glassScrim.color }
    var borderColor: Color { border.color.opacity(borderOpacity) }
}

// MARK: - Catalog

enum AppThemeCatalog {
    static let defaultTokens = tokens(id: .systemGlass, scheme: .dark)

    static func tokens(id: AppThemeID, scheme: ColorScheme) -> AppThemeTokens {
        let dark = scheme == .dark
        switch id {
        case .systemGlass:
            return systemGlass(dark: dark)
        case .midnight:
            return midnight(dark: dark)
        case .slate:
            return slate(dark: dark)
        case .forest:
            return forest(dark: dark)
        case .sunset:
            return sunset(dark: dark)
        case .highContrast:
            return highContrast(dark: dark)
        }
    }

    // MARK: Helpers

    private static func rgba(_ hex: String, a: Double = 1.0) -> ThemeRGBA {
        let s = hex.hasPrefix("#") ? String(hex.dropFirst()) : hex
        var value: UInt64 = 0
        Scanner(string: s).scanHexInt64(&value)
        return ThemeRGBA(
            r: Double((value >> 16) & 0xff) / 255,
            g: Double((value >> 8) & 0xff) / 255,
            b: Double(value & 0xff) / 255,
            a: a)
    }

    private static func statusColors(dark: Bool) -> (warning: ThemeRGBA, danger: ThemeRGBA, success: ThemeRGBA) {
        if dark {
            return (rgba("#fbbf24"), rgba("#f87171"), rgba("#4ade80"))
        }
        return (rgba("#d97706"), rgba("#dc2626"), rgba("#16a34a"))
    }

    private static func make(
        window: ThemeRGBA,
        card: ThemeRGBA,
        cardOpacity: Double,
        elevated: ThemeRGBA,
        border: ThemeRGBA,
        borderOpacity: Double,
        textPrimary: ThemeRGBA,
        textSecondary: ThemeRGBA,
        textTertiary: ThemeRGBA,
        accent: ThemeRGBA,
        prefersGlass: Bool,
        usesHudMaterial: Bool,
        glassScrim: ThemeRGBA,
        dark: Bool
    ) -> AppThemeTokens {
        let status = statusColors(dark: dark)
        return AppThemeTokens(
            windowBackground: window,
            cardFill: card,
            cardFillOpacity: cardOpacity,
            elevatedFill: elevated,
            border: border,
            borderOpacity: borderOpacity,
            textPrimary: textPrimary,
            textSecondary: textSecondary,
            textTertiary: textTertiary,
            accent: accent,
            warning: status.warning,
            danger: status.danger,
            success: status.success,
            prefersGlass: prefersGlass,
            usesHudMaterial: usesHudMaterial,
            glassScrim: glassScrim)
    }

    // MARK: Themes

    /// Near current glass behavior: clear window, material shows through.
    private static func systemGlass(dark: Bool) -> AppThemeTokens {
        if dark {
            return make(
                window: rgba("#000000", a: 0.0),
                card: rgba("#000000"),
                cardOpacity: 0.32,
                elevated: rgba("#000000", a: 0.40),
                border: rgba("#ffffff"),
                borderOpacity: 0.12,
                textPrimary: rgba("#ffffff"),
                textSecondary: rgba("#c7c7cc"),
                textTertiary: rgba("#8e8e93"),
                accent: rgba("#3b82f6"),
                prefersGlass: true,
                usesHudMaterial: true,
                glassScrim: rgba("#000000", a: 0.32),
                dark: true)
        }
        return make(
            window: rgba("#ffffff", a: 0.0),
            card: rgba("#ffffff"),
            cardOpacity: 0.10,
            elevated: rgba("#ffffff", a: 0.18),
            border: rgba("#000000"),
            borderOpacity: 0.10,
            textPrimary: rgba("#1c1c1e"),
            textSecondary: rgba("#3a3a3c"),
            textTertiary: rgba("#8e8e93"),
            accent: rgba("#3b82f6"),
            prefersGlass: true,
            usesHudMaterial: true,
            glassScrim: rgba("#ffffff", a: 0.10),
            dark: false)
    }

    private static func midnight(dark: Bool) -> AppThemeTokens {
        if dark {
            return make(
                window: rgba("#0b1220"),
                card: rgba("#141c2e"),
                cardOpacity: 1.0,
                elevated: rgba("#1a2438"),
                border: rgba("#94a3b8"),
                borderOpacity: 0.18,
                textPrimary: rgba("#e8eefc"),
                textSecondary: rgba("#94a3b8"),
                textTertiary: rgba("#64748b"),
                accent: rgba("#60a5fa"),
                prefersGlass: false,
                usesHudMaterial: false,
                glassScrim: rgba("#0b1220", a: 0.0),
                dark: true)
        }
        return make(
            window: rgba("#eef3fb"),
            card: rgba("#ffffff"),
            cardOpacity: 1.0,
            elevated: rgba("#f8fafc"),
            border: rgba("#94a3b8"),
            borderOpacity: 0.22,
            textPrimary: rgba("#0f172a"),
            textSecondary: rgba("#64748b"),
            textTertiary: rgba("#94a3b8"),
            accent: rgba("#2563eb"),
            prefersGlass: false,
            usesHudMaterial: false,
            glassScrim: rgba("#eef3fb", a: 0.0),
            dark: false)
    }

    private static func slate(dark: Bool) -> AppThemeTokens {
        if dark {
            return make(
                window: rgba("#111827"),
                card: rgba("#1f2937"),
                cardOpacity: 1.0,
                elevated: rgba("#273549"),
                border: rgba("#9ca3af"),
                borderOpacity: 0.18,
                textPrimary: rgba("#f3f4f6"),
                textSecondary: rgba("#9ca3af"),
                textTertiary: rgba("#6b7280"),
                accent: rgba("#38bdf8"),
                prefersGlass: false,
                usesHudMaterial: false,
                glassScrim: rgba("#111827", a: 0.0),
                dark: true)
        }
        return make(
            window: rgba("#f3f4f6"),
            card: rgba("#ffffff"),
            cardOpacity: 1.0,
            elevated: rgba("#f9fafb"),
            border: rgba("#9ca3af"),
            borderOpacity: 0.22,
            textPrimary: rgba("#111827"),
            textSecondary: rgba("#6b7280"),
            textTertiary: rgba("#9ca3af"),
            accent: rgba("#0284c7"),
            prefersGlass: false,
            usesHudMaterial: false,
            glassScrim: rgba("#f3f4f6", a: 0.0),
            dark: false)
    }

    private static func forest(dark: Bool) -> AppThemeTokens {
        if dark {
            return make(
                window: rgba("#0c1410"),
                card: rgba("#15231c"),
                cardOpacity: 1.0,
                elevated: rgba("#1c2e24"),
                border: rgba("#86efac"),
                borderOpacity: 0.16,
                textPrimary: rgba("#ecfdf5"),
                textSecondary: rgba("#a7c4b5"),
                textTertiary: rgba("#6b8f7c"),
                accent: rgba("#4ade80"),
                prefersGlass: false,
                usesHudMaterial: false,
                glassScrim: rgba("#0c1410", a: 0.0),
                dark: true)
        }
        return make(
            window: rgba("#f0f5f1"),
            card: rgba("#ffffff"),
            cardOpacity: 1.0,
            elevated: rgba("#f7faf8"),
            border: rgba("#86efac"),
            borderOpacity: 0.28,
            textPrimary: rgba("#0f1f17"),
            textSecondary: rgba("#4b6656"),
            textTertiary: rgba("#7a9486"),
            accent: rgba("#15803d"),
            prefersGlass: false,
            usesHudMaterial: false,
            glassScrim: rgba("#f0f5f1", a: 0.0),
            dark: false)
    }

    private static func sunset(dark: Bool) -> AppThemeTokens {
        if dark {
            return make(
                window: rgba("#1a1210"),
                card: rgba("#2a1c18"),
                cardOpacity: 1.0,
                elevated: rgba("#35241f"),
                border: rgba("#fbbf24"),
                borderOpacity: 0.16,
                textPrimary: rgba("#fef3e8"),
                textSecondary: rgba("#c4a99a"),
                textTertiary: rgba("#8f7568"),
                accent: rgba("#f59e0b"),
                prefersGlass: false,
                usesHudMaterial: false,
                glassScrim: rgba("#1a1210", a: 0.0),
                dark: true)
        }
        return make(
            window: rgba("#faf6f1"),
            card: rgba("#ffffff"),
            cardOpacity: 1.0,
            elevated: rgba("#fcfaf7"),
            border: rgba("#f59e0b"),
            borderOpacity: 0.24,
            textPrimary: rgba("#1c1410"),
            textSecondary: rgba("#6b5348"),
            textTertiary: rgba("#9a8174"),
            accent: rgba("#d97706"),
            prefersGlass: false,
            usesHudMaterial: false,
            glassScrim: rgba("#faf6f1", a: 0.0),
            dark: false)
    }

    private static func highContrast(dark: Bool) -> AppThemeTokens {
        if dark {
            return make(
                window: rgba("#000000"),
                card: rgba("#111111"),
                cardOpacity: 1.0,
                elevated: rgba("#1a1a1a"),
                border: rgba("#ffffff"),
                borderOpacity: 0.45,
                textPrimary: rgba("#ffffff"),
                textSecondary: rgba("#d4d4d4"),
                textTertiary: rgba("#a3a3a3"),
                accent: rgba("#ffffff"),
                prefersGlass: false,
                usesHudMaterial: false,
                glassScrim: rgba("#000000", a: 0.0),
                dark: true)
        }
        return make(
            window: rgba("#ffffff"),
            card: rgba("#ffffff"),
            cardOpacity: 1.0,
            elevated: rgba("#f5f5f5"),
            border: rgba("#000000"),
            borderOpacity: 0.55,
            textPrimary: rgba("#000000"),
            textSecondary: rgba("#333333"),
            textTertiary: rgba("#555555"),
            accent: rgba("#000000"),
            prefersGlass: false,
            usesHudMaterial: false,
            glassScrim: rgba("#ffffff", a: 0.0),
            dark: false)
    }
}

// MARK: - Environment

private struct AppThemeKey: EnvironmentKey {
    static let defaultValue = AppThemeCatalog.tokens(id: .systemGlass, scheme: .dark)
}

extension EnvironmentValues {
    var appTheme: AppThemeTokens {
        get { self[AppThemeKey.self] }
        set { self[AppThemeKey.self] = newValue }
    }
}
