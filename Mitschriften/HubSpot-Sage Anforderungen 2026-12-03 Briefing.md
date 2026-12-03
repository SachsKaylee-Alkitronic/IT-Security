---
title: Briefing HubSpot-Sage Anforderungen 03.12.2026
datum: 2026-12-03
autor: Kaylee Sachs (IT)
status: Briefing
tags: [briefing, hubspot, sage, schnittstelle]
---

# Briefing HubSpot-Sage Anforderungen - 03.12.2026

Zeitraum/Grundlage: seit [[HubSpot-Sage Termine 2026-11-24 Briefing]] und [[Jour Fixe 2026-11-26 Protokoll]]. Quellen: Einladung Martin (09:00–09:30, kleiner Besprechungsraum; Martin, Tobias Scheil, Marina Fisch, Kaylee), Mail Petra Scherer vom 30.11. „Überarbeitete Anforderungen Schnittstelle Sage 100 / HubSpot“ (Word + PDF im Anhang), Themen-Notiz [[HubSpot-Sage-Integration]].

> [!summary] Auf einen Blick
> - **Ziel laut Martin:** festlegen, welche Sage-Daten zeitnah in HubSpot gebraucht werden, um Inside Sales zu entlasten → Priorisierung.
> - **Neue Anforderungsbeschreibung (Scherer, 30.11.):** Stufe 1 nur Sage → HubSpot (Bestandskunden, Umsatz 3 Jahre + Hauptprodukte, Angebote am Deal). Stufe 2 HubSpot → Sage (Unternehmen + Ansprechpartner bei Angebotserstellung). Neu: optionales Modul „Kontakte nur noch in HubSpot pflegen, automatisch nach Sage“.
> - **Ab Stufe 2 / Kontaktmodul braucht die Schnittstelle Schreibrechte in Sage** – das ändert die bisherige Annahme „Sage führend, nur lesen“.
> - **Kundenabgleich über die Sage-Kundennummer**, die laut Mail in HubSpot „bereits als eindeutige Eigenschaft gepflegt“ wird → prüfen (am 24.11.: kein Import aus Pipedrive, neuer Datenstamm).
> - **Entscheidung: Wer schickt die Mail an Bauknecht/Softfolio, mit welchem Rückmeldedatum?** Erbeten ist eine Aufwandsschätzung getrennt nach Stufe 1, Stufe 2 und optionalem Modul.

## 1. Priorisierung: Was braucht Inside Sales zuerst?
- [ ] Reicht Stufe 1 (Sage → HubSpot) für den Start? Was davon zuerst: Bestandskunden, Umsatzhistorie, Angebote?
→ Notizen:
- [ ] Welche Kennzahlen genau am Unternehmen: Umsatz pro Jahr (3 Jahre), Hauptprodukte, letzter Kauf, offene Angebote?
→ Notizen:
- [ ] Umsatz-Definition: Rechnungen oder Aufträge, netto, Gutschriften/Stornos?
→ Notizen:
- [ ] Wie aktuell muss es sein (täglich reicht? stündlich?)
→ Notizen:
- [ ] Wer darf Umsätze in HubSpot sehen?
→ Notizen:

## 2. Führendes System und Sync-Richtung (offen seit Jour Fixe 26.11.)
- [ ] Entscheidung: Bleibt Sage für Kunden/Stammdaten führend? → [[HubSpot-Sage-Integration]]
→ Notizen:
- [ ] Entscheidung: Wollen wir das optionale Kontaktmodul (Ansprechpartner nur noch in HubSpot)? Dann ist HubSpot für Kontakte führend; Pflege in Sage entfällt.
→ Notizen:
- [ ] Neukunde: Interessent in HubSpot wird Kunde – wer legt in Sage an (manuell vs. Stufe 2 / „In Sage übertragen“-Button, Wunsch Marina)?
→ Notizen:
- [ ] Ist die Sage-Kundennummer bei allen Bestandskunden in HubSpot gepflegt? Wer prüft/ergänzt?
→ Notizen:
- [ ] Rolle von Sage XRM neben HubSpot?
→ Notizen:

## 3. Vorgaben IT (kurz einbringen)
- [ ] Kein Zugriff aus dem Internet auf den Sage-Server; Verbindung nur von innen nach außen. Der Dienstleister soll den Weg empfehlen (Mail gibt ihn bewusst nicht vor) – diese Vorgabe gehört mit in die Mail.
→ Notizen:
- [ ] Stufe 1: nur lesender technischer Benutzer. Stufe 2/Kontaktmodul: eingeschränkter Schreibzugriff nötig → bewusst entscheiden.
→ Notizen:
- [ ] Entwicklung/Tests gegen `sage-test`; Betrieb und Fehlermeldungen: wer?
→ Notizen:
- [ ] Datenschutz: Umsätze in HubSpot (Cloud) → AVV HubSpot / ggf. Middleware, Kreiti einbinden.
→ Notizen:
- [ ] Edition laut Mail: Sales Hub + Marketing Hub **Professional**. Custom Objects gibt es nach bisherigem Stand erst in Enterprise → Angebote/Umsatz als Eigenschaften bzw. am Deal abbilden (vom Dienstleister bestätigen lassen).
→ Notizen:

## 4. Weiteres Vorgehen
- [ ] Mail an Bauknecht/Softfolio: Absender (Entwurf ist in Martins Namen), Anhang, Rückmeldedatum, ggf. eigene Ergänzungen in der Word-Fassung (IT-Vorgaben, Umsatzdefinition, Sync-Frequenz)
→ Notizen:
- [ ] Nach Eingang der Schätzung: gemeinsame Bewertung mit VALUE HUB – Schnittstelle oder vorerst Workaround ohne Schnittstelle?
→ Notizen:
- [ ] Stockklauser (10 h) für API-Prüfung noch nötig, oder übernimmt das Softfolio mit der Schätzung?
→ Notizen:

# Notizen

- 

# Liegen geblieben

| Thema | Offen | Wer |
|---|---|---|
| Eigene Anforderungen (Richtung, führendes System, einmalig/dauerhaft) | Wird in diesem Termin geklärt | Martin (mit IT) |
| Gespräch mit Tobi zu HubSpot–Sage, danach ggf. Auftrag an Stockklauser | Ausstehend | Kaylee |
| Sage-API-Doku | Softfolio anschreiben; Ansprechpartner hat die Doku nicht mehr | Kaylee / Softfolio |
| Lücken im Lastenheft (Datenmenge, Sync-Frequenz, Umsatzdefinition, Rechte, Betrieb) | Teilweise in neuer Fassung? Anhang noch nicht geprüft | Kaylee |

> [!warning] Intern (nicht für die Runde): Der Word-/PDF-Anhang der neuen Anforderungsbeschreibung wurde für dieses Briefing nicht gelesen, nur die Mail. FDI-Hinweis aus dem Jour Fixe 26.11. beachten – Softfolio bleibt unser Sage-Dienstleister.
