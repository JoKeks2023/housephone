import SwiftUI

enum MacSection: String, CaseIterable, Identifiable {
    case recents, keypad, contacts, settings

    var id: Self { self }

    var title: LocalizedStringKey {
        switch self {
        case .recents: "Anrufe"
        case .keypad: "Tastenfeld"
        case .contacts: "Kontakte"
        case .settings: "Einstellungen"
        }
    }

    var symbol: String {
        switch self {
        case .recents: "clock"
        case .keypad: "circle.grid.3x3"
        case .contacts: "person.2"
        case .settings: "gearshape"
        }
    }
}

/// A slim sidebar on the Surface plane and the content directly on the
/// canvas: separated by the background step, not by lines.
struct MainView: View {
    @AppStorage("ui.section") private var section = MacSection.recents.rawValue

    private var current: MacSection { MacSection(rawValue: section) ?? .recents }

    var body: some View {
        HStack(spacing: 0) {
            Sidebar(current: current) { section = $0.rawValue }
                .frame(width: 208)
            Group {
                switch current {
                case .recents: RecentsPane()
                case .keypad: KeypadPane()
                case .contacts: ContactsPane()
                case .settings: SettingsPane()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(MacTheme.bg)
    }
}

private struct Sidebar: View {
    @Environment(MacFritzBox.self) private var fritzBox
    let current: MacSection
    let select: (MacSection) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: MacTheme.Space.s1) {
            Text("Housephone")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(MacTheme.textStrong)
                .padding(.horizontal, MacTheme.Space.s3)
                .padding(.top, 44)
                .padding(.bottom, MacTheme.Space.s4)

            ForEach(MacSection.allCases) { section in
                SidebarItem(
                    section: section,
                    isSelected: section == current,
                    count: section == .recents ? fritzBox.missedCount : 0
                ) { select(section) }
            }
            Spacer()
            ConnectionStatus()
                .padding(.horizontal, MacTheme.Space.s3)
                .padding(.bottom, MacTheme.Space.s2)
        }
        .padding(.horizontal, MacTheme.Space.s3)
        .frame(maxHeight: .infinity)
        .background(MacTheme.surface)
    }
}

private struct SidebarItem: View {
    let section: MacSection
    let isSelected: Bool
    let count: Int
    let action: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: MacTheme.Space.s3) {
                Image(systemName: section.symbol)
                    .font(.system(size: 14))
                    .frame(width: 18)
                Text(section.title)
                    .font(.system(size: 13, weight: .medium))
                Spacer()
                if count > 0 {
                    Text("\(count)")
                        .font(.system(size: 12, weight: .medium)).monospacedDigit()
                        .foregroundStyle(MacTheme.dangerText)
                        .accessibilityLabel(Text("\(count) verpasst"))
                }
            }
            .foregroundStyle(isSelected ? MacTheme.accentText : MacTheme.textSecondary)
            .padding(.horizontal, MacTheme.Space.s3)
            .frame(height: 32)
            .background(
                RoundedRectangle(cornerRadius: MacTheme.Radius.sm, style: .continuous)
                    .fill(isSelected ? MacTheme.accentTint.opacity(0.9) : (hovering ? MacTheme.raised : .clear))
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
        .onHover { hovering = $0 }
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// Is the line ready to call? One dot and a label.
struct ConnectionStatus: View {
    @Environment(MacBridge.self) private var bridge
    @Environment(MacDemo.self) private var demo

    var body: some View {
        StatusDot(color: color, label: text)
    }

    private var isDemo: Bool { demo.isShowing(bridge: bridge) }

    private var text: LocalizedStringKey {
        if isDemo { return "Demo · Anrufe simuliert" }
        switch bridge.status {
        case .online(true): return "Bereit für Anrufe"
        case .online(false): return "FRITZ!Box nicht erreichbar"
        case .connecting: return "Verbinde …"
        case .offline: return "Offline"
        case .rejected: return "Kopplung ungültig"
        case .unpaired: return "Nicht gekoppelt"
        }
    }

    private var color: Color {
        if isDemo { return MacTheme.call }
        switch bridge.status {
        case .online(true): return MacTheme.call
        case .online(false), .connecting: return MacTheme.warning
        case .offline, .rejected, .unpaired: return MacTheme.danger
        }
    }
}

/// Page header: title left, optional trailing control.
struct PaneHeader<Trailing: View>: View {
    let title: LocalizedStringKey
    @ViewBuilder let trailing: Trailing

    var body: some View {
        HStack {
            Text(title).pageTitle()
            Spacer()
            trailing
        }
        .padding(.horizontal, MacTheme.Space.s8)
        .padding(.top, 40)
        .padding(.bottom, MacTheme.Space.s4)
    }
}

extension PaneHeader where Trailing == EmptyView {
    init(_ title: LocalizedStringKey) {
        self.init(title: title) { EmptyView() }
    }
}
