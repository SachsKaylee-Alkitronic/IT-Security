---
title: Protokoll Telefon KI Andi 10.12.2026
datum: 2026-12-10
autor: Kaylee Sachs (IT)
status: Protokoll
tags: [protokoll, ki, telefon-ki, customer-service]
---

# Protokoll Telefon KI Andi – 10.12.2026

Teilnehmende: Andi, Kaylee (Teams). Vorbereitung: [[Telefon KI Andi 2026-12-10 Briefing]]. Grundlage: KI-Zusammenfassung des Teams-Transkripts, von Andi im Chat geteilt (keine eigene Mitschrift im Briefing). Siehe auch [[Teams-Telefonie]], [[Servicefalldokumentation KI]], [[KI-Richtlinie]]. alkiINFRA: [Telefon-KI](https://infra.internal.alkitronic.com/#/app/go-insitut-telefon-ki?expand=detail), [go!Institut](https://infra.internal.alkitronic.com/#/provider/go-institut?expand=detail).

## Ergebnisse

### IST-Stand der Telefon-KI
- Die Telefon-KI läuft als **Pilot** beim go!Institut. Einrichtung ca. **1.000 €**, laufend ca. **59 € pro Monat** für 100 Gesprächsminuten, jede weitere Minute **0,15 €**.
- Anrufe werden an eine **externe Rufnummer weitergeleitet**, dort verarbeitet und als **Zusammenfassung per E-Mail** zurückgeschickt. An wen die Mails gehen, ist im Protokoll nicht festgehalten.
- Die Lösung läuft **vollständig beim Anbieter**. Es gibt keine Verbindung zu internen Datenbanken oder zur Wissensdatenbank im alkiAGENT (Gofore). go!Institut hat nach aktuellem Stand keine Rechte auf interne Systeme.
- Für die Telefon-KI liegt ein **unterschriebener AVV** vor. Bisher wurde er vor allem datenschutzrechtlich bewertet. Ablage laut Andi: `P:\DSMS System Datenschutz varISO\4. Auftragsverarbeitung nach Art. 28 DSGVO`.

### Hosting und Anbindung
- Geprüft werden soll, ob die Telefon-KI in die eigene Infrastruktur bzw. nach Azure verlagert und an die Teams-Telefonie angebunden werden kann.
- Der Anbieter könnte die Rufnummer selbst hosten, **gibt den Quellcode aber nicht heraus**.

### Zugriff auf Wissen
- **Die KI darf bei Kundentelefonaten auf keinen Fall auf geschützte Informationen wie Ersatzteillisten zugreifen.**
- Bei einer Anbindung an die Wissensdatenbank (Azure) müsste sicher sein, dass deren Berechtigungen und Tags zuverlässig an die KI weitergegeben werden.
- Als risikoärmere Variante wurde eine **technisch getrennte Bibliothek nur mit öffentlichen Dokumenten** genannt.
- Bedienungsanleitungen und Website-Inhalte, auf die die Telefon-KI zurückgreift, sind teilweise veraltet.

### Priorisierung
- **IT kann das Thema wegen anderer sicherheitskritischer Aufgaben nicht sofort angehen.** Kapazität für einen ersten Termin sieht Kaylee in den nächsten ein bis zwei Monaten.
- Vor einem Gespräch mit dem Anbieter werden zuerst der AVV und die vorhandenen Unterlagen gesichtet.

### Weitere Themen
- **Support-Postfach:** Andi zeigte, dass Mails aus dem Support-Postfach zusätzlich im persönlichen Gesendet-Ordner und im Support-Posteingang landen und die Absenderauswahl nicht wie gewünscht funktioniert. Wird geprüft und auf den gewünschten Stand gebracht (Termin „Outlook Support Postfach“ heute 14:30).
- **Unternehmenskontext für Claude:** Andi hat das Dokument „Context für alkitronic KI.docx“ (ursprünglich für Gofore erstellt) geteilt und gefragt, ob Claude es zentral bekommen kann. Kaylee: Als zentraler Systemprompt zu lang, stattdessen ein zentraler Skill „Unternehmensprofil“, den Claude bei Bedarf abruft.

## Aufgaben
- [ ] Telefon-KI: Pfad zum AVV, Zusammenfassungen, Transkripte und Projektunterlagen an Kaylee senden (Andi) – AVV-Pfad ist im Chat bereits geschickt
- [ ] AVV-Prüfung: Vorhandene AVVs auf Gültigkeit, tatsächliche technische Anbieter und IT-Sicherheitsanforderungen prüfen, zuerst go!Institut (Kaylee)
- [ ] Telefon-KI: Nach der AVV-Sichtung bewerten, ob und wie sie sicher in der eigenen Infrastruktur bzw. Azure betrieben und an die Teams-Telefonie angebunden werden kann, inkl. Berechtigungen für geschützte Wissensdaten (Kaylee)
- [ ] Telefon-KI: Veraltete Bedienungsanleitungen, Website-Links und Wissensinhalte überarbeiten und die nötigen Aktualisierungen zentral dokumentieren (Andi)
- [ ] Support-Postfach: Outlook so einrichten, dass gesendete Mails nur einmal abgelegt werden und die Absenderauswahl funktioniert (Kaylee)
- [ ] Claude: Skill „Unternehmensprofil“ auf Basis von „Context für alkitronic KI.docx“ bauen und zentral bereitstellen (Kaylee)

## Nachbetrachtung (IT, nach dem Termin)

**1. Die Grundlage ist eine KI-Zusammenfassung.** Namen sind dort teils falsch erkannt. In der Aufgabe zur AVV-Prüfung nennt sie neben go!Institut „GoFor“ (vermutlich Gofore), „Nordiston“ (vermutlich Norizon), „Pipetreff“ (vermutlich Pipedrive) und Asana; der bisherige Prüfer heißt dort „Tietze“. Diese Zuordnungen sind Vermutungen und nicht geprüft.
- [ ] Namen aus der Teams-Zusammenfassung prüfen: Wer ist „Tietze“, welche AVVs sind mit „Nordiston“ und „Pipetreff“ gemeint? (Kaylee)

**2. Das bisherige IST war falsch erfasst.** alkiINFRA führte die Telefon-KI als Teil der früheren Telefonanlage. Laut Termin läuft sie über eine Weiterleitung an eine externe Rufnummer mit Rückmeldung per E-Mail. alkiINFRA ist entsprechend aktualisiert. Offen ist, wo die Weiterleitung seit dem Umstieg auf Teams-Telefonie eingerichtet ist (Teams, Rufnummer, Anrufwarteschleife).

**3. Eigener Betrieb ist ohne Quellcode kaum möglich.** Wenn go!Institut den Quellcode nicht herausgibt, bleibt „eigene Infrastruktur/Azure“ entweder ein Nachbau oder ein Anbieterwechsel. Realistisch sind drei Wege: beim Anbieter bleiben und nur eine schmale, öffentliche Wissensquelle anbinden; Anbieter wechseln (z. B. die Anfrage „Meistertelefon“ in Asana); oder selbst bauen. Einschätzung der IT, nicht im Termin besprochen.

**4. Öffentliche Bibliothek ist der naheliegende erste Schritt.** Eine getrennte Sammlung nur öffentlicher Dokumente (Bedienungsanleitungen, Website) passt zur Pflicht, veraltete Inhalte ohnehin zu überarbeiten, und vermeidet das Berechtigungsrisiko der Wissensdatenbank. Auskünfte zu Aufträgen, Reparaturstatus oder Sendungen (Asana „Telefon KI 3“) sind damit noch nicht abgedeckt und bräuchten eine Prüfung des Anrufers. Einschätzung der IT.

**5. Asana und Protokoll abgleichen.** Die Asana-Aufgaben „Telefon KI 1–3“ im Projekt „OKR Customer Service Projekte“ haben weiter niemanden zugewiesen und keinen Termin.
- [ ] Asana „Telefon KI 1–3“ mit den Aufgaben aus diesem Protokoll abgleichen und zuweisen (Kaylee / Andi)
