---
title: Protokoll IT Jour Fixe 26.11.2026
datum: 2026-11-26
autor: Kaylee Sachs (IT)
status: Protokoll
tags: [jour-fixe, protokoll]
---

# Protokoll IT Jour Fixe – 26.11.2026

Teilnehmende: Kaylee, Andi, Christoph. **Alex hat kurzfristig abgesagt.** Vorbereitung und Mitschrift: [[Jour Fixe 2026-11-26 Briefing]]. Vorheriger Termin: [[Jour Fixe 2026-11-19 Protokoll]].

> [!warning] Keine Entscheidungen
> Ohne Geschäftsführung konnte nichts freigegeben oder priorisiert werden. Offen für Alex: IT-Fahrplan, Entzug der lokalen Adminrechte, Monitoring (Zabbix), Backup-Härtung, Cyberversicherung, Priorisierung IT-Unterstützung für die OKR-Projekte Customer Service.

## Ergebnisse

### IT-Fahrplan
- [[IT-Fahrplan]] vorgestellt, **viel Anklang**. Alex, für den er am wichtigsten ist, war nicht da.
- Verbindliche Zusage von Alex für den nächsten Termin wird erbeten.
- Vorschlag der anderen Teilnehmenden: **regelmäßiger 1:1 zwischen Kaylee und Alex** für konkrete Entscheidungen. Der Jour Fixe dient eher dazu, sich gegenseitig zur IT auf dem Laufenden zu halten.
- [[Monitoring]] (Zabbix) nur angeschnitten, wartet auf Alex.

### Backup
- Angesprochen (unverschlüsselt, Cloud-Kopie nicht unveränderbar). Entscheidung über die Beauftragung bei MCS offen. → [[Backup und Notfallplan]]

### Lokale Adminrechte
- Von den Teilnehmenden als **sinnvoll** gesehen, Freigabe durch die Geschäftsführung steht aus. → [[Lokale Admins und LAPS]]
- Mehraufwand für MCS wird als **überschaubar** eingeschätzt, weil Kaylee vor Ort viel selbst übernehmen kann.
- Prüfen: Lässt sich die UAC-Abfrage über TeamViewer bedienen (Fernwartung durch MCS)?

### Übergabe Microsoft und Claude
- Übergabe der Microsoft-Themen erwähnt. Christoph grob über die Änderungen an Claude informiert, Details im Termin am Mo 30.11.
- **Copilot:** Die konstante Nutzung liegt laut Andi auch daran, dass die meisten mit Copilot Free arbeiten. Christoph (Controlling-Sicht): KI-Nutzung sollte auditiert werden. Alle sagen „ich brauche es“; wird eine Lizenz in der Praxis nicht genutzt, zahlt man ein paar hundert Euro umsonst.

### KI-Lizenzen (Anfrage Jenny: Copilot)
- Frage: Was sind die Voraussetzungen für eine Lizenz, wo wird sie beantragt?
- KI-Nutzung muss **auditierbar** sein. Abos für jeden sind zu teuer.
- Gedanke Kaylee: API-Abrechnung (nach Verbrauch) könnte hier günstiger sein.
- Andi: KI-Anbieter aus Deutschland/EU prüfen.
- Problem: Es gibt viele verschiedene (KI-)Anbieter, aber niemand weiß, welche Datenschutzanforderungen jeweils gelten. Die Anweisung, keine Firmendaten z. B. in ChatGPT einzufügen, wird erfahrungsgemäß nicht eingehalten. → [[KI-Richtlinie]]

### HubSpot–Sage-Integration
- **Unsere eigenen Anforderungen sind noch nicht klar:** was von wo wohin synchronisiert wird, welches System führend ist, einmalig oder dauerhaft.
- **Martin organisiert einen rein internen Termin (mit IT)**, um das zu definieren, bevor weitere Externe einbezogen werden. → [[HubSpot-Sage-Integration]]
- **FDI:** Hinweis der anderen Teilnehmenden: Der Geschäftsführer von FDI ist der Bruder von Petra Scherer (Ansprechpartnerin des externen Projektpartners). Fr. Scherer hatte gegenüber Kaylee nur erwähnt, dass sie mit FDI zusammenarbeiten. **Softfolio ist und bleibt unser Sage-Dienstleister.**
- Gespräch mit Tobi und Auftrag an Stockklauser: ausstehend.

