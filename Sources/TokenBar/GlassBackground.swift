import AppKit
import SwiftUI

/// Reusable backdrop for popover/panel content. Uses Liquid Glass on
/// macOS 26+ SDKs (when the active theme prefers glass) and falls back to an
/// `NSVisualEffectView` or solid theme fill otherwise.
struct GlassBackground: View {
    var cornerRadius: CGFloat = 0
    @Environment(\.appTheme) private var theme

    var body: some View {
        if theme.prefersGlass {
            glassOrMaterial
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        } else {
            theme.windowBackgroundColor
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        }
    }

    @ViewBuilder
    private var glassOrMaterial: some View {
        #if TOKENBAR_LIQUID_GLASS
        if #available(macOS 26.0, *) {
            GlassEffectContainer {
                Rectangle()
                    .fill(.clear)
                    .glassEffect(.regular, in: .rect(cornerRadius: cornerRadius))
            }
        } else {
            VisualEffectBackground(material: .popover)
        }
        #else
        VisualEffectBackground(material: .popover)
        #endif
    }
}

/// Popover root backdrop: HUD-grade translucency for glass themes, solid
/// window fill for solid themes.
struct PopoverBackdrop: View {
    @Environment(\.appTheme) private var theme

    var body: some View {
        if theme.prefersGlass || theme.usesHudMaterial {
            VisualEffectBackground(material: .hudWindow)
        } else {
            theme.windowBackgroundColor
        }
    }
}

/// AppKit visual-effect bridge.
struct VisualEffectBackground: NSViewRepresentable {
    let material: NSVisualEffectView.Material

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = .behindWindow
        view.state = .active
        return view
    }

    func updateNSView(_ view: NSVisualEffectView, context: Context) {
        view.material = material
    }
}
