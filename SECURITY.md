# Sicherheit

Housephone verarbeitet Telefonate und Zugangsdaten zu deiner FRITZ!Box. Sicherheitsprobleme nehmen wir ernst.

## Eine Schwachstelle melden

**Bitte melde Schwachstellen nicht in einem öffentlichen Issue.**

Nutze stattdessen die private Meldung von GitHub:
**[Schwachstelle melden](https://github.com/JoKeks2023/housephone/security/advisories/new)** (Reiter „Security“ → „Report a vulnerability“).

Hilfreich in der Meldung:

- was betroffen ist (Bridge, iPhone-App, Watch-App, Mac-App, Push-Relay-Protokoll, Add-on),
- wie sich das Problem nachstellen lässt und welche Version betroffen ist,
- was ein Angreifer damit erreicht (z. B. Anrufe mithören, Geräte koppeln, Zugangsdaten lesen).

Bitte schicke **keine echten Rufnummern, Namen, Tokens oder Schlüssel** mit. Geschwärzte oder erfundene Beispiele reichen.

## Was du erwarten kannst

Housephone ist ein Hobbyprojekt, deshalb gibt es keine feste Reaktionszeit. Ich versuche, innerhalb von **sieben Tagen** zu antworten, und halte dich über den Stand auf dem Laufenden. Eine Behebung veröffentliche ich, bevor ich die Schwachstelle öffentlich beschreibe. Auf Wunsch nenne ich dich in den Release-Notizen.

## Unterstützte Versionen

Es gibt Sicherheitskorrekturen für den jeweils **aktuellen Release** (Bridge bzw. Home-Assistant-Add-on und App). Ältere Versionen bekommen keine eigenen Korrekturen: bitte aktualisiere zuerst.

## Zum Hintergrund

Wie Kopplung, Verschlüsselung und Push funktionieren, steht in der [README](README.md#-wie-sicher-ist-das) und in den Architekturentscheidungen unter [`docs/architecture/`](docs/architecture/).
