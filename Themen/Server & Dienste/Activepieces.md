---
title: Activepieces
datum: 2026-11-09
autor: Kaylee Sachs (IT)
status: Test – Vergleich mit n8n
tags: [it-security, activepieces, automatisierung, docker]
---

# Activepieces

> [!summary] Kernaussage
> Activepieces läuft seit 2026-11-09 als **Testinstallation** auf `docker01` hinter [[Caddy Reverse Proxy|Caddy]] (`https://activepieces.internal.alkitronic.com`), zum Vergleich mit [[n8n]].
> Während des Tests: **keine produktiven Zugangsdaten** hinterlegen.

## Anforderungen an das Automatisierungstool
- No-Code, für Fachanwender bedienbar
- KI-Integration
- Microsoft-Integration (M365/Graph)
- FOSS, ohne ständigen Druck in Richtung Cloud-Abo

## Aufbau
- Ein Container `activepieces` (App und Worker zusammen), Version fest vorgegeben
- Datenbank `activepieces` auf dem gemeinsamen `postgres` (18), **ohne pgvector**
- Redis als eigener Dienst im Compose-Projekt, mit Passwort
- Netze: `proxy` (zu Caddy), `postgres` (zur Datenbank)
- DNS: CNAME auf `docker01.internal.alkitronic.com`
- Interne Root-CA über `NODE_EXTRA_CA_CERTS`, zusätzlich in `AP_SANDBOX_PROPAGATED_ENV_VARS` (sonst sieht die Engine sie nicht)
- Geplante Härtung im Test: `AP_EXECUTION_MODE=SANDBOX_CODE_ONLY`, `AP_NETWORK_MODE=STRICT` (interne Ziele nur gezielt über `AP_SSRF_ALLOW_LIST`), Telemetrie aus

## pgvector
Nicht nötig. Ohne pgvector fehlt nur die Wissensdatenbank von Activepieces (Dokumente für KI-Agenten). Dafür gibt es intern die eigene Datenbank des alkiAGENT. Wird pgvector später installiert, legt Activepieces die Tabelle beim Start selbst an.

## Zu beachten
- **Ressourcen:** Activepieces empfiehlt mindestens 2 vCPU / 4 GB RAM. `docker01` hat insgesamt 2 vCPU / 4 GB und 30 GB Platte, zusammen mit n8n und den übrigen Diensten. Auslastung im Test beobachten.
- **Webhooks von Microsoft** erreichen die interne URL nicht. Im Test nur Polling-Trigger (gilt für n8n genauso).
- **Community Edition:** SSO und Rollen nur in der Enterprise-Version.
- **Encryption Key** im Passwortmanager sichern. Geht er verloren, sind alle gespeicherten Verbindungen unbrauchbar.
- **Updates:** Version fest vorgeben, vor jedem Update die Breaking Changes lesen und `pg_dump` ziehen.

## Vergleich mit n8n (offen)
| Kriterium | n8n | Activepieces |
|---|---|---|
| Bedienbarkeit für Fachanwender | | |
| KI-Bausteine | | |
| Microsoft-Integration | | |
| Einschränkungen der Community Edition | | |
| Druck in Richtung Cloud/Abo | | |
| Ressourcenbedarf auf docker01 | | |

## Quellen
- [Activepieces – Environment Variables](https://www.activepieces.com/docs/install/reference/environment-variables)
- [Activepieces – Breaking Changes](https://www.activepieces.com/docs/install/reference/breaking-changes)
- [Activepieces – Network Security](https://www.activepieces.com/docs/install/architecture/network-security)
- [Activepieces – docker-compose.yml](https://github.com/activepieces/activepieces/blob/main/docker-compose.yml)
