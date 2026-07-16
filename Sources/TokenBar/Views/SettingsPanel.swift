import AppKit
import SwiftUI
import TokenBarCore

/// In-popover settings, port of SettingsPanel.tsx. Every control binds the
/// same UserDefaults keys the cards/tray read live. Autostart, tray animation
/// and the updater arrive with their subsystems in later phases.
struct SettingsPanel: View {
    /// For the quota-source picker (the windows currently known).
    var agentUsage: AgentUsagePayload?

    /// Present clients (used for the client tabs reorder/hide UI).
    var presentClients: [String] = []

    @AppStorage(TrayMode.storageKey) private var trayModeRaw = TrayMode.todayTokens.rawValue
    @AppStorage(TrayAnimator.animateKey) private var animateTray = true
    @AppStorage(TrayAnimator.styleKey) private var animationStyle = "cat"
    @AppStorage(IconColoring.storageKey) private var iconColoringRaw = IconColoring.warningOnly.rawValue
    @AppStorage(TrayAnimator.quotaSourceKey) private var quotaSource = QuotaResolver.auto
    @AppStorage("tokenbar.updates.beta") private var betaUpdates = false
    /// Mirrors SMAppService's actual state (read once per panel appearance).
    @State private var autostartEnabled = AutostartService.isAvailable && AutostartService.isEnabled
    @AppStorage("tokenbar.limits.enabled") private var limitsEnabled = true
    @AppStorage("tokenbar.limits.asUsed") private var limitsAsUsed = false
    @AppStorage("tokenbar.limits.paceMode") private var paceModeRaw = PaceMode.historical.rawValue
    @AppStorage("tokenbar.limits.layout") private var layoutRaw = LimitsLayout.full.rawValue
    @AppStorage("tokenbar.trace.detailed") private var detailedTrace = false
    @AppStorage("tokenbar.refresh.intervalMin") private var refreshIntervalMin = 30
    /// 0 = auto (≈60% of the screen). The popover's drag handle writes the
    /// same key, so the two stay in sync.
    @AppStorage(PopoverChrome.heightKey) private var popoverHeight = 0.0

    // New for tabs improvement
    @AppStorage(ClientRegistry.tabOrderKey) private var tabsOrderRaw = ""
    @AppStorage(ClientRegistry.tabHiddenKey) private var tabsHiddenRaw = ""
    /// Per-client Agent-limits visibility, independent of tab visibility.
    @AppStorage(ClientRegistry.limitsHiddenKey) private var limitsHiddenRaw = ""

    @AppStorage(AppLanguage.storageKey) private var languageRaw = AppLanguage.system.rawValue
    @AppStorage(AppAppearance.storageKey) private var appearanceRaw = AppAppearance.system.rawValue
    @AppStorage(AppThemeID.storageKey) private var themeRaw = AppThemeID.systemGlass.rawValue

    // Drag state for client tabs reorder (scoped to this panel)
    @State private var tabsDragId: String?
    @State private var tabsOverId: String?
    @State private var tabsCardFrames: [String: CGRect] = [:]

    private static let tabsDragSpace = "client-tabs-order"

