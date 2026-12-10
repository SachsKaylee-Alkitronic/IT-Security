---
title: Briefing HubSpot-Sage Anforderungen 03.12.2026
datum: 2026-12-03
autor: Kaylee Sachs (IT)
status: Briefing
tags: [briefing, hubspot, sage, schnittstelle]
---

# Briefing HubSpot-Sage Anforderungen - 03.12.2026

Zeitraum/Grundlage: seit [[HubSpot-Sage Termine 2026-11-24 Briefing]] und [[Jour Fixe 2026-11-26 Protokoll]]. Quellen: Einladung Martin (09:00–09:30, kleiner Besprechungsraum; Martin, Tobias Scheil, Marina Fisch, Kaylee), Mail Petra Scherer vom 30.11. mit Anhang „Anforderungsbeschreibung Schnittstelle Sage 100 ↔ HubSpot“ (VALUE HUB, Stand 29.11.2026, Word + PDF), Themen-Notiz [[HubSpot-Sage-Integration]].

> [!summary] Auf einen Blick
> - **Ziel laut Martin:** festlegen, welche Sage-Daten Inside Sales zeitnah in HubSpot braucht → Priorisierung.
> - **Neue Anforderungsbeschreibung:** Stufe 1 (MUSS) nur Sage → HubSpot: Bestandskunden-Abgleich, Umsatz 3 Jahre + Hauptprodukte, Angebote am Deal. Stufe 2 HubSpot → Sage bei Deal-Phase „Angebot erstellen“. Optionales Kontaktmodul: Ansprechpartner nur noch in HubSpot, Kopie nach Sage innerhalb von Minuten.
> - **Datenhoheit ist jetzt geregelt:** Sage führt Bestandskunden, Angebote, Aufträge, Umsätze, Artikel. HubSpot führt Deals, Neukunden bis zur Sage-Anlage und **Kontakte**. Viele Lücken aus dem alten Lastenheft sind damit geschlossen (Frequenz, Umsatzdefinition, Kontakte, Monitoring, Testumgebung).
> - **Stufe 1 braucht trotzdem Mitarbeit in Sage:** Deal-Referenz als Zusatzfeld am Angebot (manuell durch Innendienst), Sage-Kundennummer bei Neukunden manuell in HubSpot nachtragen, Merkmal „Hauptprodukt“ in Sage nötig.
> - **Schreibzugriff auf Sage** erst ab Stufe 2 / Kontaktmodul – bewusst entscheiden. Unsere Vorgabe „kein Zugriff aus dem Internet auf Sage“ steht nicht im Dokument (Make wird als Option genannt).
> - **Entscheidung:** Was beauftragen wir zur Schätzung, wer schickt die Mail an Bauknecht/Softfolio, mit welchem Rückmeldedatum?

## 1. Priorisierung für Inside Sales (Kern des Termins)
- [ ] Reicht Stufe 1 für den Start? Reihenfolge innerhalb Stufe 1: Kunden-Abgleich → Umsatz/Kaufhistorie → Angebote?
→ Notizen:
- [ ] Umsatz/Kaufhistorie (AF 2): Umsatz lfd. Jahr/Vorjahr/Vorvorjahr netto aus Rechnungen, letzter Kauf, Anzahl Aufträge, Hauptprodukte; Aufträge mit Positionen im HubSpot-Objekt „Aufträge“; täglich (nachts). Passt das?
→ Notizen:
- [ ] Angebote (AF 3): mind. stündlich, sonst täglich akzeptabel. Was brauchen wir wirklich? Positionen und PDF sind nur KANN.
→ Notizen:
- [ ] Kontaktmodul (AF 5) jetzt mit schätzen lassen oder später? Laut Dokument mit Stufe 1 kombinierbar.
→ Notizen:
- [ ] Wer darf Umsätze in HubSpot sehen? (steht nicht im Dokument)
→ Notizen:

