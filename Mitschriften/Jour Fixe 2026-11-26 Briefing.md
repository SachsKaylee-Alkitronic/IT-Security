---
title: Briefing IT Jour Fixe 26.11.2026
datum: 2026-11-26
autor: Kaylee Sachs (IT)
status: Briefing
tags: [jour-fixe, briefing]
---

# Briefing IT Jour Fixe - 26.11.2026

Zeitraum: seit dem letzten Jour Fixe am 19.11.2026. Grundlage: Commits im IT-Security-Vault, Asana, alkiINFRA-Änderungen (43 Einträge: 11 neu, 30 geändert, 2 gelöscht), [[Jour Fixe 2026-11-19 Protokoll]], [[MCS Termin 2026-11-19]], [[Christoph Schmid Termin 2026-11-24 Protokoll]] und [[HubSpot-Sage Termine 2026-11-24 Briefing]].

> [!summary] Auf einen Blick
> - **IT-Fahrplan** liegt als Entwurf vor ([[IT-Fahrplan]]) → heute vorstellen.
> - **Backup:** Laut MCS ist das Backup **unverschlüsselt** (die Mail sagte „verschlüsselt“), die Cloud-Kopie ist **nicht gegen Löschen geschützt**. M365 wird gesichert (ca. 2 TB).
> - **Lokale Admins:** Alle Benutzer sind lokale Admins, dazu das gemeinsame Konto `sysadmin`, dessen Kennwort die IT nicht kennt. LAPS ist nicht aktiv.
> - **Übergabe:** Alle Microsoft-Themen und die Claude-Organisation liegen seit 24.11. bei Kaylee. Claude abgesichert (SSO über Entra, Feedback aus).
> - **HubSpot–Sage:** Start mit kleinem POC (nur Firmen). Die Sage-API läuft vermutlich über die Cloud-Anbindung → mit der Vorgabe „kein Zugriff von außen“ abgleichen.
> - **Neu:** Cyberversicherung (Alex/DVM) und Akquise-Rufnummer für Proaktiv Netzwerken (MCS beauftragt).
> - **Bitwarden-Pilot** läuft (inkl. Kirk), **Bitdefender** bis 16.11.2029 verlängert.

Teilnehmer: Kaylee, Andi, Christoph - Alex hat kurzfristig abgesagt
## 1. IT-Fahrplan (offen vom 19.11.)
- [ ] Zusage aus dem letzten Protokoll: Vorstellung heute. Stationen: Bitwarden, Zabbix, Intune, Altlasten aufräumen, 2FA, Reparaturprozess (Fotos bis KI-Sprachassistent).
→ 
- [ ] Entwurf liegt vor: [[IT-Fahrplan]] (11 Stationen, Meilenstein CyberRisikoCheck). Neu gegenüber dem 12.11.: lokale Adminrechte, Backup härten, Lizenzumstellung vor Intune, Netzwerk trennen, Schulung als Querschnitt.
→ Notizen: Vorgestellt, ist auf viel Anklang gestoßen, jedoch war Alex nicht da für den es am wichtigsten gewesen wäre
→ Verbindliche Zusage für den nächsten Termin wird ersucht
→ Anmerkung andere: 1:1 Regel-Termin zwischen Kaylee und Alex wäre sinnvoll. Dieser Termin dient eher darum sich gegenseitig aktuell zu halten mit IT. Der 1:1 kann der konkreten Entscheidungsfassung dienen. 
- [ ] Monitoring (Zabbix) wartet laut Jour Fixe 12.11. auf den Fahrplan.
→ Notizen: Nur angeschnitten, aber wartet auf Alex.

## 2. Backup und USV (Antworten MCS vom 19.11.)
- [ ] **Backup ist unverschlüsselt**, entgegen der Mail vom 17.11. Die Kopie in der Synology C2 Cloud ist **nicht schreibgeschützt** (die NAS selbst darf dort nicht löschen, Zugang nur bei MCS mit 2FA). → [[Backup und Notfallplan]]
→ Notizen: Angesprochen.
- [ ] Positiv: Microsoft 365 wird gesichert (pro Postfach, ca. 2 TB). Eine vollständige Desaster-Wiederherstellung wurde getestet (Datum unbekannt); neuer Test geplant 2027 Q2/Q3.
→ Notizen: /
- [ ] USV: Hyper-V-Host, LANCOM und Switch hängen dran, **nur der DATEV-Lizenzserver nicht**. Laufzeit ca. 1:30 h. → [[USV Stromversorgung]]
→ Notizen: /
- [ ] Offen bei MCS (Mail an Hans am 23.11., keine Antwort): Sicherungsrhythmus und Aufbewahrung, USV-Modell und Zugangsdaten, PowerChute (MCS prüft, Nachfassen im Dezember), BIOS-Zeitzone des Hyper-V-Hosts (Nachfassen im neuen Jahr).
→ Notizen: /
- [ ] Entscheidung: Verschlüsselung und unveränderbare Cloud-Kopie bei MCS beauftragen?
→ Notizen: Angesprochen.

