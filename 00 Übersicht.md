---
title: Übersicht IT-Security
datum: 2026-11-23
autor: Kaylee Sachs (IT)
status: Startseite – Status automatisch (Dataview), offene Punkte in [[Offene Punkte]]
tags: [it-security, übersicht]
---

# Übersicht IT-Security

Startseite des Vaults. Hier stehen alle Themen mit Status und die geplante Reihenfolge. Die offenen Punkte aus allen Notizen sammelt [[Offene Punkte]]. Die großen geplanten Veränderungen stehen im [[IT-Fahrplan]].

> [!danger] Höchste Priorität
> [[Lokale Admins und LAPS]]: Alle Benutzer sind lokale Admins, gemeinsames lokales Admin-Konto `sysadmin`, LAPS nicht aktiv.

## Themen nach Bereich

Wird automatisch aus dem Frontmatter (`status`) der Notizen unter `Themen/` erzeugt (Plugin Dataview). „Offen“ zählt die nicht abgehakten Checkboxen der Notiz.

```dataview
TABLE WITHOUT ID
  replace(file.folder, "Themen/", "") AS "Bereich",
  file.link AS "Notiz",
  status AS "Status",
  length(filter(file.tasks, (t) => !t.completed)) AS "Offen"
FROM "Themen"
SORT file.folder ASC, file.name ASC
```
## Ablage

| Ordner              | Inhalt                                                                                   |
| ------------------- | ---------------------------------------------------------------------------------------- |
| `Themen/<Bereich>/` | Eine Notiz pro Thema oder Projekt (Planung, SOLL, offene Punkte). Status im Frontmatter. |
| `Anleitungen/`      | Betriebshandbücher und Schritt-für-Schritt-Anleitungen                                   |
| `Mitschriften/`     | Briefings, Protokolle, Termine (Dateiname mit Datum)                                     |
| `Anhänge/`          | PDFs und andere Dateien, Unterordner pro Thema                                           |
| `Skripte/`          | Skripte und deren Ausgaben                                                               |
| `Archiv/`           | Abgeschlossene oder verworfene Themen                                                    |

Neue Themen bekommen eine eigene Notiz im passenden Bereich, nicht einen Abschnitt in einer Sammelnotiz. Ist ein Thema abgeschlossen oder verworfen, wandert es nach `Archiv/`. Links bleiben dabei gültig, weil Obsidian sie über den Dateinamen auflöst.

## Konventionen

- **Status** steht im Frontmatter jeder Themen-Notiz und erscheint automatisch oben in der Tabelle.
- **Offene Punkte** sind Checkboxen (`- [ ] …`) direkt in der Themen-Notiz. Gesammelt werden sie mit dem Plugin Tasks in [[Offene Punkte]].
- **Fälligkeit** nur bei Bedarf: `📅 2026-12-15` an die Zeile hängen (Befehl „Tasks: Create or edit task“ hilft). Prioritäten und wiederkehrende Aufgaben nutzen wir nicht; Wiederkehrendes gehört nach Asana oder in den Kalender.

## Vorschlag Reihenfolge

Stand Onboarding (2026-10-20), mit Links auf die neuen Notizen. Erledigtes ist vermerkt.

1. **Schnell und günstig:** DMARC/SPF prüfen ([[E-Mail-Sicherheit SPF DKIM DMARC]]), Fragen zu Backup und lokalem Admin an MCS ([[Backup und Notfallplan]], [[Lokale Admins und LAPS]]; im MCS-Termin 2026-11-19 größtenteils beantwortet), Aushang Notfallkarte ([[Backup und Notfallplan]]), [[KI-Richtlinie]].
2. **Nach dem Passwortmanager:** Windows LAPS ([[Lokale Admins und LAPS]]), WLAN-Umbau inkl. Firmengerät für QA-Fotos ([[WLAN und Privatgeräte]]).
3. **Größer:** Berechtigungskonzept Laufwerke mit Audit ([[Netzlaufwerke Berechtigungen und Audit]]), Desasterplan ([[Backup und Notfallplan]]).
4. **Mit der Lizenzumstellung:** Defender for Office 365 ([[E-Mail-Sicherheit SPF DKIM DMARC]], [[M365 Lizenzbereinigung]]), MDM-Entscheidung ([[MDM Anbietervergleich]], entschieden: Intune, Jour Fixe 2026-11-19).

## Archiv

- [[Offene Themen Onboarding]]: Herkunft der Themen aus dem Onboarding (2026-10-01), seit 2026-11-23 aufgeteilt.
