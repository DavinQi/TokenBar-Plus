import Foundation

enum L10n {
    /// Translate a key using the active app language (or an explicit locale override).
    /// Lookup order: explicit `.lproj` tables → system String Catalog APIs →
    /// raw `Localizable.xcstrings` in the resource bundle (SPM often ships the
    /// catalog JSON without compiling it into `.lproj` tables).
    static func tr(_ key: String, locale: Locale? = nil) -> String {
        let bundle = Bundle.tokenBarResources
        let lang = locale ?? AppLanguage.current.resolvedLocale()
        let langId = languageCode(for: locale) ?? AppLanguage.current.localeIdentifier
            ?? languageCode(for: lang)

        if let langId,
           let path = bundle.path(forResource: langId, ofType: "lproj"),
           let locBundle = Bundle(path: path)
        {
            let value = locBundle.localizedString(forKey: key, value: nil, table: "Localizable")
            if value != key { return value }
        }

        let catalogLocalized = String(
            localized: String.LocalizationValue(key),
            bundle: bundle,
            locale: lang)
        if catalogLocalized != key { return catalogLocalized }

        if let langId, let fromCatalog = catalogValue(key: key, language: langId) {
            return fromCatalog
        }
        // Fall back to English source language from the catalog.
        if let en = catalogValue(key: key, language: "en") {
            return en
        }
        return bundle.localizedString(forKey: key, value: key, table: "Localizable")
    }

    /// Prefer BCP-47 language tags that match our catalog (`en`, `zh-Hans`).
    private static func languageCode(for locale: Locale?) -> String? {
        guard let locale else { return nil }
        let id = locale.identifier
        if id == "zh-Hans" || id.hasPrefix("zh-Hans") { return "zh-Hans" }
        if id == "zh_CN" || id.hasPrefix("zh_CN") || id.hasPrefix("zh-CN") { return "zh-Hans" }
        if let code = locale.language.languageCode?.identifier {
            if code == "zh" {
                // Default Simplified for generic Chinese when app offers only zh-Hans.
                return "zh-Hans"
            }
            return code
        }
        if id.hasPrefix("en") { return "en" }
        return id
    }

    // MARK: - xcstrings fallback (SPM resource bundle)

    private static let catalogLock = NSLock()
    // Guarded by catalogLock; nonisolated(unsafe) satisfies Swift 6 static mutability rules.
    nonisolated(unsafe) private static var catalogCache: [String: [String: String]]?

    /// Map of key → (language → value), loaded once from Localizable.xcstrings.
    private static func catalogTable() -> [String: [String: String]] {
        catalogLock.lock()
        defer { catalogLock.unlock() }
        if let catalogCache { return catalogCache }

        let bundle = Bundle.tokenBarResources
        let urls = [
            bundle.url(forResource: "Localizable", withExtension: "xcstrings"),
            bundle.resourceURL?.appendingPathComponent("Localizable.xcstrings"),
        ].compactMap { $0 }

        var table: [String: [String: String]] = [:]
        if let url = urls.first(where: { FileManager.default.fileExists(atPath: $0.path) }),
           let data = try? Data(contentsOf: url),
           let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let strings = root["strings"] as? [String: Any]
        {
            for (key, raw) in strings {
                guard let entry = raw as? [String: Any],
                      let locs = entry["localizations"] as? [String: Any]
                else { continue }
                var byLang: [String: String] = [:]
                for (lang, locRaw) in locs {
                    guard let loc = locRaw as? [String: Any],
                          let unit = loc["stringUnit"] as? [String: Any],
                          let value = unit["value"] as? String
                    else { continue }
                    byLang[lang] = value
                }
                if !byLang.isEmpty { table[key] = byLang }
            }
        }
        catalogCache = table
        return table
    }

    private static func catalogValue(key: String, language: String) -> String? {
        catalogTable()[key]?[language]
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