    private struct TabsCardFramesKey: PreferenceKey {
        static let defaultValue: [String: CGRect] = [:]
        static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) {
            value.merge(nextValue(), uniquingKeysWith: { $1 })
        }
    }

    static let refreshIntervalOptions = [1, 5, 15, 30, 60]

    /// First-wins dedup of two id lists, preserving order (a's entries first,
    /// then b's not already seen). Used to build the client-tabs universe from
    /// present clients ∪ quota-card clients.
    private static func orderedUnion(_ a: [String], _ b: [String]) -> [String] {
        var seen = Set<String>()
        return (a + b).filter { seen.insert($0).inserted }
    }

    // MARK: - Client tabs drag reorder helpers (adapted from AgentLimitsCard)

    private func dropEdge(for id: String, in orderList: [String]) -> VerticalEdge? {
        guard let dragId = tabsDragId,
              tabsOverId == id,
              dragId != id,
              let fromI = orderList.firstIndex(of: dragId),
              let toI = orderList.firstIndex(of: id)
        else { return nil }
        return fromI < toI ? .bottom : .top
    }

    private func dragGestureForTab(id: String, orderList: [String]) -> some Gesture {
        DragGesture(minimumDistance: 2, coordinateSpace: .named(Self.tabsDragSpace))
            .onChanged { value in
                tabsDragId = id
                let over = tabsCardFrames.first { $0.value.contains(value.location) }?.key
                tabsOverId = (over != nil && over != id) ? over : nil
            }
            .onEnded { _ in
                if let over = tabsOverId, over != id {
                    let next = ClientRegistry.reorder(orderList, from: id, to: over)
                    tabsOrderRaw = next.joined(separator: ",")
                }
                tabsDragId = nil
                tabsOverId = nil
            }
    }

    var body: some View {
        // Computed once and shared by the two sections below (Agent limits +
        // Client tabs), instead of re-deriving `knownClientIds` per section.
        // `orderRaw:` overloads keep both lists reactive to a drag/reorder.
        let knownIds = AgentLimitsCard.knownClientIds(
            agentUsage: agentUsage, present: presentClients)
        // Agent-limits management universe: only clients that can actually
        // render a quota card (placeholder rows or a live snapshot).
        let limitOrdered = ClientRegistry.orderedClients(knownIds, orderRaw: tabsOrderRaw)
        // Client-tabs universe: every client that can be a top tab (present)
        // OR a quota card (knownIds — e.g. quota-only Antigravity), so both
        // orderings are managed from one list. Mirrors displayClients' source.
        let presentSet = Set(presentClients)
        let tabsUniverse = ClientRegistry.orderedClients(
            Self.orderedUnion(presentClients, knownIds), orderRaw: tabsOrderRaw)

        return VStack(alignment: .leading, spacing: 14) {
            section(L10n.tr(L10n.Settings.language)) {
                radioGroup(
                    selection: $languageRaw,
                    options: AppLanguage.allCases.map { ($0.rawValue, $0.settingsLabel) })
            }

            section(L10n.tr(L10n.Settings.appearance)) {
                radioGroup(
                    selection: $appearanceRaw,
                    options: AppAppearance.allCases.map {
                        ($0.rawValue, L10n.tr("settings.appearance.\($0.rawValue)"))
                    })
            }

            section(L10n.tr(L10n.Settings.theme)) {
                themePicker
            }

            section(L10n.tr("settings.section.menubar_title")) {
                radioGroup(
                    selection: $trayModeRaw,
                    options: TrayMode.allCases.map { ($0.rawValue, $0.label) })
            }

            if AutostartService.isAvailable {
                section(L10n.tr("settings.section.startup")) {
                    toggleRow(
                        L10n.tr("settings.launch_at_login"),
                        isOn: Binding(
                            get: { autostartEnabled },
                            set: { next in
                                if AutostartService.setEnabled(next) {
                                    autostartEnabled = next
                                }
                            }))
                }
            }

            section(L10n.tr("settings.section.menubar_icon")) {
                radioGroup(
                    selection: $animationStyle,
                    options: [
                        ("cat", L10n.tr("settings.icon.spinning_cat")),
                        ("parrot", L10n.tr("settings.icon.party_parrot")),
                    ] + QuotaIconStyle.allCases.map { ($0.rawValue, $0.label) })
                if isAnimatedStyle {
                    toggleRow(L10n.tr("settings.animate_tray"), isOn: $animateTray)
                    hint(L10n.tr("settings.hint.animate_tray"))
                } else {
                    radioGroup(
                        selection: $iconColoringRaw,
                        options: IconColoring.allCases.map { ($0.rawValue, $0.label) })
                    hint(L10n.tr("settings.hint.icon_coloring"))
                }
            }

            section(L10n.tr("settings.section.quota_source")) {
                radioGroup(selection: $quotaSource, options: quotaSourceOptions)
                hint(L10n.tr("settings.hint.quota_source"))
            }

            section(L10n.tr("settings.section.agent_limits")) {
                toggleRow(L10n.tr("settings.show_agent_limits"), isOn: $limitsEnabled)
                hint(L10n.tr("settings.hint.show_agent_limits"))

                if limitsEnabled {
                    toggleRow(L10n.tr("settings.show_as_used"), isOn: $limitsAsUsed)
                    hint(L10n.tr("settings.hint.show_as_used"))
                    radioGroup(
                        selection: $layoutRaw,
                        options: LimitsLayout.allCases.map {
                            ($0.rawValue, "\(L10n.tr("settings.layout")): \($0.rawValue.capitalized)")
                        })
                    hint(L10n.tr("settings.hint.layout"))
                    if LimitsLayout(rawValue: layoutRaw) != .classic {
                        radioGroup(
                            selection: $paceModeRaw,
                            options: PaceMode.allCases.map {
                                ($0.rawValue, "\(L10n.tr("settings.pace")): \($0.rawValue.capitalized)")
                            })
                        hint(L10n.tr("settings.hint.pace"))
                    }

                    if !limitOrdered.isEmpty {
                        let limitsHiddenSet = ClientRegistry.parseIdSet(limitsHiddenRaw)
                        // A tab hidden below always hides its quota card too — the
                        // toggle here reflects that (off + disabled) rather than
                        // offering a state the card can never actually reach.
                        let tabHiddenSet = ClientRegistry.parseIdSet(tabsHiddenRaw)
                        Divider()
                        VStack(spacing: 1) {
                            ForEach(limitOrdered, id: \.self) { id in
                                let tabHidden = tabHiddenSet.contains(id)
                                HStack {
                                    HStack(spacing: 6) {
                                        AgentIconView(clientId: id, size: 14)
                                        Text(ClientRegistry.shortName(id))
                                            .font(.caption)
                                    }
                                    Spacer()
                                    Toggle("", isOn: Binding(
                                        get: { !tabHidden && !limitsHiddenSet.contains(id) },
                                        set: { show in
                                            var hidden = limitsHiddenSet
                                            if show {
                                                hidden.remove(id)
                                            } else {
                                                hidden.insert(id)
                                            }
                                            limitsHiddenRaw = hidden.sorted().joined(separator: ",")
                                        }
                                    ))
                                    .disabled(tabHidden)
                                    .toggleStyle(.switch)
                                    .controlSize(.mini)
                                    .labelsHidden()
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 7)
                                .opacity(tabHidden ? 0.5 : 1)
                            }
                        }
                        .glassCard(cornerRadius: 8)
                        hint(L10n.tr("settings.hint.limits_per_client"))
                    }
                }
            }

            section(L10n.tr("settings.section.client_tabs")) {
                let hiddenSet = ClientRegistry.parseIdSet(tabsHiddenRaw)

                if tabsUniverse.isEmpty {
                    Text(L10n.tr("settings.no_clients_yet"))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(L10n.tr("settings.client_tabs_drag_hint"))
                            .font(.caption2)
                            .foregroundStyle(.secondary)

                        VStack(spacing: 1) {
                            ForEach(tabsUniverse, id: \.self) { id in
                                let isVisible = !hiddenSet.contains(id)
                                // Only present clients can be top tabs, so only
                                // they get the show/hide switch. Quota-only ids
                                // (e.g. Antigravity — OAuth quota, no local
                                // sessions) appear solely to order their quota
                                // card, so they show a caption instead.
                                let canTab = presentSet.contains(id)
                                HStack(spacing: 8) {
                                    // Drag handle - always shown for every provider
                                    Text("⠿")
                                        .font(.caption)
                                        .foregroundStyle(tabsDragId == id ? .primary : .tertiary)
                                        .help("Drag to reorder")
                                        .gesture(dragGestureForTab(id: id, orderList: tabsUniverse))

                                    AgentIconView(clientId: id, size: 14)
                                    Text(ClientRegistry.shortName(id))
                                        .font(.caption)

                                    if !canTab {
                                        Text(L10n.tr("settings.quota_card_only"))
                                            .font(.caption2)
                                            .foregroundStyle(.tertiary)
                                    }

                                    Spacer()

                                    if canTab {
                                        Toggle("", isOn: Binding(
                                            get: { isVisible },
                                            set: { show in
                                                var hidden = hiddenSet
                                                if show {
                                                    hidden.remove(id)
                                                } else {
                                                    hidden.insert(id)
                                                }
                                                tabsHiddenRaw = hidden.sorted().joined(separator: ",")
                                            }
                                        ))
                                        .toggleStyle(.switch)
                                        .controlSize(.mini)
                                        .labelsHidden()
                                    }
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 7)
                                .opacity(tabsDragId == id ? 0.5 : 1)
                                .overlay(alignment: dropEdge(for: id, in: tabsUniverse) == .top ? .top : .bottom) {
                                    if let edge = dropEdge(for: id, in: tabsUniverse) {
                                        Rectangle()
                                            .fill(Color.accentColor)
                                            .frame(height: 2)
                                            .offset(y: edge == .top ? -3 : 3)
                                    }
                                }
                                .background(
                                    GeometryReader { geo in
                                        Color.clear.preference(
                                            key: TabsCardFramesKey.self,
                                            value: [id: geo.frame(in: .named(Self.tabsDragSpace))])
                                    })
                            }
                        }
                        .coordinateSpace(name: Self.tabsDragSpace)
                        .onPreferenceChange(TabsCardFramesKey.self) { tabsCardFrames = $0 }
                        .glassCard(cornerRadius: 8)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                hint(L10n.tr("settings.hint.client_tabs"))
            }

            section(L10n.tr("settings.section.live_trace")) {
                toggleRow(L10n.tr("settings.split_trace"), isOn: $detailedTrace)
                hint(L10n.tr("settings.hint.split_trace"))
            }

            section(L10n.tr("settings.section.popover_size")) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(L10n.tr("settings.height"))
                            .font(.caption)
                        Spacer()
                        Text("\(Int(popoverHeightBinding.wrappedValue.rounded())) pt")
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(.secondary)
                        if popoverHeight > 0 {
                            Button(L10n.tr("settings.auto")) { popoverHeight = 0 }
                                .controlSize(.mini)
                                .buttonStyle(.plain)
                                .font(.caption2)
                                .foregroundStyle(.tint)
                                .help(L10n.tr("settings.help.auto_height"))
                        }
                    }
                    Slider(
                        value: popoverHeightBinding,
                        in: Double(PopoverChrome.minHeight)...popoverHeightMax,
                        step: 10)
                        .controlSize(.small)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .glassCard(cornerRadius: 8)
                hint(L10n.tr("settings.hint.popover_size"))
            }

            section(L10n.tr("settings.section.data_refresh")) {
                radioGroup(
                    selection: Binding(
                        get: { String(refreshIntervalMin) },
                        set: { refreshIntervalMin = Int($0) ?? 30 }),
                    options: Self.refreshIntervalOptions.map {
                        (
                            String($0),
                            $0 == 60
                                ? L10n.tr("settings.every_hour")
                                : String(format: L10n.tr("settings.every_n_min"), $0)
                        )
                    })
                hint(L10n.tr("settings.hint.data_refresh"))
            }

            section(L10n.tr("settings.section.about")) {
                row(L10n.tr("settings.version")) {
                    Text(AppInfo.version)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                if UpdaterService.isAvailable {
                    row(L10n.tr("settings.check_for_updates")) {
                        Button(L10n.tr("settings.check_now")) { UpdaterService.shared.checkForUpdates() }
                            .controlSize(.small)
                    }
                    row(L10n.tr("settings.receive_beta")) {
                        Toggle("", isOn: $betaUpdates)
                            .toggleStyle(.switch)
                            .controlSize(.mini)
                            .labelsHidden()
                    }
                }
                hint(L10n.tr("settings.hint.about"))
            }
        }
    }

    // MARK: - Theme picker

    private var themePicker: some View {
        let scheme: ColorScheme = {
            switch AppAppearance(rawValue: appearanceRaw) ?? .system {
            case .light: return .light
            case .dark: return .dark
            case .system:
                return NSApp.effectiveAppearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
                    ? .dark : .light
            }
        }()

        return LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
            ForEach(AppThemeID.allCases) { id in
                let tokens = AppThemeCatalog.tokens(id: id, scheme: scheme)
                Button {
                    themeRaw = id.rawValue
                } label: {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 4) {
                            themeSwatch(tokens.windowBackground.color)
                            themeSwatch(tokens.cardFill.color)
                            themeSwatch(tokens.accent.color)
                            themeSwatch(tokens.textPrimary.color)
                        }
                        Text(L10n.Theme.name(id))
                            .font(.caption2)
                            .foregroundStyle(.primary)
                            .lineLimit(1)
                    }
                    .padding(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .strokeBorder(
                                themeRaw == id.rawValue
                                    ? Color.accentColor : Color.primary.opacity(0.12),
                                lineWidth: themeRaw == id.rawValue ? 2 : 1))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func themeSwatch(_ color: Color) -> some View {
        RoundedRectangle(cornerRadius: 3)
            .fill(color)
            .frame(width: 18, height: 14)
            .overlay(
                RoundedRectangle(cornerRadius: 3)
                    .strokeBorder(Color.primary.opacity(0.15), lineWidth: 1))
    }

    private var isAnimatedStyle: Bool {
        animationStyle == "cat" || animationStyle == "parrot"
    }

    /// Shows the resolved auto height while 0 (auto), the chosen value once set.
    private var popoverHeightBinding: Binding<Double> {
        Binding(
            get: {
                popoverHeight > 0
                    ? popoverHeight
                    : Double(PopoverChrome.autoHeight(
                        visibleHeight: NSScreen.main?.visibleFrame.height ?? 900))
            },
            set: { popoverHeight = $0 })
    }

    /// Slider ceiling: the screen the settings window is on (the controller
    /// re-clamps to the popover's actual screen on open anyway).
    private var popoverHeightMax: Double {
        Double(max(700, (NSScreen.main?.visibleFrame.height ?? 1000) - 24))
    }

    /// Auto + every window the latest quota snapshot knows about.
    private var quotaSourceOptions: [(String, String)] {
        var options = [(QuotaResolver.auto, L10n.tr("settings.quota_auto"))]
        for agent in agentUsage?.agents ?? [] where agent.error == nil {
            let name = ClientRegistry.style(agent.clientId).displayName
            for window in agent.windows {
                options.append(
                    (QuotaResolver.selection(clientId: agent.clientId, label: window.label),
                     "\(name) · \(window.label)"))
            }
        }
        return options
    }

    // MARK: - Building blocks

    private func section(_ label: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label.uppercased())
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.tertiary)
            content()
        }
    }

    private func row(_ label: String, @ViewBuilder trailing: () -> some View) -> some View {
        HStack {
            Text(label)
                .font(.caption)
            Spacer()
            trailing()
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .glassCard(cornerRadius: 8)
    }

    private func toggleRow(_ label: String, isOn: Binding<Bool>) -> some View {
        row(label) {
            Toggle("", isOn: isOn)
                .toggleStyle(.switch)
                .controlSize(.mini)
                .labelsHidden()
        }
    }

    private func radioGroup(
        selection: Binding<String>, options: [(value: String, label: String)]
    ) -> some View {
        VStack(spacing: 1) {
            ForEach(options, id: \.value) { option in
                Button {
                    selection.wrappedValue = option.value
                } label: {
                    HStack {
                        Text(option.label)
                            .font(.caption)
                        Spacer()
                        if selection.wrappedValue == option.value {
                            Image(systemName: "checkmark")
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(Color.accentColor)
                        }
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .glassCard(cornerRadius: 8)
    }

    private func hint(_ text: String) -> some View {
        Text(text)
            .font(.caption2)
            .foregroundStyle(.tertiary)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Build/version info. The bare SwiftPM executable has no bundle, so the
/// version is a constant until Phase 9 wraps it in a .app with an Info.plist.
enum AppInfo {
    static var version: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "dev"
    }
}
