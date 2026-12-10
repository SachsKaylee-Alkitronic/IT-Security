---
title: Telefon-KI (go!Institut)
datum: 2026-12-10
autor: Kaylee Sachs (IT)
status: Bewertung – Vorabsichtung AVV/TOMs, nicht entschieden
tags: [ki, telefon-ki, customer-service, datenschutz, avv]
---

# Telefon-KI (go!Institut)

> [!summary] Kernaussage
> Der Voicebot des go!Instituts nimmt Anrufe im Customer Service an und schickt Zusammenfassungen und Sprachaufnahmen per E-Mail. Technisch läuft er auf einer n8n-Instanz bei Hetzner (DE), **Sprache und Dialog laufen aber über ElevenLabs (USA/EU), Zusammenfassungen über OpenAI, Minutenzählung über Supabase (USA/EU)**.
> **Folge für die Weiterentwicklung:** Alles, was der Bot an Wissen bekommt, geht an diese Anbieter. Deshalb nur öffentliche Dokumente anbinden, keine internen Daten.
> **AVV:** unterschrieben am 31.10.2025, aber mit Lücken bei Drittlandübermittlung, Löschfristen, Kontrollrechten und Haftung. Prüfung mit Kreiti nötig.

Protokoll: [[Telefon KI Andi 2026-12-10 Protokoll]]. alkiINFRA: `go-insitut-telefon-ki`, `go-institut`. Siehe auch [[Teams-Telefonie]], [[KI-Richtlinie]].
Unterlagen: [[Anhänge/Telefon-KI/251031_AV-Vertrag_GO_Institut_Internationale_Anbieter_Anpassungen_finale_Version_unterzeichnet.pdf|AV-Vertrag 31.10.2025]], [[Anhänge/Telefon-KI/Toms_Go_Voicebot_alkitronic_07_2025.pdf|TOMs Juli 2025]]

## IST (laut Termin 10.12. und Unterlagen)

- Pilot, Einrichtung ca. 1.000 €, ca. 59 €/Monat für 100 Minuten, 0,15 € je weitere Minute (Andi, 10.12.).
- Anrufe gehen per Weiterleitung an eine externe Rufnummer, Ergebnis kommt per E-Mail.
- Laut AVV Anlage 1 werden **Gesprächsaudio und Transkription** verarbeitet, dazu freiwillig genannte Namen, Firmen, Kontaktdaten. Laut Anlage 3 werden **Zusammenfassungen und Sprachaufnahmen per E-Mail** an Empfänger bei uns geschickt.
- Plattform laut TOMs: eigene n8n-Instanz des go!Instituts, Hosting und Speicher bei Hetzner (Nextcloud, Hetzner Storage).

### Unterauftragsverarbeiter (AVV Anlage 3)

| Anbieter | Leistung | Ort |
|---|---|---|
| Hetzner Online GmbH | Hosting, Orchestrierung, Versand der Zusammenfassungen und Aufnahmen per Mail | DE |
| ElevenLabs Inc. (USA) / Eleven Labs Poland sp. z o.o. | Voicebot, Sprachverarbeitung, Zusammenfassung/Übersetzung, Telefon-Metadaten (Rufnummer) | USA, Europa |
| OpenAI Ireland Ltd. | Zusammenfassung und Übersetzung der Transkripte | USA, Europa |
| Supabase Inc. | Erfassung der Gesprächsminuten | USA, Europa |

## Vorabsichtung AVV und TOMs (IT, 10.12.2026)

> [!warning] Keine Rechtsberatung
> Einschätzung der IT. Die rechtliche Bewertung muss der Datenschutz (Kreiti) bzw. der Datenschutzbeauftragte vornehmen.

### Datenschutz
1. **Drittlandübermittlung ohne genannte Grundlage.** ElevenLabs, OpenAI und Supabase verarbeiten auch in den USA. Der AVV nennt keine Grundlage (EU-Standardvertragsklauseln oder EU-US Data Privacy Framework). § 2 Abs. 3 und § 9 Abs. 8 verlangen sie aber.
2. **Widerspruch zu ElevenLabs.** Die separaten TOMs (Juli 2025) sagen ausdrücklich: mit ElevenLabs **kein AVV und keine SCC** abgeschlossen, nur „Zero Retention Mode“ laut Anbieter. Der AVV (Oktober 2025) führt ElevenLabs trotzdem als genehmigten Subunternehmer. Offen: Wurde inzwischen ein Vertrag geschlossen, und mit welcher Gesellschaft (Inc. oder Poland)?
3. **Keine Löschfrist.** Weder AVV noch TOMs sagen, wie lange Audio, Transkripte und Zusammenfassungen gespeichert werden. Nur bei Vertragsende: Löschung binnen 30 Tagen. Dazu kommen die Kopien in unseren Postfächern.
4. **Aufzeichnung von Anrufern.** Gespräche werden aufgezeichnet. Anrufer müssen vorher informiert werden und ggf. einwilligen (Vertraulichkeit des gesprochenen Wortes). Die TOMs nennen nur einen Hinweis „systemisch oder über begleitende Datenschutzhinweise“. Prüfen, was der Bot zu Beginn tatsächlich sagt.
5. **OpenAI:** keine Aussage, ob Daten zum Training genutzt oder gespeichert werden (API-Bedingungen, Zero Data Retention, EU-Datenresidenz).
6. **Nextcloud** steht in den TOMs, aber nicht in Anlage 3. Vermutlich selbst betrieben auf Hetzner – nachfragen.

