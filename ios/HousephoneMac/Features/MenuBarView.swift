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
        VStack(alignment: .leading, spacing: 10) {
            if let call = calls.activeCall {
                activeCallRow
            } else if bridge.isPaired || demo.isActive {
                dialRow
                favoritesList
            } else {
                Text("Kopple Housephone mit deiner Bridge, um zu telefonieren.")
                    .foregroundStyle(.secondary)
            }
            Divider()
            HStack {
                ConnectionBadge()
                Spacer()
                Button("Öffnen") { showWindow() }
                Button("Beenden") { NSApp.terminate(nil) }
            }
            .buttonStyle(.link)
            .font(.footnote)
        }
        .padding(14)
        .frame(width: 280)
    }

    private var dialRow: some View {
        HStack {
            TextField("Nummer wählen", text: $number)
                .textFieldStyle(.roundedBorder)
                .onSubmit(dial)
            Button(action: dial) {
                Image(systemName: "phone.fill")
            }
            .buttonStyle(.borderedProminent)
            .tint(.green)
            .disabled(number.isEmpty || !calls.canDial)
            .help("Anrufen")
        }
    }

    @ViewBuilder
    private var favoritesList: some View {
        let favorites = Array(fritzBox.favorites.prefix(5))
        if !favorites.isEmpty {
            VStack(alignment: .leading, spacing: 2) {
                Text("Favoriten").font(.caption).foregroundStyle(.secondary)
                ForEach(favorites) { contact in
                    if let target = contact.primaryNumber?.number {
                        Button {
                            calls.startCall(to: target, name: contact.name)
                        } label: {
                            HStack {
                                Text(contact.name)
                                Spacer()
                                Image(systemName: "phone").foregroundStyle(.secondary)
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .padding(.vertical, 3)
                        .disabled(!calls.canDial)
                    }
                }
            }
        }
    }

    private var activeCallRow: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let session = calls.activeCall {
                Text(session.remoteName ?? session.remoteNumber).font(.headline)
            }
            HStack {
                Button("Fenster zeigen") { showWindow() }
                Spacer()
                Button("Auflegen", role: .destructive) { calls.end() }
                    .buttonStyle(.borderedProminent)
                    .tint(.red)
            }
        }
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
