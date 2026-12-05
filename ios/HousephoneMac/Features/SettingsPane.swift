import AVFAudio
import HousephoneKit
import SwiftUI

/// Bridge, demo, microphone and version: grouped rows on the canvas, no
/// boxes around sections.
struct SettingsPane: View {
    @Environment(MacBridge.self) private var bridge
    @Environment(MacDemo.self) private var demo
    @State private var confirmsUnpair = false
    @State private var microphone = AVAudioApplication.shared.recordPermission

    var body: some View {
        VStack(spacing: 0) {
            PaneHeader("Einstellungen")
            ScrollView {
                VStack(alignment: .leading, spacing: MacTheme.Space.s8) {
                    if demo.isShowing(bridge: bridge) {
                        group("Demo") {
                            Text("Du siehst Beispieldaten. Anrufe sind simuliert, es wird nichts übertragen.")
                                .font(.system(size: 13)).foregroundStyle(MacTheme.textSecondary)
                            textButton("Demo beenden", destructive: true) { demo.stop() }
                        }
                    } else {
                        bridgeGroup
                    }
                    group("Dieser Mac") {
                        row("Mikrofon") {
                            switch microphone {
                            case .granted: StatusDot(color: MacTheme.call, label: "Erlaubt")
                            case .denied: StatusDot(color: MacTheme.danger, label: "Nicht erlaubt")
                            default: StatusDot(color: MacTheme.textMuted, label: "Noch nicht gefragt")
                            }
                        }
                        if microphone == .undetermined {
                            textButton("Mikrofon erlauben") {
                                Task {
                                    _ = await AVAudioApplication.requestRecordPermission()
                                    microphone = AVAudioApplication.shared.recordPermission
                                }
                            }
                        } else if microphone == .denied {
                            textButton("In Systemeinstellungen öffnen") {
                                if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Microphone") {
                                    NSWorkspace.shared.open(url)
                                }
                            }
                        }
                    }
                    group("Über") {
                        row("Version") {
                            Text(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "–").numberStyle(size: 13)
                        }
                    }
                }
                .frame(maxWidth: 560, alignment: .leading)
                .padding(.horizontal, MacTheme.Space.s8)
                .padding(.bottom, MacTheme.Space.s8)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .confirmationDialog("Kopplung aufheben?", isPresented: $confirmsUnpair, titleVisibility: .visible) {
            Button("Kopplung aufheben", role: .destructive) {
                Task { await bridge.unpair() }
            }
        } message: {
            Text("Die Zugangsdaten werden von diesem Mac gelöscht.")
        }
        .onAppear { microphone = AVAudioApplication.shared.recordPermission }
    }

    @ViewBuilder
    private var bridgeGroup: some View {
        group("Bridge") {
            row("Name") { Text(bridge.credentials?.bridgeName ?? "–").rowTitle() }
            row("Status") { ConnectionStatus() }
            if let problem = bridge.problem {
                Text(problemText(problem)).font(.system(size: 12)).foregroundStyle(MacTheme.textSecondary)
            }
            if bridge.isOnHomeNetwork {
                row("Verbindung") { StatusDot(color: MacTheme.accentText, label: "Direkt im Heimnetz") }
            }
            if let fingerprint = bridge.credentials?.bridgeFingerprint {
                row("Kennung") {
                    Text(fingerprint).numberStyle().textSelection(.enabled).lineLimit(1).truncationMode(.middle).frame(maxWidth: 260, alignment: .trailing)
                }
            }
        }
        group("Kopplung") {
            Text("Danach klingelt dieser Mac nicht mehr. Du kannst ihn jederzeit neu koppeln.")
                .font(.system(size: 12)).foregroundStyle(MacTheme.textMuted)
            textButton("Kopplung aufheben …", destructive: true) { confirmsUnpair = true }
        }
    }

    private func group(_ title: LocalizedStringKey, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: MacTheme.Space.s3) {
            Text(title).font(.system(size: 12, weight: .medium)).foregroundStyle(MacTheme.textMuted)
            VStack(alignment: .leading, spacing: MacTheme.Space.s3, content: content)
        }
    }

    private func row(_ title: LocalizedStringKey, @ViewBuilder value: () -> some View) -> some View {
        HStack {
            Text(title).font(.system(size: 13)).foregroundStyle(MacTheme.text)
            Spacer()
            value()
        }
        .frame(minHeight: 24)
    }

    private func textButton(_ title: LocalizedStringKey, destructive: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(destructive ? MacTheme.dangerText : MacTheme.accentText)
                .padding(.horizontal, MacTheme.Space.s3)
                .frame(height: 30)
                .background(RoundedRectangle(cornerRadius: MacTheme.Radius.sm, style: .continuous).fill(MacTheme.input))
        }
        .buttonStyle(PressStyle())
    }

    private func problemText(_ problem: MacBridge.Problem) -> String {
        switch problem {
        case .untrustedBridge: "Die Bridge konnte ihre Identität nicht belegen. Die Verbindung wurde nicht aufgebaut."
        case .clockSkew: "Die Uhr dieses Macs weicht zu stark von der der Bridge ab."
        }
    }
}
