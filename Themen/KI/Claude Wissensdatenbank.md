---
title: Claude Wissensdatenbank
datum: 2026-10-19
autor: Kaylee Sachs (IT)
status: "Entschieden – bleibt deaktiviert (30.11.)"
tags: [it-security, claude, ki, datenschutz, dsgvo, m365, sharepoint]
---

# Claude Wissensdatenbank („Ask alki Technik“)

> [!summary] Kernaussage
> „Ask alki Technik“ ist die Firmensuche in Claude (Enterprise Search). Sie durchsucht die angebundenen M365-Quellen und antwortet mit Quellenangabe.
> **Technisch sauber gebaut:** Sie beachtet die Berechtigungen jedes Nutzers, und Anthropic baut keinen Index über die Firmendaten auf.
> **Aber:** Gefundene Inhalte werden in Claude-Chats in den USA **kopiert** und bleiben dort außerhalb der M365-Löschregeln. Im Team-Plan sind Löschung und Auskunft nach DSGVO nicht zentral möglich.
> **Empfehlung:** Mit einem kleinen Pilotkreis starten, **nur Dokumente** als Quelle, **nur Lesezugriff**. Vorher die SharePoint-Freigaben prüfen und den Datenschutzbeauftragten einbinden.

Siehe auch: [[Claude Team Härtung]]

## Funktion

- Ein vorkonfiguriertes Projekt in der linken Leiste der Claude-App. Bei der Einrichtung wird es von „Ask Your Org“ in „Ask alki Technik“ umbenannt.
- Im **Team-Plan enthalten** und standardmäßig eingeschaltet. Nutzbar erst, wenn ein **Owner die Einrichtung abschließt**. Abschalten: Organization settings → Capabilities → Disable.
- Bei der Einrichtung muss man mindestens einen Connector für **Dokumente** und einen für **Chats** anbinden, Mail ist optional.
- Läuft in Web und Desktop, **nicht in der Handy-App**. Die Abfragen zählen zum normalen Nutzungskontingent.
- Gedacht für schnelles Nachschlagen. Für längere Recherchen über mehrere Schritte gibt es die Funktion „Research“.

### Microsoft-365-Connector

| Punkt | Details |
|---|---|
| Lesezugriff | SharePoint und OneDrive, Outlook-Mail und -Kalender, Teams-Chats und -Kanäle, in denen der Nutzer Mitglied ist |
| Schreibzugriff (optional) | Mails senden, Termine ändern, Dateien schreiben, in Teams posten. Muss von den Admins zusätzlich freigegeben werden |
| Zustimmung | Ein **globaler Administrator in Entra ID** stimmt einmalig für den ganzen Tenant zu, zusätzlich gibt der Claude-Owner den Connector frei |
| Berechtigungen | Jeder meldet sich mit seinem eigenen M365-Konto an und sieht nur, was er in M365 sehen darf |
| Einschränkungen | **Keine Beschränkung auf einzelne SharePoint-Seiten** möglich (`Sites.Selected`). Nur das Hauptpostfach, nicht das Online-Archiv |

### Datenfluss

- **Keine Indexierung bei Anthropic:** Claude fragt die Daten bei jeder Frage live ab.
- **Aber:** Die gefundenen Ausschnitte bleiben **im jeweiligen Chat gespeichert**, bis der Chat gelöscht wird. Im Team-Plan gibt es dafür keine automatische Löschfrist.
- Markiert die Sicherheitsprüfung von Anthropic einen Chat, bleiben die Inhalte bis zu 2 Jahre bei Anthropic, Klassifizierungswerte bis zu 7 Jahre.
- Feedback-Daten werden 5 Jahre aufbewahrt. Das Feedback wird abgeschaltet, siehe [[Claude Team Härtung]].

## Datenschutz (DSGVO)

> [!warning] Keine Rechtsberatung
> Die folgende Bewertung muss der Datenschutzbeauftragte prüfen und bestätigen.

### Mail und Teams als Quelle

1. **Auftragsverarbeitung und Transfer in die USA:** Abgedeckt über den DPA mit den Standardvertragsklauseln. Der Transfer muss trotzdem bewertet werden. Zum Vergleich: Microsoft 365 Copilot bleibt innerhalb der EU Data Boundary.
2. **Speicherbegrenzung (Art. 5 Abs. 1 lit. e):** Wird eine Mail in Exchange gelöscht, bleibt der Ausschnitt im Claude-Chat erhalten. Das Löschkonzept greift dort nicht.
3. **Auskunft und Löschung (Art. 15 und 17):** Im Team-Plan können die Admins die Chats der Nutzer **nicht zentral durchsuchen** (keine Compliance-API, keine Audit-Logs). **Das ist die größte praktische Lücke.**
4. **Dritte als Betroffene:** Kunden, Lieferanten und Bewerber wissen nichts von der Verarbeitung durch Claude. Nötig sind eine Rechtsgrundlage (vermutlich berechtigtes Interesse) und ein Hinweis in der Datenschutzerklärung.
5. **Besondere Kategorien (Art. 9):** Krankmeldungen und Personalangelegenheiten in Mails können ungefiltert in Antworten landen.
6. **Betriebsrat:** Durchsuchbare Mails und Teams-Chats sind geeignet, Leistung und Verhalten zu überwachen. Falls ein Betriebsrat besteht, hat er wahrscheinlich ein Mitbestimmungsrecht nach § 87 Abs. 1 Nr. 6 BetrVG.
7. **Dokumentation:** Eintrag im Verzeichnis der Verarbeitungstätigkeiten. Eine **Datenschutz-Folgenabschätzung (Art. 35)** ist wahrscheinlich nötig.

