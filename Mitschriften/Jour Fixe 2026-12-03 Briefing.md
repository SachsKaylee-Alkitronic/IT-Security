---
title: Briefing IT Jour Fixe 03.12.2026
datum: 2026-12-03
autor: Kaylee Sachs (IT)
status: Briefing
tags: [jour-fixe, briefing]
---

# Briefing IT Jour Fixe - 03.12.2026

Zeitraum/Grundlage: seit dem letzten Jour Fixe am 26.11.2026 ([[Jour Fixe 2026-11-26 Protokoll]]). Quellen: Commits im IT-Security-Vault (30 seit 26.11.), alkiINFRA-Änderungen (22 Einträge: 2 neu, 20 geändert) und offene ISSUEs, Asana (offene Aufgaben), Protokolle [[Christoph Schmid Termin 2026-11-30 Protokoll]], [[WAF Besprechung 2026-12-02 Protokoll]], [[Philipp Dorn Termin 2026-12-02 Protokoll]], Briefings [[Norizon 2026-12-02 Briefing]] und [[HubSpot-Sage Anforderungen 2026-12-03 Briefing]].

> [!summary] Auf einen Blick
> - **Entscheidungsbedarf bei Alex** (falls anwesend): IT-Fahrplan, Entzug der lokalen Adminrechte, Backup-Härtung bei MCS, Monitoring (Zabbix), Cyberversicherung/CyberRisikoCheck, Priorisierung der OKR-Projekte. Alle waren am 26.11. offen, weil er fehlte.
> - **KI-Plan mit Christoph abgestimmt (30.11.):** Claude-Team-Konto abgesichert, Microsoft-365-Connector für alle (nur lesend), ChatGPT soll verboten werden. **Mo 07.12. Team-Meeting:** KI-Umfrage präsentieren.
> - **HubSpot–Sage:** Neue Anforderungsbeschreibung liegt vor, heute 09:00 interner Termin mit Martin. Danach: Was lassen wir bei Softfolio schätzen?
> - **Norizon:** Workshop gestern war der letzte Termin der Testphase. Entscheidung Lizenz/Verlängerung/Eigenbau steht an, der Preis ist seit 12.11. offen.
> - **Neu:** Datenaustausch mit Vollnhals (Lösungsvorschlag SharePoint, Rückmeldung an Kreiti offen) und WAF vor Website/Shop (Besprechung 02.12.).
> - **Infrastruktur:** USV fährt den Server jetzt per Skript herunter (Test steht aus), Klingelanlage eingebaut, aber ohne Ton in Teams.

Teilnehmende: im Kalender kein Termin gefunden, daher unbekannt, wer teilnimmt (vorgesehen: Kaylee, Andi, Christoph, Alex).

## 1. Entscheidungen für die Geschäftsführung (alle offen seit 26.11.)
- [x] Entscheidung: **IT-Fahrplan** ([[IT-Fahrplan]]) mittragen? Verbindliche Zusage von Alex war für diesen Termin erbeten. Regelmäßiger 1:1 Kaylee–Alex für Entscheidungen? ✅ 2026-12-03
→ Notizen: IT-Fahrplan: Zustimmung durch Alex, passt für ihn alles. 1:1 kam nicht zur Sprache
- [x] Entscheidung: **Lokale Adminrechte entziehen**? Von den Teilnehmenden am 26.11. als sinnvoll gesehen, Mehraufwand MCS überschaubar. Schritt 1 ist die UAC-Abfrage per Gruppenrichtlinie (Pilot auf Kaylees Laptop), vor dem Entzug braucht es getrennte Admin-Konten. Freigabe der Geschäftsführung fehlt. → [[Lokale Admins und LAPS]] ✅ 2026-12-03
→ Notizen: Freigegeben
- [x] Entscheidung: **Backup bei MCS härten** (Verschlüsselung, unveränderbare Cloud-Kopie)? Heute ist das Backup unverschlüsselt und die Cloud-Kopie löschbar. Dazu in Asana: Backup-NAS fast voll (fällig 31.12.). → [[Backup und Notfallplan]] ✅ 2026-12-03
→ Notizen: Freigegeben
- [x] Entscheidung: **Monitoring (Zabbix)** weiterverfolgen? Wartet seit 12.11. auf den Fahrplan. → [[Monitoring]] ✅ 2026-12-03
→ Notizen: Freigegeben
- [ ] **Cyberversicherung** (Makler DVM): Neuen Domain-Scan durch DVM anstoßen? Aktuell keine Versicherung, laut Alex nicht eilig.
→ Notizen: Nicht angesprochen
- [x] **CyberRisikoCheck:** Termin steht, Teilnahme von Alex ist als verpflichtend vereinbart (19.11.). MCS-Einladung: Stand nicht dokumentiert. → [[CyberRisikoCheck]] ✅ 2026-12-03
→ Notizen: Gleicher Stand wie davor. MCS Einladung soll direkt im Anschluss passieren.
- [ ] Entscheidung: **Priorisierung** der IT-Unterstützung für die OKR-Projekte Customer Service (Sprint bis April) gegenüber den Security-Themen.
→ Notizen: Nicht angesprochen

