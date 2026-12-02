---
title: Briefing Philipp Dorn Termin 02.12.2026
datum: 2026-12-02
autor: Kaylee Sachs (IT)
status: Briefing
tags: [briefing, vollnhals, sharepoint, datenaustausch]
---

# Briefing Philipp Dorn Termin - 02.12.2026

Zeitraum/Grundlage: Ersttermin mit Phil, 10:30–11:00 („Absprechen Ersatzteilordner für Vollnhals“, kleiner Besprechungsraum/Teams). Quellen: Mail von Kreiti vom 01.12. (11:49), eigene Mail an Phil vom 01.12., [[Datenaustausch Vollnhals]], [[Netzlaufwerke Berechtigungen und Audit]], [[Christoph Schmid Termin 2026-11-30 Protokoll]], alkiINFRA (Azure DevOps, SolidWorks), Asana.

> [!summary] Auf einen Blick
> - Vollnhals (Michel) soll an `I:\Technik\SolidWorksKonstruktion\Ersatzteile` und Phils Entwicklungsbereich `I:\Technik` kommen (Vorschlag Kreiti).
> - Haltung IT: kein direkter Netzlaufwerkzugriff für Vollnhals, stattdessen SharePoint mit Gastzugang.
> - Ziel des Termins: Phils Arbeitsweise und den echten Bedarf von Vollnhals verstehen.
> - Entscheidung: Phils Bereich als SharePoint-Pilot – jetzt oder erst nur ein Austauschordner?
> - Nebenbei, falls Zeit: Claude-Zugriff für Roland und Azure DevOps/Quellcode (Phil ist Ansprechpartner).

## 1. Datenaustausch mit Vollnhals (Ersatzteilordner)
- [ ] Anlass kurz einordnen: Kreiti möchte Michel Zugriff auf `I:\Technik\SolidWorksKonstruktion\Ersatzteile` und `I:\Technik` geben → [[Datenaustausch Vollnhals]]
→ Notizen:
- [ ] Warum kein direkter Laufwerkzugriff: Vollnhals hat eigene Sicherheitsstandards, SMB über VPN ins LAN wäre ein Einfallstor (Ransomware), Berechtigungen auf den Laufwerken sind noch nicht sauber getrennt → [[Netzlaufwerke Berechtigungen und Audit]]
→ Notizen:
- [ ] Phils Prozess: Wofür nutzt er `I:\Technik` und den Ordner Ersatzteile? Wer arbeitet dort noch?
→ Notizen:
- [ ] Bedarf Vollnhals: nur Lesen oder auch Ablegen? Welche Dateitypen (STEP, PDF, Einzelteile, Baugruppen)? Welche Ordner genau? Wie oft?
→ Notizen:
- [ ] Arbeitet Phil mit SolidWorks-Baugruppen direkt vom Laufwerk (Referenzen, absolute Pfade)? Baugruppen vertragen OneDrive-Sync nicht immer gut, Einzeldateien sind unkritisch.
→ Notizen:
- [ ] Entscheidung: Ganzer Bereich `I:\Technik` als Pilot nach SharePoint – oder zunächst nur eine Austausch-Bibliothek für Vollnhals (Gastzugang für Michel, MFA, Protokollierung)?
→ Notizen:
- [ ] Wer pflegt den Austausch auf alkitronic-Seite (wer legt Dateien ab, wer räumt auf)? Ansprechpartner bei Vollnhals: Michel.
→ Notizen:
- [ ] Nächste Schritte: Bedarf mit Michel abstimmen, Rückmeldung an Kreiti mit Lösungsvorschlag
→ Notizen:

## 2. Claude-Zugriff für Roland
- [ ] Laut Termin mit Christoph (30.11.) soll Rolands Anfrage nach Claude mit Phil geklärt werden (fällig 01.12., noch offen). Braucht Roland Claude, wofür? Grundsatz: eine Person, ein KI-Tool (Copilot oder Claude). → [[Claude Team Härtung]]
→ Notizen:

## 3. Azure DevOps und Quellcode (falls Zeit)
- [ ] Phil und Zeljko nutzen Azure DevOps. Offen: Welche Organisation(en), wem gehören sie (alkitronic-Tenant oder Gofore), wer ist Admin? → [alkiINFRA: Azure DevOps](https://infra.internal.alkitronic.com/#/app/azure-devops?expand=detail)
→ Notizen:
- [ ] Welche Projekte/Repos liegen dort, gibt es weitere Orte für Quellcode (lokale Laufwerke, GitHub, Dienstleister)?
→ Notizen:
- [ ] Ggf. nur Folgetermin mit Phil und Zeljko vereinbaren
→ Notizen:

# Notizen

- 