### Cyberversicherung und CyberRisikoCheck
- Cyberversicherung kurz vorgestellt, Alex nicht anwesend. Neuer Domain-Scan durch DVM: ausstehend.
- [[CyberRisikoCheck]]: MCS-Einladung ausstehend.

### Kurzmeldungen
- Erwähnt: Akquise-Rufnummer Proaktiv Netzwerken ([[Teams-Telefonie]]), Bitwarden-Pilot, Bitdefender, Klingelanlage, Telefonanlage.
- **Neue Reparaturverwaltung (Andi):** Aus IT-Sicht ist das System live und an die Live-Datenbanken angebunden, es fehlt nur noch die Konfiguration. Danach Tablets klären: welche und wie viele? Die Pilotphase im Januar soll mit den Tablets laufen. → [[Werkstatt Tablets]]
- **Hardware Susanne:** Laut MCS keine 4K-Bildschirme. Ihr Laptop hat keine eigene Grafikkarte und kann anders als Kaylees Laptop keine zwei 4K-Bildschirme ansteuern → zwei normale Bildschirme werden bestellt.

### Themen von Andi
- **Asana-Projekt „OKR Customer Service Projekte“:** Sprint bis April wäre gut, Andi schafft es aber nicht ohne Unterstützung der IT → Priorisierungsthema.
- **Gofore-Projekt:** sauberer Abschluss fehlt noch (finale Tests, Übergabe).
- **alkiAGENT** ist jetzt für jeden installierbar.
  - Wissensdatenbank der OTH Regensburg besser anbinden: Der POC ist drin, aber nicht durchdacht (Rechte usw.).
  - Überlegen, ob die Wissensdatenbank über den Customer Service hinaus genutzt werden soll (Prozesse usw.).
  - Sage-Integration planen.
- **Telefon-KI:** läuft komplett außerhalb des Unternehmens. Ziel: näher anbinden, damit sie Zugriff auf Dokumente hat; weiterentwickeln (Einblick in die Sendungsverfolgung, Tickets erfassen).
- **Priorisierung ohne Alex nicht möglich.**
  - Christoph: In der Firma gibt es das Muster, vieles anzufangen und wenig fertigzustellen. Es wäre gut, Themen einmal komplett abzuschließen.
  - Andererseits: Es ist auch eine Frage, wo es am meisten brennt.

## Aufgaben

| Aufgabe | Wer |
|---|---|
| Verbindliche Teilnahme von Alex am nächsten Jour Fixe erbitten; regelmäßigen 1:1 Kaylee–Alex vorschlagen | Kaylee |
| Für Alex vorbereiten: Fahrplan, Adminrechte, Zabbix, Backup-Härtung, Cyberversicherung, Priorisierung OKR-Projekte | Kaylee |
| Prüfen, ob UAC über TeamViewer bedienbar ist | Kaylee / MCS |
| Interner Termin HubSpot–Sage: Anforderungen definieren (Richtung, führendes System, einmalig/dauerhaft) | Martin (mit IT) |
| Gespräch mit Tobi zu HubSpot–Sage; danach ggf. Auftrag an Stockklauser | Kaylee |
| Voraussetzungen und Antragsweg für KI-Lizenzen klären (Anfrage Jenny), Auditierbarkeit, API-Abrechnung, EU-Anbieter | Kaylee / Andi |
| Tablets für die Reparaturverwaltung festlegen (Modell, Anzahl), Pilot ab Januar | Andi / Kaylee |
| Zwei normale Bildschirme für Susanne bestellen | Christoph |
| Neuen Domain-Scan durch DVM anstoßen (nach Rücksprache mit Alex) | Kaylee |
| MCS zum CyberRisikoCheck einladen | Kaylee |
