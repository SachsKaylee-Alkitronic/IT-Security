---
title: CyberRisikoCheck nach DIN SPEC 27076
datum: 2026-11-12
autor: Kaylee Sachs (IT)
status: Entschieden – wird durchgeführt (Jour Fixe 2026-11-19)
tags: [it-security, cyberrisikocheck, din-spec-27076, bsi, förderung, protokoll]
---

# CyberRisikoCheck (CRC) nach DIN SPEC 27076

Kostenfreies, strukturiertes Assessment des IT-Sicherheitsniveaus für Klein- und Kleinstunternehmen (bis 50 MA), angeboten über das **Enterprise Europe Network (EEN)** bei **Bayern Innovativ**. Ergebnis ist ein BSI-Bericht mit Scoring, Handlungsempfehlungen und Hinweisen auf Förderprogramme.

Unterlagen: [[Anhänge/CyberRisikoCheck/2026_CyberRisikoCheck_Kurzvorstellung.pdf|Folien Kurzvorstellung]] · [[Anhänge/CyberRisikoCheck/Datenschutzrechtliche_Hinweise_CRC.pdf|Datenschutzhinweise]]

> [!summary] Auf einen Blick
> - Vorgespräch am 12.11.2026 geführt.
> - **Entscheidung (Jour Fixe 2026-11-19): weitermachen.** Termin bestätigen, Alex informieren (Teilnahme verpflichtend), MCS einladen.
> - **Stand 2026-12-03:** Haupttermin **Di 09.03.2027, 09:00–12:00 Uhr** (Teams), Teilnehmende informiert, **MCS am 03.12.2026 eingeladen** (Rückmeldung offen).
> - **Guter Startpunkt, kein Audit:** keine technische Tiefenprüfung; auch volle Erfüllung bedeutet keinen umfassenden Schutz.
> - **Nächster Schritt:** Rückmeldung von MCS abwarten (wer nimmt teil), Unterlagen 1–9 sichten.
> - **Pflicht:** Geschäftsführung (Hr. Kipfelsberger) muss dabei sein, externer IT-Dienstleister erwünscht.
> - **Förderung:** Digitalbonus Bayern für daraus abgeleitete *neue* Maßnahmen.

## Vorgespräch 12.11.2026

**Bayern Innovativ / EEN**
- Anne-Marie Hußnätter – seit Oktober fest bei EEN, neu im Thema CyberRisikoCheck
- Robin Hesch – seit 2017 bei Bayern Innovativ (dort als Student angefangen), EEN; der CRC läuft über das EEN

**alkitronic**
- Kaylee Sachs – IT-Managerin
- Kreiti – Compliance-Manager, Datenschutzbeauftragter der alki TECHNIK, SAGE-Key-User; zugleich GF der Schwesterfirma Vollnhals
- Philipp Textor – Marketingleiter, Key User Webseite
- Andi – Leiter Customer Service; KI-Erfahrung, Ansprechpartner für AVV

### Rahmen
- EEN: weltweit größtes Unterstützungsnetzwerk für KMU, EU-kofinanziert (581 Organisationen, 53 Länder, 182,5 Mio. € für 3 Jahre).
- 27 Anforderungen in 6 Dimensionen:
  1. Organisation & Sensibilisierung
  2. Identitäts- & Berechtigungsmanagement
  3. Datensicherung
  4. Patch- und Änderungsmanagement
  5. Schutz vor Schadprogrammen
  6. IT-Systeme und Netzwerke
- Erhebung als **Interview**; neben Technik viele Fragen zu Struktur und Verantwortlichkeiten → deshalb GF oder Vertretung **verpflichtend** (Verantwortung, von der SPEC vorgeschrieben).
- Externer Dienstleister empfohlen, um „die andere Seite“ zu hören.

### Ablauf
| # | Schritt | Dauer | Status |
|---|---|---|---|
| 1 | Vorgespräch & Vorbereitung | ca. 1 h | erledigt 12.11.2026 |
| 2 | Assessment (Haupttermin, online) | max. 3 h | offen, ab KW 10/2027 |
| 3 | Report & Analyse (durch Bayern Innovativ) | – | – |
| 4 | Ergebnisbesprechung & Aktionsplan | ca. 1–1,5 h, eigener Termin | – |
| 5 | Optional: Follow-up nach 3–4 Monaten | ca. 1 h | – |

### Unternehmensdaten (fürs Erstgespräch)
- Unternehmen: alki TECHNIK GmbH, **35 MA**, alle mit eigenem Endgerät
- Unternehmensverbund: Die Holding der alki TECHNIK hat Vollnhals gekauft, beide sind Schwesterunternehmen. Im Verbund knapp unter 50 MA – Teilnahmeberechtigung im Vorgespräch geklärt.
- Verantwortlicher GF: Alexander Kipfelsberger
- Branche: Entwicklung, Produktion und Vertrieb von Schraubsystemen; ca. 70–80 % des Umsatzes Eigenentwicklung/-produktion
- **WZ-Code (WZ 2008): noch zu klären**
- IT-Sicherheitsorganisation: IT-Managerin intern, Tagesgeschäft über externe Dienstleister (v. a. MCS)

### WZ-Code – Kandidaten (Bestätigung durch Buchhaltung ausstehend)
Verbindlich ist der Code, unter dem wir bereits geführt werden (z. B. im Schreiben der Bundesagentur für Arbeit zur Betriebsnummer oder in IHK-/Statistik-Meldungen). Seit 2025 gibt es die WZ 2025; der CRC fragt nach WZ 2008.

