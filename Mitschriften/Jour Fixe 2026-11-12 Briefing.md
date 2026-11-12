---
title: Briefing IT Jour Fixe 12.11.2026
datum: 2026-11-12
autor: Kaylee Sachs (IT)
status: Briefing
tags: [jour-fixe, briefing]
---

# Briefing IT Jour Fixe – 12.11.2026

Zeitraum: seit dem letzten Jour Fixe am 05.11.2026. Grundlage: Commits im IT-Security-Vault, Notizen und erledigte Asana-Aufgaben.

> [!summary] Auf einen Blick
> - **Neu & dringend:** Altlisten mit Klartext-Passwörtern gefunden, für alle Mitarbeitenden lesbar → Projekt [[Passwort-Rotation Altlisten]] gestartet.
> - **In Betrieb:** Caddy Reverse Proxy mit Zertifikaten der internen CA (pgAdmin, n8n, Activepieces).
> - **Blocker:** Bitwarden-SSO wartet auf Entra-Admin-Zugriff von MCS.
> - **Im Test:** n8n und Activepieces auf docker01 (Automatisierung für einen Kollegen).
> - **Entscheidungsreif vorbereitet:** Monitoring – Zabbix Cloud vs. On-Prem.
> - **alkiAGENT:** Berechtigungsprüfung umgesetzt; offen sind OpenAI-kompatibler Endpoint (bei Gofore angefragt) und Token-Kosten über MCS.
> - **Servicefalldoku:** Norizon-Termin ausgewertet, Empfehlung: mit Norizon bis zur neuen Reparaturverwaltung (Q1 2027) überbrücken.

## 1. Passwort-Rotation Altlisten (neu, 11.11.)

- Zwei alte IT-Dokumentationen (`EDV Übersicht Steckbrief_IT.xlsx`, `EDV_Dienstleister_Uebersicht.xlsx`, Stand Q2/2026) enthielten Passwörter **im Klartext**; **jeder Mitarbeitende hat Zugriff**. Alle Passwörter daraus gelten als kompromittiert.
- Fakten aus den Listen sind in alkiINFRA übernommen (11.11.).
- Restfunde in der bereinigten Kopie: Web-Passwort der beiden EPSON-Drucker (identisch), verdächtige „Kundennummer“ bei Personio.
- Nebenbefunde:
  - `webapi.alkitronic.com` zeigt auf unsere öffentliche IP, dahinter antwortet ein **IIS** – Weiterleitung vom LANCOM auf ein unbekanntes internes Ziel. → Portweiterleitungen inventarisieren.
  - Feste IP 192.168.0.90 („RDP Homeoffice“): keine Portweiterleitung, Status unklar.
  - Mehrere Dienstleister mit Zugriff auf unsere Systeme; **AVV fehlt/offen** u. a. bei Power Partners, MCS, FDI.
  - Kamerasoftware Produktion/Warenausgang: geforderte DSFA ungeklärt.
- **Nächste Schritte:** Originale auf den Netzlaufwerken auf IT beschränken, Schattenkopien/Versionsverlauf prüfen, Zugangsliste erstellen, Rotation priorisiert (Außenzugang/Infra-Admin → Finanzen → Cloud-Admin → Fachanwendungen → Geräte). Abhängig von Bitwarden.

**Für den Jour Fixe:** Wer rotiert was (wir / MCS / Partner)? Zeitplan abstimmen.

## 2. Passwortmanager Bitwarden

- **AVV und TOMs von Bitwarden erhalten**, Prüfung läuft beim Datenschützer (Kreiti).
- Organisation wird eingerichtet: SSO über Entra (SAML 2.0), vertrauenswürdige Geräte. DNS-Schritt erledigt (Asana, 09.11.).
- **Blocker:** Für die Enterprise Application in Entra fehlt der Admin-Zugriff auf den Tenant. Bei MCS angefordert (10.11.), Rückmeldung steht aus.
- Pilot: 6 Personen inkl. Geschäftsführung, 4 Wochen.

**Für den Jour Fixe:** Admin-Zugriff Entra bei MCS nachhaken.

## 3. PKI & Caddy Reverse Proxy (06.11.)

