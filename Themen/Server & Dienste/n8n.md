---
title: n8n
datum: 2026-11-09
autor: Kaylee Sachs (IT)
status: Test – Entscheidung über Produktivbetrieb offen
tags: [it-security, n8n, automatisierung, docker]
---

# n8n

> [!summary] Kernaussage
> n8n läuft seit 2026-11-09 als **Testinstallation** auf `docker01` hinter [[Caddy Reverse Proxy|Caddy]] (`https://n8n.internal.alkitronic.com`). Ein Kollege probiert es aus.
> Während des Tests: **keine produktiven Zugangsdaten** hinterlegen.
> Entscheidet sich der Kollege für n8n, sind vor dem Produktivbetrieb die Punkte unten umzusetzen. Wichtigster Punkt: n8n von PKI und alkiINFRA **isolieren**.

## Edition

Die **Community Edition** reicht für einen einzelnen Nutzer mit wenigen Workflows. Interne Nutzung im Unternehmen ist durch die Lizenz (Sustainable Use License) gedeckt.

**Enthalten:** alle Nodes, keine Begrenzung der Ausführungen, Queue Mode, 2FA pro Benutzer. Mit kostenloser Registrierung zusätzlich: Ordner, „Debug in Editor“, eigene Ausführungsdaten.

**Fehlt, mit Folgen für uns:**

| Fehlt | Folge |
|---|---|
| Teilen von Workflows und Zugangsdaten, Projekte, Rollen | Nur Owner (IT) und Ersteller sehen einen Workflow. Vertretung in der Fachabteilung ist nicht möglich. |
| SSO/LDAP (Entra ID) | Lokale Konten mit eigenem Passwort, Offboarding von Hand. |
| Git und Umgebungen | Keine Trennung Test/Produktion. Teilersatz: Workflows per CLI exportieren und in Git ablegen. |
| External Secrets | Zugangsdaten liegen verschlüsselt in der n8n-Datenbank. |
| Log Streaming | Logs nicht automatisch an ein zentrales System. |
| Support | Nur Community-Forum. |

**Business (Selbsthosting):** laut Übersicht vom September 2026 rund 667 €/Monat bei jährlicher Zahlung, 40.000 Ausführungen im Monat. Bringt Projekte, Teilen von Zugangsdaten, SSO/LDAP, Git. Preis vor einer Entscheidung direkt bei n8n prüfen.

**Wann Business sinnvoll wird:** sobald mehrere Personen gemeinsam Workflows bauen oder SSO Pflicht wird.

## Checkliste: vom Test zum Produktivbetrieb

### 1. Isolieren
n8n speichert Zugangsdaten zu vielen Systemen, kann beliebigen Code ausführen und hatte 2025/26 mehrere kritische Lücken (u. a. Remote Code Execution). Im Test liegt n8n auf derselben VM und im Netz `proxy` wie step-ca und im Netz `postgres` neben der Datenbank von alkiINFRA.

- [ ] Bevorzugt: eigene VM (z. B. `docker02`) mit eigenem Caddy bzw. eigener Route
- [ ] Mindestens: eigene Postgres-Instanz im Compose-Projekt von n8n, raus aus den Netzen `proxy` und `postgres`, eigenes Netz nur zwischen Caddy und n8n
- [ ] Festlegen, welche internen Systeme n8n erreichen darf (Firewall, ausgehende Verbindungen)

### 2. Zugangsdaten und Konten
- [ ] Pro angebundenem System ein eigenes technisches Konto mit minimalen Rechten, keine persönlichen und keine Admin-Konten
- [ ] Diese Konten im [[Passwort Manager|Passwortmanager]] dokumentieren
- [ ] 2FA für alle n8n-Benutzer
- [ ] n8n-Konten in die Offboarding-Checkliste aufnehmen

### 3. Härten
- [x] Prüfen, ob „Execute Command“ und andere riskante Nodes gesperrt sind (`NODES_EXCLUDE`): gesperrt sind `executeCommand`, `localFileTrigger`, `e2eTest`, `dynamicCredentialCheck` (Audit 2026-11-23)
- [x] Community-Nodes abgeschaltet (`N8N_COMMUNITY_PACKAGES_ENABLED: "false"` in `compose.yaml`, per Audit bestätigt 2026-11-23)
- [x] Public API abgeschaltet (`N8N_PUBLIC_API_DISABLED: "true"` in `compose.yaml`, per Audit bestätigt 2026-11-23)
  - Hinweis: Variablen in `/opt/n8n/.env` wirken nur als `${…}`-Platzhalter in `compose.yaml`, sie landen nicht automatisch im Container.
