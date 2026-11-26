---
title: Briefing HubSpot-Sage-Integration – Termine 24.11.2026
datum: 2026-11-24
autor: Kaylee Sachs (IT)
status: Briefing
tags: [hubspot, sage, schnittstelle, briefing]
---

# Briefing HubSpot-Sage-Integration – 24.11.2026

Thema: [[HubSpot-Sage-Integration]]. Lastenheft: ![[260929_alkitronic_API Hubspot Sage.pdf]]

> [!summary] Auf einen Blick
> - **11:00 – externer Projektansprechpartner:** Rahmen klären (Adressat des Lastenhefts, HubSpot-Edition, Zeitplan, Datenmodell, Datenschutz). Ergebnisse fließen in den Nachmittag.
> - **16:00 – Stockklauser (API):** Was kann die vorhandene Sage-API wirklich? Ziel: Kapitel 4 des Lastenhefts mit Fakten füllen.
> - **Stand:** Die Sage-API hat keine fertigen n8n-/Make-Bausteine → Anbindung nur per HTTP. Damit rücken Variante A (Middleware) und C (eigener Dienst) zusammen.
> - **Kontingent Stockklauser: 10 h.** Reicht für eine API-Prüfung, nicht für einen Vergleich A/B/C mit Personentagen.
> - **Sicherheits-Vorgabe:** Kein Zugriff aus dem Internet auf den Sage-Server.

## 11:00 – Externer Projektansprechpartner

Teilnehmende:

- [ ] An wen genau geht das Lastenheft zur Bewertung (Migrationspartner, Softfolio, Stockklauser)? Wer liefert den Vergleich A/B/C?
  →
- [ ] Welche HubSpot-Edition (Sales Hub Pro oder Enterprise)? Custom Objects nötig für Angebote/Kaufhistorie?
  →
- [ ] Wie werden Sage-Angebote und -Aufträge in HubSpot abgebildet (Deals, Line Items, Custom Objects, nur Eigenschaften)?
  →
- [ ] Ist die Sage-Kundennummer bei der Migration aus Pipedrive übernommen und sauber gepflegt?
  → Keine Migration aus Piepdrive, neuer Datenstamm
- [ ] Zeitplan: Go-live HubSpot? Ende der Pipedrive-Lizenzen? Muss die Sage-Anbindung zum Go-live fertig sein?
  →
- [ ] Reicht ein MVP (Kennzahlen pro Firma) für den Start? Angebote/Aufträge in späteren Stufen?
  →
- [ ] Ist Make gesetzt, oder ist eine intern betriebene Lösung (n8n/Activepieces, eigener Dienst) möglich? Vorgabe: kein Zugriff von außen auf Sage.
  →
- [ ] Kennt der Partner eine Standardintegration für das **deutsche** Sage 100 (nicht US-Sage 100)?
  →
- [ ] AVV mit HubSpot vorhanden? Wird weitere Cloud-Middleware eingesetzt? (Kreiti einbinden)
  →
- [ ] Wer betreibt die Schnittstelle später (Überwachung, Fehlerbehebung)?
  → Betrieb bei uns auf SAGE Server
- [ ] Welche Datenflüsse Sage → Pipedrive gibt es heute, die ersetzt werden müssen?
  → Keine, alles wird manuell doppelt gepflegt
- [ ] Bleibt Sage XRM neben HubSpot bestehen?
  →
- Herr Wöhre, Chef kümmert sich um die Umsetzung
- Ansprechpartnerin: Petra Scherer (Du)
- Noch dabei: Martin Höhler
- In einem ersten Schritt erstmal nur die Unternehmen mit ihrem Namen syncen als POC, dann erweitern
	- Finale Ausbaustufe: "Deals" verknüpfen -> SAGE Angebote durch HubSpot weg tracken etc
	- Die Lösung soll eher pragmatisch sein
- Doppelte Daten: Schwierig
- BiDi Sync: KANN
	- Wenn Interessent zu Kunde wird es halt doof weil man es manuell in SAGE übertragen muss
	- Bisherigen manuell kopierte Kontakte, Unternehmen usw wurden in HubSpot sauber gelabelt
	- Marina fände Button "In SAGE übertragen" gut