**Fazit:** Mail und Teams lassen sich als Quelle im Team-Plan datenschutzrechtlich kaum ordentlich betreiben.

### Dokumente als Quelle

Auch Dokumente enthalten personenbezogene Daten, vor allem Namen von Mitarbeitenden. Entscheidend ist, **in welchem Zusammenhang** sie vorkommen.

**Namen in normalen Geschäftsdokumenten** (Autor, Ansprechpartner, Verantwortlicher, Teilnehmer im Protokoll) sind alltägliche Verarbeitung im Arbeitsverhältnis, wie heute schon mit Microsoft als Auftragsverarbeiter. Nötig sind:
- ein Eintrag im Verzeichnis der Verarbeitungstätigkeiten
- ein Hinweis in der Datenschutzinformation für die Mitarbeitenden
- die Bewertung des Transfers in die USA
- eine Bestätigung der Rechtsgrundlage (Art. 6 / Art. 88 DSGVO, § 26 BDSG) durch den Datenschutzbeauftragten

**Dokumente *über* Mitarbeitende** (Gehaltslisten, Verträge, Abmahnungen, Beurteilungen, Krankmeldungen, Bewerbungen) sind das eigentliche Risiko. Hier helfen keine Formulare, sondern **richtige Zugriffsrechte in SharePoint**. Claude sieht nur, was der Nutzer sieht, und der Zugriff lässt sich nicht auf einzelne Seiten begrenzen.

## Weitere Punkte

- **Überschneidung mit Copilot:** Es gibt 9 bis 10 Copilot-Business-Lizenzen (siehe [[M365 Lizenzbereinigung]]). Microsoft 365 Copilot deckt die Suche in M365 weitgehend ab. Lohnt sich beides parallel?
- **Enterprise-Plan:** Mit eigenen Löschfristen und der Compliance-API wären die Lücken bei Speicherdauer und Auskunft lösbar. Bewertung siehe [[Claude Team Härtung#Bewertung Enterprise-Plan (Stand 10/2026)]].

## Voraussetzungen vor dem Start

- [ ] Datenschutzbeauftragten einbinden: Transfer, Rechtsgrundlage, Verzeichnis der Verarbeitungstätigkeiten, Folgenabschätzung
- [ ] **SharePoint- und OneDrive-Freigaben prüfen:** „Jeder“-Freigaben, Freigaben für „Alle Mitarbeitenden“, offene Freigabelinks (Berichte im SharePoint Admin Center). Lohnt sich auch für Copilot.
- [ ] Personaldaten an **einem** Ort mit eingeschränktem Zugriff ablegen (nur Personalabteilung und Geschäftsführung)
- [ ] Klären, wer in Entra ID als globaler Administrator zustimmt (MCS oder alkitronic)
- [ ] Prüfen, ob sich Mail und Teams beim M365-Connector getrennt abschalten lassen (Einrichtung verlangt einen Chat-Connector)
- [ ] Feedback abschalten, siehe [[Claude Team Härtung]]

## Pilot (Vorschlag)

- Kleiner Pilotkreis, **nicht** aus Personalabteilung oder Geschäftsführung (deren Zugriff umfasst die sensiblen Bereiche)
- Quelle: **nur Dokumente** (SharePoint und OneDrive)
- **Nur Lesezugriff**, keine Schreib-Tools
- Nutzungsregeln:
  - keine Fragen **zu** einzelnen Mitarbeitenden (z. B. „Was steht über Herrn X …?“)
  - keine Personal- oder Gesundheitsthemen
  - Chats nach Erledigung löschen
- Nach 4 bis 8 Wochen auswerten: Nutzen, Überschneidung mit Copilot, Ausweitung ja oder nein

## Offene Fragen

- Will alkitronic die Funktion nutzen? Gespräch mit dem Claude-Verantwortlichen am 19.10.2026
- Welche Quellen genau? Nur Dokumente oder auch Mail und Teams?
- Claude oder Copilot für die Suche in M365, oder beides?
- Wird der Datenschutzbeauftragte intern oder extern gestellt?

## Entscheidung 30.11.2026

**„Ask alki Technik“ bleibt deaktiviert** ([[Christoph Schmid Termin 2026-11-30 Protokoll|Termin mit Christoph 30.11.]]). Die Wissensbasis der Firma ist alkiAGENT. Eine Anbindung von Claude an alkiAGENT wäre denkbar; dafür wird auf Gofore gewartet (OpenAI-Zugangsdaten usw.).

## Quellen

- [Use enterprise search](https://support.claude.com/en/articles/12489464-use-enterprise-search)
- [Connect to Microsoft 365](https://support.claude.com/en/articles/15183774-connect-to-microsoft-365)
- [How long do you store my organization's data?](https://privacy.claude.com/en/articles/7996866-how-long-do-you-store-my-organization-s-data)
- [How do I view and sign your DPA?](https://privacy.claude.com/en/articles/7996862-how-do-i-view-and-sign-your-data-processing-addendum-dpa)
- [Claude Plans & Pricing](https://claude.com/pricing)
