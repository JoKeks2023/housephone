import AppKit
import SwiftUI

/// The menu bar item: dial a number or a favorite without opening the
/// window; while a call runs it shows who and a hang-up button.
struct MenuBarView: View {
    @Environment(MacBridge.self) private var bridge
    @Environment(MacDemo.self) private var demo
    @Environment(MacCallCenter.self) private var calls
    @Environment(MacFritzBox.self) private var fritzBox
    @Environment(\.openWindow) private var openWindow
    @State private var number = ""

    var body: some View {
        VStack(alignment: .leading, spacing: MacTheme.Space.s3) {
            if calls.activeCall != nil {
                activeCallRow
            } else if bridge.isPaired || demo.isActive {
                dialRow
                favoritesList
            } else {
                Text("Kopple Housephone mit deiner Bridge, um zu telefonieren.")
                    .font(.system(size: 13)).foregroundStyle(MacTheme.textSecondary)
            }
            HStack {
                ConnectionStatus()
                Spacer()
                link("Öffnen") { showWindow() }
                link("Beenden") { NSApp.terminate(nil) }
            }
            .padding(.top, MacTheme.Space.s1)
        }
        .padding(MacTheme.Space.s4)
        .frame(width: 300)
    }

    private var dialRow: some View {
        HStack(spacing: MacTheme.Space.s2) {
            TextField("", text: $number, prompt: Text("Nummer wählen").foregroundColor(MacTheme.textMuted))
                .textFieldStyle(.plain)
                .font(.system(size: 14).monospacedDigit())
                .padding(.horizontal, MacTheme.Space.s3)
                .frame(height: 32)
                .background(RoundedRectangle(cornerRadius: MacTheme.Radius.sm, style: .continuous).fill(MacTheme.input))
                .onSubmit(dial)
            Button(action: dial) {
                Image(systemName: "phone.fill").font(.system(size: 12))
            }
            .buttonStyle(RoundButtonStyle(fill: MacTheme.call, foreground: .white, size: 32))
            .opacity(number.isEmpty || !calls.canDial ? 0.35 : 1)
            .disabled(number.isEmpty || !calls.canDial)
            .help("Anrufen")
        }
    }

    @ViewBuilder
    private var favoritesList: some View {
        let favorites = Array(fritzBox.favorites.prefix(5))
        if !favorites.isEmpty {
            VStack(alignment: .leading, spacing: 2) {
                Text("Favoriten").metaStyle().padding(.bottom, MacTheme.Space.s1)
                ForEach(favorites) { contact in
                    if let target = contact.primaryNumber?.number {
                        Button {
                            calls.startCall(to: target, name: contact.name)
                        } label: {
                            HoverRow { _ in
                                HStack(spacing: MacTheme.Space.s3) {
                                    Avatar(name: contact.name, size: 26)
                                    Text(contact.name).rowTitle()
                                    Spacer()
                                }
                            }
                        }
                        .buttonStyle(PressStyle())
                        .disabled(!calls.canDial)
                    }
                }
            }
        }
    }

    private var activeCallRow: some View {
        HStack(spacing: MacTheme.Space.s3) {
            if let session = calls.activeCall {
                Avatar(name: session.remoteName, size: 32)
                VStack(alignment: .leading, spacing: 2) {
                    Text(session.remoteName ?? session.remoteNumber).rowTitle().lineLimit(1)
                    if session.phase == .connected, let connectedAt = session.connectedAt {
                        Text(timerInterval: connectedAt...Date.distantFuture, countsDown: false)
                            .font(.system(size: 12).monospacedDigit()).foregroundStyle(MacTheme.accentText)
                    } else {
                        Text("Verbinde …").metaStyle()
                    }
                }
            }
            Spacer()
            Button { showWindow() } label: {
                Image(systemName: "arrow.up.left.and.arrow.down.right").font(.system(size: 12))
            }
            .buttonStyle(GhostStyle())
            .help("Fenster zeigen")
            Button { calls.end() } label: {
                Image(systemName: "phone.down.fill").font(.system(size: 12))
            }
            .buttonStyle(RoundButtonStyle(fill: MacTheme.danger, foreground: .white, size: 32))
            .help("Auflegen")
        }
    }

    private func link(_ title: LocalizedStringKey, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(.system(size: 12, weight: .medium)).foregroundStyle(MacTheme.accentText)
        }
        .buttonStyle(.plain)
    }

    private func dial() {
        guard !number.isEmpty, calls.startCall(to: number) else { return }
        number = ""
    }

    private func showWindow() {
        openWindow(id: "main")
        NSApp.activate(ignoringOtherApps: true)
    }
}
