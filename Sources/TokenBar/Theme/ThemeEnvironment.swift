import SwiftUI

/// Injects resolved locale, forced color scheme, and theme tokens into the
/// popover / settings roots so preference changes apply immediately.
struct TokenBarChrome: ViewModifier {
    @AppStorage(AppLanguage.storageKey) private var languageRaw = AppLanguage.system.rawValue
    @AppStorage(AppAppearance.storageKey) private var appearanceRaw = AppAppearance.system.rawValue
    @AppStorage(AppThemeID.storageKey) private var themeRaw = AppThemeID.systemGlass.rawValue
    @Environment(\.colorScheme) private var systemScheme

    private var language: AppLanguage {
        AppLanguage(rawValue: languageRaw) ?? .system
    }

    private var appearance: AppAppearance {
        AppAppearance(rawValue: appearanceRaw) ?? .system
    }

    private var themeID: AppThemeID {
        AppThemeID(rawValue: themeRaw) ?? .systemGlass
    }

    private var resolvedScheme: ColorScheme {
        appearance.forcedColorScheme ?? systemScheme
    }

    func body(content: Content) -> some View {
        let tokens = AppThemeCatalog.tokens(id: themeID, scheme: resolvedScheme)
        content
            .environment(\.appTheme, tokens)
            .environment(\.locale, language.resolvedLocale())
            .applyForcedColorScheme(appearance.forcedColorScheme)
            // Rebuild accessory popover content when language/theme changes.
            .id("chrome-\(languageRaw)-\(appearanceRaw)-\(themeRaw)")
    }
}

extension View {
    @ViewBuilder
    fileprivate func applyForcedColorScheme(_ scheme: ColorScheme?) -> some View {
        if let scheme {
            self.environment(\.colorScheme, scheme)
        } else {
            self
        }
    }

    func tokenBarChrome() -> some View {
        modifier(TokenBarChrome())
    }
}
