---
title: Übersicht IT-Security
datum: 2026-11-23
autor: Kaylee Sachs (IT)
status: Startseite – von Hand gepflegt
tags: [it-security, übersicht]
---

# Übersicht IT-Security

Startseite des Vaults. Hier stehen alle Themen mit Status und die geplante Reihenfolge. Details und offene Punkte (`- [ ] TODO`, `- [ ] ISSUE`) stehen in den einzelnen Notizen.

> [!danger] Höchste Priorität
> [[Lokale Admins und LAPS]]: Alle Benutzer sind lokale Admins, gemeinsames lokales Admin-Konto `sysadmin`, LAPS nicht aktiv.

## Ablage

| Ordner | Inhalt |
|---|---|
| `Themen/<Bereich>/` | Eine Notiz pro Thema oder Projekt (Planung, SOLL, offene Punkte). Status im Frontmatter. |
| `Anleitungen/` | Betriebshandbücher und Schritt-für-Schritt-Anleitungen |
| `Mitschriften/` | Briefings, Protokolle, Termine (Dateiname mit Datum) |
| `Anhänge/` | PDFs und andere Dateien, Unterordner pro Thema |
| `Skripte/` | Skripte und deren Ausgaben |
| `Archiv/` | Abgeschlossene oder verworfene Themen |

Neue Themen bekommen eine eigene Notiz im passenden Bereich, nicht einen Abschnitt in einer Sammelnotiz. Ist ein Thema abgeschlossen oder verworfen, wandert es nach `Archiv/`. Links bleiben dabei gültig, weil Obsidian sie über den Dateinamen auflöst.

## Themen nach Bereich

### Identität & Zugriff

| Notiz | Status |
|---|---|
| [[Lokale Admins und LAPS]] | In Klärung – höchste Priorität |
| [[Netzlaufwerke Berechtigungen und Audit]] | Idee – Bestandsaufnahme offen |
| [[Passwort Manager]] | Angenommen (2026-11-03) |
| [[Passwort-Rotation Altlisten]] | Neu – Umfang wird erhoben |
| [[RDP Single Sign-On Terminal01]] | Idee, umsetzbar |

### Endgeräte

| Notiz | Status |
|---|---|
| [[MDM Anbietervergleich]] | Entschieden – Intune (Jour Fixe 2026-11-19) |
| [[Prüfboxen Werkstatt]] | Planung |
| [[Werkstatt Tablets]] | Planung |

### Netzwerk

| Notiz | Status |
|---|---|
| [[WLAN und Privatgeräte]] | Idee – Bestandsaufnahme Crew-WLAN offen |

### Server & Dienste

| Notiz | Status |
|---|---|
| [[Activepieces]] | Test – Vergleich mit n8n |
| [[Caddy Reverse Proxy]] | In Betrieb |
| [[Monitoring]] | Entwurf – Toolentscheidung offen (Cloud vs. On-Prem) |
| [[n8n]] | Test – Entscheidung über Produktivbetrieb offen |
| [[PKI step-ca]] | In Betrieb |
| [[RDS-Lizenzierung Terminal01]] | Geprüft, ein Punkt offen |
| [[RemoteApp SAGE]] | Idee, Test ausstehend |
| [[USV Stromversorgung]] | In Umsetzung – USV angeschlossen, PowerChute und Zugangsdaten offen |

### M365 & Mail

| Notiz | Status |
|---|---|
| [[E-Mail-Sicherheit SPF DKIM DMARC]] | Idee – erster Schritt: DNS-Einträge prüfen |
| [[M365 Lizenzbereinigung]] | Entwurf, nachgelagert zu [[Passwort Manager]] |

### Notfall & Backup

| Notiz | Status |
|---|---|
| [[Backup und Notfallplan]] | In Klärung mit MCS |

### KI

| Notiz | Status |
|---|---|
| [[Claude Team Härtung]] | Plan, umsetzbar |
| [[Claude Wissensdatenbank]] | Bewertung – Entscheidung offen |
| [[KI-Richtlinie]] | Idee |
| [[Servicefalldokumentation KI]] | Idee – Bewertung, nicht entschieden |

### Compliance

| Notiz | Status |
|---|---|
| [[CyberRisikoCheck]] | Entschieden – wird durchgeführt (Jour Fixe 2026-11-19) |

## Vorschlag Reihenfolge

Stand Onboarding (2026-10-20), mit Links auf die neuen Notizen. Erledigtes ist vermerkt.

1. **Schnell und günstig:** DMARC/SPF prüfen ([[E-Mail-Sicherheit SPF DKIM DMARC]]), Fragen zu Backup und lokalem Admin an MCS ([[Backup und Notfallplan]], [[Lokale Admins und LAPS]]; im MCS-Termin 2026-11-19 größtenteils beantwortet), Aushang Notfallkarte ([[Backup und Notfallplan]]), [[KI-Richtlinie]].
2. **Nach dem Passwortmanager:** Windows LAPS ([[Lokale Admins und LAPS]]), WLAN-Umbau inkl. Firmengerät für QA-Fotos ([[WLAN und Privatgeräte]]).
3. **Größer:** Berechtigungskonzept Laufwerke mit Audit ([[Netzlaufwerke Berechtigungen und Audit]]), Desasterplan ([[Backup und Notfallplan]]).
4. **Mit der Lizenzumstellung:** Defender for Office 365 ([[E-Mail-Sicherheit SPF DKIM DMARC]], [[M365 Lizenzbereinigung]]), MDM-Entscheidung ([[MDM Anbietervergleich]], entschieden: Intune, Jour Fixe 2026-11-19).

## Archiv

- [[Offene Themen Onboarding]]: Herkunft der Themen aus dem Onboarding (2026-10-01), seit 2026-11-23 aufgeteilt.