- **Caddy auf docker01 in Betrieb**, holt Zertifikate per ACME von step-ca (24 h Laufzeit). Erstes Zertifikat geprüft.
- Dienste hinter Caddy: pgAdmin, n8n, Activepieces. Feste Caddy-IP im Netz `proxy` (172.20.0.0/24) für vertrauenswürdige Forwarded-Header.
- PKI-Backup-Konzept (VM-Backup + verschlüsselte CA-Kopie) erstellt (05.11.).
- Vault-Notizen auf IST-Stand umgeschrieben, IST-Stand in alkiINFRA übertragen.
- Offen: RDP-Zertifikatsprozess, Backup-Abstimmung mit dem Verantwortlichen.

## 4. Automatisierung: n8n & Activepieces (09.11.)

- **n8n** als Testinstallation für einen Kollegen (`n8n.internal.alkitronic.com`). Community Edition bewertet: kein Teilen, kein SSO, keine Rollen. Business ca. 667 €/Monat. Checkliste für Produktivbetrieb erstellt – wichtigster Punkt: **Isolation** von PKI und alkiINFRA.
- **Activepieces** zum Vergleich installiert (`activepieces.internal.alkitronic.com`). Härtung (Sandbox, Strict Network), kein pgvector nötig (Wissen liegt im alkiAGENT).
- docker01 ist ein **neuer Server**, ursprünglich eigens für n8n und die PKI erstellt. Die Checkliste empfiehlt für den Produktivbetrieb aber, n8n von der PKI zu trennen.
- Risiko: docker01 hat nur 2 vCPU / 4 GB / 30 GB – Activepieces empfiehlt das allein.
- Regel im Test: **keine produktiven Zugangsdaten**.

**Für den Jour Fixe:** Feedback des Kollegen? Entscheidung n8n vs. Activepieces steht noch aus.

## 5. Monitoring (10.11.)

- Vergleich **Zabbix Cloud (Micro, ab ~100 $/Monat) + lokaler Proxy** vs. **On-Prem** (ohne Support / Silver 245 €/Monat). Hinweis: Silver/Gold sind Support-Verträge, keine Cloud-Tarife.
- Größenschätzung: ~60–100 NVPS (Micro), mit Clients eher Small.
- Cloud-Vorteile: kein Plattformbetrieb, Alarm auch bei Totalausfall des Standorts. Nachteile: Daten außer Haus (Frankfurt), keine eigenen Skripte.
- Datenbank-Monitoring (PostgreSQL, MySQL, MSSQL) über Zabbix Agent 2 mit Plugins.
- **Vor Cloud-Nutzung AVV bei Zabbix anfragen** (nicht öffentlich verfügbar).
- Nächster Schritt: 5-Tage-Test Zabbix Cloud mit Proxy auf docker01, echte NVPS messen.

**Für den Jour Fixe:** Auf welchen Servern laufen MySQL und MSSQL? Hat MCS ein RMM-Tool?

## 6. Servicefalldokumentation / Norizon (05.–11.11.)

- Protokoll des Vor-Ort-Termins vom 05.11. erstellt ([[Servicefalldokumentation Termin 2026-11-05]]).
- Hauptziel laut Termin: **Rückfragen minimieren, schneller dokumentieren**. Rückfragen aus dem Büro nur ca. 1/Tag – Gewinn eher bei Dokumentationszeit.
- Hürden sind überwiegend keine KI-Themen (Login, extra Tab, Standardfälle).
- **Empfehlung:** bis zur neuen Reparaturverwaltung (SAGE-Modul, Q1 2027) mit Norizon überbrücken, Eigenbau dort einbetten (Entra-SSO).
- alkiAGENT: **Berechtigungsprüfung inzwischen implementiert** – Rechte werden aus dem Teams-Account übernommen und angewendet, von uns getestet. Das bisher größte Risiko für den Eigenbau ist damit entschärft. Betrieb weiterhin durch Gofore.
- Azure Speech gerechnet: STT ~0,90 €/h, bei 15 h/Monat ~14 € → **kein relevanter Kostenfaktor**; TCO bestimmt durch Entwicklung/Betrieb.
- Wer baut (Kaylee oder Gofore): Entscheidung nach Norizon-Preis.

