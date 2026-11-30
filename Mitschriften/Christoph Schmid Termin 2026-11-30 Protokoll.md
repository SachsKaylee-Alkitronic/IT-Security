---
title: Protokoll Termin Christoph Schmid 30.11.2026
datum: 2026-11-30
autor: Kaylee Sachs (IT)
status: Protokoll
tags: [protokoll, claude, ki-richtlinie, bitdefender, übergabe, quellcode]
---

# Protokoll Termin Christoph Schmid – 30.11.2026

Vorbereitung und Mitschrift: [[Christoph Schmid Termin 2026-11-30 Briefing]]. Vorheriger Termin: [[Christoph Schmid Termin 2026-11-24 Protokoll]].

## Ergebnisse

### Claude: Rollen, Zweitkonten, SSO
- **Primary Owner an Christoph übertragen**, Kaylee bleibt Owner. Alle übrigen sind User.
- **Privates Zweitkonto:** Betroffen ist Christoph selbst. Er zieht alles ins Team-Konto um, sein privates Abo ist bereits gekündigt. Das Konto kann ab **Montag, 07.12.** gesperrt werden.
- **SSO über Entra wird erzwungen.** Nicht jeder soll dadurch sofort eine Bezahllizenz bekommen.
- Wunsch: Gelegenheitsnutzer nach Verbrauch abrechnen (z. B. Budget von X € zu API-Preisen als Obergrenze; wer es regelmäßig ausschöpft, bekommt eine reguläre Lizenz). Ergebnis der Nachrecherche siehe unten.

### Claude: Lizenzen und Integrationen
- **Eine Person, ein KI-Tool:** entweder Copilot oder Claude, nicht beides. Keine ChatGPT-Lizenzen oder andere Anbieter.
- Anfragen:
  - Roland (Claude): Phil fragen, Termin am 01.12.
  - Jenny (Copilot): Es sind keine Copilot-Lizenzen mehr frei.
  - Martin (Claude): Er hat bereits Copilot.
  - Tatjana (Claude): Braucht zuerst eine KI-Strategie für sich (was will sie machen?). Ein Termin steht bereits.
- **Lizenzen werden beantragt.** Die bestehende KI-Schulung entspricht nicht mehr dem IST-Stand (Claude ist darin ganz untersagt, Copilot kommt nur über alkiAGENT vor).
- **Gewünschte Integrationen:** Microsoft 365, HubSpot, Asana, TradingView MCP, alkiINFRA, Microsoft Learn.
- **Nutzungsprüfung:** Christoph und Kaylee in einem Regeltermin **alle 2 Monate**, Christoph organisiert ihn.
- **Es gibt keinen Betriebsrat.**

### Microsoft-365-Connector
- **Wird für alle erlaubt.** Die Leute nutzen Claude bereits über die Add-Ins in M365.
- **Nur lesend.** Schreibrechte, falls möglich, nur nach Genehmigung.
- Die Entra-Zustimmung erteilt und die Einschränkungen richtet **Kaylee** ein.

### KI-Richtlinie
- **Datenregeln gemäß Tabelle im Briefing** (Öffentlich/Intern/Vertraulich in Claude Team; personenbezogene und streng vertrauliche Daten nicht ohne Freigabe Datenschutz; private Konten nur für öffentliche Daten).
- **ChatGPT wird verboten.** Weg dahin:
  1. Bis zum Team-Meeting am **Montag, 07.12.** die KI-Umfrage (KI-Nutzung aller Mitarbeitenden) auswerten und präsentieren.
  2. Mitarbeitende auffordern, sich bei Christoph oder Kaylee zu melden, um auf Copilot oder Claude umzuziehen. Wer ein bezahltes ChatGPT-Abo hat, kommt zuerst.
  3. Danach **Netzwerksperre** für alle KI-Anbieter außer Claude und Copilot, mit Weiterleitung auf eine Hinweisseite (nicht mehr erlaubt, so bekommt man eine KI-Lizenz).