## 2. KI: Claude, Copilot, Richtlinie (Termin Christoph 30.11., Termin Phil 02.12.)
- [x] **Claude-Organisation:** Primary Owner ist Christoph (Rechnungen), Kaylee Owner, alle anderen User. SSO über Entra wird erzwungen, Lizenzen gibt es nur auf Antrag. → [[Claude Team Härtung]] ✅ 2026-12-03
→ Notizen: Keine Einwände
- [x] **Microsoft-365-Connector für alle freigegeben, nur lesend** (Entwürfe erlaubt), Atlassian-Connector entfernt (nutzt alkitronic nicht), TradingView bleibt (Controlling). Eingerichtet am 30.11. ✅ 2026-12-03
→ Notizen: Keine Einwände
- [x] **Eine Person, ein KI-Tool** (Copilot oder Claude). Copilot: keine bezahlten Lizenzen mehr frei (Anfrage Jenny). Roland bekommt Claude, Tatjana braucht erst eine KI-Strategie. ✅ 2026-12-03
→ Notizen: Keine Einwände
- [x] **ChatGPT-Verbot** mit festem Weg: Umfrage auswerten und am **Mo 07.12.** im Team-Meeting präsentieren, Umzug der Nutzer (bezahlte Abos zuerst), danach Netzwerksperre mit Hinweisseite. Wer bereitet die Umfrage-Auswertung vor? → [[KI-Richtlinie]] ✅ 2026-12-03
→ Notizen: Abgesegnet, Auswertung durch Kaylee
- [x] **Freigabe der KI-Richtlinie** durch Andi, Termin erst nach dem Team-Meeting. Datenschutz: Kreiti ist angeschrieben (Anthropic-DPA, Unterauftragsverarbeiter). ✅ 2026-12-03
→ Notizen: Freigegeben
- [x] **Private Claude-Konten** (Christoph, Phil) ziehen ins Firmenkonto um, Sperre privater Konten ab Mo 07.12. möglich. Regeltermin Nutzungsprüfung alle 2 Monate organisiert Christoph. ✅ 2026-12-03
→ Notizen: Keine Einwände
- [ ] Geplant: regelmäßiges **KI-Treffen** in der Firma (Ansätze teilen). Wer organisiert?
→ Notizen: Treffen erwähnt, keine nähere Entscheidung getroffen

## 3. HubSpot–Sage-Integration (Termin Martin heute 09:00)
- [ ] Die neue Anforderungsbeschreibung (VALUE HUB, Stand 29.11.) regelt die Datenhoheit: Sage führt Kunden, Angebote, Aufträge, Umsätze; HubSpot führt Deals und Kontakte. Stufe 1 liest nur aus Sage, Schreiben in Sage erst ab Stufe 2 und Kontaktmodul. → [[HubSpot-Sage Anforderungen 2026-12-03 Briefing]]
→ Notizen: Nicht angesprochen
- [ ] Ergebnis des Termins von 09:00: Was braucht Inside Sales zuerst (Kunden-Abgleich, Umsatz, Angebote)? Ist in den Quellen noch nicht dokumentiert.
→ Notizen: Nicht angesprochen
- [ ] Entscheidung: Schätzung bei Bauknecht/Softfolio für Stufe 1, Stufe 2 und Kontaktmodul getrennt anfragen? Wer schickt die Mail, bis wann Rückmeldung?
→ Notizen: Nicht angesprochen
- [ ] IT-Vorgabe: Kein Zugriff aus dem Internet auf Sage. Steht noch nicht in der Anforderungsbeschreibung. → [[HubSpot-Sage-Integration]]
→ Notizen: Nicht angesprochen