- [x] Root-CA korrekt eingebunden (2026-11-23): Verzeichnis `/opt/n8n/custom-certificates` (Eigentümer UID 1000, beschreibbar, da `c_rehash` beim Start Hash-Links anlegt) nach `/opt/custom-certificates`. Enthält eine **Kopie** von `/opt/pki/root_ca.crt`, bei Root-Wechsel von Hand aktualisieren. Vorher Einzeldatei-Mount → `ERROR: Access denied '/opt/custom-certificates'`.
- [x] `n8n audit` ausführen (2026-11-23), Ergebnisse siehe unten
- [ ] SMTP für Einladungen und Passwort-Resets einrichten

### 4. Updates
- [x] Update von 2.46.6 auf die aktuelle Version durchgeführt (2026-11-23, ohne vorherigen `pg_dump`, da Testinstallation ohne produktive Daten); Audit danach ohne Hinweis auf ausstehende Updates
- [ ] Version weiterhin fest vorgeben
- [ ] GitHub-Sicherheitsmeldungen von n8n abonnieren
- [ ] Kritische Lücken innerhalb weniger Tage einspielen
- [ ] Update-Ablauf als Runbook festhalten

### 5. Backup und Wiederherstellung
- [ ] Datenbank täglich per `pg_dump` sichern (VM-Snapshot allein ist für Postgres nicht sicher konsistent)
- [ ] Volume `n8n_data` und Encryption Key sichern
- [ ] Workflows per CLI nach Git exportieren
- [ ] Wiederherstellung einmal testen

### 6. Betrieb und Datenschutz
- [ ] `/healthz` ins [[Monitoring]] aufnehmen
- [ ] „Error Workflow“ für fehlgeschlagene Läufe einrichten
- [ ] Aufbewahrung der Ausführungsdaten festlegen (Pruning), da oft personenbezogene Daten enthalten
- [ ] Regeln, welche Daten KI-Nodes an externe LLMs senden dürfen

### 7. Organisation
- [ ] Rollen: Kollege verantwortet die Workflows fachlich, IT betreibt n8n
- [ ] Vertretung regeln
- [ ] Workflows kurz dokumentieren

## Assistant und Code-Sandbox

Der n8n-Assistant braucht eine Sandbox für Code. Geplant ist der n8n Sandbox Service auf einer eigenen VM `docker02` und nicht auf `docker01`, weil der Runner privilegiert (Docker-in-Docker) läuft. Anleitung: [[n8n Sandbox docker02]]. Stand 2026-12-04: Plan, noch nicht umgesetzt. Der Anthropic-API-Key für den Assistant ist bereits hinterlegt.

## Quellen
- [n8n Docs – Community edition features](https://docs.n8n.io/deploy/host-n8n/community-edition-features/)
- [n8n Enterprise vs Community 2026 (n8nlogic)](https://n8nlogic.com/blog/n8n-enterprise-vs-community-2026)
- [n8n Pricing 2026 (Jetadmin)](https://www.jetadmin.io/blog/n8n-pricing/)

## Audit 2026-11-23 (`n8n audit`)

Nur der Bericht „Instance“ hatte Befunde. Credentials, Datenbank, Nodes und Dateisystem ohne Befund (n8n gibt leere Berichte nicht aus).

| Punkt | Stand | Bewertung |
|---|---|---|
| Version | 2.46.6, 3 Updates verfügbar (2.46.7, 2.47.7, 2.48.8), keine als Sicherheitsfix markiert | Update einplanen |
| Community-Pakete | aktiv | abschalten |
| Public API | aktiv | abschalten, falls nicht genutzt |
| Templates | aktiv | unkritisch |
| Versionshinweise | aktiv | gut |
| Riskante Nodes | `executeCommand`, `localFileTrigger`, `e2eTest`, `dynamicCredentialCheck` gesperrt | gut |
| Telemetrie (Diagnostics) | aus | gut |

**Nachtrag 2026-11-23:** Nach Update und Anpassung der `compose.yaml` meldet das Audit Community-Pakete und Public API als **aus** und keine ausstehenden Updates mehr.
