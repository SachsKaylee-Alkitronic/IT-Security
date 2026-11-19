---
title: Briefing IT Jour Fixe 19.11.2026
datum: 2026-11-19
autor: Kaylee Sachs (IT)
status: Briefing
tags: [jour-fixe, briefing]
---

# Briefing IT Jour Fixe – 19.11.2026

Zeitraum: seit dem letzten Jour Fixe am 12.11.2026. Grundlage: Commits im IT-Security-Vault, Asana, alkiINFRA-Änderungen und das [[Jour Fixe 2026-11-12 Protokoll]].

> [!summary] Auf einen Blick
> - **Incident 17.11.:** MCS zieht beim USV-Anschluss versehentlich den Strom des Hyper-V-Hosts. Sage DMS danach für alle nicht erreichbar, gegen 12:22 behoben. Grundursache: BIOS-Zeitzone UTC+2 auf dem Host.
> - **USV:** jetzt angeschlossen. Akku vor ca. 1 Monat getauscht, ca. 1:30 h Laufzeit. PowerChute fehlt noch.
> - **Bitwarden:** Entra-Blocker gelöst. SSO, SCIM und EU-Server-GPO laufen. Pilot mit 6 Personen bis 25.11.
> - **Backup:** Konzept von MCS erhalten (Active Backup → NAS → Hyper Backup verschlüsselt in Synology C2). Viele Detailfragen offen.
> - **Neu & dringend:** Bitdefender-Lizenzen abgelaufen (Asana 17.11.); Angebot akzeptiert, Ausrollen steht aus.
> - **Monitoring:** MCS-Monitoring ist pro Monitor kostenpflichtig → Entscheidung für eigenes Tool.
> - **Werkstatt-Tablets & MDM:** Tablets da, Kontomodell (Shared Device Mode) und MDM-Vergleich erarbeitet; Empfehlung Intune.
> - **Achtung GitHub:** Der lokale Vault ist 73 Commits vor `origin/main`; letzter Push am 19.10.

## Agenda-Vorschlag

1. **Incident 17.11. + USV** (5 min): Ablauf, Ursache, nächste Schritte (BIOS-Zeit, PowerChute, Wartungsfenster mit MCS).
2. **Bitdefender-Lizenzen abgelaufen** (5 min): Seit wann ohne Schutz? Wann wird ausgerollt?
3. **Vorbereitung MCS-Termin heute nach dem Jour Fixe** (5 min): Fragen priorisieren und ergänzen – Klingelanlage, Backup, USV/PowerChute, Adminrechte, AVV MCS. → [[MCS Termin 2026-11-19]]
4. **Nachholer vom 12.11.** (10 min): Passwort-Rotation (wer rotiert was), n8n vs. Activepieces, Norizon-Preis, CyberRisikoCheck weiterverfolgen (fällig 20.11.).
5. **Werkstatt-Tablets & MDM** (5 min): Shared Device Mode, Intune-Empfehlung, Termin mit Finki.
6. **Bitwarden-Pilot** (3 min): Start bis 25.11., Teilnehmende bestätigen.
7. **IT-Fahrplan** (5 min): Stand der Stationen, wann Vorstellung?
8. **Gofore** (2 min): Stunden und Azure-Nutzung weiter offen.

## 1. Incident 17.11.: Sage DMS nach Stromausfall nicht erreichbar

- Beim Anschließen der USV hat MCS versehentlich das Stromkabel des Hyper-V-Hosts gezogen. Alle VMs fielen hart aus.
- Symptom: „DMS-Anmeldung fehlgeschlagen … d.3 gateway nicht erreichbar“ bei allen Anwendern. Sage, SQL und Port 3400 liefen.
- Ursache: sage bootete mit einer Uhr, die **eine Stunde vorging**. Der d.ecs license server (`dlservice`) blieb in *StartPending* hängen, d.3 kam nur teilweise hoch.
- Behebung durch Kaylee (ca. 12:22): `dlicsvc.exe` beendet, Dienst neu gestartet, Process Manager und d.link neu gestartet. Anwendertest erfolgreich.
- **Grundursache:** BIOS des Hyper-V-Hosts steht auf `UtcP2` (UTC+2), Sommerzeit aus. VMs mit Hyper-V-Zeitsynchronisierung übernehmen die falsche Zeit beim Kaltstart, bis der DC (`ptbtime1.ptb.de`, korrekt) sie korrigiert.
- Dokumentiert in alkiINFRA: `sage/Nicht-Erreichbar`, `hyper-v/VMs`, `sage-dms`.
- Lehren für [[Monitoring]] Phase 2 eingetragen: `dlservice`, Port 3400, Zeitabweichung zum DC, unerwartete Neustarts.

