import Foundation
import HousephoneKit
import Observation

/// A look around the app without a bridge or FRITZ!Box, for App Review and
/// for anyone who wants to try it first. Nothing leaves the Mac: calls are
/// simulated in `MacCallCenter`, phonebook and call list are samples with
/// fictional numbers (Berlin, 030 5550…, a reserved range).
@MainActor
@Observable
final class MacDemo {
    private static let key = "demo.enabled"

    private(set) var isActive = UserDefaults.standard.bool(forKey: MacDemo.key)

    func start() {
        isActive = true
        UserDefaults.standard.set(true, forKey: Self.key)
    }

    func stop() {
        isActive = false
        UserDefaults.standard.set(false, forKey: Self.key)
    }

    /// The demo shows only while no bridge is paired.
    func isShowing(bridge: MacBridge) -> Bool { isActive && !bridge.isPaired }

    // MARK: - Samples

    static func phonebook() -> FritzBoxPhonebook {
        func contact(_ id: String, _ name: String, favorite: Bool, _ number: String, _ type: FritzBoxNumberType) -> FritzBoxContact {
            FritzBoxContact(id: id, name: name, favorite: favorite, phonebook: nil, numbers: [FritzBoxNumber(number: number, type: type, preferred: true)])
        }
        return FritzBoxPhonebook(updatedAt: .now, contacts: [
            contact("d1", "Anna Beispiel", favorite: true, "03055500101", .mobile),
            contact("d2", "Werkstatt Muster", favorite: true, "03055500102", .work),
            contact("d3", "Familie Muster", favorite: true, "03055500103", .home),
            contact("d4", "Praxis Beispiel", favorite: false, "03055500105", .work),
            contact("d5", "Bernd Probe", favorite: false, "03055500106", .mobile),
            contact("d6", "Clara Demo", favorite: false, "03055500107", .home),
        ])
    }

    static func history(now: Date = .now) -> FritzBoxCallList {
        func call(_ id: String, _ direction: FritzBoxCall.Direction, _ result: FritzBoxCall.Result, _ number: String, _ name: String?, hoursAgo: Double, seconds: Int) -> FritzBoxCall {
            FritzBoxCall(id: id, direction: direction, result: result, number: number, name: name,
                         startedAt: now.addingTimeInterval(-hoursAgo * 3_600), durationSeconds: seconds)
        }
        return FritzBoxCallList(updatedAt: now, calls: [
            call("h1", .incoming, .answered, "03055500101", "Anna Beispiel", hoursAgo: 1, seconds: 180),
            call("h2", .incoming, .missed, "03055500103", "Familie Muster", hoursAgo: 5, seconds: 0),
            call("h3", .outgoing, .answered, "03055500102", "Werkstatt Muster", hoursAgo: 26, seconds: 60),
            call("h4", .outgoing, .missed, "03055500104", nil, hoursAgo: 50, seconds: 0),
            call("h5", .incoming, .answered, "03055500105", "Praxis Beispiel", hoursAgo: 74, seconds: 120),
        ])
    }
}
