---
title: Protokoll IT Jour Fixe 03.12.2026
datum: 2026-12-03
autor: Kaylee Sachs (IT)
status: Protokoll
tags: [jour-fixe, protokoll]
---

# Protokoll IT Jour Fixe – 03.12.2026

Teilnehmende: Kaylee, Alex, Andi (weitere Teilnehmende sind in der Mitschrift nicht vermerkt). Vorbereitung und Mitschrift: [[Jour Fixe 2026-12-03 Briefing]]. Vorheriger Termin: [[Jour Fixe 2026-11-26 Protokoll]].

> [!success] Entscheidungen
> Mit Alex konnte diesmal entschieden werden: **IT-Fahrplan mitgetragen, Entzug der lokalen Adminrechte freigegeben, Backup-Härtung freigegeben, Monitoring (Zabbix) freigegeben, KI-Richtlinie freigegeben.**

## Ergebnisse

### Entscheidungen der Geschäftsführung
- **IT-Fahrplan:** Alex stimmt zu, der Fahrplan passt für ihn. Der regelmäßige 1:1 Kaylee–Alex kam nicht zur Sprache. → [[IT-Fahrplan]]
- **Lokale Adminrechte: Entzug freigegeben.** → [[Lokale Admins und LAPS]]
- **Backup bei MCS härten: freigegeben.** Die Einzelheiten werden nach dem Termin geklärt. → [[Backup und Notfallplan]]
- **Monitoring (Zabbix): freigegeben.** → [[Monitoring]]
- **CyberRisikoCheck:** Gleicher Stand wie zuvor. Die Einladung an MCS erfolgt direkt im Anschluss an den Termin. → [[CyberRisikoCheck]]
- **Cyberversicherung (neuer Domain-Scan durch DVM)** und **Priorisierung der OKR-Projekte Customer Service** wurden nicht angesprochen und bleiben offen.

### KI: Claude, Copilot, Richtlinie
- Keine Einwände gegen die Claude-Organisation (Rollen, SSO, Lizenzen auf Antrag), den Microsoft-365-Connector für alle (nur lesend), den Grundsatz „eine Person, ein KI-Tool“ und den Umzug privater Konten ins Firmenkonto. → [[Claude Team Härtung]]
- **Der Weg zum ChatGPT-Verbot ist abgesegnet** (Umfrage, Umzug der Nutzer, danach Netzwerksperre). **Die Auswertung der KI-Umfrage übernimmt Kaylee** für das Team-Meeting am Mo 07.12. → [[KI-Richtlinie]]
- **KI-Richtlinie freigegeben.**
- Ein regelmäßiges KI-Treffen wurde erwähnt, entschieden wurde dazu nichts.

### Norizon (Servicefalldokumentation)
- Laut Andi kostet Norizon **5.000 € einmalig**. alkitronic bekommt den Quellcode, Norizon richtet es lokal bei uns ein. Spätere Anpassungen und Updates übernimmt Norizon im Rahmen von „Fair Use“.
- Ein Eigenbau wäre im Vergleich unwirtschaftlich.
- **Der Kauf ist noch nicht freigegeben**, die Richtung geht aber dahin.

### Weitere Themen
- **Digitalisierung der Auftragsabwicklung** (weg von analogen Listen): Großes Anliegen von Andi und Alex. Eine Lösung mit Power Automate oder eine eigene Software wäre jeweils in etwa einer Woche denkbar. Zuerst abwarten: SAGE in Kombination mit der neuen Reparaturverwaltung hat ein Feature mit demselben Ergebnis (nicht in genau dieser Form). Andi spricht es beim nächsten OKR an, dann wird weiterverfolgt.
- **MDM-Alternativen zu Intune** (Anregung aus Christophs Bekanntenkreis): Laut IT nur dann neu bewerten, wenn bei Microsoft konkret etwas fehlt (siehe Nachbetrachtung).
- **Microsoft-Lizenzen:** Alex nennt Wege, Lizenzen über Drittanbieter in größerer Menge zu beziehen, das könnte günstiger werden. Er kommt mit Informationen auf die IT zu (für die Lizenzbereinigung).
- **Backup:** erwähnt, Klärung nach dem Termin.
- **Hardware:** Susanne hat die neuen Bildschirme, der alte Bildschirm steht wieder im Serverraum.

### Nicht angesprochen
- HubSpot–Sage-Integration (alle Punkte), Tablets für die Werkstatt, Datenaustausch Vollnhals, WAF vor Website/Shop, die Kurzmeldungen zur Infrastruktur (USV, Klingelanlage, Starke DMS/DATEV, Bitdefender, Bitwarden) und die Themen von Andi (Gofore, alkiAGENT, Telefon-KI).

## Aufgaben
- [ ] CyberRisikoCheck: MCS einladen, direkt nach dem Termin (Kaylee)
- [ ] KI: Umfrage auswerten und im Team-Meeting am 07.12. präsentieren (Kaylee)
- [ ] Backup: Härtung (Verschlüsselung, unveränderbare Cloud-Kopie) klären und bei MCS beauftragen (Kaylee)
- [ ] Lokale Adminrechte: Umsetzung gemäß Plan starten, mit der UAC-Abfrage per Gruppenrichtlinie (Kaylee)
- [ ] Monitoring: Einführung von Zabbix beginnen (Kaylee)
- [ ] Microsoft-Lizenzen: Informationen zur Lizenzierung über Drittanbieter liefern (Alex)
- [ ] Auftragsabwicklung: Digitalisierung beim nächsten OKR ansprechen (Andi)

## Nachbetrachtung (IT, nach dem Termin)

**1. Intune ist nicht automatisch kostenlos.** Im Termin wurde gesagt, Intune sei für uns kostenlos, weil wir schon bei Microsoft sind. Nach dem Stand vom 26.11. ist Intune nur in Business Premium enthalten, nicht in E3 (siehe [[Jour Fixe 2026-11-26 Briefing]], [[Werkstatt Tablets]]). Ob Intune ohne Zusatzkosten nutzbar ist, hängt also von der Lizenz ab. Deshalb steht die Lizenzumstellung im IT-Fahrplan vor Intune.
- [ ] Intune: Prüfen, welche Lizenzen heute vorhanden sind und was die Umstellung kostet, bevor Intune als „kostenlos“ gilt (Kaylee)

**2. Norizon lokal betreiben heißt: Betrieb und Datenschutz liegen bei uns.** Die bisherige Einschätzung der IT war, mit Norizon bis zur neuen Reparaturverwaltung zu überbrücken. Mit Quellcode und lokaler Einrichtung kommen Fragen dazu, die ein reiner Mietdienst nicht hat: Wo läuft es, wer pflegt es, wie weit reicht „Fair Use“ bei Updates, bleibt der KI-Teil bei Norizon oder auch bei uns (Datenschutz, Unterauftragnehmer). Das ist eine Einschätzung der IT und nicht im Termin besprochen.
- [ ] Norizon: Vor der Kaufentscheidung Betrieb, Updates im Fair-Use-Rahmen, Datenhaltung und KI-Anbieter klären (Kaylee / Andi)