**Offen:** BIOS-Zeitzone durch MCS korrigieren (wirksam erst beim nächsten Neustart); verzögerten Start der DMS-Dienste mit dem Sage-Partner klären.

**Für den Jour Fixe:** Wartungsfenster für BIOS-Korrektur und PowerChute-Test festlegen.

## 2. USV und Hyper-V-Host

- USV war **nie angeschlossen**, ist es seit 17.11. (Hyper-V-Host, Router, Core-Switch laut Asana). → [[USV Stromversorgung]]
- Laut MCS: Akku vor knapp einem Monat getauscht, ca. 1:30 h Laufzeit im Regelbetrieb. Modell weiter unbekannt.
- **PowerChute Network Shutdown fehlt** – bei Stromausfall geht der Host weiter hart aus (Asana, fällig 20.11.).
- Bestandsaufnahme Hyper-V in alkiINFRA: 15 VMs mit Start-/Stoppaktionen, Netzwerk, iLO.
  - VMs TIME und TERMINAL aus, Zweck unklar; „Interner Switch“ ohne VM; Alt-IP 192.168.178.254 am Host.
  - FlexFabric-Karte meldet „Degraded“, Firmware und Treiber älter.
  - iLO: HPE-Werkszertifikat („Do not trust“), Zeitzone GMT+2, kein NTP. Zugangsdaten jetzt in Bitwarden.
  - Stoppaktion fast aller VMs „Save“ statt „Herunterfahren“ – für PowerChute relevant.

## 3. Bitdefender-Lizenzen abgelaufen (neu, 17.11.)

- Laut Asana sind die Bitdefender-Lizenzen abgelaufen.
- Angebot ist akzeptiert, Ausrollen steht aus (fällig 23.11.).

**Für den Jour Fixe:** Seit wann ohne gültige Lizenz? Ist der Schutz in der Zwischenzeit aktiv?

## 4. Passwortmanager Bitwarden

- **Blocker gelöst** (12.11.): Admin-Zugriff auf Entra erhalten.
- SSO über Entra (SAML 2.0) eingerichtet und getestet, Domain `alkitronic.com` verifiziert, signierte Assertions aktiv.
- **SCIM-Bereitstellung** aus Entra aktiv; Zugriff über die Gruppe „Bitwarden Zugriff“.
- **GPO** für EU-Server (Edge-Erweiterung und Desktop-App) an alle ausgerollt (16.11.).
- AVV und TOMs liegen bei Kreiti zur Prüfung.
- Offen: Kurzanleitung für Nutzer; Bitwarden-2FA-Richtlinie vs. MFA über Microsoft.
- Pilot: 6 Personen inkl. Geschäftsführung, Ausrollen bis 25.11.; ein Werkstattkollege soll dabei sein. → [[Passwort Manager]]

**Für den Jour Fixe:** Teilnehmende bestätigen, Pilotstart festlegen.

## 5. Antworten von MCS (vor dem Termin)

- **Backup** (Mail, 17.11.): Active Backup for Business auf der Backup-NAS sichert die VMs → Hyper Backup kopiert verschlüsselt in die Synology C2 Cloud. Zusätzlich wird die Vollnhals-NAS über VPN gesichert. Offen: Aufbewahrung, Unveränderbarkeit der C2-Kopie, Schlüsselverwaltung, Restore-Test, M365.
- **Lokale Adminrechte:** Jeder Benutzer ist lokaler Admin. Folgerung: Entzug der Rechte ist der größere Hebel, LAPS danach als Notfallzugang. → [[Offene Themen Onboarding]]
- **Monitoring:** MCS hat ein Monitoring mit Mail-Alarmen (CRM-Modul), jeder Monitor wird abgerechnet → **eigenes Tool**. → [[Monitoring]]
- **Klingelanlage:** läuft noch nicht, nur Fürbacher kann das Problem beheben.
- **Telefonanlage:** wird durch MCS ausgebaut, Telefonie läuft über Teams. Nachfrage Anfang Februar.
- **Crew-WLAN:** wild geteilt, eigentlich für Privatgeräte; soll irgendwann abgeschafft werden.

