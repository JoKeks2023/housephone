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
        .background(MacTheme.bg)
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
        VStack(alignment: .leading, spacing: MacTheme.Space.s5) {
            Spacer()
            Image(systemName: "phone.circle.fill")
                .font(.system(size: 40))
                .foregroundStyle(MacTheme.accent)
            VStack(alignment: .leading, spacing: MacTheme.Space.s2) {
                Text("Mit deiner Bridge koppeln").pageTitle()
                Text("Füge den Kopplungslink ein. Du bekommst ihn mit `housephone-bridge pair`.")
                    .font(.system(size: 14)).foregroundStyle(MacTheme.textSecondary)
            }

            TextField("", text: $text, prompt: Text("housephone://pair?…").foregroundColor(MacTheme.textMuted))
                .textFieldStyle(.plain)
                .font(.system(size: 13, design: .monospaced))
                .padding(.horizontal, MacTheme.Space.s3)
                .frame(height: 36)
                .background(RoundedRectangle(cornerRadius: MacTheme.Radius.sm, style: .continuous).fill(MacTheme.input))
                .onSubmit(pair)
                .disabled(isPairing)

            HStack(spacing: MacTheme.Space.s3) {
                Button(action: pair) {
                    Text("Koppeln")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.white)
                        .padding(.horizontal, MacTheme.Space.s5)
                        .frame(height: 32)
                        .background(RoundedRectangle(cornerRadius: MacTheme.Radius.sm, style: .continuous).fill(MacTheme.accent))
                }
                .buttonStyle(PressStyle())
                .keyboardShortcut(.defaultAction)
                .disabled(text.isEmpty || isPairing)
                .opacity(text.isEmpty ? 0.45 : 1)
                if isPairing { ProgressView().controlSize(.small) }
            }

            if let failure {
                Label(failure, systemImage: "exclamationmark.triangle.fill")
                    .font(.system(size: 13))
                    .foregroundStyle(MacTheme.dangerText)
            }

            Spacer()
            HStack {
                Text("Noch keine Bridge?").font(.system(size: 13)).foregroundStyle(MacTheme.textMuted)
                Button("Mit Beispieldaten ausprobieren") { demo.start() }
                    .buttonStyle(.plain)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(MacTheme.accentText)
            }
        }
        .padding(MacTheme.Space.s10)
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
