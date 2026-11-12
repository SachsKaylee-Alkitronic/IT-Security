---
title: Briefing IT Jour Fixe 12.11.2026
datum: 2026-11-12
autor: Kaylee Sachs (IT)
status: Briefing
tags: [jour-fixe, briefing]
---

# Briefing IT Jour Fixe – 12.11.2026

Zeitraum: seit dem letzten Jour Fixe am 05.11.2026. Grundlage: Commits im IT-Security-Vault und Notizen.

> [!summary] Auf einen Blick
> - **Neu & dringend:** Altlisten mit Klartext-Passwörtern gefunden, für alle Mitarbeitenden lesbar → Projekt [[Passwort-Rotation Altlisten]] gestartet.
> - **In Betrieb:** Caddy Reverse Proxy mit Zertifikaten der internen CA (pgAdmin, n8n, Activepieces).
> - **Im Test:** n8n und Activepieces auf docker01 (Automatisierung für einen Kollegen).
> - **Entscheidungsreif vorbereitet:** Monitoring – Zabbix Cloud vs. On-Prem.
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

- Neuer offener Schritt: **AVV inkl. TOMs** mit Bitwarden abschließen (kein Self-Service-AVV, Anfrage über Account Executive). ISO 27001 / SOC 2 als optionaler Nachweis (vom Datenschützer nicht gefordert).
- Organisation wird eingerichtet: SSO über Entra (SAML 2.0), vertrauenswürdige Geräte.
- Pilot: 6 Personen inkl. Geschäftsführung, 4 Wochen.

## 3. PKI & Caddy Reverse Proxy (06.11.)

- **Caddy auf docker01 in Betrieb**, holt Zertifikate per ACME von step-ca (24 h Laufzeit). Erstes Zertifikat geprüft.
- Dienste hinter Caddy: pgAdmin, n8n, Activepieces. Feste Caddy-IP im Netz `proxy` (172.20.0.0/24) für vertrauenswürdige Forwarded-Header.
- PKI-Backup-Konzept (VM-Backup + verschlüsselte CA-Kopie) erstellt (05.11.).
- Vault-Notizen auf IST-Stand umgeschrieben, IST-Stand in alkiINFRA übertragen.
- Offen: RDP-Zertifikatsprozess, Backup-Abstimmung mit dem Verantwortlichen.

## 4. Automatisierung: n8n & Activepieces (09.11.)

- **n8n** als Testinstallation für einen Kollegen (`n8n.internal.alkitronic.com`). Community Edition bewertet: kein Teilen, kein SSO, keine Rollen. Business ca. 667 €/Monat. Checkliste für Produktivbetrieb erstellt – wichtigster Punkt: **Isolation** von PKI und alkiINFRA.
- **Activepieces** zum Vergleich installiert (`activepieces.internal.alkitronic.com`). Härtung (Sandbox, Strict Network), kein pgvector nötig (Wissen liegt im alkiAGENT).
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
- Risiko alkiAGENT: von Gofore betrieben, **keine Berechtigungsprüfung** nach der Teams-App.
- Azure Speech gerechnet: STT ~0,90 €/h, bei 15 h/Monat ~14 € → **kein relevanter Kostenfaktor**; TCO bestimmt durch Entwicklung/Betrieb.
- Wer baut (Kaylee oder Gofore): Entscheidung nach Norizon-Preis.

**Für den Jour Fixe:** Norizon-Preis bekannt? Testphase verlängert?

## 7. Sonstiges

- Vault-Pflege: Obsidian-Plugins/Graph in `.gitignore`, einheitliche Zeilenenden (LF).

## Offene Punkte / Entscheidungsbedarf (Übersicht)

| Thema | Offen | Wer |
|---|---|---|
| Altlisten | Zugriff auf Originale beschränken, Rotation planen | IT, MCS |
| Altlisten | `webapi`-IIS und LANCOM-Portweiterleitungen klären | IT / MCS |
| AVV | Bitwarden, Zabbix, Power Partners, MCS, FDI | IT / Datenschutz |
| Monitoring | Cloud vs. On-Prem – Test starten | IT |
| Automatisierung | n8n vs. Activepieces, Ressourcen docker01 | IT + Kollege |
| Servicefalldoku | Norizon-Preis, Verlängerung, Build-Entscheidung | Customer Service, IT |
| PKI | RDP-Zertifikate, Backup-Abstimmung | IT |