Fragenliste für den Termin nach dem Jour Fixe: [[MCS Termin 2026-11-19]]

## 6. Werkstatt-Tablets & MDM (18.11.)

- Samsung Galaxy Tab Active3 (Knox) sind da. Einsatz für neue Reparaturverwaltung und Norizon, gleichzeitig erster **MDM-Pilot**. → [[Werkstatt Tablets]]
- **Personenbezug pro Schritt ist Pflicht** → gemeinsames Konto scheidet aus.
- Vorschlag: **Entra Shared Device Mode** mit Anmeldung per YubiKey (NFC).
- Apps: Norizon (Einmal-Code per Mail, Entra-SSO anfragen), alki App (keine Anmeldung), neue Reparaturverwaltung (**Entra-SSO als Muss-Anforderung**).
- [[MDM Anbietervergleich]]: 7 Anbieter verglichen. Empfehlung **Intune** (in Business Premium enthalten), Windows-Drittanbieter-Patching ggf. ergänzen.

**Für den Jour Fixe:** Termin mit Finki; Ansprechpartner für die Entwicklung der neuen Reparaturverwaltung?

## 7. alkiINFRA-Pflege (12.–19.11.)

25 Einträge geändert, davon 4 neu.

- **Neu:** `bitwarden`, `sage-dms` (d.velop d.3, Dienste/Ports), `dps-workflow-editor`, `wissensdatenbank`.
- **DPS Reparaturverwaltung (alt)** auf sage: seit Langem ungenutzt, läuft weiter, weil die Daten nie gesichert wurden. Kein Supportvertrag; **nicht anmelden** (löst Lizenzkosten aus).
- **sage:** SQL Server-Agent deaktiviert → unklar, wie das SQL-Backup der Sage-Datenbanken läuft.
- **DNS:** Wildcard `*.alkitronic.com` zeigt auf eine fremde IP (92.205.52.200). `reparatur.alkitronic.com` nur intern.
- **dc:** DNS-Zonen gegenübergestellt, Zeitquelle `ptbtime1.ptb.de` geprüft.
- **alkiAGENT:** Rechte aus dem Teams-Account, Wissensdatenbank angebunden, Abrechnung über MCS; Gofore 85 €/h.
- **office365:** Anleitung zur Sendesperre in Defender (Massenversand).
- **mcs:** neuer Ansprechpartner Ludwig Fuchs; Switches 02/05 mit Zugängen in Bitwarden, Standort Switch05 unbekannt.

## 8. Erledigt laut Asana (12.–19.11.)

**IT-Security**
- Bitwarden: Fertigstellung der Einrichtung, Zugriffe von MCS, Bitwarden VW TOTP (12.11.).
- Zugriff Microsoft Entra (12.11.).
- USV 0 V verfolgen (17.11.).
- MCS Klingel + Telefon Entsorgung: Anruf erledigt, Folgeaufgaben angelegt (17.11.).
- Ausnahme-Ausgangsrichtlinie (Antispam) in Defender wieder deaktiviert (19.11.).
- 2FA: ersetzt durch neue Aufgabe im IT-Security-Projekt (16.11.).

**Organisation / Sonstiges**
- Besprechungsraum Beamer/Kamera, CI-Vorlagen, Durchwahl, KIT+ angeschaut (16.11.).
- Onboarding Kirk angelegt (Christoph Schmid, 12.11.); IT-relevant: Rechner aufsetzen, Sage/DMS, Smartphone.

**Fällig in den nächsten Tagen**
- 19.11.: KUS Angebot Digitalisierung
- 20.11.: PowerChute (Nachverfolgung MCS), Klingelanlage Termin Fürbacher, CyberRisikoCheck weiterverfolgen?, Bürosituation (Umzug Ziegler-Büro)
- 23.11.: Bitdefender ausrollen
- 25.11.: Bitwarden-Pilot
- 31.12.: Backup-NAS fast voll

