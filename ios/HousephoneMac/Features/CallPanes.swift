import HousephoneKit
import SwiftUI

/// The call list of the FRITZ!Box, newest first; a double click calls back.
struct RecentsPane: View {
    @Environment(MacCallCenter.self) private var calls
    @Environment(MacFritzBox.self) private var fritzBox

    var body: some View {
        Group {
            if fritzBox.calls.isEmpty {
                ContentUnavailableView(
                    "Noch keine Anrufe",
                    systemImage: "clock",
                    description: Text(fritzBox.isLoading ? "Wird geladen …" : "Die Anrufliste deiner FRITZ!Box erscheint hier.")
                )
            } else {
                List(fritzBox.calls) { call in
                    CallRow(call: call, name: name(for: call))
                        .contentShape(Rectangle())
                        .onTapGesture(count: 2) { callBack(call) }
                        .contextMenu {
                            Button("Zurückrufen") { callBack(call) }
                                .disabled(call.number.isEmpty || !calls.canDial)
                            Button("Nummer kopieren") { copy(call.number) }
                                .disabled(call.number.isEmpty)
                        }
                }
            }
        }
        .navigationTitle("Anrufe")
        .toolbar {
            Button {
                Task { await fritzBox.refreshAll() }
            } label: {
                Label("Aktualisieren", systemImage: "arrow.clockwise")
            }
            .disabled(fritzBox.isLoading)
        }
    }

    private func name(for call: FritzBoxCall) -> String? {
        if let name = fritzBox.name(for: call.number) { return name }
        let own = call.name?.trimmingCharacters(in: .whitespaces)
        return own?.isEmpty == false ? own : nil
    }

    private func callBack(_ call: FritzBoxCall) {
        guard !call.number.isEmpty else { return }
        calls.startCall(to: call.number, name: name(for: call))
    }

    private func copy(_ text: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
    }
}

private struct CallRow: View {
    let call: FritzBoxCall
    let name: String?

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .foregroundStyle(call.isMissed ? .red : .secondary)
                .frame(width: 20)
            VStack(alignment: .leading, spacing: 2) {
                Text(name ?? (call.number.isEmpty ? "Unbekannt" : call.number))
                    .foregroundStyle(call.isMissed ? .red : .primary)
                if name != nil, !call.number.isEmpty {
                    Text(call.number).font(.footnote).foregroundStyle(.secondary).monospacedDigit()
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(call.startedAt, format: .relative(presentation: .named))
                if call.durationSeconds > 0 {
                    Text(Duration.seconds(call.durationSeconds), format: .time(pattern: .minuteSecond))
                        .monospacedDigit()
                }
            }
            .font(.footnote)
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
    }

    private var symbol: String {
        if call.isMissed { return "phone.arrow.down.left.fill" }
        return call.direction == .incoming ? "phone.arrow.down.left" : "phone.arrow.up.right"
    }
}

/// Dial pad: type with the keyboard or click the keys.
struct KeypadPane: View {
    @Environment(MacCallCenter.self) private var calls
    @State private var number = ""
    @FocusState private var focused: Bool

    private let rows = [["1", "2", "3"], ["4", "5", "6"], ["7", "8", "9"], ["*", "0", "#"]]

    var body: some View {
        VStack(spacing: 20) {
            HStack {
                TextField("Nummer", text: $number)
                    .textFieldStyle(.plain)
                    .font(.system(size: 30, weight: .light).monospacedDigit())
                    .multilineTextAlignment(.center)
                    .focused($focused)
                    .onSubmit(call)
                if !number.isEmpty {
                    Button {
                        number.removeLast()
                    } label: {
                        Image(systemName: "delete.left")
                    }
                    .buttonStyle(.borderless)
                    .help("Löschen")
                }
            }
            .frame(width: 270)

            Grid(horizontalSpacing: 14, verticalSpacing: 14) {
                ForEach(rows, id: \.self) { row in
                    GridRow {
                        ForEach(row, id: \.self) { key in
                            Button { number.append(key) } label: {
                                Text(verbatim: key)
                                    .font(.title.weight(.medium))
                                    .frame(width: 76, height: 52)
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                }
            }

            Button(action: call) {
                Label("Anrufen", systemImage: "phone.fill")
                    .frame(width: 200, height: 30)
            }
            .buttonStyle(.borderedProminent)
            .tint(.green)
            .controlSize(.large)
            .disabled(number.isEmpty || !calls.canDial)
            .keyboardShortcut(.defaultAction)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationTitle("Tastenfeld")
        .onAppear { focused = true }
    }

    private func call() {
        guard !number.isEmpty, calls.startCall(to: number) else { return }
        number = ""
    }
}

/// The FRITZ!Box phonebook: favorites first, search, call with a click.
struct ContactsPane: View {
    @Environment(MacCallCenter.self) private var calls
    @Environment(MacFritzBox.self) private var fritzBox
    @State private var query = ""

    var body: some View {
        let contacts = filtered
        Group {
            if contacts.isEmpty {
                ContentUnavailableView(
                    query.isEmpty ? "Keine Kontakte" : "Keine Treffer",
                    systemImage: "person.crop.circle",
                    description: Text(query.isEmpty ? "Das Telefonbuch deiner FRITZ!Box erscheint hier." : "Für „\(query)“ gibt es keinen Kontakt.")
                )
            } else {
                List {
                    let favorites = contacts.filter(\.favorite)
                    if !favorites.isEmpty {
                        Section("Favoriten") { ForEach(favorites) { ContactRow(contact: $0) } }
                        Section("Alle Kontakte") { ForEach(contacts) { ContactRow(contact: $0) } }
                    } else {
                        ForEach(contacts) { ContactRow(contact: $0) }
                    }
                }
            }
        }
        .searchable(text: $query, prompt: "Suchen")
        .navigationTitle("Kontakte")
    }

    private var filtered: [FritzBoxContact] {
        let all = fritzBox.contacts
        guard !query.isEmpty else { return all }
        return all.filter { contact in
            contact.name.localizedCaseInsensitiveContains(query)
                || contact.numbers.contains { $0.number.contains(query) }
        }
    }
}

private struct ContactRow: View {
    @Environment(MacCallCenter.self) private var calls
    let contact: FritzBoxContact

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(contact.name)
                if let number = contact.primaryNumber?.number {
                    Text(number).font(.footnote).foregroundStyle(.secondary).monospacedDigit()
                }
            }
            Spacer()
            if contact.numbers.count > 1 {
                Menu {
                    ForEach(contact.numbers, id: \.self) { entry in
                        Button(entry.number) { calls.startCall(to: entry.number, name: contact.name) }
                    }
                } label: {
                    Image(systemName: "phone")
                }
                .menuStyle(.borderlessButton)
                .fixedSize()
                .disabled(!calls.canDial)
            } else if let number = contact.primaryNumber?.number {
                Button {
                    calls.startCall(to: number, name: contact.name)
                } label: {
                    Image(systemName: "phone")
                }
                .buttonStyle(.borderless)
                .help("Anrufen")
                .disabled(!calls.canDial)
            }
        }
        .padding(.vertical, 2)
    }
}
