import Foundation

enum AppLanguage: String, CaseIterable, Identifiable {
    case system
    case en
    case zhHans = "zh-Hans"

    static let storageKey = "tokenbar.language"

    var id: String { rawValue }

    static var current: AppLanguage {
        UserDefaults.standard.string(forKey: storageKey)
            .flatMap(AppLanguage.init(rawValue:)) ?? .system
    }

    /// nil means follow the process / system locale.
    var localeIdentifier: String? {
        switch self {
        case .system: return nil
        case .en: return "en"
        case .zhHans: return "zh-Hans"
        }
    }

    func resolvedLocale(system: Locale = .current) -> Locale {
        if let localeIdentifier { return Locale(identifier: localeIdentifier) }
        return system
    }

    /// Settings radio label (always bilingual-stable; not itself localized via catalog).
    var settingsLabel: String {
        switch self {
        case .system: return "System"
        case .en: return "English"
        case .zhHans: return "简体中文"
        }
    }
}