- Petra: FDI macht am Laufenden Band solche Schnittstellen -> Die kann man Anfragen
	- Die nutzen auch HubSpot, aber anderes ERP
	- Die haben auch den Shop angebunden
## 16:00 – Stockklauser: Sage-API

Teilnehmende:

### Was wir schon wissen (alkiINFRA, geprüft 2026-11-17)

- Sage 100 9.0 (Office Line 9.0), Sage Applikationsserver 2019 auf `sage` (192.168.0.24), SQL-Instanz `SAGESQL`.
- Keine eigenen SData-Endpunkte des Applikationsservers in der Registry; Standard-Ports 5493/5494 nicht belegt.
- Belegte Ports: 5466 (Sage Security Token Service), 8090 `/AS/` (wohl Applikationsserver), 5471/5473/5487/5502 (HTTPS, Sage-Endpunkte), 4000/4010/4020 (BlobStorage).
- Dienst „Sage Cloud Connectivity Client“ läuft, Zweck unbekannt.
- Testsystem `sage-test` vorhanden.
- Keine fertigen n8n-/Make-Bausteine für die Sage-API.

### Fragen
API wurde von Softfolio umgesetzt, er hat nur Koordiniert -> Softfolio schreiben -> Er hat die Doku nicht mehr
Er hat Transskript der Übergabe

- [ ] Welche API genau ist „die vorhandene Sage-API“? (REST oder SOAP/SData, JSON oder XML, Version) Wo liegt die Doku?
  → [openapi.sage100.de](https://openapi.sage100.de/)
- [ ] Über welchen Dienst/Port läuft sie? Nur intern (Applikationsserver) oder über den Cloud Connectivity Client von außen?
  → Es sieht nach Cloud Connectivity aus
- [ ] Warum wurde davon abgeraten, die API zu nutzen? Von wem?
  →
- [ ] Anmeldung: Wie funktioniert sie (Token über STS, Basic, Windows)? Lässt sich ein **nur lesender** technischer Benutzer einrichten?
  → Einzelnes M2M token -> Alles oder nichts -> Aber hinten dran hängt trotzdem user auth
- [ ] Kann man **Änderungen seit einem Zeitpunkt** abfragen (Änderungsdatum, Delta), oder nur alles abrufen?
  →
- [ ] Webhooks oder Events vorhanden? (vermutlich nein → regelmäßiger Abruf)
  →
- [ ] Grenzen bei Abrufhäufigkeit oder Datenmenge? Last auf dem Produktivsystem?
  →
- [ ] Sind zusätzliche Sage-Lizenzen oder -Module für die API nötig?
  →
- [ ] Alternative: Lesender SQL-Zugriff auf Views in `SAGESQL` – sinnvoller? Was sagt Softfolio dazu (Support, Updates)?
  →
- [ ] Können wir gegen `sage-test` entwickeln und testen?
  →

### Datenbereiche aus dem Lastenheft (Kapitel 4)

Pro Bereich: verfügbar über die API? Endpunkt? Eindeutige ID für die Zuordnung?

| Datenbereich | Über API? | Endpunkt | Eindeutige ID | Bemerkung |
|---|---|---|---|---|
| Kunden / Debitoren | | | | |
| Angebote | | | | |
| Angebotspositionen | | | | |
| Aufträge | | | | |
| Auftragspositionen | | | | |
| Artikel / Produkte | | | | |
| Rechnungen (für Umsatz) | | | | |
| Umsatz- / Bewegungsdaten | | | | |

### Auftrag an Stockklauser (10 h)

Vorschlag für den Umfang – kein Vergleich A/B/C, sondern die Grundlage dafür:

- [ ] API-Doku beschaffen und sichten, Zugriff auf `sage-test` einrichten (lesender Benutzer)
- [ ] Tabelle „Datenbereiche“ oben vollständig ausfüllen, mit Beispielabruf je Bereich
- [ ] Anmeldung, Änderungserkennung und Erreichbarkeit (intern/extern) klären
- [ ] Kurze Einschätzung: API oder SQL-Lesen für die Sage-Seite? Was fehlt ggf. auf Sage-Seite?
- [ ] Ergebnis schriftlich bis: 

## Nach den Terminen

- [ ] Ergebnisse in [[HubSpot-Sage-Integration]] übernehmen, Fakten zur API in alkiINFRA eintragen
- [ ] Beim Jour Fixe berichten