## 3. Lokale Adminrechte (höchste Priorität)
- [ ] Laut MCS: Rechner werden komplett von Hand eingerichtet, jeder Benutzer ist lokaler Admin, dazu gibt es auf allen Clients das gemeinsame lokale Admin-Konto `sysadmin`. → [[Lokale Admins und LAPS]]
→ Notizen: Von anderen Teilnehmern als sinnvoll erachtet, wartet auf GF Teilnahme zur Freigabe.
- [ ] Kennwort von `sysadmin` ist der IT **unbekannt** (Stichprobe 23.11. auf Kaylees Laptop; die MCS-Angabe „wie Domänenadmin“ ist widerlegt). LAPS nicht aktiv, Rechner liegen in keiner OU.
→ Notizen: /
- [ ] MCS findet das Ziel „Adminrechte entziehen“ gut; Zwischenschritt UAC aktivieren. Mehraufwand bei MCS (Anfahrten) einplanen.
→ Notizen: Mehraufwand von MCS Aufgrund von Kaylee für diese als Überschaubar angesehen. Auch prüfen: Kann das UAC via TeamViewer bedient werden?
- [ ] Rückendeckung der Geschäftsführung für den Entzug der Adminrechte?
→ Notizen: /

## 4. Übergabe Microsoft und Claude (Termin Christoph 24.11.)
- [ ] **Alle Microsoft-Themen** gehen ab sofort an Kaylee. Christoph behält Starke DMS. Anwendungen gehen nach der Key-User-Umfrage an die Key User ([[Ansprechpartnerlandkarte]]).
→ Notizen: Erwähnt.
- [ ] **Claude:** Organisation an Kaylee übergeben, 7 Personen mit Zugriff. Umgesetzt: Feedback („Rate chats“) aus, „Ask alki Technik“ aus, Domain verifiziert, **SSO über Entra**. → [[Claude Team Härtung]]
→ Notizen: Erwähnt, Christoph grob über Änderungen informiert, Details am Montag.
- [ ] Folgetermin Christoph **Mo 30.11., 14:30**: Rollen (Primary Owner wegen Rechnungen), 22 Connectoren prüfen, Lizenzen für Interessenten, Datenregeln für die [[KI-Richtlinie]].
→ Notizen: /
- [ ] Copilot-Lizenzen: abwarten, **Ende Q1/2027** neu bewerten (Claude-Nutzung +700 % in 2 Monaten, Copilot konstant).
→ Notizen: Angesprochen, liegt aber laut Andi auch daran dass die meisten MA mit Copilot Free arbeiten. Controlling Ansicht von Christoph: Man müsste Auditen wer wie viel KI nutzt, weil jeder immer sagt "ich brauche es", aber wenn es in der Praxis nicht genutzt wird zahlt man ein paar hundert Euro umsonst.
- [ ] Entra 25.11.: Fehler beim Verbinden von Geräten (Kirk, Kaylee) behoben (veraltete WIP-Einstellung). Intune wird nicht genutzt und ist nur in Business Premium enthalten, nicht in E3 → relevant für die Intune-Entscheidung vom 19.11.
→ Notizen: Erwähnt.

## 5. HubSpot–Sage-Integration (Termine 24.11.)
- [ ] Ansatz: **pragmatisch**, erster Schritt POC nur mit Firmennamen, Ausbaustufe später Deals/Angebote. Kein Import aus Pipedrive, neuer Datenstamm. Heute wird alles doppelt von Hand gepflegt. → [[HubSpot-Sage-Integration]]
→ Notizen: Unsere eigenen genauen Anforderungen nicht noch gar nicht klar. Wir wissen nicht was von wo wohin syncen soll, was wo Federführend sein soll, und ob es einmalig oder dauerhaft passieren soll. Martin organisiert hier erstmal einen reinen internen Termin (mit Involvierung IT) um das zu definieren bevor wir hier weiter Externe involvieren.
- [ ] Betrieb der Schnittstelle bei uns auf dem Sage-Server. Partnerin bringt **FDI** ins Spiel (bauen solche Schnittstellen laufend).
→ Notizen: Hinweis von an anderen - das hat einen negativen Beigeschmack: Der GF von FDI ist der Bruder von Petra Scherer (Value Hub Ansprechpartnerin). Softfoiio ist und bleibt unser SAGE Dienstleister. Mir gegenüber hat Fr. Scherer nur erwähnt, dass die bereits mit FDI Zusammenarbeiten, nicht dass er ihr Bruder ist.
- [ ] Sage-API wurde von Softfolio umgesetzt (Doku: openapi.sage100.de), läuft vermutlich über die **Cloud-Anbindung**. Anmeldung per M2M-Token „alles oder nichts“. → Widerspricht ggf. der Vorgabe „kein Zugriff von außen auf Sage“.
→ Notizen: /
- [ ] Auftrag an Stockklauser (10 h) noch offen. Gespräch mit Tobi zur Priorität erfolgt?
→ Notizen: Aussehend

