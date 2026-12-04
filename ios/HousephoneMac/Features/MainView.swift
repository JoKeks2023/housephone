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
        case .keypad: "circle.grid.3x3.fill"
        case .contacts: "person.crop.circle"
        case .settings: "gearshape"
        }
    }
}

/// Sidebar with the four areas, like the iPhone app's tabs.
struct MainView: View {
    @Environment(MacBridge.self) private var bridge
    @Environment(MacDemo.self) private var demo
    @Environment(MacFritzBox.self) private var fritzBox
    @AppStorage("ui.section") private var section = MacSection.recents.rawValue

    private var selectionBinding: Binding<MacSection?> {
        Binding(get: { MacSection(rawValue: section) }, set: { if let value = $0 { section = value.rawValue } })
    }

    var body: some View {
        NavigationSplitView {
            List(MacSection.allCases, selection: selectionBinding) { section in
                Label(section.title, systemImage: section.symbol)
                    .badge(section == .recents ? fritzBox.missedCount : 0)
            }
            .navigationSplitViewColumnWidth(min: 160, ideal: 180, max: 240)
            .safeAreaInset(edge: .bottom) {
                ConnectionBadge()
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        } detail: {
            switch MacSection(rawValue: section) ?? .recents {
            case .recents: RecentsPane()
            case .keypad: KeypadPane()
            case .contacts: ContactsPane()
            case .settings: SettingsPane()
            }
        }
    }
}

/// One line: is the line ready to call?
struct ConnectionBadge: View {
    @Environment(MacBridge.self) private var bridge
    @Environment(MacDemo.self) private var demo

    var body: some View {
        Label(text, systemImage: "circle.fill")
            .labelStyle(BadgeStyle(color: color))
            .font(.footnote)
            .foregroundStyle(.secondary)
    }

    private struct BadgeStyle: LabelStyle {
        let color: Color
        func makeBody(configuration: Configuration) -> some View {
            HStack(spacing: 6) {
                configuration.icon.font(.system(size: 7)).foregroundStyle(color)
                configuration.title
            }
        }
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
        if isDemo { return .green }
        switch bridge.status {
        case .online(true): return .green
        case .online(false), .connecting: return .orange
        case .offline, .rejected, .unpaired: return .red
        }
    }
}
