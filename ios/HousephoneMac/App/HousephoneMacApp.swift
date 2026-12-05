import SwiftUI

@main
struct HousephoneMacApp: App {
    @State private var bridge: MacBridge
    @State private var demo: MacDemo
    @State private var calls: MacCallCenter
    @State private var fritzBox: MacFritzBox
    @Environment(\.scenePhase) private var scenePhase

    init() {
        let bridge = MacBridge()
        let demo = MacDemo()
        _bridge = State(initialValue: bridge)
        _demo = State(initialValue: demo)
        _calls = State(initialValue: MacCallCenter(bridge: bridge, demo: demo))
        _fritzBox = State(initialValue: MacFritzBox(bridge: bridge, demo: demo))
        // The menu bar item keeps the connection up with the window closed.
        bridge.start()
    }

    var body: some Scene {
        Window("Housephone", id: "main") {
            RootView()
                .environment(bridge)
                .environment(demo)
                .environment(calls)
                .environment(fritzBox)
                .frame(minWidth: 720, minHeight: 520)
                .preferredColorScheme(nil)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 860, height: 600)
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { bridge.refresh() }
        }

        MenuBarExtra {
            MenuBarView()
                .environment(bridge)
                .environment(demo)
                .environment(calls)
                .environment(fritzBox)
        } label: {
            MenuBarLabel(isOnCall: calls.hasActiveCall)
        }
        .menuBarExtraStyle(.window)
    }
}

/// The menu bar icon. It exists from launch on, so it also opens the main
/// window once: SwiftUI shows no window by itself next to a menu bar item.
private struct MenuBarLabel: View {
    let isOnCall: Bool
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Image(systemName: isOnCall ? "phone.fill" : "phone")
            .task { openWindow(id: "main") }
    }
}
