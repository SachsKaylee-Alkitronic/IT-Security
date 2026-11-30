---
title: Briefing Termin Christoph Schmid 30.11.2026
datum: 2026-11-30
autor: Kaylee Sachs (IT)
status: Briefing (Mitschrift)
tags: [briefing, claude, ki-richtlinie, bitdefender, übergabe]
---

# Briefing Termin Christoph Schmid – 30.11.2026, 14:30

Folgetermin zu [[Christoph Schmid Termin 2026-11-24 Protokoll]]. Ergebnisse: [[Christoph Schmid Termin 2026-11-30 Protokoll]]. Dort wurden die Punkte vertagt, die aktiv entschieden oder diskutiert werden müssen. Grundlage: IT-Security-Vault und alkiINFRA (Stand 30.11.2026).

> [!summary] Auf einen Blick
> 1. **Claude-Rollen:** Christoph wieder Primary Owner, Rollen der übrigen festlegen; private Zweitkonten; SSO-Erzwingung und Bereitstellung.
> 2. **Claude-Lizenzen und Integrationen:** Wer bekommt Zugang, wie wird beantragt und abgerechnet, wie wird die Nutzung geprüft? **Wird der Microsoft-365-Connector (Mail, Kalender, Teams, SharePoint) erlaubt?**
> 3. **KI-Richtlinie:** Welche Daten dürfen in welches KI-Tool? Datenschutz (Kreiti) einbinden.
> 4. **„Ask alki Technik“:** seit 24.11. deaktiviert – nutzen oder aus lassen?
> 5. **Connectoren:** nicht genutzte deaktivieren, Herkunft Atlassian klären.
> 6. **Bitdefender:** eigenes Admin-Konto, Geräteübersicht.
> 7. **Übergabe:** Folgetermine, AVV Power Partners, Zweitkonto `cs@`.
> 8. **Quellcode:** Wo liegt der Code der Entwicklung? Azure DevOps wird genutzt (Zeljko, Gofore), Eigentum und Zugriffe unklar.

## Seit 24.11. erledigt (zur Info)

