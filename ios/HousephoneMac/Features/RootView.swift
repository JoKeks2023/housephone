import HousephoneKit
import SwiftUI

struct RootView: View {
    @Environment(MacBridge.self) private var bridge
    @Environment(MacDemo.self) private var demo
    @Environment(MacCallCenter.self) private var calls
    @Environment(MacFritzBox.self) private var fritzBox
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        Group {
            if let call = calls.activeCall {
                InCallView(call: call)
            } else if bridge.isPaired || demo.isActive {
                MainView()
            } else {
                PairingView()
            }
        }
        .task { await fritzBox.refreshAll() }
        .onChange(of: bridge.generation) { Task { await fritzBox.refreshAll() } }
        .onChange(of: bridge.isPaired) { _, paired in
            if !paired { fritzBox.clear() }
        }
        .alert(
            "Anruf nicht möglich",
            isPresented: Binding(get: { calls.failure != nil }, set: { if !$0 { calls.failure = nil } }),
            presenting: calls.failure
        ) { _ in
            Button("OK", role: .cancel) {}
        } message: { failure in
            Text(failure.message)
        }
    }
}

/// Pairing with the link the bridge shows (`housephone-bridge pair`), or a
/// look around with sample data.
private struct PairingView: View {
    @Environment(MacBridge.self) private var bridge
    @Environment(MacDemo.self) private var demo
    @State private var text = ""
    @State private var isPairing = false
    @State private var failure: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Housephone")
                .font(.largeTitle.bold())
            Text("Füge den Kopplungslink deiner Bridge ein. Du bekommst ihn mit `housephone-bridge pair`.")
                .foregroundStyle(.secondary)

            TextField("housephone://pair?…", text: $text)
                .textFieldStyle(.roundedBorder)
                .onSubmit(pair)
                .disabled(isPairing)

            HStack {
                Button("Koppeln", action: pair)
                    .keyboardShortcut(.defaultAction)
                    .disabled(text.isEmpty || isPairing)
                if isPairing { ProgressView().controlSize(.small) }
            }

            if let failure {
                Label(failure, systemImage: "exclamationmark.triangle.fill")
                    .foregroundStyle(.red)
            }

            Spacer()
            Divider()
            HStack {
                Text("Noch keine Bridge? Schau dich mit Beispieldaten um.")
                    .foregroundStyle(.secondary)
                Spacer()
                Button("Demo ausprobieren") { demo.start() }
            }
        }
        .padding(24)
        .frame(maxWidth: 520, maxHeight: .infinity, alignment: .topLeading)
        .frame(maxWidth: .infinity)
    }

    private func pair() {
        failure = nil
        let link: PairingLink
        do {
            link = try PairingLink(string: text)
        } catch {
            failure = "Das ist kein gültiger Kopplungslink."
            return
        }
        isPairing = true
        Task {
            defer { isPairing = false }
            do {
                try await bridge.pair(with: link)
                text = ""
            } catch {
                failure = "Kopplung fehlgeschlagen: \(error.localizedDescription)"
            }
        }
    }
}
