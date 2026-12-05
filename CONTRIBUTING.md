# Mitmachen

Danke, dass du Housephone besser machen willst. Dieses Projekt ist ein Hobbyprojekt: Antworten können ein paar Tage dauern.

## Bevor du anfängst

- **Fehler oder Idee?** Schau kurz in die [offenen Issues](https://github.com/JoKeks2023/housephone/issues), ob es das Thema schon gibt, und lege sonst eines an. Es gibt Vorlagen dafür.
- **Größere Änderung?** Beschreibe sie zuerst in einem Issue, bevor du viel Zeit hineinsteckst. Das spart dir Arbeit, falls sie nicht zur Richtung passt (Architektur: [`docs/architecture/`](docs/architecture/), Plan: [`docs/roadmap.md`](docs/roadmap.md)).
- **Sicherheitslücke?** Bitte nicht als Issue, sondern wie in [`SECURITY.md`](SECURITY.md) beschrieben.
- **Fragen?** Dafür sind die [Discussions](https://github.com/JoKeks2023/housephone/discussions) da.

## Aufbau

| Ordner | Inhalt |
|---|---|
| `bridge/` | Die Bridge in Go (FRITZ!Box ↔ Apps), siehe [`bridge/README.md`](bridge/README.md) |
| `ios/` | iPhone-, Watch- und Mac-App in SwiftUI und das Swift-Paket `HousephoneKit`, siehe [`ios/README.md`](ios/README.md) |
| `ha-addon/` | Home-Assistant-Add-on der Bridge |
| `docs/` | Architekturentscheidungen, Protokoll, Aufgaben, Store-Texte |

## Bauen und testen

```sh
cd bridge && go test -race ./...                  # Bridge
cd ios/Packages/HousephoneKit && swift test       # Protokoll, Krypto, Zustände
```

Die Apps baust du in Xcode (`ios/Housephone.xcodeproj`, Schemes `Housephone`, `HousephoneWatch`, `HousephoneMac`). Die CI baut sie unsigniert und führt dieselben Tests aus.

Wenn du etwas an Oberfläche oder Verhalten änderst: **Probiere den betroffenen Weg wirklich aus** (App starten, Anruf auslösen, Endpunkt aufrufen). „Baut und Tests grün“ reicht nicht als Nachweis. Schreibe in den Pull Request, was du ausprobiert hast und was nicht.

## Pull Requests

1. Forke das Repository und lege **pro Thema einen eigenen Branch** an, ausgehend von `master`.
2. Halte die Änderung klein und beim Thema. Keine Aufräumarbeiten nebenbei.
3. Schreibe Tests, wo es welche gibt: Protokoll, Zustandsautomat und Bridge sind gut getestet.
4. Commit-Nachrichten auf Englisch, im Imperativ und mit dem *Warum*: `Fall back to WebSocket audio when WebRTC does not connect`.
5. Öffne den Pull Request gegen `master` und fülle die Vorlage aus.
6. **Kein Squash-Merge.** Gemergt wird per Merge-Commit oder Rebase, damit die Historie erhalten bleibt. Halte deinen Branch deshalb sauber (ein Commit pro sinnvollem Schritt).

## Stil

- **Oberfläche:** Deutsch, mit englischer Übersetzung im String-Katalog (`Localizable.xcstrings`). Neue Texte brauchen beide.
- **Design:** Dieselben Werte wie überall in der App (Farben, Abstände, Radien, Bewegung); siehe `ios/Housephone/Design/Theme.swift`. Eine Auswahl aus festen Werten ist ein Dropdown, kein Freitextfeld.
- **Barrierefreiheit:** Beschriftungen für VoiceOver, Verhalten bei „Bewegung reduzieren“ und größere Schrift gehören zu jeder neuen Oberfläche (siehe [`ACCESSIBILITY.md`](ACCESSIBILITY.md)).
- **Code:** Folge dem Stil der Umgebung. Kommentare erklären das *Warum*, nicht das *Was*.

## Keine echten Daten

Weder in Issues, Pull Requests, Tests, Logs noch Screenshots dürfen **echte Rufnummern, Namen, Tokens, Schlüssel, Zugangsdaten oder Adressen deines Heimnetzes** stehen. Nimm erfundene Daten. Für Telefonnummern in Tests und Demos eignet sich der Bereich `030 5550…`.

## Lizenz

Mit deinem Beitrag erklärst du dich einverstanden, dass er unter der [Apache-Lizenz 2.0](LICENSE) des Projekts veröffentlicht wird.

## Verhalten

Für alle gilt der [Verhaltenskodex](CODE_OF_CONDUCT.md).