**Für den Jour Fixe:** Norizon-Preis bekannt? Testphase verlängert?

## 6a. alkiAGENT / Gofore

- **Erledigt:** Berechtigungsprüfung implementiert. Rechte kommen aus dem Teams-Account und werden angewendet; von uns getestet.
- **Neu offen:** Wir haben bei Gofore Zugriff auf einen **OpenAI-kompatiblen Endpoint** für die Wissens-KI angefordert, Rückmeldung steht aus.
- **Offen (Kosten):** Die KI-Token-Kosten werden **über MCS abgerechnet**. Zu klären: Was kostet es, und berechnet MCS einen **Aufschlag**?

**Für den Jour Fixe:** Stand der Endpoint-Anfrage bei Gofore? Wer klärt die Token-Abrechnung mit MCS?

## 7. Erledigt laut Asana (05.–12.11.)

**IT-Security**
- **SPF-Records überarbeitet** (06.11.), Waldemar informiert.
- **CyberRisikoCheck (BSI):** Kontakt aufgenommen, Termin vereinbart (laut Kommentar vom 09.11. „Mittwoch“). Neue Unteraufgaben angelegt: weiterverfolgen ja/nein, durchführen, Maßnahmen planen, Folgetermin.
- **Passwortmanager:** Vorentscheidungen abgehakt (Bedarf, Nutzerkreis, Self-Hosting vs. SaaS, Lösung), DNS erledigt, Admin-Zugriff bei MCS angefordert.
- **EDV Übersicht Steckbrief IT** durchgelesen → Auslöser für die [[Passwort-Rotation Altlisten]].
- **SSH-/Zugangsdaten zum Server** erhalten (09.11.).
- **Zugangsdaten Webseite** geklärt (10.11.).
- **Cyber Frühschoppen:** Bedarf geklärt.

**Organisation / Sonstiges**
- **Termin Ziegler** (Ausweichbüro für 2–4 Monate während des Umbaus): wahrgenommen, Vorbereitung eingeschätzt.
- **Empfang:** Frage nach künftiger IT-Lösung am Empfang abgeschlossen (09.11.).
- Headset-Empfehlung von Andi mit Christoph bestellt, Termin mit Tatjana nachgeholt.
- Onboarding: Unterschriften im Einarbeitungsplan nachgetragen (Marina Fisch, Kreiti, Martin, Angi).

**Zur Info, andere Teams**
- „Finalisierung Gofore Lösung“ (ALKI Wissens- und KI-Plattform, Andreas Breu) am 11.11. abgeschlossen. Teil davon: Berechtigungsprüfung im alkiAGENT umgesetzt (siehe 6a).

## 8. Sonstiges

- Vault-Pflege: Obsidian-Plugins/Graph in `.gitignore`, einheitliche Zeilenenden (LF).

## Offene Punkte / Entscheidungsbedarf (Übersicht)

| Thema | Offen | Wer |
|---|---|---|
| Altlisten | Zugriff auf Originale beschränken, Rotation planen | IT, MCS |
| Altlisten | `webapi`-IIS und LANCOM-Portweiterleitungen klären | IT / MCS |
| Bitwarden | Entra-Admin-Zugriff für Enterprise App | MCS |
| AVV | Bitwarden (in Prüfung bei Kreiti), Zabbix, Power Partners, MCS, FDI | IT / Datenschutz |
| alkiAGENT | OpenAI-kompatibler Endpoint (bei Gofore angefordert) | Gofore |
| alkiAGENT | Token-Kosten über MCS: Höhe, Aufschlag? | IT / MCS |
| CyberRisikoCheck | Weiterverfolgen? Durchführung planen | IT |
| Monitoring | Cloud vs. On-Prem – Test starten | IT |
| Automatisierung | n8n vs. Activepieces, Ressourcen docker01 | IT + Kollege |
| Servicefalldoku | Norizon-Preis, Verlängerung, Build-Entscheidung | Customer Service, IT |
| PKI | RDP-Zertifikate, Backup-Abstimmung | IT |
