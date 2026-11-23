---
title: Briefing Termin Christoph Schmid 24.11.2026
datum: 2026-11-24
autor: Kaylee Sachs (IT)
status: Briefing
tags: [briefing, claude, bitdefender, hardware, übergabe]
---

# Briefing Termin Christoph Schmid – 24.11.2026

Christoph ist intern Ansprechpartner für Claude und bisher für den Großteil der internen IT. Grundlage: IT-Security-Vault, alkiINFRA, Asana (Stand 23.11.2026).

> [!summary] Auf einen Blick
> 1. **Hardware Susanne:** Bildschirm aus dem Serverraum ausgeliehen, Tastatur/Maus fehlen → freie Geräte oder bestellen?
> 2. **Bitdefender:** Zugang zur GravityZone-Konsole fehlt, um bei Susanne auszurollen. Wer verwaltet den Zugang?
> 3. **Claude:** Anfragen nach tieferer Integration (inzwischen 3 Personen, u. a. Martin und Tatjana) – vorher Härtung, Datenschutz und Datenregeln klären. Dazu Owner-Rechte, „Rate chats“, Org-UUID, Lizenzen, „Ask alki Technik“.
> 4. **Übergabe:** Christoph ist in alkiINFRA bei ca. 25 Apps/Dienstleistern als interner Ansprechpartner eingetragen.

## Agenda-Vorschlag

1. Hardware Susanne (5 min)
2. Bitdefender-Zugang (5 min)
3. Claude: Integrationswünsche, Härtung und „Ask alki Technik“ (20 min)
4. Copilot-Lizenzen (5 min)
5. Übergabe der Zuständigkeiten (10 min)

## 1. Hardware für Susanne

Nachricht an Christoph:

> Hi Christoph, für die Susanne bräuchten wir noch Bildschirm & Tastatur. Ich habe ihr jetzt erstmal den Bildschirm aus dem Serverraum gegeben damit sie arbeiten kann, aber der ist natürlich eigentlich für den Server gedacht.
> Haben wir hier noch andere freie Bildschirme? Falls nein wäre es mMn sinnvoll hier einen für sie zu bestellen. Selbes gilt für Tastatur/Maus.

- [ ] Christoph: freie Bildschirme/Tastatur/Maus vorhanden? Sonst Bestellung für Susanne
- [ ] Bildschirm zurück in den Serverraum, sobald Susanne eigene Geräte hat

## 2. Bitdefender-Zugang

