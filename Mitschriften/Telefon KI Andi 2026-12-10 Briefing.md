---
title: Briefing Telefon KI Andi 10.12.2026
datum: 2026-12-10
autor: Kaylee Sachs (IT)
status: Briefing
tags: [briefing, ki, telefon-ki, customer-service]
---

# Briefing Telefon KI Andi - 10.12.2026

Zeitraum/Grundlage: Ersttermin. Einladung „Themen Telefon KI“ von Andi, 09:00–09:30, Teams. Andis Notizen in der Einladung: AVV vom go!Institut, „Markus Stampfer war mal involviert“. Quellen: alkiINFRA `go-insitut-telefon-ki` und `go-institut`, [[Jour Fixe 2026-11-26 Protokoll]] (Themen von Andi), [[Jour Fixe 2026-12-03 Briefing]] (dort nicht angesprochen), [[Servicefalldokumentation KI]], [[KI-Richtlinie]], Asana „OKR Customer Service Projekte“ (Abschnitt 021 – ALKI Wissens- und KI-Plattform).

> [!summary] Auf einen Blick
> - **IST:** KI-Bot von go!Institut nimmt Anrufe im Customer Service an, läuft komplett extern, kein Zugriff auf unsere Dokumente. AVV liegt vor, Key User ist Andi.
> - **Erste Frage: Wie ist der Bot seit dem Ausbau der OpenScape-Anlage (19.11.) angebunden?** Telefonie läuft jetzt über Teams – in alkiINFRA nicht erfasst.
> - **Wünsche (Andi/Asana):** Zugriff auf Dokumente, Einblick in Sendungsverfolgung, Tickets erfassen, Schrauber ankündigen, Reparaturstatus abfragen.
> - **Sicherheitslinie IT (Vorschlag):** Bot bekommt keinen Zugang ins interne Netz und nicht zu SAGE, sondern eine schmale Schnittstelle mit genau den Antworten, die er braucht; Status nur nach Prüfung des Anrufers.
> - **Entscheidung:** Erst klären, was go!Institut technisch anbieten kann (Asana „Telefon KI 2“), oder zuerst die Alternative „Meistertelefon“ ansehen (Asana-Aufgabe heute fällig)?

## 1. IST-Stand und Anbindung
- [x] Wie ist der Bot seit dem Wechsel auf Teams-Telefonie angebunden (Weiterleitung, Direct Routing, eigene Rufnummer)? Läuft er überhaupt noch wie vorher? → alkiINFRA `go-insitut-telefon-ki` ✅ 2026-12-10
→ Notizen:
- [ ] Was macht der Bot heute genau (Begrüßung, Weiterleitung, Rückrufbitte, Mail an Support)? Wohin gehen die Ergebnisse (support@, Teams, Mail an Andi)?
→ Notizen:
- [ ] Wer ist Markus Stampfer, und welche Rolle hatte er bei der Einrichtung (go!Institut, MCS, früherer Telefonanlagen-Dienstleister)?
→ Notizen:
- [ ] Vertrag: Kosten, Laufzeit, Kündigungsfrist bei go!Institut? (Ansprechpartner dort: Manuel Gollner)
→ Notizen:

## 2. Was soll die Telefon-KI künftig können?
- [ ] Priorität der Wünsche festlegen: Dokumente/Wissen, Sendungsverfolgung, Tickets erfassen, Schrauber ankündigen, Reparaturstatus
→ Notizen:
- [ ] Reparaturstatus: Quelle wäre die neue Reparaturverwaltung (SAGE-Modul, Pilot ab Januar, Fertigstellung Q1 2027) – vorher bauen oder darauf warten?
→ Notizen:
- [ ] Sendungsverfolgung: Welcher Versanddienstleister, wo steht die Sendungsnummer (SAGE)?
→ Notizen:
- [ ] Tickets erfassen: Wo soll ein Ticket landen (support@, HubSpot, SAGE, Reparaturverwaltung)?
→ Notizen:
- [x] Dokumente: Welche genau (Bedienungsanleitungen und FAQs = öffentlich/intern, oder auch Kundendaten)? Kandidat: Wissen über alkiAGENT statt eigener Ablage beim Anbieter ✅ 2026-12-10
→ Notizen:

## 3. Sicherheit und Daten (Asana „Telefon KI 1“)
- [x] Grundsatz: kein direkter Zugriff des Bots auf SAGE oder ins interne Netz. Stattdessen eine schmale, nur lesende Schnittstelle (z. B. „Status zu Reparaturnummer X“), die IT kontrolliert, mit eigenem Konto und Protokoll → wie bei [[Servicefalldokumentation KI#SAGE-Schreibzugriff]] ✅ 2026-12-10
→ Notizen:
- [ ] Anruferprüfung: Auskunft zu Reparatur oder Sendung nur, wenn der Anrufer z. B. Reparatur-/Auftragsnummer plus ein zweites Merkmal (PLZ, Kundennummer) nennt – sonst kann jeder fremde Aufträge abfragen
→ Notizen:
- [ ] Tickets: Bot legt nur Entwürfe/Einträge an, keine Änderungen an bestehenden Aufträgen
→ Notizen:
- [ ] Wer baut die Schnittstelle: Gofore (alkiAGENT, Azure) oder IT intern? Passt zum offenen Gofore-Abschluss
→ Notizen:

## 4. Datenschutz
- [x] AVV go!Institut: Andi schickt ihn mir, Prüfung mit Kreiti (Unterauftragnehmer, welche KI-Modelle, Hosting-Standort, Training mit unseren Daten?) ✅ 2026-12-10
→ Notizen:
- [ ] Werden Gespräche aufgezeichnet oder transkribiert? Wie lange gespeichert, wird der Anrufer darauf hingewiesen?
→ Notizen:

## 5. Alternative und nächste Schritte
- [ ] „Meistertelefon“ (LinkedIn-Anfrage, Server laut Anbieter in Nürnberg, Transkript nach jedem Gespräch): Asana-Aufgabe „Alternative Telefon KI“ heute fällig – ansehen oder vertagen?
→ Notizen:
- [ ] Entscheidung: Wer übernimmt Asana „Telefon KI 1–3“ (alle ohne Zuständigkeit und ohne Termin)? Vorschlag: 1 = Kaylee/Andi, 2 = Andi mit go!Institut, 3 = Andi
→ Notizen:
- [x] Priorisierung gegenüber den anderen OKR-Projekten (Andi braucht IT-Unterstützung, Priorisierung mit Alex offen) ✅ 2026-12-10
→ Notizen:

# Notizen

- 

> [!warning] Intern (nicht für die Runde)
> - alkiINFRA `go-insitut-telefon-ki` und `go-institut` sind ungeprüft (Stand Steckbrief Q2/26); Anbindung über Teams nach dem Termin dort nachtragen.
> - Vault-Repo ist über 70 Commits vor `origin`, fremde offene Änderungen (HubSpot-Sage Briefing, Vorfallsbericht eMundo, E-Mail-Sicherheit, E-Mail-Signaturen, Anhänge, Skript) wurden nicht mitcommittet.