| WZ 2008 | Bezeichnung | Passt, wenn … |
|---|---|---|
| **28.24** | Herstellung von handgeführten Werkzeugen mit Motorantrieb | Schwerpunkt auf hydraulischen, pneumatischen oder elektrischen Schraubern – wahrscheinlichster Kandidat |
| 28.12 | Herstellung von hydraulischen und pneumatischen Komponenten und Systemen | Hydraulikaggregate/Pumpen den Umsatz dominieren |
| 25.73 | Herstellung von Werkzeugen | Schwerpunkt auf manuellen Werkzeugen (z. B. Drehmomentvervielfältiger ohne Antrieb) |

## Vorbereitung Haupttermin

Die Unterlagen dienen „zur eigenen Information“ im Interview – sie werden nicht eingereicht. Wo nichts existiert, ist das ein ehrliches Ergebnis, kein Grund zum Verschieben.

| # | Benötigt | Stand bei uns | Bezug im Vault |
|---|---|---|---|
| 1 | Back-up-Konzepte | PKI-Backup-Konzept; VM-Backup laut MCS: Active Backup for Business → Backup-NAS → Hyper Backup verschlüsselt in Synology C2 (Details wie Aufbewahrung, Restore-Test offen) | [[PKI step-ca Betrieb]], [[Backup und Notfallplan]] |
| 2 | Sicherheitsrichtlinien | ? | [[Claude Team Härtung]] (KI-Richtlinie) |
| 3 | Vertraulichkeitserklärungen | ? (Arbeitsverträge/HR, Dienstleister-AVV teils offen) | [[Passwort-Rotation Altlisten]] |
| 4 | Betriebsanweisungen für die IT | ? | [[PKI step-ca Betrieb]] |
| 5 | Notfallpläne | nur USV und Notfallkonto | [[USV Stromversorgung]], [[Backup und Notfallplan]] |
| 6 | Rollenkonzepte | ? | – |
| 7 | Zugriffs- und Zutrittsrechte | ? | [[Passwort-Rotation Altlisten]] (Zugangsliste) |
| 8 | Übersicht Hard- und Software | weitgehend in alkiINFRA (IST) | alkiINFRA |
| 9 | Mitarbeitertrainings & Awareness | ? | – |

Punkt 9 steht nur in der Folge-Mail, nicht auf den Folien.

### Teilnehmerkreis (Vorschlag, zu bestätigen)
- Geschäftsführung: Alexander Kipfelsberger (Pflicht)
- IT: Kaylee Sachs
- Externer IT-Dienstleister: MCS
- Compliance/Datenschutz: Kreiti
- ggf. weitere Fachabteilungen

## Förderung

- **EEN stellt keine Anträge**, gibt nur Empfehlungen.
- **Digitalbonus Bayern** (laut Gespräch bis Ende 2027): Zuschuss bis **50 %** der förderfähigen Ausgaben für Digitalisierung und IT-Sicherheit.
  - Standard: bis 7.500 € · Digitalbonus Plus: bis 30.000 €
  - Nur für **Neueinführungen** (z. B. neues Firewall-Konzept), **keine** Ersatzbeschaffung oder Updates.
  - Darüber sind auch Zertifizierungen förderfähig.
- **Förderlotse Bayern Innovativ:** kostenfreie Erstberatung zu Förderprogrammen (Land, Bund, EU); zusätzlich Förderfinder zur Selbstrecherche.
- Kandidaten aus laufenden Projekten prüfen (Neueinführung!): [[Monitoring]], [[Passwort Manager|Passwortmanager]], ggf. Firewall-/Netzkonzept.

## Datenschutz

- BSI und CRC-Berater sind **gemeinsam Verantwortliche** (Art. 26 DSGVO).
- Verarbeitet werden Name der verantwortlichen GF und bis zu 5 weitere IT-Sicherheits-Beteiligte, ggf. Namen in Bemerkungsfeldern.
- Befragungsplattform: SUXEDO GmbH & Co. KG als Auftragsverarbeiter des BSI.
- Keine Übermittlung in Drittländer durch das BSI; **automatische Löschung nach 40 Tagen**.
- Teilnahme an EEN-Leistungen = Zustimmung zu den Nutzungsbedingungen der EEN-Services von Bayern Innovativ.
- Haftung: Ergebnis rein empfehlend, BSI haftet nicht für Korrektheit/Vollständigkeit.

## Nächste Schritte
- [x] Intern entscheiden (GF), ob der CRC durchgeführt wird (Jour Fixe 2026-11-19: weitermachen)
- [x] Teilnehmende informiert, Teilnahme der GF verpflichtend (2026-11-23)
- [x] MCS zum Haupttermin einladen ✅ 2026-12-03 (Mail an Markus Stampfer; Rückmeldung zu Teilnahme steht aus)
- [x] Termin bei Fr. Hußnätter vereinbart (2026-11-23)
- [ ] WZ-Code bei der Buchhaltung bestätigen lassen (Kandidaten oben)
- [ ] Unterlagen 1–9 sichten bzw. Lücken ehrlich dokumentieren
- [ ] Förderlotse für Digitalbonus kontaktieren, sobald Maßnahmen feststehen