Stand laut alkiINFRA ([bitdefender](https://infra.internal.alkitronic.com/#/app/bitdefender?expand=detail)):

- **Bitdefender GravityZone Business Security**, Konsole https://gravityzone.bitdefender.com/
- Lizenz verlängert: 17.11.2026 bis 16.11.2029, Staffel 50–99 Nodes ([Lizenzen](https://infra.internal.alkitronic.com/#/app/bitdefender/Lizenzen?expand=detail))
- Dienstleister: MCS. Laut Jour Fixe 19.11. ist **MCS am Ausrollen** dran.
- Verwaltung, Ansprechpartner und Abdeckung (welche Geräte) sind in alkiINFRA bisher unbekannt.
- Asana: „Bitdefender für Susanne weiterverfolgen“ (fällig 24.11.)

Fragen:

- [ ] Christoph: Wer verwaltet den Bitdefender-Zugang (GravityZone-Admin) – alkitronic oder MCS?
- [ ] Christoph: Bekomme ich ein **eigenes, personalisiertes** Admin-Konto mit 2FA (kein geteilter Login)? Zugangsdaten danach in Bitwarden
- [ ] Christoph: Ist in der Konsole sichtbar, welche Geräte geschützt sind und seit wann die Lizenz abgelaufen war? Ergebnis in alkiINFRA eintragen

## 3. Claude: Integrationswünsche und Härtung

Details: [[Claude Team Härtung]], [[Claude Wissensdatenbank]], [[KI-Richtlinie]]. Asana: [„KI Richtlinien / Härtung“](https://app.asana.com/1/1200260089531856/project/1219010714476165/task/1219630066830578) (fällig 24.11.).

### Anfragen nach tieferer Claude-Integration

- Mehrere Mitarbeitende möchten Claude tiefer in den Unternehmenskosmos einbinden (E-Mails usw.). Laut Asana Martin und Tatjana, **inzwischen sind es 3 Personen**.
- Reihenfolge aus Sicht IT: **erst Härtung, Datenschutz und Datenregeln, dann Integration.**
- Die Anbindung an M365 (Mail, Kalender, Teams, SharePoint) läuft über den Microsoft-365-Connector. Dafür braucht es die Freigabe durch den Claude-Owner und die Zustimmung eines globalen Entra-Admins. Mail und Teams als Quelle sind im Team-Plan datenschutzrechtlich kritisch (keine zentrale Löschung/Auskunft), siehe [[Claude Wissensdatenbank#Datenschutz (DSGVO)]].

Fragen:

- [ ] Claude: Bekommen die 3 Interessenten eine Lizenz? Wer entscheidet und wer zahlt (Kostenstelle)? (alkiINFRA: aktuell 2 Lizenzen)
- [ ] Claude: Welche Integrationen sind konkret gewünscht (Mail, Kalender, Teams, SharePoint, Asana …)? Anforderungen der 3 Personen einsammeln
- [ ] Claude: Welche Daten dürfen in Claude verarbeitet werden? Regel für die [[KI-Richtlinie]] festlegen, Datenschutz (Kreiti) einbinden
- [ ] Claude: Kann Copilot die Wünsche abdecken (in M365 und zwischen den Apps integriert)? Lizenzen sind bereits vorhanden, siehe Abschnitt 4

### Härtung und Administration

Ich bin kein Admin der Claude-Organisation; Änderungen im Admin-Bereich gehen nur mit Christoph.

Stand alkiINFRA ([claude](https://infra.internal.alkitronic.com/#/app/claude?expand=detail)): Team-Plan, 2 Firmenlizenzen, genutzt von IT und Rechnungswesen (Stand 13.10., prüfen).

Gemeinsam im Admin-Bereich erledigen:

- [ ] Claude: Wer ist Owner / Primary Owner? Bekomme ich eine Admin-Rolle (oder Owner) für die laufende Pflege?
- [ ] Claude: „Rate chats“ abschalten (Organization settings → Data and Privacy), danach in Web, Desktop und Mobile prüfen
- [ ] Claude: Org-UUID für die GPO `forceLoginOrgUUID` ermitteln
- [ ] Claude: Lizenzen und Nutzer aktuell? (alkiINFRA: 2, IT und Rechnungswesen)
- [ ] Claude: Gibt es Nutzer mit privatem Zweitkonto auf der Firmenadresse (Umschalter „Persönlich“/„Team“)? → Migration ins Team-Konto
- [ ] Claude: Werden Claude Code oder Cowork genutzt, sollen sie erlaubt bleiben?
- [ ] Claude: Ist SSO über Entra eingerichtet bzw. gewünscht?

Entscheidung „Ask alki Technik“ (Enterprise Search):

- Empfehlung aus [[Claude Wissensdatenbank]]: Pilot nur mit Dokumenten (SharePoint/OneDrive), nur Lesezugriff, kleiner Kreis; Mail und Teams nicht.
- Voraussetzungen: Datenschutz (Kreiti) einbinden, SharePoint-Freigaben prüfen, Zustimmung eines globalen Entra-Admins.
- [ ] Claude: Soll „Ask alki Technik“ genutzt werden? Falls nein: unter Capabilities deaktivieren

Enterprise-Plan: derzeit **nicht empfohlen** (mind. 20 Plätze, Nutzung nach API-Preisen), siehe [[Claude Team Härtung#Bewertung Enterprise-Plan (Stand 10/2026)]].

## 4. Copilot-Lizenzen

- Christoph ist in alkiINFRA Ansprechpartner für [Copilot](https://infra.internal.alkitronic.com/#/app/copilot?expand=detail). Laut [[M365 Lizenzbereinigung]] gibt es 9–10 Copilot-Business-Lizenzen. Asana: „CoPilot Lizenz“.
- Überschneidung mit Claude bzw. „Ask alki Technik“ (Suche in M365).
- [ ] Christoph: Wer nutzt Copilot tatsächlich? Brauchen wir Copilot und Claude parallel?

## 5. Übergabe der Zuständigkeiten

Christoph ist in alkiINFRA bei folgenden Einträgen interner Ansprechpartner (meist Quelle: Steckbrief-Liste Q2/26):

- **Apps:** Microsoft 365, Copilot, ChatGPT, Claude, Asana, Miro, PCVisit, VPN, FileZilla, PDF 24, Davinci, Office 365 myPortal, Personio, PLEO, S-Firm, POWER BI, Datev RW, Datev Unternehmen Online, ERP SAGE ReWe, ERP SAGE WaWi, Starke DMS
- **Dienstleister:** MCS, DPS, reitzner, DATEV eG, ecovium, Power Partners

Vorschlag: Nicht alles im Termin durchgehen, sondern priorisieren.

- [ ] Christoph: Welche Zuständigkeiten gehen zuerst an mich über (Vorschlag: sicherheitsrelevante wie M365, VPN, PCVisit, Bitdefender)?
- [ ] Christoph: Folgetermin(e) für die Übergabe festlegen
- [ ] Christoph: AVV Power Partners fehlt laut alkiINFRA (Zugriff auf unsere Systeme: ja) – wer kümmert sich?
- [ ] Christoph: Wird das Zweitkonto `cs@` in M365 noch gebraucht? (siehe [[M365 Lizenzbereinigung]])

## Sonstiges (bei Zeit)

- Onboarding Kirk (von Christoph angelegt, 12.11.): Rechner, Sage/DMS, Smartphone – Stand? Kirk kommt laut Entscheidung Alex in den Bitwarden-Pilot ([[Passwort Manager]]).

## Ergebnisse

_(im Termin ausfüllen)_