## 6. Neu: Cyberversicherung und CyberRisikoCheck
- [ ] Alex hat Infos vom Makler DVM weitergeleitet: Fragebogen mit den Punkten, auf die Versicherer achten. Ein früherer Domain-Scan fiel „nicht positiv“ aus, DVM bietet einen neuen Scan an. Aktuell keine Cyberversicherung, laut Alex nicht eilig.
→ Notizen: Kurz vorgestellt, jedoch war Alex nicht anwesend.
- [ ] Neuen Domain-Scan durch DVM anstoßen? Ergebnis passt als Input zum CRC.
→ Notizen: Aussehend.
- [ ] [[CyberRisikoCheck]]: Termin vereinbart, Teilnehmende informiert. **MCS noch nicht eingeladen.**
→ Notizen: Aussehend.

## 7. Neu: Akquise-Rufnummer Proaktiv Netzwerken (Marina)
- [ ] Eigene Rufnummer nur für die Akquise, dauerhaft an den Anrufbeantworter von Proaktiv Netzwerken weitergeleitet. **MCS am 26.11. beauftragt.** → [[Teams-Telefonie]]
→ Notizen: Erwähnt
- [ ] AVV/TOMs von Kreiti am 26.11. unterschrieben zurückgeschickt. Offen: schriftliche Erlaubnis zur Anzeige der Nummer (§ 120 TKG) separat nötig?
→ Notizen: Erwähnt

## 8. Kurzmeldungen
- [ ] **Bitwarden-Pilot:** Regensburger, Kreiti und Kirk sind onboarded, Pilotphase bis 24.12. → [[Passwort Manager]]
→ Notizen: Erwähnt
- [ ] **Bitdefender:** GravityZone Business Security verlängert bis 16.11.2029 (50–99 Geräte). Konsole verwaltet MCS; eigenes Admin-Konto und Installation bei Susanne offen.
→ Notizen: Erwähnt
- [ ] **Klingelanlage:** Fürbacher muss neue Relais bestellen, Einbau **Di 01.12., 8:00**.
→ Notizen: Erwähnt
- [ ] **Telefonanlage** am 19.11. von MCS ausgebaut, Altgeräte mitgenommen.
→ Notizen: Erwähnt
- [ ] **Werkstatt:** Etikettendrucker BP730i+ (seit Monaten Störung) diagnostiziert und an MCS übergeben. UPS-Labeldruck: Software fehlt bei einer Anwenderin, Installation durch MCS ausstehend. Prüfboxen (Windows 7, kein Upgrade-Pfad) erfasst → [[Prüfboxen Werkstatt]]
→ Notizen: /
- [ ] **Neue Reparaturverwaltung** (Bauknecht Softfolio) in der Pilotphase, Ansprechpartner Andi; Prototyp bis 18.12. laut Asana.
→ Andi: Aus IT-Sicht ist das System live. Es ist an live DBs angebunden usw. Es muss nur noch konfiguriert werden.
→ Dannach das Thema Tablets klären: Mit welchen Tablets soll hier gearbeitet werden, Welche Tablets werden gebraucht? Pilotphase im Januar soll mit diesen erfolgen
- [ ] Jenny hätte gerne Copilot. Was sind die Vorraussetzungen das jemanden zu Lizensieren? Wo muss es beantragt werden?
→ Notizen: KI Nutzung muss Auditable sein. Subscriptions für jeden sind zu teuer. 
→ Gedanke Kaylee: Evtl kann genau hier API Pricing besser sein
→ Andi: KI Anbieter aus Deutschland/EU Prüfen
→ Wir haben aktuell viele verschiedene Anbieter auch in Bezug auf KI, aber keiner weiß wo wirklich was deren Datenschutzanforderungen sind. Es gibt auch Anweisungen keine Firmendaten in z.B. ChatGPT einzufügen aber jeder weiß dass das natürlich trotzdem passiert.

# Themen von Andi

- ASANA Projekt: "OKR Customer Service Projekte" -> Wäre für Sprint bis April toll, aber Andi wird es nicht ohne Unterstützung aus IT schaffen -> Priorisierungsthema
- Für GoFore Projekt fehlt noch sauberer Abschluss: Finale Tests, Übergabe
- alkiAGENT ist jetzt für jeden installierbar
	- Wissensdatenbank von OTH Regensburg soll noch besser angebunden werden (POC ist drinnen, aber nicht gut durchdacht: Rechte usw)
		- Überlegen ob die Wissensdatenbank über den CS hinausgesetzt werden soll (Prozesse, etc...)
	- SAGE Integration planen
