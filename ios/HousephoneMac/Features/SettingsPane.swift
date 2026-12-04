import AVFAudio
import HousephoneKit
import SwiftUI

/// Bridge, demo, microphone and version in one form.
struct SettingsPane: View {
    @Environment(MacBridge.self) private var bridge
    @Environment(MacDemo.self) private var demo
    @State private var confirmsUnpair = false
    @State private var microphone = AVAudioApplication.shared.recordPermission

    var body: some View {
        Form {
            if demo.isShowing(bridge: bridge) {
                Section {
                    Text("Du siehst Beispieldaten. Anrufe sind simuliert, es wird nichts übertragen.")
                        .foregroundStyle(.secondary)
                    Button("Demo beenden", role: .destructive) { demo.stop() }
                } header: {
                    Text("Demo")
                }
            } else {
                bridgeSection
            }

            Section("Dieser Mac") {
                LabeledContent("Mikrofon") {
                    switch microphone {
                    case .granted: Text("Erlaubt").foregroundStyle(.green)
                    case .denied: Text("Nicht erlaubt").foregroundStyle(.red)
                    default: Text("Noch nicht gefragt").foregroundStyle(.secondary)
                    }
                }
                if microphone == .undetermined {
                    Button("Mikrofon erlauben") {
                        Task {
                            _ = await AVAudioApplication.requestRecordPermission()
                            microphone = AVAudioApplication.shared.recordPermission
                        }
                    }
                } else if microphone == .denied {
                    Button("In Systemeinstellungen öffnen") {
                        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Microphone") {
                            NSWorkspace.shared.open(url)
                        }
                    }
                }
            }

            Section("Über") {
                LabeledContent("Version", value: Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "–")
            }
        }
        .formStyle(.grouped)
        .navigationTitle("Einstellungen")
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
    private var bridgeSection: some View {
        Section("Bridge") {
            LabeledContent("Name", value: bridge.credentials?.bridgeName ?? "–")
            LabeledContent("Status") { ConnectionBadge() }
            if let problem = bridge.problem {
                Text(problemText(problem)).foregroundStyle(.secondary)
            }
            if bridge.isOnHomeNetwork {
                Label("Direkt im Heimnetz", systemImage: "house").foregroundStyle(.secondary)
            }
            if let fingerprint = bridge.credentials?.bridgeFingerprint {
                LabeledContent("Kennung der Bridge") {
                    Text(fingerprint).font(.caption.monospaced()).textSelection(.enabled)
                }
            }
        }
        Section {
            Button("Kopplung aufheben …", role: .destructive) { confirmsUnpair = true }
        } footer: {
            Text("Danach klingelt dieser Mac nicht mehr. Du kannst ihn jederzeit neu koppeln.")
        }
    }

    private func problemText(_ problem: MacBridge.Problem) -> String {
        switch problem {
        case .untrustedBridge: "Die Bridge konnte ihre Identität nicht belegen. Die Verbindung wurde nicht aufgebaut."
        case .clockSkew: "Die Uhr dieses Macs weicht zu stark von der der Bridge ab."
        }
    }
}