## 4. Reparaturverwaltung, Norizon und Tablets
- [ ] **Norizon:** Der Workshop am 02.12. war der letzte Termin der Testphase. Jetzt Entscheidung Lizenz, Verlängerung oder Eigenbau. Preis seit 12.11. offen, Einschätzung IT bisher: bis zur neuen Reparaturverwaltung überbrücken. Ergebnis des Workshops ist in den Quellen nicht dokumentiert. → [[Norizon 2026-12-02 Briefing]]
→ Notizen: Andi: Norizon kostet 5000€ einmalig. Wir bekommen den Quellcode, die richten es lokal bei uns ein. Spätere Anpassungen und Updates werden im Fair Use Bereich von ihnen übernommen. Eigenbau wäre im Vergleich unwirtschaftlich. Ein Kauf ist noch nicht freigegeben, aber der Weg geht dazu hin.
- [ ] **Tablets** für die Werkstatt festlegen (Modell, Anzahl), Pilot der Reparaturverwaltung ab Januar 2027. Offen: Anmeldung (Entra-SSO statt Einmal-Code) und Intune-Lizenz. → [[Werkstatt Tablets]]
→ Notizen: Nicht angesprochen

## 5. Datenaustausch Vollnhals und Website/Shop
- [ ] **Vollnhals:** Statt Netzlaufwerkzugriff schlägt die IT eine gemeinsame SharePoint-Ablage vor (Michel als Gast, „B2B Sync“). Phil pflegt den Austausch. Offen: Hat Vollnhals einen eigenen M365-Tenant, Bedarf mit Michel abstimmen, Rückmeldung an Kreiti. → [[Datenaustausch Vollnhals]]
→ Notizen: Nicht angesprochen
- [ ] **WAF vor Website/Shop:** Havasis wird laut MCS von der WAF gesperrt (wechselnde IP-Länder, parallele Angriffe). Entscheidung 02.12.: Havasis soll eine statische IPv4 besorgen, Kommunikation über Carmen/Philipp. Weitere Prüfpunkte mit MCS/DomainFactory laufen. → [[WAF Besprechung 2026-12-02 Protokoll]]
→ Notizen: Nicht angesprochen

## 6. Kurzmeldungen Infrastruktur
- [ ] **USV:** Server wird bei Stromausfall per USB und Skript heruntergefahren (kein PowerChute, Lizenz zu teuer). Testtermin steht aus. Die Zeitzone im BIOS hat MCS behoben, der Boot-Test steht aus.
→ Notizen: Nicht angesprochen
- [ ] **Klingelanlage:** Alle 5 Klingeln sind laut Fürbacher einsatzbereit, der Anruf kommt in Teams an, aber **ohne Ton**. Bei MCS gemeldet, eigene Tests (inkl. Türöffner) offen.
→ Notizen: Nicht angesprochen
- [ ] **Starke DMS / DATEV:** Windows Update hat den Server am 25.11. dreimal während der Arbeitszeit neu gestartet. Die Aussetzer der DATEV-Schnittstelle (Meldung Tobi) sind seit dem 25.11. nicht mehr aufgetreten, abwarten. Ticket bei Reitzner wegen Abstürzen seit dem Update vom 13.10. steht aus.
→ Notizen: Nicht angesprochen
- [ ] **Bitdefender:** Nachfrage bei MCS wegen eigenem Admin-Konto am Fr 04.12.
→ Notizen: Nicht angesprochen
- [ ] **Bitwarden-Pilot** läuft bis 24.12.
→ Notizen: Nicht angesprochen

## 7. Themen von Andi
- [ ] Gofore-Projekt: sauberer Abschluss (finale Tests, Übergabe); Rückmeldung zu Stunden, Azure-Nutzung und Token-Kosten war bis 04.12. erwartet.
→ Notizen: Nicht angesprochen
- [ ] alkiAGENT: Anbindung der Wissensdatenbank (Rechte), Sage-Integration planen; Anbindung von Claude an alkiAGENT wartet auf Gofore.
→ Notizen: Nicht angesprochen
- [ ] Telefon-KI: näher anbinden (Dokumente, Sendungsverfolgung, Tickets).
→ Notizen: Nicht angesprochen

# Notizen