- Telefon KI
	- Läuft komplett außerhalb des Unternehmens
	- Wie binden wir die näher an dass sie auch Zugriff auf die Dokumente haben
	- Weiterentwickeln (Genauen Einblick in Sendungsverfolgung, Tickets erfassen)
- Priorisierung ohne Alex nicht möglich
	- Christoph: Wir haben in der Firma das Muster vieles anzufangen aber nichts fertig zu machen. Es wäre mal toll es komplett abzuschließen
	- Ist aber auch ein Thema wo es am meisten brennt
# Liegen geblieben

| Thema                           | Offen                                                                                                                                                                                                                                                                                     | Wer                    |
| ------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------- |
| IT-Fahrplan                     | Fertigstellen und vorstellen (zugesagt für heute)                                                                                                                                                                                                                                         | Kaylee                 |
| [[Monitoring]]                  | Toolentscheidung (Zabbix), wartet auf Fahrplan; was MCS weiter überwacht                                                                                                                                                                                                                  | Kaylee / Markus (MCS)  |
| [[Passwort-Rotation Altlisten]] | Keine Änderung seit 11.11.; Frage „wer rotiert was“ im MCS-Termin unbeantwortet                                                                                                                                                                                                           | Kaylee / MCS           |
| Backup                          | Rhythmus, Aufbewahrung, Verschlüsselung, unveränderbare C2-Kopie                                                                                                                                                                                                                          | Hans (MCS)             |
| USV / Hyper-V                   | PowerChute, USV-Modell und Zugangsdaten, BIOS-Zeitzone                                                                                                                                                                                                                                    | MCS                    |
| Sage                            | SQL-Backup ohne SQL-Agent; verzögerter Start der DMS-Dienste                                                                                                                                                                                                                              | MCS / Sage-Partner     |
| alkiAGENT / Gofore              | Investierte Stunden, Azure-Nutzung/Schulungsumfang, Token-Kosten, in welchem Tenant liegt es? (Rückmeldung erwartet bis 04.12.)                                                                                                                                                           | Kaylee / Andi, Gofore  |
| AVVs                            | MCS hält AVV für nicht nötig → Bewertung Datenschutz; Zabbix, Power Partners, FDI, Logisoft offen                                                                                                                                                                                         | Kreiti                 |
| Servicefalldoku / Norizon       | Preis weiter offen, Build-Entscheidung                                                                                                                                                                                                                                                    | Kaylee / Andi          |
| n8n vs. Activepieces            | n8n am 23.11. gehärtet und aktualisiert; Entscheidung über Produktivbetrieb offen                                                                                                                                                                                                         | Kaylee + Andi          |
| Werkstatt-Tablets               | Termin mit Finki; Intune-Lizenz (nur Business Premium) klären                                                                                                                                                                                                                             | Kaylee                 |
| Bitwarden                       | Kurzanleitung für Nutzer, 2FA-Richtlinie; MCS als Reseller und Funktionskonto für MCS                                                                                                                                                                                                     | Kaylee                 |
| Zugangsdaten bei Dritten        | Klingelanlage (Markus), USV-Netzwerkkarte (Hans), DATEV-Dongle-Server silex (unbekannt) → in Bitwarden                                                                                                                                                                                    | MCS                    |
| DNS                             | Wildcard `*.alkitronic.com` zeigt auf fremde IP                                                                                                                                                                                                                                           | Kaylee / DomainFactory |
| KUS Angebot Digitalisierung     | Fällig 19.11., anschauen                                                                                                                                                                                                                                                                  | Andi                   |
| Hardware                        | 2 unbekannte Laptops bei Ute identifizieren (Mo 30.11.); 4K-Bildschirme Susanne bestellen<br>→ MCS: Keine 4K Bildschirme für Susanne. Ihr Laptop hat keine GPU und wird somit anders als Kaylees Laptop nicht 2 4K Bildschirme ansteuern können -> 2 reguläre Bildschirme werden bestellt | Kaylee / Christoph     |

> [!success] Intern: GitHub – erledigt 2026-11-26
> Mit dem Merge von PR #1 am 23.11. waren die Entra-Lizenzexporte vom 16.11. (`Skripte/*.csv`) im privaten Repo auf GitHub gelandet. Bereinigt am 2026-11-26: Dateien per `git filter-branch` aus der Historie entfernt, Branch `vault-struktur` gelöscht, Repo auf GitHub gelöscht und neu angelegt, `.gitignore` schließt `Skripte/*.csv` und `Claude outputs/` aus. Lokale Sicherung `IT-Security-Backup-2026-11-26` nach einigen Tagen löschen.