### IT-Sicherheit
7. **TOMs sind dünn und teils fehlerhaft.** Anlage 2 nennt als verschlüsselte Protokolle „FTP, Telnet“ (beide unverschlüsselt, vermutlich Vorlagenfehler). Abschnitt III (Verfügbarkeit) ist in Anlage 2 leer; die separaten TOMs nennen dazu verschlüsselte Backups, Redundanz in der Hetzner Cloud und Monitoring. Anmeldung laut Anlage 2 nur mit Benutzername/Passwort, 2FA laut separaten TOMs nur „bei kritischen Systemen“. Keine Zertifizierung der Informationssicherheit bzw. des Datenschutzes (z. B. ISO 27001, BSI C5, SOC 2), keine Pseudonymisierung.
8. **Zwei TOM-Stände.** Vertragsbestandteil ist Anlage 2 (§ 7). Die separaten TOMs (Juli 2025) sind konkreter, aber älter. Klären, welcher Stand gilt.
9. **Meldung von Vorfällen:** „unverzüglich“, aber ohne feste Frist. Wir selbst haben 72 Stunden (Art. 33 DSGVO). Eine Frist von z. B. 24 Stunden wäre üblich.

### Vertrag
10. **Kontrollrechte stark eingeschränkt** (§ 5): Prüfung nur einmal jährlich **und** nur bei begründetem Anlass, Kosten trägt alkitronic inkl. interner Aufwände des Anbieters, der Anbieter kann ablehnen.
11. **Haftung praktisch auf die Jahresvergütung begrenzt** (§ 6 Abs. 7, § 14): bei ca. 59 €/Monat also im Bereich weniger hundert bis ca. 1.700 € im Jahr. Für Subunternehmer nur bei grober Fahrlässigkeit (§ 9 Abs. 6), für Cyberangriffe Dritter gar nicht (§ 6 Abs. 8).
12. **Weisungsberechtigt** sind nur Alexander und Tatjana Kipfelsberger sowie Kreiti (§ 4 Abs. 5). Die Liste stammt aus der Zeit vor Kaylees Start; Andi (Key User) und IT sind nicht eingetragen. Änderungen teilt alkitronic dem Anbieter formlos mit (§ 4 Abs. 4).
13. Laufzeit unbefristet, Kündigung mit 3 Monaten (§ 3, gilt für den AVV; Hauptvertrag liegt nicht vor). § 13 fehlt in der Nummerierung.

### Bedeutung für die Weiterentwicklung
- Jede Anbindung von Wissen oder Auftragsdaten heißt: diese Daten gehen an ElevenLabs/OpenAI. Für **öffentliche Dokumente** (Bedienungsanleitungen, Website) ist das vertretbar, für Ersatzteillisten, Kunden- oder Auftragsdaten nicht ohne geklärte Drittlandgrundlage.
- Auskünfte zu Reparaturstatus oder Sendungen würden personenbezogene Auftragsdaten an die Subunternehmer geben. Erst nach Klärung von Punkt 1–3.
- Vergleich mit Alternativen (z. B. „Meistertelefon“, Server laut Anbieter in Nürnberg) muss dieselben Punkte abfragen: welche Sprach- und KI-Anbieter stecken dahinter?

## Offene Fragen an go!Institut
- [ ] Grundlage für die Übermittlung an ElevenLabs, OpenAI, Supabase (SCC/DPF)? Vertrag mit ElevenLabs inzwischen geschlossen, mit welcher Gesellschaft?
- [ ] Wird ElevenLabs im Zero-Retention-Modus und mit EU-Verarbeitung genutzt? OpenAI mit Zero Data Retention / ohne Training?
- [ ] Wie lange werden Audio, Transkripte und Zusammenfassungen gespeichert? Löschfrist einstellbar?
- [ ] Was sagt der Bot den Anrufern zu Aufzeichnung und KI zu Beginn des Gesprächs?
- [ ] Welcher TOM-Stand gilt? Korrektur Anlage 2 (FTP/Telnet, Verfügbarkeit leer), 2FA für alle Zugänge?
- [ ] Nextcloud: eigener Betrieb bei Hetzner?
- [ ] An welche Adressen gehen die E-Mails mit Zusammenfassungen und Aufnahmen?

## Aufgaben
- [ ] AVV und TOMs mit Kreiti besprechen (Punkte 1–5, 10–12) (Kaylee)
- [ ] Fragen an go!Institut stellen, sobald Kapazität da ist (Kaylee / Andi)
- [ ] Weisungsberechtigte aktualisieren: Andi und Kaylee beim go!Institut nachmelden (Kaylee / GF)
- [ ] Telefon-KI in die Übersicht der KI-Anbieter der [[KI-Richtlinie]] aufnehmen (nutzt OpenAI und ElevenLabs) (Kaylee)
