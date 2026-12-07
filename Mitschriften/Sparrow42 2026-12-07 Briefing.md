---
title: Briefing Sparrow42 07.12.2026
datum: 2026-12-07
autor: Kaylee Sachs (IT)
status: Briefing
tags: [briefing, sparrow42, standortbestimmung, security]
---

# Briefing Sparrow42 - 07.12.2026

Zeitraum/Grundlage: Ersttermin, 13:00–13:30 (30 min, Teams) mit Kevin Palinkas (Inhaber palinkas.digital e. K., Sparrow42) und Florian Scholz (Sparrow42). Kreiti ist nicht dabei und bekommt die Ergebnisse. Quellen: Einladung „alki TECHNIK x SP42: Abstimmung Standortbestimmung Security“ (Kevin, 01.12.), Teams-Chat mit Kreiti (26.11.), [[CyberRisikoCheck]], [[IT-Fahrplan]], [[Jour Fixe 2026-12-03 Protokoll]], alkiINFRA. Im Vault gibt es noch keine Themen-Notiz zu Sparrow42. Was Sparrow42 konkret anbietet, steht in keiner meiner Quellen (Kevins Mail nennt nur „Abstimmung eines konkreten Angebots und nächsten sinnvollen Schritten“).

> [!summary] Auf einen Blick
> - Ziel des Termins laut Kevin: **konkretes Angebot** für eine Standortbestimmung Security und nächste Schritte abstimmen. Es gibt keine Agenda und keine Unterlagen.
> - Unsere **eigene Bestandsaufnahme** ist weit, aber nicht perfekt: Infrastruktur in alkiINFRA, Pläne im Vault ([[IT-Fahrplan]], 11 Stationen).
> - Offen ist, **was Sparrow42 zusätzlich liefert** und wie sich das vom **CyberRisikoCheck** (Haupttermin Di 09.03.2027, kostenlos, Interview, kein technisches Audit) abgrenzt.
> - **Entscheidung (bei uns, nicht heute):** Beauftragung braucht die Geschäftsführung (Alex). Heute nichts zusagen, nur Angebot einholen.
> - Kreiti ist nicht dabei: Ergebnis danach kurz an ihn weitergeben.

## 1. Was ist die Standortbestimmung konkret?
- [ ] Was genau liefert Sparrow42 (Interview, technische Prüfung/Scan, Bericht, Maßnahmenplan, Priorisierung)? Wie lange dauert es, und was brauchen sie von uns?
→ Notizen:
- [ ] Was bringt sie **über** den CyberRisikoCheck hinaus (BSI-Scoring über 27 Anforderungen, Interview, keine Tiefenprüfung)? Was würde sich überschneiden?
→ Notizen:
- [ ] Wie gehen sie mit unserer vorhandenen Bestandsaufnahme um (alkiINFRA, [[IT-Fahrplan]]), damit wir nichts doppelt erheben?
→ Notizen:

## 2. Unser Stand (kurz, für Kevin und Florian)
- [ ] Rahmen: alki TECHNIK GmbH, ca. 35 MA, alle mit eigenem Endgerät; Tagesgeschäft über externe Dienstleister (v. a. MCS), IT intern bei mir.
→ Notizen:
- [ ] Bestandsaufnahme: Infrastruktur dokumentiert (IST), geplante Veränderungen als [[IT-Fahrplan]]. Bekannte Schwerpunkte: lokale Adminrechte, Passwörter (Bitwarden), Backup härten, Lizenzumstellung/Intune, 2FA, Netzwerk trennen.
→ Notizen:
- [ ] Was möchten wir von außen bestätigt oder priorisiert haben, was nicht?
→ Notizen:

## 3. Angebot und Rahmen
- [ ] Umfang, Aufwand und Zeitraum im Angebot; wann ist es bei uns? Welches Ergebnis (Bericht, Workshop, Aktionsplan) ist enthalten?
→ Notizen:
- [ ] Kosten und Abrechnung. Offen für uns: Ob die Leistung unter den **Digitalbonus Bayern** fallen kann (der gilt laut Vorgespräch nur für Neueinführungen, nicht für Ersatz oder Updates). Nachfragen, ob Sparrow42 damit Erfahrung hat.
→ Notizen:
- [ ] Zusammenspiel mit MCS: Braucht Sparrow42 Zugriff oder Auskünfte von MCS? Wer koordiniert das?
→ Notizen:
- [ ] Vertraulichkeit/Datenschutz: NDA oder AV-Vertrag nötig, bevor Sparrow42 Einblick in Infrastrukturdaten bekommt? Das klärt Kreiti.
→ Notizen:

## 4. Nächste Schritte
- [ ] Entscheidung: Wer entscheidet bei uns (Alex), bis wann, und was brauchen wir dafür von Sparrow42 (schriftliches Angebot, Leistungsbeschreibung)?
→ Notizen:
- [ ] Zeitplan: Passt ein Start vor dem CyberRisikoCheck (09.03.2027), oder wäre sie sinnvoller danach auf dessen Ergebnissen aufbauend?
→ Notizen:
- [ ] Wer informiert Kreiti über das Ergebnis (ich, kurz nach dem Termin)?
→ Notizen:

# Notizen

- 

> [!warning] Intern (nicht für die Runde): Der IT-Fahrplan ist noch **nicht von Alex freigegeben** (steht aus). Heute deshalb keine Prioritäten oder Zusagen für Maßnahmen nennen. Außerdem sollten die Kosten für die Standortbestimmung vor einer Zusage zur Beauftragung mit Alex abgestimmt sein.
> Hinweis zum Stand der Bestandsaufnahme: In alkiINFRA gibt es offene Sicherheitsbefunde (z. B. unverschlüsseltes und nicht unveränderbares Backup, [Hyper-V Backup](https://infra.internal.alkitronic.com/#/device/hyper-v/Backup?expand=detail); Default-Admin auf der NAS; SSH des eMundo-Servers aus dem Internet erreichbar). Das gehört nicht in ein Erstgespräch, bevor Vertraulichkeit geklärt ist.
