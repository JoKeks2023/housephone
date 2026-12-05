import HousephoneKit
import SwiftUI

/// The running call: who, how long, mute and hang up; answer and decline
/// while an incoming call rings. The one surface with an ambient glow, which
/// lights up once the call is connected.
struct InCallView: View {
    @Environment(MacCallCenter.self) private var calls
    let call: CallSession

    private var isConnected: Bool { call.phase == .connected }

    var body: some View {
        VStack(spacing: MacTheme.Space.s4) {
            Spacer()
            Avatar(name: call.remoteName, size: 96)
            VStack(spacing: MacTheme.Space.s2) {
                Text(title)
                    .font(.system(size: 28, weight: .semibold)).tracking(-0.42)
                    .foregroundStyle(MacTheme.textStrong)
                    .multilineTextAlignment(.center)
                if call.remoteName != nil, !call.remoteNumber.isEmpty {
                    Text(call.remoteNumber).numberStyle(size: 13)
                }
                statusLine
                    .font(.system(size: 14).monospacedDigit())
                    .foregroundStyle(isConnected ? MacTheme.accentText : MacTheme.textSecondary)
            }
            Spacer()
            buttons.padding(.bottom, MacTheme.Space.s10)
        }
        .padding(MacTheme.Space.s8)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            ZStack {
                MacTheme.bg
                RadialGradient(colors: [MacTheme.accent.opacity(isConnected ? 0.30 : 0.10), .clear], center: .top, startRadius: 0, endRadius: 420)
            }
            .ignoresSafeArea()
            .animation(MacTheme.standard, value: isConnected)
        }
    }

    private var title: String {
        call.remoteName ?? (call.remoteNumber.isEmpty ? String(localized: "Unbekannt") : call.remoteNumber)
    }

    @ViewBuilder
    private var statusLine: some View {
        switch call.phase {
        case .connected:
            if let connectedAt = call.connectedAt {
                Text(timerInterval: connectedAt...Date.distantFuture, countsDown: false)
            }
        case .ended:
            Text("Beendet")
        case .ringing where call.direction == .incoming:
            Text("Eingehender Anruf")
        case .ringing:
            Text("Es klingelt …")
        case .answering:
            Text("Verbinde …")
        case .waitingForBridge, .earlyMedia:
            Text(call.direction == .incoming ? "Eingehender Anruf" : "Verbinde …")
        }
    }

    @ViewBuilder
    private var buttons: some View {
        if call.direction == .incoming, call.phase == .ringing || call.phase == .waitingForBridge, !call.userAnswered {
            HStack(spacing: MacTheme.Space.s8) {
                control("Ablehnen", symbol: "phone.down.fill", fill: MacTheme.danger, foreground: .white) { calls.end() }
                control("Annehmen", symbol: "phone.fill", fill: MacTheme.call, foreground: .white) { calls.answer() }
                    .keyboardShortcut(.defaultAction)
            }
        } else {
            HStack(spacing: MacTheme.Space.s8) {
                control(
                    calls.isMuted ? "Ton an" : "Stumm",
                    symbol: calls.isMuted ? "mic.slash.fill" : "mic.fill",
                    fill: calls.isMuted ? MacTheme.textStrong : MacTheme.input,
                    foreground: calls.isMuted ? MacTheme.bg : MacTheme.text
                ) { calls.setMuted(!calls.isMuted) }
                control("Auflegen", symbol: "phone.down.fill", fill: MacTheme.danger, foreground: .white) { calls.end() }
                    .keyboardShortcut(.defaultAction)
            }
            .disabled(call.phase == .ended)
        }
    }

    private func control(_ title: LocalizedStringKey, symbol: String, fill: Color, foreground: Color, action: @escaping () -> Void) -> some View {
        VStack(spacing: MacTheme.Space.s2) {
            Button(action: action) {
                Image(systemName: symbol).font(.system(size: 22))
            }
            .buttonStyle(RoundButtonStyle(fill: fill, foreground: foreground, size: 64))
            Text(title).font(.system(size: 12)).foregroundStyle(MacTheme.textSecondary)
        }
        .accessibilityElement(children: .combine)
    }
}
