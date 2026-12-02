---
title: Briefing Norizon 02.12.2026
datum: 2026-12-02
autor: Kaylee Sachs (IT)
status: Briefing
tags: [briefing, norizon, ki, service]
---

# Briefing Norizon - 02.12.2026

Zeitraum/Grundlage: seit dem Vor-Ort-Termin am 05.11.2026 ([[Servicefalldokumentation Termin 2026-11-05]]). Quellen: [[Servicefalldokumentation KI]], [[Werkstatt Tablets]], Jour-Fixe-Protokolle 12.11./19.11./26.11., alkiINFRA (`norizon`, `norizon-app`), Asana, Kalendereinladung.

Termin: 11:30–14:30, Besprechungsraum, organisiert von Andi. Laut Einladung der **letzte Termin** der Reihe, ein **Pilotworkshop „Wissensmanagement“**: Erfahrungswissen an konkreten Beispielen erfassen, verschiedene Arten der Wissensdoku testen, Software selbst ausprobieren (Laptop oder Handy mitbringen). Zugesagt: Alex, Finki, Zlatko, Angi, Kaylee (optional). Christian Regensburger abgesagt. Anschließend gemeinsames Mittagessen.

> [!summary] Auf einen Blick
> - Letzter Termin der Testphase: Danach steht die **Entscheidung Lizenz / Verlängerung / Eigenbau** an. Der **Preis von Norizon ist seit dem 12.11. offen** (Asana: „Preise von Norizon abwarten“).
> - Bisherige Empfehlung IT: **mit Norizon bis zur neuen Reparaturverwaltung überbrücken** (Pilot ab Januar 2027 mit Tablets), Eigenbau später dort einbetten.
> - Workshop-Fokus ist **Wissensmanagement**, nicht nur Servicefalldoku. Für IT relevant: Wo liegt das Wissen, wie kommt es wieder heraus (Export/API), wer darf es sehen?
> - Tablets: Norizon-Login per **Einmal-Code per Mail** passt schlecht zum Weiterreichen in der Werkstatt → **Entra-SSO** anfragen.
> - SAGE-Übergabe weiter nur manuell („Für SAGE kopieren“), Format mit Angi.

## 1. Preis, Laufzeit und Entscheidung
- [ ] Preis: Was kostet die Lizenz (pro Nutzer, pro Fall, pauschal)? Welche Module (Servicefalldoku vs. Wissensmanagement) kosten extra? → [[Servicefalldokumentation KI]]
→ Notizen:
- [ ] Testphase: Wann endet sie genau? Verlängerung oder Lizenz für wenige Monate (Brücke bis zur Reparaturverwaltung) möglich?
→ Notizen:
- [ ] Mindestlaufzeit und Kündigungsfrist?
→ Notizen:
- [ ] Entscheidung: Wer entscheidet nach dem Termin, bis wann? (Andi / IT; Build-Entscheidung Kaylee oder Gofore hängt am Preis)
→ Notizen:

## 2. Daten, Export und Schnittstellen
- [ ] Gibt es eine **API oder einen Export** (Fälle, Wissenseinträge, Audio)? In welchem Format? Wichtig für SAGE und für einen späteren Wechsel.
→ Notizen:
- [ ] SAGE: Ist eine direkte Anbindung geplant oder bleibt es beim Button „Für SAGE kopieren“? Anbindung an die neue Reparaturverwaltung denkbar?
→ Notizen:
- [ ] Datenhaltung: Wo werden Fälle und Wissen gespeichert (EU-Hosting)? Laut Website auch Betrieb in Kunden-Cloud oder On-Premise möglich – unter welchen Bedingungen?
→ Notizen:
- [ ] Beim Vertragsende: Bekommen wir alle Daten vollständig zurück, und werden sie danach gelöscht?
→ Notizen:

## 3. Anmeldung, Rechte und Tablets
- [ ] **Entra-SSO** (Microsoft-Anmeldung) möglich? Heute Einmal-Code per Mail; auf geteilten Werkstatt-Tablets kostet jeder Wechsel einen Mail-Code. → [[Werkstatt Tablets]]
→ Notizen:
- [ ] Nachvollziehbarkeit: Wird pro Eintrag gespeichert, welche Person ihn erfasst hat? (Pflicht laut Werkstatt-Anforderung)
→ Notizen:
- [ ] Rechte: Kann man steuern, wer welches Wissen sieht (intern/extern, Abteilungen)?
→ Notizen:
- [ ] Läuft die Web-App sauber auf Android-Tablets (Samsung Galaxy Tab Active3), inkl. Mikrofon und Fotos?
→ Notizen:

## 4. Inhalt und Format (Werkstatt, Customer Service, Inside Sales)
- [ ] Trennung **intern/extern**: Wie stellt Nora sicher, dass interne Infos nicht im externen Text landen?
→ Notizen:
- [ ] Format für SAGE mit Angi: Sind die ca. 20 Beispielnotizen bei Norizon angekommen und eingearbeitet?
→ Notizen:
- [ ] Standardfälle (Wartung): Gibt es einen Schnellweg („alles in Ordnung“), damit die Doku nicht länger dauert als die Reparatur?
→ Notizen:
- [ ] Fachbegriffe: Wie gut klappt die Erkennung inzwischen, wer pflegt das Vokabular?
→ Notizen:

## 5. Datenschutz und KI
- [ ] Welche KI-Modelle und Anbieter nutzt Nora (Sprache, Text)? Unterauftragnehmer im AV-Vertrag enthalten?
→ Notizen:
- [ ] Werden Sprachaufnahmen gespeichert? Wie lange, und lässt sich eine Löschfrist einstellen? → Kreiti
→ Notizen:
- [ ] Werden unsere Daten zum Training genutzt?
→ Notizen:

# Notizen

- 

# Liegen geblieben

| Thema | Offen | Wer |
|---|---|---|
| Preis Norizon | Seit 12.11. offen (Asana „Preise von Norizon abwarten“, ohne Zuständigkeit) | Andi / Norizon |
| Testphase verlängern | Nicht geklärt | Andi |
| API/Export, Betrieb in eigener Azure-Umgebung | Bei Norizon nie angefragt | Kaylee |
| Entra-SSO für Norizon | Anfrage bei Nina/Lisa geplant (18.11.), noch nicht gestellt | Kaylee |
| 20 Beispielnotizen für Norizon | Offen, ob geliefert; offen, ob auch externe Notizen | Andi / Angi |
| Build-Entscheidung Eigenbau (Kaylee oder Gofore) | Hängt am Norizon-Preis und an Gofores investierten Stunden (Rückmeldung bis 04.12. erwartet) | Kaylee / Andi |
| 80/20-Analyse Rückfragen | Nicht begonnen | Customer Service / IT |
| Löschfrist Sprachaufnahmen | Nicht mit Datenschutz geklärt | Kreiti |
