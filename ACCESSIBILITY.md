# Barrierefreiheit

Housephone soll sich mit VoiceOver, Voice Control, größerer Schrift und reduzierter Bewegung bedienen lassen. Diese Seite sagt ehrlich, was dafür gebaut ist, was nie auf einem echten Gerät geprüft wurde und wo es Lücken gibt.

**Stand:** Keine Konformitätserklärung. Housephone ist ein Hobbyprojekt, und die Barrierefreiheit wurde bisher am Code geprüft, nicht mit Menschen, die Hilfstechnologien täglich nutzen.

## Was umgesetzt ist

Aus dem Quellcode der Apps (`ios/`):

| Bereich | iPhone | Apple Watch | Mac |
|---|---|---|---|
| **VoiceOver:** Beschriftungen für Schaltflächen und Symbole | ja | ja | kaum |
| Zusammengefasste Elemente (eine Zeile wird als eins vorgelesen) | ja | ja | kaum |
| Rufnummern **Ziffer für Ziffer** vorlesen | ja | ja | nein |
| Zusätzliche VoiceOver-Aktionen (z. B. „Nummer löschen“) | ja | ja | nein |
| Dekorative Bilder vor VoiceOver verborgen | ja | nein | kaum |
| **Dynamic Type** (größere Schrift) | ja, an festen Stellen mit Grenze | Systemschriften | nicht vorhanden (macOS kennt es nicht) |
| **Bewegung reduzieren** | ja | ja | nein |
| **Transparenz reduzieren** | ja | nein | nein |
| Tastaturbedienung | – | – | Enter wählt, Enter legt auf |
| Haptik bei Tasten | ja | ja | – |

Außerdem:

- **Farbe trägt nie allein die Bedeutung.** Status (bereit, nicht erreichbar, verpasst) steht immer mit Text oder Symbol dabei, nicht nur als Farbpunkt.
- **Kontrast:** Die Farben sind so gewählt, dass Text im dunklen Design mindestens AA erreicht (4,5:1 für Fließtext). Rote und warnende Texte haben eine eigene, hellere Textfarbe.
- **Bewegung hat einen Grund.** Animationen zeigen Zustandswechsel (Anruf verbindet, Taste gedrückt) und fallen bei „Bewegung reduzieren“ auf kurzes Überblenden zurück.
- **Anrufe nutzen die Systemoberfläche** (CallKit), wo es sie gibt. Annehmen, Ablehnen und Stumm funktionieren damit wie bei jedem Telefonanruf, auch mit VoiceOver, Sprachsteuerung und AssistiveTouch.

## Was nicht geprüft ist

Nichts davon lief bisher auf einem echten Gerät oder mit Hilfstechnologie-Nutzern. Das steht seit dem Design-Review vom 29.09.2026 als offene Prüfliste ([`docs/reviews/2026-09-29_design-hig-appstore.md`](docs/reviews/2026-09-29_design-hig-appstore.md)):

- VoiceOver auf dem Wählpfad, beim Annehmen und Ablehnen, bei Stumm und bei der Kopplung
- Voice Control („Tippe Plus“, „Tippe Lautsprecher“)
- Schriftgrößen bis zu den größten Stufen (AX), besonders auf kleinen iPhones
- „Erhöhter Kontrast“ in Hell und Dunkel
- „Bewegung reduzieren“ in der laufenden App
- Tastengröße auf der Watch in 41 mm und 45/46 mm
- Mac-App: VoiceOver, Tastaturbedienung und „Kontrast erhöhen“

## Bekannte Lücken

- **Mac-App:** Sie ist neu und deutlich weniger geprüft als die iPhone-App. Die meisten Elemente haben noch keine eigenen VoiceOver-Beschriftungen, und die Schrift ist an vielen Stellen fest eingestellt, folgt also nicht den Systemeinstellungen.
- **Helles Design:** Im Review von 2026-09-29 lagen einzelne Farben im hellen Design unter AA (Rot, Warnfarbe, Akzenttext). Ob das inzwischen behoben ist, wurde nicht neu gemessen.
- **„Erhöhter Kontrast“:** Statusfarben haben noch keinen eigenen Pfad dafür.
- **Watch:** Die Tasten der Wähltastatur passen sich der Uhrgröße an (28 bis 44 pt) und sind damit teils kleiner als die empfohlenen 40 pt.
- **Sprache:** Die App gibt es auf Deutsch und Englisch. Sprachausgabe und Beschriftungen folgen der Systemsprache.

## Ein Problem melden

Wenn etwas für dich nicht funktioniert, melde es bitte als [Fehler](https://github.com/JoKeks2023/housephone/issues/new?template=bug_report.yml). Beschreibe, welche Hilfstechnologie du nutzt (z. B. VoiceOver auf iOS 18) und was passiert. Solche Meldungen haben Vorrang, weil ich sie selbst nicht alle erkennen kann.

Bitte ohne echte Rufnummern, Namen oder Tokens.