Siehe [[Claude Team Härtung#Stand 24.11.2026]]:
- „Rate chats“ und Location Metadata abgeschaltet, Daumen-Buttons sind weg
- „Ask alki Technik“ deaktiviert
- Org-UUID ermittelt (`35b13bc6-460c-4de7-a91e-040bbba4df52`, für die GPO `forceLoginOrgUUID`)
- Domain `alkitronic.com` verifiziert, **SSO über Entra ID eingerichtet**
- Im [[Jour Fixe 2026-11-26 Protokoll|Jour Fixe 26.11.]] wurde Christoph grob über die Änderungen an Claude informiert; Details heute.

## Agenda-Vorschlag

1. Claude: Rollen, Zweitkonten, SSO (10 min)
2. Claude: Lizenzen, Nutzung und Microsoft-365-Connector (15 min)
3. KI-Richtlinie: Datenregeln (15 min)
4. „Ask alki Technik“ und Connectoren (10 min)
5. Bitdefender (5 min)
6. Übergabe (10 min)
7. Quellcode und Entwicklung (5 min)

## 1. Claude: Rollen, Zweitkonten, SSO

Stand alkiINFRA ([claude](https://infra.internal.alkitronic.com/#/app/claude?expand=detail)): 7 Personen mit Zugriff (Alekss, Daniel, Tobi, Phil, Zeljko, Christoph, Kaylee). Organisation an Kaylee übergeben, Rollenverteilung noch nicht festgelegt.

- [x] Claude: Christoph wieder **Primary Owner** (Rechnungen) – Kaylee Owner/Admin für die laufende Pflege? ✅ 2026-11-30
→ Übertragen; Kaylee bleibt Owner
- [x] Claude: Rollen der übrigen 5 Personen (alle „User“?) ✅ 2026-11-30
→ Alle User
- [x] Claude: Gibt es Nutzer mit **privatem Zweitkonto** auf der Firmenadresse (Umschalter „Persönlich“/„Team“)? Vorgehen: Rundmail mit Migrationsanleitung, Frist ca. 2 Wochen (siehe [[Claude Team Härtung#2. Private Konten auflösen (Mitarbeitende)]]) ✅ 2026-11-30
→ Ja, Christoph selbst, er zieht alles um, kann am kommenden Montag gesperrt werden, ist bereits gekündigt
- [x] Claude: SSO – soll die Anmeldung per SSO **erzwungen** werden? Wie werden Nutzer bereitgestellt (Zuweisung in Entra, JIT)? Test mit einem normalen Nutzerkonto steht noch aus ✅ 2026-11-30
→ Ja, via Entra. Es soll aber nicht jeder sofort eine Bezahllizenz erhalten.
→ Klären: Gibt es die Option manche User Token-Basiert abzurechnen? Manche würden gerne KI Nutzen aber eine Subscription lohnt sich hier nicht. Jedem X€ Tokens via API Pricing als Cap bereit stellen. Kommt er regelmäßig daran hin dann auf reguläres Pricing umstellen (kann man schauen was alles per API Pricing gekostet hätte, evtl wäre das eh schon billiger?)
## 2. Claude: Lizenzen und Integrationswünsche

Aus dem [[Jour Fixe 2026-11-26 Protokoll|Jour Fixe 26.11.]]: KI-Nutzung muss **auditierbar** sein, ungenutzte Lizenzen kosten Geld, Abos für jeden sind zu teuer. Idee: API-Abrechnung nach Verbrauch.

- [x] Claude: Bekommen weitere Interessenten (u. a. Martin, Tatjana) eine Lizenz? Wer entscheidet, wer zahlt (Kostenstelle)? ✅ 2026-11-30
→ Eine Person muss sich für ein KI Tool entscheiden. Entweder Copilot oder Claude, nicht beides. Keine ChatGPT Lizenz oder anderes (Martin hat bereits Copilot).
- [x] Roland hätte gerne Claude Zugriff ✅ 2026-11-30
→Phil fragen -> Termin morgen
- [x] Jenny hätte gerne Copilot Zugriff ✅ 2026-11-30
→Wir haben keine Lizenzen mehr
- [x] Martin hätte gerne Claude Zugriff ✅ 2026-11-30
→Er hat bereits Copilot
- [x] Tatjana hätte gerne Claude Zugriff ✅ 2026-11-30
→ Tatjana braucht erstmal eine bessere KI Strategie für sich selbst bevor sie KI braucht. Was will sie machen usw. Ein Termin steht bereits.
- [x] Claude: **Antragsweg und Voraussetzungen** für KI-Lizenzen festlegen (z. B. Antrag mit Anwendungsfall, Freigabe durch Vorgesetzte, Schulung zur Richtlinie) ✅ 2026-11-30
→ Es soll beantragt werden. Eine KI Schulung existiert bereits, jedoch entspricht diese nicht der IST-Situation (Claude ist hier z.B. ganz untersagt, Copilot ist auch nur über den alkiAGENT erwähnt usw)
- [x] Claude: Welche Integrationen sind konkret gewünscht (Mail, Kalender, Teams, SharePoint, Asana …)? Anforderungen einsammeln – wer macht das? ✅ 2026-11-30
→MS365, HubSpot, Asana, TradingView MCP, alkiINFRA, MS Learn

### Nutzung pro Person nachvollziehen

Christophs Einwand: Jeder möchte KI, aber ungenutzte Lizenzen lohnen sich nicht. Was der Team-Plan dafür bietet (Stand 30.11.2026):

- **Analytics** im Admin-Bereich, sichtbar nur für **Owner und Primary Owner** → bei der Rollenverteilung (Punkt 1) berücksichtigen.
- **Chat:** Ranglisten pro Person nach Chats und Projektnutzung, Top 10 nach erstellten Artifacts; Anteil der Nutzer mit mindestens einem Chat.
- **Claude Code:** Auswertung pro Person (E-Mail, übernommene Codezeilen pro Monat).
- **Cowork:** nur Gesamtzahlen (Sitzungen pro Tag, aktive Nutzer), keine Auswertung pro Person.
- Daten werden täglich aktualisiert.
- Analytics-API und Auswertung pro Mitglied („Member analytics“) **nur im Enterprise-Plan** – für die Frage „wird die Lizenz genutzt?“ nicht nötig.

Vorschlag für den Antragsweg:
1. Antrag mit konkretem Anwendungsfall, Schulung zur [[KI-Richtlinie]] vor der Freischaltung.
2. Monatlicher Blick eines Owners in die Ranglisten.
3. Nach ca. 30–60 Tagen ohne Nutzung kurze Nachfrage, danach wird der Platz wieder freigegeben.

Datenschutz: Die Auswertung pro Person ist eine Form von Leistungs- und Verhaltenskontrolle. Falls es einen Betriebsrat gibt, hat er nach § 87 BetrVG ein Mitbestimmungsrecht. Kreiti einbinden und die monatliche Prüfung transparent in die KI-Richtlinie schreiben.

Quelle: [View usage analytics for Team and Enterprise plans](https://support.claude.com/en/articles/12883420-view-usage-analytics-for-team-and-enterprise-plans)

- [x] Claude: Lizenzvergabe an Nutzung koppeln (monatliche Prüfung, Freigabe nach ca. 30–60 Tagen ohne Nutzung)? Wer prüft? ✅ 2026-11-30
→Christoph und Kaylee, 2 monatiger Regeltermin, Christoph übernimmt Orga davon
- [x] Claude: Gibt es einen Betriebsrat, der bei der Nutzungsauswertung beteiligt werden muss? ✅ 2026-11-30
→Nein

### Microsoft-365-Connector (Mail, Kalender, Teams, SharePoint)

Von vielen gewünscht. In der Organisation ist er bisher **nicht eingetragen** (alkiINFRA [claude/Connectoren](https://infra.internal.alkitronic.com/#/app/claude/Connectoren?expand=detail)).

Funktionsweise (Stand 30.11.2026):
- Jeder Nutzer verbindet sein **eigenes** M365-Konto und sieht nur, worauf er in M365 ohnehin Zugriff hat (inkl. freigegebener Postfächer). Die Daten bleiben im Tenant, Claude greift bei Bedarf darauf zu.
- Freischaltung in zwei Schritten: **Claude-Owner** fügt den Connector der Organisation hinzu, **globaler Entra-Admin** erteilt einmalig die Zustimmung (Admin Consent).
- Die Entra-Zustimmung gilt für den ganzen Tenant, also auch für Mitarbeitende mit **privaten Claude-Konten** und Firmen-M365-Konto. Ohne Zustimmung kann niemand Firmendaten anbinden – das ist aktuell die Sperre.
- **Nur lesen** oder zusätzlich **Schreibrechte** (Mails senden, Termine anlegen/löschen, Dateien ändern). Achtung: Der Admin-Consent-Link genehmigt alle Berechtigungen inkl. Schreibrechte – bewusst konfigurieren.
- Einschränkbar in Entra: einzelne Dienste über Berechtigungen sperren (z. B. `Mail.Read` → kein Outlook, `Chat.Read` → kein Teams) und die Enterprise-App nur bestimmten Nutzern/Gruppen zuweisen.
- Datenschutz: Mail und Teams als Quelle sind im Team-Plan kritisch (keine zentrale Löschung/Auskunft, Inhalte Dritter wie Kunden und Kollegen), siehe [[Claude Wissensdatenbank#Datenschutz (DSGVO)]].

Entscheidungsvorschlag als Diskussionsgrundlage:
1. Erst nach Freigabe der [[KI-Richtlinie]] und Abstimmung mit Kreiti.
2. Pilot mit kleiner Gruppe (Entra-Gruppe, App-Zuweisung erforderlich).
3. Zunächst **nur lesen**; Kalender und Dokumente (SharePoint/OneDrive) ja, Mail nach Datenschutzklärung, Teams-Chats vorerst nein.
4. Private Claude-Konten mit Firmen-M365 ausschließen: Zuweisung nur für Nutzer des Team-Kontos, Hinweis in der Richtlinie.

- [x] Claude: Wird der **Microsoft-365-Connector** erlaubt? Für wen (alle / Pilotgruppe)? ✅ 2026-11-30
→Ja, alle
- [x] Claude: Welche Dienste (Kalender, SharePoint/OneDrive, Mail, Teams)? Nur lesen oder auch schreiben? ✅ 2026-11-30
→Lesened, falls es möglich ist soll schreiben nur nach Genehmigung freigeben werden
- [x] Claude: Wer erteilt die Entra-Zustimmung und richtet die Einschränkungen ein (Kaylee als Entra-Admin oder MCS)? ✅ 2026-11-30
→Kaylee

Quellen: [Set up the Microsoft 365 connector](https://support.claude.com/en/articles/12542951-set-up-the-microsoft-365-connector), [Microsoft 365 connector security guide](https://support.claude.com/en/articles/12684923-microsoft-365-connector-security-guide)

## 3. KI-Richtlinie: Datenregeln

Details: [[KI-Richtlinie]]. Ausgangslage: private und kostenlose KI-Konten (v. a. ChatGPT) werden genutzt, viele Anbieter mit unbekannten Datenschutzbedingungen; das Verbot, Firmendaten z. B. in ChatGPT einzufügen, wird nicht eingehalten (Jour Fixe 26.11.).

Entscheidungsvorschlag als Diskussionsgrundlage:

| Datenklasse                          | Beispiele                                     | Claude Team                            | Private/kostenlose KI-Konten |
| ------------------------------------ | --------------------------------------------- | -------------------------------------- | ---------------------------- |
| Öffentlich                           | Website, Prospekte, öffentliche Doku          | ✓                                      | ✓                            |
| Intern                               | Prozesse, interne Mails, Notizen              | ✓                                      | ✗                            |
| Vertraulich                          | Kunden-, Preis-, Vertragsdaten, Konstruktion  | ✓ mit Bedacht (nur Team-Konto)         | ✗                            |
| Personenbezogen / streng vertraulich | Personaldaten, Gesundheitsdaten, Zugangsdaten | ✗ (bzw. nur nach Freigabe Datenschutz) | ✗                            |

- [x] KI-Richtlinie: Welche **Daten** dürfen in Claude (Team-Konto) verarbeitet werden? Tabelle oben bestätigen oder anpassen ✅ 2026-11-30
→Entsprechend Tabelle, prüfen ob Anthropic einen AVV/TOMs bietet
- [x] KI-Richtlinie: Welche **Tools** sind freigegeben (Claude Team, Copilot im M365-Mandanten)? ChatGPT verbieten oder ersetzen? ✅ 2026-11-30
→ChatGPT verbieten. Der Weg dahin: Bis Montag im Team Meeting die KI Umfrage auswerten und präsentieren (hier wird die KI Nutzung aller MA angefragt) -> Leute darauf auffordern auf Christoph oder Kaylee zuzukommen um sie zu Copilot oder Claude umzuziehen (leute die aktuell ein ChatGPT Bezahlabo haben kommen zu erst) -> Netzwerksperre von Anbietern außer Claude & Copilot inkl. Weiterleitung an Seite die darauf hinweißt dass dies nicht mehr erlaubt ist + Hinweise wie sie KI Lizenzen erhalten. 
- [x] KI-Richtlinie: **Private Konten** für Firmendaten verbieten, Firmenadresse nicht für private KI-Konten nutzen ✅ 2026-11-30
→ Ja
- [x] KI-Richtlinie: **Datenschutz (Kreiti)** einbinden – DPA, Unterauftragsverarbeiter, Verzeichnis der Verarbeitungstätigkeiten. Wer spricht Kreiti an? ✅ 2026-11-30
→ Kaylee
- [x] KI-Richtlinie: **Schulung** (EU AI Act, KI-Kompetenz seit 02/2025) – kurze Schulung mit der Richtlinie, Pflicht vor Lizenzvergabe? ✅ 2026-11-30
→ Existiert bereits, die Grundlagen werden hier Rechtskonform erklärt, jedoch ist die genaue Auflistung wie die KI Nutzung in der alkitronic ist veraltet. Besonders agentisches Arbeiten fehlt hier.
- [x] KI-Richtlinie: Wer gibt die Richtlinie frei (Geschäftsführung)? Zieltermin? ✅ 2026-11-30
→Ausstehend; Termin mit Andreas Breu organisieren: Er ist verantwortlich. Dies soll jedoch erst nach dem Team Meeting geschehen in dem der Plan vorgestellt wird.

## 4. „Ask alki Technik“ und Connectoren

### „Ask alki Technik“ (Enterprise Search)

Seit 24.11. deaktiviert. Empfehlung aus [[Claude Wissensdatenbank]]: wenn überhaupt, Pilot nur mit Dokumenten (SharePoint/OneDrive), nur Lesezugriff, kleiner Kreis; Mail und Teams nicht. Voraussetzung: Datenschutz, SharePoint-Freigaben prüfen, Entra-Admin-Zustimmung.

- [x] Claude: „Ask alki Technik“ aus lassen oder Pilot nach Klärung der KI-Richtlinie? ✅ 2026-11-30
→Deaktiviert lassen. Die KB der Firma ist der alkiAGENT. Hier könnte man evtl eine Claude Integration bauen, aber hier warten wir auf GoFore für OpenAI Credentials, etc

### Connectoren

Liste: alkiINFRA [claude/Connectoren](https://infra.internal.alkitronic.com/#/app/claude/Connectoren?expand=detail). 21 von 22 sind für alle freigegeben, GitHub nicht. Vorschlag aus [[Claude Team Härtung#Connectoren (Stand 24.11.)]]:

- **Behalten:** Asana, HubSpot, Microsoft Learn, Claude Data, Meetings
- **Deaktivieren:** Gmail und Google Calendar/Docs/Drive/Sheets/Slides (Abfluss in private Google-Konten), Box, Notion, Slack, Linear, monday.com, Intercom, TradingView MCP
- **Klären:** Figma, Canva (Marketing?), Atlassian (Custom)

- [x] Claude: Vorschlag freigeben? Vorher bei den 7 Nutzern nachfragen, wer was angebunden hat ✅ 2026-11-30
→An sich ja, jedoch muss TradingView MCP bleiben, dies wird von Controlling genutzt. Hinzukommen soll ein MS365 Konnektor, da die Leute Claude eh bereits darin via den Add-Ins nutzen.
- [x] Claude: Wer hat den Custom-Connector **Atlassian** eingetragen, wird Jira/Confluence genutzt? (In Entra existiert eine Enterprise-App „Atlassian“ seit 12/2020, in den letzten 30 Tagen keine Anmeldungen.) ✅ 2026-11-30
→Unbekannt, entfernen, wir nutzen kein Atlassian

## 5. Bitdefender

Den GravityZone-Zugang verwaltet MCS (24.11.). Mail an MCS wegen Ausrollen bei Susanne am 26.11. gesendet, Antwort steht aus.

- [x] Bitdefender: Bekomme ich ein **eigenes, personalisiertes** Admin-Konto mit 2FA (kein geteilter Login)? Läuft das über Christoph oder direkt über MCS? ✅ 2026-11-30
→Rückmeldung MCS ausstehend -> Nachfrage am Freitag
- [x] Bitdefender: Geräteübersicht – welche Geräte sind geschützt, seit wann war die Lizenz abgelaufen? Ergebnis in alkiINFRA ✅ 2026-11-30
→ Nicht besprochen, weiter im [[Christoph Schmid Termin 2026-11-30 Protokoll]]

## 6. Übergabe

Stand 24.11.: Alle Microsoft-Themen sind bei Kaylee, Christoph behält Starke DMS, anwendungsspezifische Übergabe erst nach der Key-User-Umfrage (siehe Ansprechpartnerlandkarte).

- [x] Übergabe: Folgetermin(e) festlegen – Zeitpunkt der Key-User-Umfrage? ✅ 2026-11-30
→Ausstehend, jedoch sollte die Key-User Umfrage etwas gepusht werden, das wäre sinnvoll
- [x] Übergabe: **AVV Power Partners** fehlt (alkiINFRA [power-partners](https://infra.internal.alkitronic.com/#/provider/power-partners?expand=detail): Zugriff auf unsere Systeme ja, AVV nötig ja, vorhanden nein; Dienstleister für Power BI). Wer kümmert sich? ✅ 2026-11-30
→Christoph prüft das
- [x] Übergabe: Wird das Zweitkonto `cs@` in M365 noch gebraucht? (siehe [[M365 Lizenzbereinigung]]) ✅ 2026-11-30
→Ja, von Christoph

## 7. Quellcode und Entwicklung (Git)

Bisher unklar, wo der Quellcode der Entwicklung liegt (Firmware, Apps, alkiAGENT). Befund aus Entra ID (Anmeldeprotokoll, letzte 30 Tage, geprüft 30.11.):

- **Azure DevOps** wird mit Tenant-Konten genutzt: Enterprise-App seit 23.03.2026, regelmäßige Anmeldungen von **Zeljko** (zuletzt 26.11.), außerdem `gofore2@` (05.11.).
- Für Gofore gibt es **drei Mitgliedskonten** im Tenant: `gofore@`, `gofore2@`, `gofore3@` (keine Gastkonten). `gofore@` hat mehrere Lizenzen.
- Code und Doku von alkiAGENT liegen laut Architektur in einem DevOps-Projekt bei Gofore.
- **GitHub:** keine Enterprise-App im Tenant gefunden. Eine Nutzung mit privaten Konten wäre in Entra nicht sichtbar.
- alkiINFRA: neuer Eintrag [azure-devops](https://infra.internal.alkitronic.com/#/app/azure-devops?expand=detail) mit offenen Punkten.

Warum relevant: Quellcode ist Firmen-Know-how. Ohne Überblick gibt es keine Kontrolle über Zugriffe (Ex-Mitarbeitende, Dienstleister), Backups und Eigentum am Code (Repos bei Dienstleistern).

- [x] Wo liegt der Quellcode der Entwicklung (Azure DevOps, GitHub, lokal, bei Dienstleistern)? Wer sind die Entwickler (intern/extern)? ✅ 2026-11-30
→Unbekannt, Phil oder Zeljko fragen, die nutzen es
- [x] Wem gehört die Azure-DevOps-Organisation (alkitronic oder Gofore), wer ist Admin? ✅ 2026-11-30
→Unbekannt wofür das überhaupt genutzt wird
- [x] Wer nutzt die Konten `gofore@`, `gofore2@`, `gofore3@`? Geteilte Konten → personalisierte Konten oder Gastkonten? ✅ 2026-11-30
→GoFore; Dienstleister, ob diese wirklich gebraucht werden auch mit diesen rechten ist unbekannt. Die alki ist leider in der Vergangenheit viel zu Lax mit Rechten für externen umgegangen.
- [x] Ansprechpartner Entwicklung für ein kurzes Gespräch (Zeljko?) ✅ 2026-11-30
→Ja er oder Phil

## Sonstiges (bei Zeit)

- [x] Die 2 unbekannten Laptops in Utes Büro sollen heute identifiziert und in alkiINFRA erfasst werden – weiß Christoph etwas über ihre Herkunft? ✅ 2026-11-30
→ Nicht zur Rede gekommen, weiter im [[Christoph Schmid Termin 2026-11-30 Protokoll]]
