import SwiftUI

enum AppAppearance: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    static let storageKey = "tokenbar.appearance"

    var id: String { rawValue }

    static var current: AppAppearance {
        UserDefaults.standard.string(forKey: storageKey)
            .flatMap(AppAppearance.init(rawValue:)) ?? .system
    }

    var forcedColorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}