- **Private Konten für Firmendaten sind verboten**, die Firmenadresse wird nicht für private KI-Konten genutzt.
- **Datenschutz:** Kaylee spricht Kreiti an.
- **Schulung:** existiert bereits und erklärt die Grundlagen rechtskonform. Die Auflistung, wie KI bei alkitronic genutzt wird, ist veraltet; agentisches Arbeiten fehlt ganz.
- **Freigabe:** Verantwortlich ist **Andreas Breu**. Termin mit ihm erst nach dem Team-Meeting, in dem der Plan vorgestellt wird.

### „Ask alki Technik“ und Connectoren
- **„Ask alki Technik“ bleibt deaktiviert.** Die Wissensbasis der Firma ist alkiAGENT. Eine Claude-Anbindung an alkiAGENT wäre denkbar, dafür wird auf Gofore gewartet (OpenAI-Zugangsdaten usw.).
- **Connector-Vorschlag angenommen**, mit zwei Änderungen: **TradingView MCP bleibt** (wird vom Controlling genutzt), der **Microsoft-365-Connector kommt hinzu**.
- **Atlassian:** Herkunft unbekannt. alkitronic nutzt kein Atlassian → **entfernen**.

### Bitdefender
- Rückmeldung von MCS zum eigenen Admin-Konto steht aus → Nachfrage am **Freitag, 04.12.**
- Geräteübersicht nicht besprochen.

### Übergabe
- Folgetermin ausstehend. Die **Key-User-Umfrage** sollte vorangetrieben werden.
- **AVV Power Partners:** Christoph prüft das.
- **Zweitkonto `cs@`** wird von Christoph weiter genutzt.

### Quellcode und Entwicklung
- Wo der Quellcode liegt und wofür Azure DevOps genutzt wird, ist unbekannt. **Phil oder Zeljko** nutzen es und sind die Ansprechpartner.
- **Gofore-Konten** (`gofore@`, `gofore2@`, `gofore3@`): gehören dem Dienstleister Gofore. Ob sie gebraucht werden und mit diesen Rechten, ist unbekannt. alkitronic ist in der Vergangenheit zu lax mit Rechten für Externe umgegangen.

### Nicht besprochen
- Die 2 unbekannten Laptops in Utes Büro (aus dem [[Christoph Schmid Termin 2026-11-24 Protokoll|Protokoll vom 24.11.]]).

## Nachrecherche (nach dem Termin)

