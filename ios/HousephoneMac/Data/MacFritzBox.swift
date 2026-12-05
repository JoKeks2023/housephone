import Foundation
import HousephoneKit
import Observation

/// FRITZ!Box phonebook and call list on the Mac: fetched over the bridge's
/// HTTPS API, cached for offline use. In demo mode the samples stand in.
@MainActor
@Observable
final class MacFritzBox {
    let phonebook: FritzBoxResource<FritzBoxPhonebook>
    let history: FritzBoxResource<FritzBoxCallList>
    private(set) var names: PhonebookNameIndex

    @ObservationIgnored private let bridge: MacBridge
    @ObservationIgnored private let demo: MacDemo
    @ObservationIgnored private let demoNames = PhonebookNameIndex(MacDemo.phonebook())
    @ObservationIgnored private let http = BridgeHTTPClient()

    static let historyLimit = 200

    init(bridge: MacBridge, demo: MacDemo, directory: URL = URL.applicationSupportDirectory.appending(path: "FritzBox", directoryHint: .isDirectory)) {
        self.bridge = bridge
        self.demo = demo
        phonebook = FritzBoxResource(cacheURL: directory.appending(path: "phonebook.json"))
        history = FritzBoxResource(cacheURL: directory.appending(path: "history.json"))
        names = PhonebookNameIndex(phonebook.value)
        phonebook.onValueChange = { [weak self] value in
            self?.names = PhonebookNameIndex(value)
        }
    }

    private var isDemo: Bool { demo.isShowing(bridge: bridge) }

    var contacts: [FritzBoxContact] {
        let all = isDemo ? MacDemo.phonebook().contacts : (phonebook.value?.contacts ?? [])
        return all.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    var favorites: [FritzBoxContact] { contacts.filter(\.favorite) }

    /// Newest first.
    var calls: [FritzBoxCall] {
        let all = isDemo ? MacDemo.history().calls : (history.value?.calls ?? [])
        return all.sorted { $0.startedAt > $1.startedAt }
    }

    var missedCount: Int {
        calls.filter { $0.isMissed && $0.startedAt >= Date.now.addingTimeInterval(-24 * 3_600) }.count
    }

    func name(for number: String) -> String? {
        (isDemo ? demoNames : names).name(for: number)
    }

    var isLoading: Bool { !isDemo && (phonebook.isLoading || history.isLoading) }

    func refreshAll() async {
        guard !isDemo, bridge.isPaired, let credentials = bridge.credentials else { return }
        let http = http
        let limit = Self.historyLimit
        await phonebook.refresh { etag in
            try await http.phonebook(ifNoneMatch: etag, credentials: credentials)
        }
        await history.refresh { _ in
            .updated(try await http.history(limit: limit, credentials: credentials), etag: nil)
        }
    }

    /// Unpaired: the data belongs to the old bridge.
    func clear() {
        phonebook.clear()
        history.clear()
    }
}
