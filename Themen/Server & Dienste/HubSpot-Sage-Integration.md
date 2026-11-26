---
title: HubSpot-Sage-Integration
datum: 2026-11-23
autor: Kaylee Sachs (IT)
status: In Klärung – Lastenheft erhalten, API-Prüfung offen
tags: [it-security, hubspot, sage, schnittstelle, crm]
---

# HubSpot-Sage-Integration

> [!summary] Kernaussage
> Im Zuge der laufenden Migration **Pipedrive → HubSpot** soll der Vertrieb kaufmännische Daten aus Sage 100 direkt in HubSpot sehen (Kennzahlen pro Firma, Angebote, Aufträge und Kaufhistorie). Die Daten fließen nur **Sage → HubSpot**, Sage bleibt führend.
> Lastenheft: ![[260929_alkitronic_API Hubspot Sage.pdf]]
> Offen ist vor allem, **was die vorhandene Sage-API kann**. Erst danach lassen sich die Varianten A/B/C bewerten.

## Varianten laut Lastenheft

Die APIs sind in allen Varianten die Grundlage. Unterschied ist, wer das Stück dazwischen baut und betreibt.

| Variante | Was es ist | Anmerkung |
|---|---|---|
| A – Sage-API + Middleware (z. B. Make) | Low-Code-Ablauf: ruft Sage ab, ordnet Felder zu, schreibt nach HubSpot | Für die Sage-API gibt es **keine fertigen Bausteine** (n8n, Make usw.), nur Anbindung per HTTP-Request. Make ist Cloud → Sage müsste aus dem Internet erreichbar sein. |
| B – Standardintegration | Fertiges Produkt (Connector), Lizenz + Einrichtung | Viele „Sage 100“-Connectors sind für das **US-Produkt Sage 100** (ehem. MAS 90), nicht für das deutsche Sage 100. |
| C – Individuelle Integration | Eigener Sync-Dienst (Code), liest Sage per API oder SQL, schreibt per HubSpot-API | Keine neue HubSpot-API nötig. Offen: Hosting, Betrieb, Wartung. |

Ohne fertige Bausteine rücken A und C zusammen: Anmeldung, Paging, Fehlerbehandlung und Änderungserkennung müssen in beiden Fällen von Hand gebaut werden.

## Vorgaben aus Sicht IT-Security (SOLL)

- **Kein Zugriff aus dem Internet auf den Sage-Server.** Die Verbindung läuft von innen nach außen (intern Sage lesen, ausgehend an HubSpot schreiben). Cloud-Middleware wie Make nur, wenn sie Sage nicht direkt erreichen muss.
- **Nur lesender technischer Benutzer** in Sage bzw. SQL, nur die nötigen Datenbereiche.
- **Entwicklung und Tests gegen das Testsystem** (`sage-test`), nicht gegen das Produktivsystem.
- **Zugangsdaten** (Sage-Benutzer, HubSpot Private-App-Token) in Bitwarden, nicht im Code oder in Mails.
- **Datenschutz:** Umsätze und Auftragsdaten landen in der Cloud → AVV für HubSpot und ggf. Middleware prüfen, Kreiti einbinden.
- **Betrieb:** Fehlgeschlagene Läufe müssen gemeldet werden (Bezug [[Monitoring]]); Zuständigkeit festlegen.

## Bekannt aus alkiINFRA (IST, geprüft 2026-11-17)

- Sage 100 9.0 (Office Line 9.0) mit Sage Applikationsserver 2019 auf `sage`, SQL-Instanz `SAGESQL`.
- Der Applikationsserver hat **keine eigenen SData-Endpunkte** in der Registry; die Standard-Ports 5493/5494 sind **nicht belegt**.
- Belegt: 5466 (Sage Security Token Service), 8090 `/AS/` (sehr wahrscheinlich Applikationsserver), 5471/5473/5487/5502 (HTTPS, Sage-Endpunkte).
- Dienst „Sage Cloud Connectivity Client“ läuft – Zweck unbekannt.
- Sage-Partner: Bauknecht Softfolio (SQL-Spezialist Christoph Braun, XRM: Marcel Herzog).
- Daneben gibt es **Sage XRM** (Service/Produktion). Verhältnis zu HubSpot ungeklärt.

## Lücken im Lastenheft

- [ ] Datenmenge: Anzahl Kunden, Angebote, Aufträge; wie viele Jahre Historie?
- [ ] Aktualität / Sync-Frequenz (täglich? stündlich?)
- [ ] Definition Umsatz: Rechnungen oder Aufträge, netto/brutto, Gutschriften und Stornos
- [ ] Zuordnung: Ist die Sage-Kundennummer in HubSpot (aus Pipedrive) sauber gepflegt?
- [ ] Neue Kunden: Wer legt zuerst an, was passiert mit Kunden nur in einem System?
- [ ] Ansprechpartner/Kontakte fehlen in der Matrix
- [ ] Rechte in HubSpot: Wer darf Umsätze sehen?
- [ ] Betrieb: Wer überwacht den Sync, wer behebt Fehler?
- [ ] HubSpot-Edition (Custom Objects nur in Enterprise) – entscheidet über das Datenmodell für Angebote und Kaufhistorie
- [ ] Gibt es heute eine Sage → Pipedrive-Verbindung, die ersetzt werden muss? (alkiINFRA: „Schnittstelle Outlook“, Quelle Visio 2024)
- [ ] Verhältnis Sage XRM ↔ HubSpot klären

## MVP-Vorschlag

1. **Stufe 1:** Kennzahlen pro Firma (Sage-Kundennummer, Umsatz laufendes Jahr/Vorjahr, Datum letzter Kauf, Anzahl/Wert offener Angebote) als Eigenschaften am HubSpot-Unternehmen.
2. **Stufe 2:** Angebote (Kopf) mit Zuordnung zur Verkaufschance.
3. **Stufe 3:** Aufträge mit Positionen / Kaufhistorie, ggf. Angebotspositionen.

## Verlauf

- 2026-11-19 Jour Fixe: Stockklauser (noch 10 h Kontingent) soll die API HubSpot ↔ Sage anschauen. Offen: Warum rät jemand davon ab, die API zu nutzen? → [[Jour Fixe 2026-11-19 Protokoll]]
- 2026-11-23: Lastenheft erhalten, Termin mit dem lokalen Projektverantwortlichen. Sage-API hat keine fertigen n8n-/Make-Bausteine.
- 2026-11-24: 11:00 Termin mit externem Projektansprechpartner, 16:00 API-Termin mit Stockklauser → [[HubSpot-Sage Termine 2026-11-24 Briefing]]
- 2026-11-26 Jour Fixe: Unsere eigenen Anforderungen sind noch nicht klar (Sync-Richtung, führendes System, einmalig oder dauerhaft). **Martin organisiert einen internen Termin mit IT**, bevor weitere Externe einbezogen werden. Softfolio bleibt unser Sage-Dienstleister; zu FDI siehe Protokoll. → [[Jour Fixe 2026-11-26 Protokoll]]
  - [ ] Interner Termin zu den Anforderungen (Martin, mit IT)
