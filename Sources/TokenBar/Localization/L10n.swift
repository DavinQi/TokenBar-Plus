import Foundation

enum L10n {
    static func tr(_ key: String, locale: Locale? = nil) -> String {
        let bundle = Bundle.tokenBarResources
        let lang = locale ?? AppLanguage.current.resolvedLocale()
        // Prefer explicit locale table lookup so in-app override works without process restart.
        if let id = AppLanguage.current.localeIdentifier
            ?? (locale?.identifier),
           let path = bundle.path(forResource: id, ofType: "lproj"),
           let locBundle = Bundle(path: path)
        {
            let value = locBundle.localizedString(forKey: key, value: nil, table: "Localizable")
            if value != key { return value }
        }
        // String Catalog / default table
        if #available(macOS 14, *) {
            let localized = String(
                localized: String.LocalizationValue(key),
                bundle: bundle,
                locale: lang)
            if localized != key { return localized }
        }
        return bundle.localizedString(forKey: key, value: key, table: "Localizable")
    }

    // Keys used in Settings + chrome (expand in later tasks)
    enum Settings {
        static let language = "settings.language"
        static let appearance = "settings.appearance"
        static let theme = "settings.theme"
        static let appearanceSystem = "settings.appearance.system"
        static let appearanceLight = "settings.appearance.light"
        static let appearanceDark = "settings.appearance.dark"
        static let livePreview = "settings.live_preview"
        static let menuBar = "settings.section.menu_bar"
    }

    enum Theme {
        static func name(_ id: AppThemeID) -> String {
            tr("theme.\(id.rawValue)")
        }
    }

    enum App {
        static let settingsWindowTitle = "app.settings_window_title"
    }
}