### Abrechnung nach Verbrauch im Team-Plan
- Im **Team-Plan braucht jedes Mitglied einen Platz** (Standard oder Premium). Einen Platz ohne Grundgebühr mit reiner Abrechnung nach Verbrauch gibt es dort nicht.
- **Usage credits:** Erst wenn ein Mitglied das Kontingent seines Platzes aufgebraucht hat, wird weitere Nutzung zu API-Preisen abgerechnet. Owner kaufen das Guthaben vorab und können Obergrenzen für die Organisation, je Platztyp oder je Mitglied setzen (mit Spalte „MTD Spend“ je Nutzer).
- **Reine Abrechnung nach Verbrauch** gibt es nur im usage-based **Enterprise-Plan** (Grundgebühr pro Platz + Nutzung zu API-Preisen, Obergrenzen auch je Nutzer). Laut [[Claude Team Härtung#Bewertung Enterprise-Plan (Stand 10/2026)]] mindestens 20 Plätze – derzeit nicht wirtschaftlich.
- Alternative **API über die Claude Console** (Workspaces mit Ausgabenlimit): reine Verbrauchsabrechnung, aber ohne die Claude-App (kein Chat, Projekte, Cowork) – für Gelegenheitsnutzer ungeeignet.
- **Fazit:** Im Team-Plan bleibt der Hebel die Vergabe von Standard-Plätzen auf Antrag plus die Nutzungsprüfung alle 2 Monate. Ob sich das Verbrauchsmodell rechnet („was hätte es zu API-Preisen gekostet?“), lässt sich im Team-Plan nur grob abschätzen, weil der Spend-Export dort nur die usage credits enthält (nicht abschließend geprüft).

Quellen: [Manage usage credits for Team and seat-based Enterprise plans](https://support.claude.com/en/articles/12005970-extra-usage-for-team-and-enterprise-plans), [How am I billed for my Enterprise plan?](https://support.claude.com/en/articles/11526368-usage-based-enterprise-plans)

### AVV und TOMs von Anthropic
- Der **Data Processing Addendum (DPA)** ist Teil der Commercial Terms, die für den Team-Plan gelten; keine separate Unterschrift nötig.
- Er enthält **Schedule 2 „Technical and Organizational Measures“ (TOMs)**, die **EU-Standardvertragsklauseln** (Module 2 und 3, Schedule 3) und die **Liste der Unterauftragsverarbeiter** (Schedule 4, https://www.anthropic.com/subprocessors).
- Für Kunden aus dem EWR ist Vertragspartner **Anthropic Ireland, Limited**.
- → Unterlagen für Kreiti: [Data Processing Addendum](https://www.anthropic.com/legal/data-processing-addendum), [Commercial Terms](https://www.anthropic.com/legal/commercial-terms)

## Aufgaben

In den Themen-Notizen gepflegt (dort als Checkboxen):

| Aufgabe | Wer | Bis | Notiz |
|---|---|---|---|
| Christophs privates Claude-Konto sperren (nach seinem Umzug ins Team-Konto) | Kaylee | 07.12. | [[Claude Team Härtung]] |
| SSO-Erzwingung einrichten; Bereitstellung so, dass nicht jeder automatisch eine Lizenz bekommt | Kaylee | | [[Claude Team Härtung]] |
| Regeltermin Lizenzprüfung alle 2 Monate einrichten | Christoph | | [[Claude Team Härtung]] |
| M365-Connector: Entra-Zustimmung, nur lesend; prüfen, ob Schreibrechte pro Nutzer freigegeben werden können | Kaylee | | [[Claude Team Härtung]] |
| Connectoren gemäß Vorschlag deaktivieren (TradingView behalten), Atlassian entfernen, M365 hinzufügen | Kaylee | | [[Claude Team Härtung]] |
| KI-Umfrage auswerten und im Team-Meeting präsentieren | | 07.12. | [[KI-Richtlinie]] |
| Umzug der ChatGPT-Nutzer auf Copilot/Claude (bezahlte Abos zuerst), danach Netzwerksperre mit Hinweisseite | Christoph / Kaylee | | [[KI-Richtlinie]] |
| Kreiti einbinden (DPA, TOMs, Unterauftragsverarbeiter, VVT) | Kaylee | | [[KI-Richtlinie]] |
| KI-Schulung aktualisieren (Claude, Copilot, agentisches Arbeiten) | | | [[KI-Richtlinie]] |
| Antragsweg für KI-Lizenzen ausarbeiten | | | [[KI-Richtlinie]] |
| Termin mit Andreas Breu zur Freigabe der KI-Richtlinie (nach dem Team-Meeting) | Kaylee | | [[KI-Richtlinie]] |
| Gofore-Konten: Bedarf und Rechte prüfen | Kaylee | | [[M365 Lizenzbereinigung]] |

Ohne eigene Themen-Notiz:

- [ ] Roland: Claude-Zugriff mit Phil klären 📅 2026-12-01
→ Kaylee
- [ ] Bitdefender: bei MCS wegen eigenem, personalisiertem Admin-Konto nachfragen 📅 2026-12-04
→ Kaylee
- [ ] Bitdefender: Geräteübersicht (welche Geräte geschützt, seit wann war die Lizenz abgelaufen), Ergebnis in alkiINFRA
- [ ] Key-User-Umfrage vorantreiben (Voraussetzung für die anwendungsspezifische Übergabe)
- [ ] AVV Power Partners prüfen
→ Christoph
- [ ] Phil oder Zeljko zu Quellcode und Azure DevOps befragen (wo liegt der Code, wem gehört die Organisation, wer ist Admin)
→ Kaylee
- [ ] Die 2 unbekannten Laptops in Utes Büro identifizieren und in alkiINFRA erfassen (offen seit 24.11.)
→ Kaylee
