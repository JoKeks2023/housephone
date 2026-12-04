import HousephoneKit
import SwiftUI

/// The call list of the FRITZ!Box, newest first; a click on the phone (or a
/// double click) calls back.
struct RecentsPane: View {
    @Environment(MacCallCenter.self) private var calls
    @Environment(MacFritzBox.self) private var fritzBox

    var body: some View {
        VStack(spacing: 0) {
            PaneHeader(title: "Anrufe") {
                Button {
                    Task { await fritzBox.refreshAll() }
                } label: {
                    Image(systemName: "arrow.clockwise").font(.system(size: 13))
                }
                .buttonStyle(GhostStyle())
                .disabled(fritzBox.isLoading)
                .help("Aktualisieren")
            }
            if fritzBox.calls.isEmpty {
                EmptyState(symbol: "clock", title: "Noch keine Anrufe", detail: fritzBox.isLoading ? "Wird geladen …" : "Die Anrufliste deiner FRITZ!Box erscheint hier.")
            } else {
                ScrollView {
                    LazyVStack(spacing: 2) {
                        ForEach(fritzBox.calls) { call in
                            CallRow(call: call, name: name(for: call)) { callBack(call) }
                        }
                    }
                    .padding(.horizontal, MacTheme.Space.s5)
                    .padding(.bottom, MacTheme.Space.s6)
                }
            }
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
}

struct EmptyState: View {
    let symbol: String
    let title: LocalizedStringKey
    let detail: LocalizedStringKey

    var body: some View {
        VStack(spacing: MacTheme.Space.s2) {
            Image(systemName: symbol)
                .font(.system(size: 22))
                .foregroundStyle(MacTheme.textMuted)
                .padding(.bottom, MacTheme.Space.s1)
            Text(title).rowTitle()
            Text(detail).metaStyle()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.bottom, 80)
    }
}

private struct CallRow: View {
    @Environment(MacCallCenter.self) private var calls
    let call: FritzBoxCall
    let name: String?
    let action: () -> Void

    var body: some View {
        HoverRow { hovering in
            HStack(spacing: MacTheme.Space.s3) {
                Avatar(name: name)
                VStack(alignment: .leading, spacing: 2) {
                    Text(name ?? (call.number.isEmpty ? String(localized: "Unbekannt") : call.number))
                        .rowTitle()
                        .foregroundStyle(call.isMissed ? MacTheme.dangerText : MacTheme.text)
                    HStack(spacing: 5) {
                        Image(systemName: directionSymbol)
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundStyle(call.isMissed ? MacTheme.dangerText : MacTheme.textMuted)
                        if name != nil, !call.number.isEmpty {
                            Text(call.number).numberStyle()
                        } else {
                            Text(call.isMissed ? "Verpasst" : (call.direction == .incoming ? "Eingehend" : "Ausgehend")).metaStyle()
                        }
                    }
                }
                Spacer()
                if hovering, calls.canDial, !call.number.isEmpty {
                    Button(action: action) {
                        Image(systemName: "phone.fill").font(.system(size: 12))
                    }
                    .buttonStyle(RoundButtonStyle(fill: MacTheme.call, foreground: .white, size: 28))
                    .help("Zurückrufen")
                    .transition(.opacity)
                } else {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(call.startedAt, format: .relative(presentation: .named)).metaStyle()
                        if call.durationSeconds > 0 {
                            Text(Duration.seconds(call.durationSeconds), format: .time(pattern: .minuteSecond)).numberStyle()
                        }
                    }
                }
            }
            .animation(MacTheme.snappy, value: hovering)
        }
        .onTapGesture(count: 2, perform: action)
        .contextMenu {
            Button("Zurückrufen", action: action).disabled(call.number.isEmpty || !calls.canDial)
            Button("Nummer kopieren") {
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(call.number, forType: .string)
            }
            .disabled(call.number.isEmpty)
        }
    }

    private var directionSymbol: String {
        if call.isMissed { return "arrow.down.left" }
        return call.direction == .incoming ? "arrow.down.left" : "arrow.up.right"
    }
}

/// Dial pad: type with the keyboard or click the keys.
struct KeypadPane: View {
    @Environment(MacCallCenter.self) private var calls
    @State private var number = ""
    @FocusState private var focused: Bool

    private static let keys: [[(String, String)]] = [
        [("1", ""), ("2", "ABC"), ("3", "DEF")],
        [("4", "GHI"), ("5", "JKL"), ("6", "MNO")],
        [("7", "PQRS"), ("8", "TUV"), ("9", "WXYZ")],
        [("*", ""), ("0", "+"), ("#", "")],
    ]