## 2. Offene Punkte aus der Anforderungsbeschreibung, die wir beantworten müssen
- [ ] Anzahl Sage-Kunden für die Erstbefüllung; inaktive Kunden (letzter Kauf > 5 Jahre) ausschließen? (VALUE HUB empfiehlt ja)
→ Notizen:
- [ ] Kunden mit mehreren Sage-Kundennummern (Standorte, abweichende Rechnungsadressen) – wie abbilden?
→ Notizen:
- [ ] Vorab-Prüfung: Haben alle Bestandskunden in HubSpot eine Sage-Kundennummer? (Dokument sagt, sie wird „seit Beginn der HubSpot-Einführung gepflegt“) Wer prüft?
→ Notizen:
- [ ] Neukunden in Stufe 1 (1f): Prozessregel „Innendienst trägt Sage-Nr. in HubSpot nach“ oder Zusatzfeld HubSpot-ID in Sage?
→ Notizen:
- [ ] Deal-Referenz (3b): Innendienst trägt sie bei Angebotserstellung in Sage ein – mit Marina/Inside Sales machbar? Wie kommt sie mit der Anfrage mit?
→ Notizen:
- [ ] Hauptprodukte (nur Schrauber, kein Zubehör): gibt es dafür ein Merkmal in Sage (Produktgruppe/Artikelkategorie)?
→ Notizen:
- [ ] Kontaktmodul: Wie viele Ansprechpartner in Sage? Umgang mit Sage-Ansprechpartnern ohne HubSpot-Treffer (inaktiv / lassen / nach HubSpot übernehmen)? Rollen in Sage (Angebot, Lieferung, Rechnung)?
→ Notizen:
- [ ] Stufe 2: Pflichtfelder Kundenanlage in Sage, Nummernkreis, Kundenart (Kunde vs. Interessent)
→ Notizen:

## 3. Vorgaben IT (vor dem Versand ins Dokument)
- [ ] **Kein Zugriff aus dem Internet auf den Sage-Server.** Ergänzen in Kap. 9 „Sicherheit“: Integration läuft intern und verbindet ausgehend zu HubSpot. Cloud-Middleware (Make) nur, wenn Sage dafür nicht von außen erreichbar sein muss. → [[HubSpot-Sage-Integration]]
→ Notizen:
- [ ] Kontaktmodul „innerhalb von Minuten“ per HubSpot-Webhook würde eine von außen erreichbare Gegenstelle brauchen → Abfrage nach Änderungsdatum von innen bevorzugen (Dokument lässt beides offen).
→ Notizen:
- [ ] Rechte: Stufe 1 nur lesender technischer Benutzer in Sage. Stufe 2/Kontaktmodul: Schreiben nur auf Kunden/Interessenten und Ansprechpartner. Laut 24.11. ist die Sage-API ein M2M-Token „alles oder nichts“ → mit Softfolio klären.
→ Notizen:
- [ ] Dokument fordert bereits: Monitoring mit Meldung an verantwortliche Person, keine Dubletten, Minimalrechte, EU-Hosting, AVV, Testinstanz + HubSpot-Sandbox, Doku/Betriebshandbuch. → Wer ist die „verantwortliche Person“ im Betrieb? (Am 24.11.: Betrieb bei uns auf dem Sage-Server)
→ Notizen:
- [ ] Datenschutz: Umsätze und Kontakte in HubSpot → AVV HubSpot / Middleware, Kreiti einbinden.
→ Notizen:

## 4. Weiteres Vorgehen
- [ ] Entscheidung: Schätzung für Stufe 1, Stufe 2 und Kontaktmodul getrennt anfragen (so im Dokument) – alles oder nur Stufe 1 + Modul?
→ Notizen:
- [ ] Mail an Bauknecht/Softfolio: Absender (Entwurf in Martins Namen), Word-Fassung mit unseren Ergänzungen (IT-Vorgaben, Antworten aus Abschnitt 2), Rückmeldedatum
→ Notizen:
- [ ] Nach Eingang der Schätzung: Bewertung mit VALUE HUB – Schnittstelle oder vorerst Workaround ohne Schnittstelle?
→ Notizen:
- [ ] Stockklauser (10 h) für die API-Prüfung noch nötig? Kap. 10.1 lässt Softfolio die API prüfen und die Doku liefern.
→ Notizen:

# Notizen

- 

# Liegen geblieben

| Thema | Offen | Wer |
|---|---|---|
| Eigene Anforderungen (Richtung, führendes System, einmalig/dauerhaft) | Durch Anforderungsbeschreibung weitgehend beantwortet; heute bestätigen | Martin (mit IT) |
| Gespräch mit Tobi zu HubSpot–Sage, danach ggf. Auftrag an Stockklauser | Ausstehend | Kaylee |
| Sage-API-Doku | Ansprechpartner hat sie nicht mehr; jetzt in Kap. 10.1 bei Softfolio angefragt | Softfolio |
| Verhältnis Sage XRM ↔ HubSpot | Nicht im Dokument | offen |

> [!warning] Intern (nicht für die Runde): FDI-Hinweis aus dem Jour Fixe 26.11. beachten – Softfolio bleibt unser Sage-Dienstleister. Kap. 2c des Dokuments gibt an, Umsatz-Eigenschaften und das Objekt „Aufträge“ seien mit Professional ohne Zusatzlizenz möglich, und bittet Softfolio, das zu bestätigen. Selbst geprüft habe ich das nicht.