## 9. Nachholer vom 12.11.

Am 12.11. waren nur Andi und Kaylee da. Folgende Briefing-Themen wurden nicht besprochen:

| Thema | Stand heute | Fragen |
|---|---|---|
| [[Passwort-Rotation Altlisten]] | Keine Änderung seit 11.11. | Wer rotiert was (IT / MCS / Partner)? Originale gesperrt? |
| n8n vs. Activepieces | Keine Änderung | Feedback des Kollegen? Entscheidung? |
| PKI / Caddy | Keine Änderung | RDP-Zertifikate, Backup-Abstimmung |
| Servicefalldoku / Norizon | Preis weiter offen | Preis da? Testphase verlängert? Build-Entscheidung |
| alkiAGENT Token-Kosten über MCS | Offen | Höhe, Aufschlag? |
| alkiAGENT OpenAI-Endpoint | Offen bei Gofore | Nachhaken |
| [[CyberRisikoCheck]] | Vorgespräch 12.11.; Backup-Konzept als Nachweis ergänzt | Weiterverfolgen? (fällig 20.11.) |
| AVVs (Zabbix, Power Partners, MCS, FDI) | MCS-AVV seit 07.07.2025 angefordert | Eskalieren? |
| `webapi`-IIS / LANCOM-Portweiterleitungen | Keine Änderung | Wer inventarisiert? |

## 10. Aufgaben aus dem Protokoll 12.11.

| Aufgabe | Wer | Stand |
|---|---|---|
| IT-Fahrplan erstellen | Kaylee | In Arbeit (Bitwarden, Zabbix, Intune, Altlasten, 2FA, Reparaturprozess), noch nicht im Vault |
| Gofore-Stunden für alkiAGENT erfragen | Kaylee / Andi | Offen, Rückmeldung Gofore steht aus |
| Mit Gofore klären, was wir in Azure nutzen → Schulungsumfang | Kaylee / Andi | Offen |
| OKR-Hinweis: Mitarbeitende können auf Kaylee zukommen | Andi | ? |
| Anforderungen Werkstatt-Geräte mit Finki klären | Kaylee | Teilweise (siehe 6), Abstimmung mit Finki offen |

## 11. Sonstiges

- Vault: 73 Commits nicht nach GitHub gepusht (letzter Push 19.10.).
- Ordner `Skripte/` (Entra-Lizenzreport, CSV-Exporte vom 16.11.) ist nicht im Repo. Die CSVs enthalten Benutzerdaten → vor einem Push per `.gitignore` ausschließen.

## Offene Punkte / Entscheidungsbedarf (Übersicht)

| Thema | Offen | Wer |
|---|---|---|
| Hyper-V | BIOS-Zeitzone korrigieren, Wartungsfenster | MCS |
| USV | PowerChute einrichten und testen; was hängt genau dran? | MCS / IT |
| Sage DMS | Verzögerter Start der DMS-Dienste | IT / Sage-Partner |
| Sage | Wie läuft das SQL-Backup ohne SQL-Agent? | MCS / Sage-Partner |
| Bitdefender | Lizenzlücke, Ausrollen | IT |
| Backup | Aufbewahrung, Unveränderbarkeit C2, Schlüssel, Restore-Test, M365 | MCS |
| Adminrechte | Vergabe (GPO?), gemeinsames lokales Admin-Konto, Bedarf | MCS |
| Bitwarden | Pilotstart, Kurzanleitung, 2FA-Richtlinie | IT |
| Werkstatt | Termin Finki, Ansprechpartner neue Reparaturverwaltung | IT |
| Altlisten | Rotation planen, Zugriff beschränken | IT, MCS |
| AVV | Bitwarden (Kreiti), Zabbix, Power Partners, MCS, FDI | IT / Datenschutz |
| alkiAGENT | Endpoint, Token-Kosten, Gofore-Stunden, Schulungsumfang | Gofore / MCS |
| CyberRisikoCheck | Weiterverfolgen? | IT |
| Automatisierung | n8n vs. Activepieces | IT + Kollege |
| DNS | Wildcard `*.alkitronic.com` auf fremde IP | IT / DomainFactory |
| IT-Fahrplan | Fertigstellen und vorstellen | Kaylee |