    var body: some View {
        VStack(spacing: MacTheme.Space.s6) {
            Spacer(minLength: 0)
            ZStack {
                TextField("", text: $number, prompt: Text("Nummer eingeben").foregroundColor(MacTheme.textMuted))
                    .textFieldStyle(.plain)
                    .font(.system(size: 32, weight: .regular).monospacedDigit())
                    .tracking(-0.6)
                    .foregroundStyle(MacTheme.textStrong)
                    .multilineTextAlignment(.center)
                    .focused($focused)
                    .onSubmit(call)
                    .padding(.horizontal, 36)
                if !number.isEmpty {
                    HStack {
                        Spacer()
                        Button { number.removeLast() } label: {
                            Image(systemName: "delete.left").font(.system(size: 14))
                        }
                        .buttonStyle(GhostStyle())
                        .help("Löschen")
                    }
                }
            }
            .frame(width: 300, height: 44)

            Grid(horizontalSpacing: MacTheme.Space.s4, verticalSpacing: MacTheme.Space.s4) {
                ForEach(Self.keys, id: \.first!.0) { row in
                    GridRow {
                        ForEach(row, id: \.0) { key in
                            Button { number.append(key.0 == "0" ? "0" : key.0) } label: {
                                VStack(spacing: 0) {
                                    Text(verbatim: key.0).font(.system(size: 26, weight: .medium)).monospacedDigit()
                                    Text(verbatim: key.1.isEmpty ? " " : key.1)
                                        .font(.system(size: 8, weight: .semibold)).tracking(1.2)
                                        .foregroundStyle(MacTheme.textMuted)
                                }
                            }
                            .buttonStyle(RoundButtonStyle(size: 68))
                        }
                    }
                }
            }

            Button(action: call) {
                Image(systemName: "phone.fill").font(.system(size: 22))
            }
            .buttonStyle(RoundButtonStyle(fill: MacTheme.call, foreground: .white, size: 68))
            .opacity(number.isEmpty || !calls.canDial ? 0.35 : 1)
            .disabled(number.isEmpty || !calls.canDial)
            .keyboardShortcut(.defaultAction)
            .help("Anrufen")
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear { focused = true }
    }

    private func call() {
        guard !number.isEmpty, calls.startCall(to: number) else { return }
        number = ""
    }
}

/// The FRITZ!Box phonebook: favorites as small widgets, then everyone.
struct ContactsPane: View {
    @Environment(MacFritzBox.self) private var fritzBox
    @State private var query = ""

    var body: some View {
        VStack(spacing: 0) {
            PaneHeader("Kontakte")
            HStack(spacing: MacTheme.Space.s2) {
                Image(systemName: "magnifyingglass").font(.system(size: 12)).foregroundStyle(MacTheme.textMuted)
                TextField("", text: $query, prompt: Text("Suchen").foregroundColor(MacTheme.textMuted))
                    .textFieldStyle(.plain)
                    .font(.system(size: 13))
            }
            .padding(.horizontal, MacTheme.Space.s3)
            .frame(height: 32)
            .background(RoundedRectangle(cornerRadius: MacTheme.Radius.sm, style: .continuous).fill(MacTheme.input))
            .padding(.horizontal, MacTheme.Space.s8)
            .padding(.bottom, MacTheme.Space.s4)

            let contacts = filtered
            if contacts.isEmpty {
                EmptyState(
                    symbol: "person.2",
                    title: query.isEmpty ? "Keine Kontakte" : "Keine Treffer",
                    detail: query.isEmpty ? "Das Telefonbuch deiner FRITZ!Box erscheint hier." : "Für „\(query)“ gibt es keinen Kontakt."
                )
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: MacTheme.Space.s4) {
                        let favorites = query.isEmpty ? contacts.filter(\.favorite) : []
                        if !favorites.isEmpty {
                            Text("Favoriten").metaStyle().padding(.horizontal, MacTheme.Space.s3)
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 190), spacing: MacTheme.Space.s3)], spacing: MacTheme.Space.s3) {
                                ForEach(favorites) { FavoriteTile(contact: $0) }
                            }
                            .padding(.horizontal, MacTheme.Space.s3)
                            Text("Alle Kontakte").metaStyle().padding(.horizontal, MacTheme.Space.s3).padding(.top, MacTheme.Space.s2)
                        }
                        LazyVStack(spacing: 2) {
                            ForEach(contacts) { ContactRow(contact: $0) }
                        }
                    }
                    .padding(.horizontal, MacTheme.Space.s5)
                    .padding(.bottom, MacTheme.Space.s6)
                }
            }
        }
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

private struct FavoriteTile: View {
    @Environment(MacCallCenter.self) private var calls
    let contact: FritzBoxContact

    var body: some View {
        Button {
            if let number = contact.primaryNumber?.number { calls.startCall(to: number, name: contact.name) }
        } label: {
            Widget {
                HStack(spacing: MacTheme.Space.s3) {
                    Avatar(name: contact.name, size: 38)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(contact.name).rowTitle().lineLimit(1)
                        if let number = contact.primaryNumber?.number { Text(number).numberStyle() }
                    }
                    Spacer(minLength: 0)
                }
                .padding(MacTheme.Space.s3)
            }
        }
        .buttonStyle(PressStyle())
        .disabled(!calls.canDial)
        .help("Anrufen")
    }
}

private struct ContactRow: View {
    @Environment(MacCallCenter.self) private var calls
    let contact: FritzBoxContact

    var body: some View {
        HoverRow { hovering in
            HStack(spacing: MacTheme.Space.s3) {
                Avatar(name: contact.name)
                VStack(alignment: .leading, spacing: 2) {
                    Text(contact.name).rowTitle()
                    if let number = contact.primaryNumber?.number { Text(number).numberStyle() }
                }
                Spacer()
                if hovering, calls.canDial {
                    if contact.numbers.count > 1 {
                        Menu {
                            ForEach(contact.numbers, id: \.self) { entry in
                                Button(entry.number) { calls.startCall(to: entry.number, name: contact.name) }
                            }
                        } label: {
                            Image(systemName: "phone.fill").font(.system(size: 12))
                        }
                        .menuStyle(.button).buttonStyle(RoundButtonStyle(fill: MacTheme.call, foreground: .white, size: 28))
                        .menuIndicator(.hidden)
                        .fixedSize()
                    } else if let number = contact.primaryNumber?.number {
                        Button { calls.startCall(to: number, name: contact.name) } label: {
                            Image(systemName: "phone.fill").font(.system(size: 12))
                        }
                        .buttonStyle(RoundButtonStyle(fill: MacTheme.call, foreground: .white, size: 28))
                        .help("Anrufen")
                    }
                }
            }
            .animation(MacTheme.snappy, value: hovering)
        }
    }
}