- Andreas/Alex: Großes Anliegen daran die Auftragsabwicklung weg von analogen Listen zu digitalisieren. Siehe Gespräch von vor einiger Zeit hier: [Andreas und Christian](https://teams.microsoft.com/l/chat/19%3Afd8e9380f345437f8d09e80bb10c2fd8%40thread.v2/conversations?context=%7B%22contextType%22%3A%22chat%22%7D)
	- Einschätzung einer Entwicklung mittels Power Automate in einer Woche realistisch
	- Ebenfalls eine software lösung innerhalb einer Woche denkbar
	- Erstmal jedoch abwarten: SAGE in Kombi mit der neuen Reperaturverwaltung haben so ein Feature eingebaut (nicht genau in der Form, aber mit dem selben Resultat). Andreas spricht es beim nächsten OKR an, dann weiterverfolgen
- Christophs bekannter arbeitet bei einer anderen Firma die MDM macht, ebentuell nochmal Alternativen zu Intune anschauen
	- IT: Intune ist für uns "kostenlos" weil wir schon bei MS sind. Alternativen nur dann neu evaluieren falls uns konkret bei MS was fehlt
- Alex: Es gibt Wege MS Lizenzen über Dirttanbieter zu Bulk-Lizensieren, eventuell wird das für uns günstiger. Er kommt hier mit Infos auf uns zu. (für die Lizenzbereinigung)
- Backup: Erwähnt, nach dem Termin klären
- Hardware: Susanne hat die Bildschirme, der alte Bildschirm ist wieder im Serverraum

# Liegen geblieben

| Thema | Offen | Wer |
|---|---|---|
| UAC über TeamViewer | TeamViewer läuft als Dienst auf den Clients; Praxistest mit MCS steht aus | Kaylee / MCS |
| Backup | Rhythmus, Aufbewahrung, Verschlüsselung, unveränderbare C2-Kopie; Backup-NAS fast voll (Asana, fällig 31.12.) | Hans (MCS) |
| Passwort-Rotation Altlisten | Seit 26.11. keine Aktivität in den Quellen gefunden; „wer rotiert was“ mit MCS unbeantwortet | Kaylee / MCS |
| Zugangsdaten bei Dritten | USV-Netzwerkkarte erledigt (in Bitwarden); offen: Klingelanlage (Markus), DATEV-Dongle-Server silex | MCS |
| DNS | Wildcard `*.alkitronic.com` liegt in der DomainFactory-DNS-Verwaltung und zeigt auf dieselbe Adresse wie die `sucuriip.*`-Einträge (92.205.52.200); ob das der Server hinter der WAF ist, ist offen. Außerdem `test`, `imap`, `pop3`, `smtp` aufräumen | Kaylee / DomainFactory |
| AVVs | Power Partners erledigt (AVV mit TOM vorhanden); Zabbix, FDI, Logisoft und Bewertung „MCS hält AVV für nicht nötig“ ohne Änderung seit 26.11. | Kreiti |
| KI-Lizenzen | Antragsweg ausarbeiten, KI-Schulung aktualisieren (Claude, Copilot, agentisches Arbeiten) | Kaylee / Andi |
| Azure DevOps / Quellcode | Wo liegt der Code, wem gehört die Organisation, wer ist Admin? Zeljko befragen; Gofore-Konten `gofore@`, `gofore2@`, `gofore3@` prüfen | Kaylee |
| Unbekannte Laptops bei Ute | 2 Geräte identifizieren und in alkiINFRA erfassen (offen seit 24.11., 30.11. nicht besprochen) | Kaylee |
| Sage | SQL-Backup ohne SQL-Agent; verzögerter Start der DMS-Dienste | MCS / Sage-Partner |
| n8n vs. Activepieces | Entscheidung über Produktivbetrieb offen | Kaylee + Andi |
| Hyper-V (Asana) | VMs TIME und TERMINAL sowie „Interner Switch“ bei MCS erfragen (Offene Aufgabe ohne Termin); Zweck des Internen Switches laut MCS seit 19.11. bekannt | Kaylee |
| KUS Angebot Digitalisierung | Fällig war 19.11., in Asana weiter offen | Andi / Kaylee |
| Klimatisierung | Asana „Klimatisierung mit Alex forcieren“, fällig war 11.11.; Details nicht in den Quellen | Kaylee / Alex |
| Hardware | Bildschirme Susanne sind bestellt (erledigt); AP/Switches in den Besprechungsräumen ansehen (Asana, fällig 04.12.) | Kaylee |

> [!warning] Intern (nicht für die Runde): Der Vault-Stand ist nicht komplett gesichert und eine Sicherheitslücke wartet auf Entscheidung
> - Im Vault liegen 3 nicht committete Änderungen (HubSpot-Briefing, E-Mail-Signaturen, SPF/DKIM/DMARC), die bewusst **nicht** in diesen Commit eingegangen sind. Der Branch ist 25 Commits vor `origin/main`.
> - Die DNS-Einträge `sucuriip.*` machen die Adresse hinter der WAF öffentlich sichtbar; Angreifer könnten die WAF umgehen. Erst mit DomainFactory klären, bevor es in der Runde breit besprochen wird.
> - Die Entra-App „M365 MCP Server for Claude“ hält Schreibrechte (Mail, Kalender, Teams); gesperrt wird nur über die Werkzeug-Einstellungen in Claude. Wird die Admin-Zustimmung erneut erteilt, gelten wieder alle Standardberechtigungen.
