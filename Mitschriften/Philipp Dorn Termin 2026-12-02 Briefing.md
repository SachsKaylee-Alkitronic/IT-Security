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
- [x] Anlass kurz einordnen: Kreiti möchte Michel Zugriff auf `I:\Technik\SolidWorksKonstruktion\Ersatzteile` und `I:\Technik` geben → [[Datenaustausch Vollnhals]] ✅ 2026-12-02
→ Notizen: Ist eingeordnet
- [x] Warum kein direkter Laufwerkzugriff: Vollnhals hat eigene Sicherheitsstandards, SMB über VPN ins LAN wäre ein Einfallstor (Ransomware), Berechtigungen auf den Laufwerken sind noch nicht sauber getrennt → [[Netzlaufwerke Berechtigungen und Audit]] ✅ 2026-12-02
→ Notizen: Wurde erwähnt
- [x] Phils Prozess: Wofür nutzt er `I:\Technik` und den Ordner Ersatzteile? Wer arbeitet dort noch? ✅ 2026-12-02
→ Notizen: Solidworks Projektdateien. Aktuell läuft der Austausch mit Michel via OneDrive -> Er lädt Dateien rein, kopiert den Link, sendet diesen Michel via Mail -> Michel lädt es runter, arbeitet lokal -> lädt es wieder in OneDrive -> sendet Link zurück -> großer Aufwand, doppelte Pflege von Verzeichnisstruktur, worin Michel anders als Phil nicht so geübt ist
- [x] Bedarf Vollnhals: nur Lesen oder auch Ablegen? Welche Dateitypen (STEP, PDF, Einzelteile, Baugruppen)? Welche Ordner genau? Wie oft? ✅ 2026-12-02
→ Notizen: Beides, Primär Solidworks Dateien & co, aber auch teils Dokus
- [x] Arbeitet Phil mit SolidWorks-Baugruppen direkt vom Laufwerk (Referenzen, absolute Pfade)? Baugruppen vertragen OneDrive-Sync nicht immer gut, Einzeldateien sind unkritisch. ✅ 2026-12-02
→ Notizen: Direkt auf Netzlaufwerk, eine einfache Datei in OneDrive getestet, hier hat es geklappt, aber die Probleme werden denke ich nicht immer auftreten
- [x] Entscheidung: Ganzer Bereich `I:\Technik` als Pilot nach SharePoint – oder zunächst nur eine Austausch-Bibliothek für Vollnhals (Gastzugang für Michel, MFA, Protokollierung)? ✅ 2026-12-02
→ Notizen: Stand IT: Ein Austausch Sharepoint den man sowohl bei Phil als auch Michel (geht das bei externen?, Vollnhals ist nicht in unserer Entra Struktur) im OneDrive einbinden kann wäre das beste.
- [x] Wer pflegt den Austausch auf alkitronic-Seite (wer legt Dateien ab, wer räumt auf)? Ansprechpartner bei Vollnhals: Michel. ✅ 2026-12-02
→ Notizen: Phil
- [x] Nächste Schritte: Bedarf mit Michel abstimmen, Rückmeldung an Kreiti mit Lösungsvorschlag ✅ 2026-12-02
→ Notizen: Ausstehend

## 2. Claude-Zugriff für Roland
- [x] Laut Termin mit Christoph (30.11.) soll Rolands Anfrage nach Claude mit Phil geklärt werden (fällig 01.12., noch offen). Braucht Roland Claude, wofür? Grundsatz: eine Person, ein KI-Tool (Copilot oder Claude). → [[Claude Team Härtung]] ✅ 2026-12-02
→ Notizen: Er bekommt Claude

## 3. Azure DevOps und Quellcode (falls Zeit)
- [x] Phil und Zeljko nutzen Azure DevOps. Offen: Welche Organisation(en), wem gehören sie (alkitronic-Tenant oder Gofore), wer ist Admin? → [alkiINFRA: Azure DevOps](https://infra.internal.alkitronic.com/#/app/azure-devops?expand=detail) ✅ 2026-12-02
→ Notizen: Zeljko fragen
- [x] Welche Projekte/Repos liegen dort, gibt es weitere Orte für Quellcode (lokale Laufwerke, GitHub, Dienstleister)? ✅ 2026-12-02
→ Notizen: Unbekannt, Zeljko fragen
- [x] Ggf. nur Folgetermin mit Phil und Zeljko vereinbaren ✅ 2026-12-02
→ Notizen: Ausstehend

# Notizen

- Es hat sich herausgestellt dass Phil ebenfalls eine private Claude Lizenz hat -> Er muss auf Firmenkonto umstellen -> Fazit für mich: Sperre bald umsetzen
- Phil hat gefragt on Claude komplett autonom für ihn arbeiten kann
	- Kaylee: Nein, aber es kann sehr viel übernehmen mit den Integrationen (MS365, Asana, etc) die wir haben. Auch Anbindung an IT-Doku wäre z.B. mit alkiINFRA möglich. Nur Zugriff auf Produktwissen ist aktuell auf den alkiAGENT beschränkt, hier warten wir auf GoFore.
- Phil meinte das würde ihm nicht reichen, der Agent muss auch Mails versenden können
	- Kaylee: Lege erstmal los, bisher ist noch keine Verknüpfung verknüpft. Wenn Du tatsächlich wiederholt an Limitationen stößt kann man sich es nochmal anschauen
- Phil meint dass er ja gar nicht Wissen kann wenn er an Limits stößt da er sich nicht gut genau auskennt / der Agent nicht weiß was er nicht kann
	- Kaylee: Angebot ihm eine Liste aller gesperrten Tools zukommen zu lassen inkl. einem Prompt für einen global Systemprompt dass Claude anmerken und begründen soll wenn ein Tool fehlt dass den Arbeitsablauf erheblich erleichtern kann
- Kaylee: Ultimativ ist aber nicht das Ziel bei uns den Menschen aus der Kommunitation komplett herauszunehmen.
	- Nahezu jeder E-Mail Entwurf den Claude bisher bei mir angelegt hat habe ich nachgebessert. 
	- Die KI kann nie verantwortlich sein. Wenn sie z.B. versehentlich eine Datenpanne verursacht, Geheimnisse rausgibt, etc steht der Mensch dahinter am Ende in der Verantwortung.
	- Ebenfalls ist unser Anspruch als Firma den Menschen an erster Stelle zu setzen. Wenn wir uns intern oder gegenüber den Kunden nur mit KI Kommunizieren geht das verloren.
- Phil: Eventuell Gruppe für Poweruser die alles ohne Einschränkungen dürfen?
	- Kalyee: A) Geht wahrscheinlich mit Team Plan nicht B) Nicht im Sinne der Firma C) Macht wenig Sinn wenn man noch keinen Use Case dafür hat
- Phil: Kann man autonome Agenten anlegen die untereinander reden?
	- Kaylee: Jein. In Claude Code wird oft mit Subagents gearbeitet, es gibt auch Schedules Tasks (z.B. meine Morgen und Abendbriefings) und man kann auch lang laufende Rechercheaufgaben erstellen. Ob man permanent laufende Agents machen kann weiß ich nicht, braucht auch erstmal ein Use-Case
	- Phil: Als Projektmanager für ein Unterprojekt dass alles in diesem Managt und nur mit Ergebnissen/Entscheidungen auf ihn zurückgreift/meldet
- Verbleib: Phil legt jetzt erstmal los, Kaylee erstellt die Liste an gesperrten Tools, Plan regelmäßig in der Firma ein KI Meeting zu organisieren in dem man Anläufe teilen kann