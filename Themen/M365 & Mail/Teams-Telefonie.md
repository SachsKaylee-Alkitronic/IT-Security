---
title: Teams-Telefonie
datum: 2026-11-26
autor: Kaylee Sachs (IT)
status: In Umsetzung (MCS beauftragt)
tags: [teams, telefonie, m365, dienstleister]
---

# Teams-Telefonie

Die Telefonie der alkitronic läuft über Teams. Die alte Telefonanlage hat MCS am 2026-11-19 ausgebaut und die Altgeräte mitgenommen (siehe [[MCS Termin 2026-11-19]], [[Jour Fixe 2026-11-19 Briefing]]).

Noch nicht dokumentiert: wie Teams ans Telefonnetz angebunden ist (Calling Plan, Operator Connect oder Direct Routing), welcher Anbieter und welcher Rufnummernblock dahinterstehen und welche Ressourcenkonten es gibt. Bezug zur Lizenzbereinigung: info@, shop@ und Einkauf@ haben Lizenzen für Ressourcenkonten, siehe [[M365 Lizenzbereinigung]].

## Akquise-Rufnummer für Proaktiv Netzwerken

### Hintergrund

- Marina möchte für die Telefonakquise **Proaktiv Netzwerken** (Alexander Wilhelm, „die Wilhelms“) nutzen.
- Die Vollnhals ist dort direkter Kunde und überlässt uns 50 % des Volumens.
- Proaktiv Netzwerken ruft in unserem Namen an und zeigt dabei eine alkitronic-Nummer an. Rückrufe auf diese Nummer sollen dauerhaft auf ihren Anrufbeantworter weitergeleitet werden: **+49 9123 980859**.
- Asana: [Marina Akquise](https://app.asana.com/1/1200260089531856/project/1219010714476165/task/1220735355201765)

### Entscheidungen

- **Eigene Rufnummer** nur für die Akquise, nicht die Zentrale und keine bestehende Durchwahl. Gründe: Eine dauerhafte Weiterleitung würde sonst auch normale Anrufe umleiten. Außerdem lässt sich die Nummer nach Ende der Akquise einfach abschalten. Kreiti: „Es soll so wie bei Vollnhals laufen, hier haben die Wilhelms auch eine eigene Telefonnummer. Bei Rückrufen bekommen die auch diese direkt.“
- **Umsetzung durch MCS.** MCS hat dasselbe schon für die Vollnhals eingerichtet. Die Beauftragung ging am 2026-11-26 per Mail an MCS.
- Vorgeschlagene technische Umsetzung: ein Ressourcenkonto mit automatischer Telefonzentrale (Auto Attendant), die immer an die externe Nummer weiterleitet. Wie MCS es tatsächlich umsetzt, ist offen.

### Rechtliches (Rücksprache Tobi, Kreiti)

- Laut Tobi ist das Rechtliche bereits über die Vollnhals geklärt.
- AVV und TOMs hat Kreiti am 2026-11-26 unterschrieben an Proaktiv Netzwerken zurückgeschickt.
- Hinweise aus der Mail an Kreiti: § 120 TKG (Anzeige einer fremden Nummer nur mit Nutzungsrecht), § 7 UWG (Kaltakquise bei Firmen nur bei vermutetem Interesse), Kosten für weitergeleitete Rückrufe (relevant bei Auslandsgesprächen).

### Offene Punkte

- [ ] MCS-Rückmeldung: Welche Rufnummer, wie umgesetzt, Lizenzen/laufende Kosten, Termin
- [ ] Schriftliche Erlaubnis zur Anzeige der Nummer (§ 120 TKG) an Proaktiv Netzwerken: durch AVV/Vollnhals abgedeckt oder separat bestätigen?
- [ ] Rufnummer an Marina und Alexander Wilhelm weitergeben
- [ ] Nach Einrichtung testen: Weiterleitung kommt an, welche Nummer sieht Proaktiv Netzwerken
- [ ] Nach Einrichtung in alkiINFRA nachtragen (Rufnummer, Ressourcenkonto, @teams)
- [ ] Anbindung von Teams ans Telefonnetz bei MCS erfragen und dokumentieren
