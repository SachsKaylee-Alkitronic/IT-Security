---
title: Zabbix Testphase
datum: 2026-12-04
autor: Kaylee Sachs (IT)
status: Läuft – Testphase seit 2026-12-07 (früher als geplant)
tags: [it-security, monitoring, zabbix]
---

# Zabbix Testphase

Zugehörig zu [[Monitoring]] (Freigabe im Jour Fixe 2026-12-03) und [[IT-Fahrplan]] (Station 5). Zabbix Cloud kann 5 Tage kostenlos getestet werden. Ziel: die Entscheidung **Cloud vs. On-Prem** belegen.

> [!warning] Die Uhr läuft ab Anlage der Instanz
> Cloud-Instanz erst anlegen, wenn alles vorbereitet ist (siehe Vorbereitung). Blocker im Kalender: Mo 2026-12-14 bis Fr 2026-12-18.
>
> **Update 2026-12-07:** Die Testphase wurde schon am 2026-12-07 gestartet. Bei 5 Tagen endet sie etwa am 2026-12-12, das genaue Ende im Cloud-Portal prüfen. Ohne Zahlungsmittel und Upgrade wird die Node danach gelöscht.

## Vorbereitung (vor dem Start)
- [ ] **AVV nach Art. 28 DSGVO** bei Zabbix anfragen und mit Kreiti abstimmen. Bis zur Klärung nur minimierte Daten anbinden (keine Klarnamen in Hostnamen, keine Ereignisprotokolle mit Benutzernamen).
- [ ] Hostliste für den Test festlegen (siehe Testumfang)
- [x] Proxy-Container für docker01 vorbereiten, ausgehende Verbindung zur Cloud in der Firewall klären → `proxy01` läuft, TCP 10051 ausgehend funktioniert (2026-12-07)
- [ ] SNMP-Zugangsdaten der Testgeräte bereitlegen (möglichst SNMPv3)
- [ ] Lesende Monitoring-Logins für MSSQL (und PostgreSQL/MySQL) vorbereiten
- [ ] Klären, auf welchen Servern MySQL und MSSQL laufen

## Stand der Umsetzung

### 2026-12-07
- **Instanz:** `https://alkitronic.zabbix.cloud`, Server-Node, Zabbix 7.0.32, Zeitzone Europe/Berlin. Zugriffsfilter: öffentliche IP von alkitronic freigegeben.
- **Proxy:** `proxy01` als Container `zabbix-proxy` auf docker01 (`zabbix/zabbix-proxy-sqlite3`, SQLite), aktiv, PSK. Port 10051 nur auf `127.0.0.1` veröffentlicht (für den lokalen Agent).
- **Erster Host:** docker01 mit Agent 2 7.0.32 aus dem Zabbix-Repo, nur aktiv (kein Listener), PSK, Template `Linux by Zabbix agent active`. Liefert Werte seit 17:13. Anleitung: [[Zabbix Agent 2 Linux-Host]].
- **Erster Fund:** docker01 meldet „High swap space usage (less than 50% free)“. 4 GB RAM für inzwischen 10 Container sind knapp. `/` zu 71 % belegt, ca. 3 GB davon sind ungenutzte Docker-Images und Build-Cache.
- **Claude-Anbindung:** Zabbix-MCP-Server (initMAX) auf docker01 hinter Caddy (`https://zabbix-mcp.internal.alkitronic.com/mcp`), nur lesend, Desktop-Erweiterung `alkitronic-zabbix-mcp.mcpb`. Den offiziellen Zabbix-MCP-Server gibt es erst ab Zabbix 8.0.
- Technische Details stehen in alkiINFRA (`zabbix`, `zabbix-proxy`, `zabbix-mcp`, `docker01/Monitoring`).
- **Docker-Dienste (Variante C, siehe [[Monitoring#Docker-Container überwachen]]):** Template `alkitronic Interne Webdienste` zum Import unter `Anleitungen/zabbix-templates/alkitronic-interne-webdienste.yaml`. Prüft `dockerd`, den HTTP-Status von PKI, alkiINFRA, pgAdmin, n8n, Activepieces und Zabbix MCP (vom Proxy aus) sowie deren Zertifikate (Agent auf docker01). Voraussetzungen getestet: Proxy-Container löst interne Namen auf und erreicht Caddy, der Host docker01 vertraut der internen Root-CA.

- **Alarmierung an Teams:** Kanal „Zabbix Alerts“, Power-Automate-Workflow (Kopie der Teams-Vorlage, damit die Fußzeile mit dem Namen entfällt), Medientyp „MS Teams Workflow“, Benutzergruppe `Alarm Teams` (kein Frontend-Zugriff, Leserechte auf alle Hostgruppen), Benutzer `teams-it-alarme`, Aktion `Teams: ab Average` mit Entwarnung („Alle Beteiligten benachrichtigen“). Getestet mit `docker stop pgadmin`: Meldung nach ca. 1 Minute, Entwarnung nach dem Start, beide zugestellt.
- E-Mail über M365 bewusst nicht: Unter Zabbix 7.0 ginge nur SMTP mit Passwort (SMTP AUTH am Postfach freischalten). Eine Mail könnte bei Bedarf derselbe Workflow schicken.
- Demo-Hosts sind entfernt.

### Offen aus dem Start
- [ ] Region der Cloud-Node prüfen (geplant war Frankfurt; im Anlegeformular war N. Virginia vorausgewählt)
- [ ] AVV ist noch nicht geklärt, es sind aber schon echte Daten angebunden (docker01). Vor weiteren Hosts mit Kreiti abstimmen.
- [ ] MCP: Admin-Token durch einen eigenen Benutzer mit Leserechten ersetzen, danach je Person ein eigenes MCP-Token
- [ ] Für weitere Hosts mit aktivem Agent muss Port 10051 des Proxys im LAN erreichbar sein (bisher nur Loopback), siehe [[Zabbix Agent 2 Linux-Host]]
- [ ] docker01: mehr RAM (Swap-Warnung), Neustart für Kernel 7.0.0-44 und ausstehende Updates
- [ ] Alarm, wenn der Proxy schweigt: Item `zabbix[proxy,proxy01,lastaccess]` auf Host `Zabbix server`, Trigger `now()-last(...)>300` (High)
- [ ] Vor dem Neustart von docker01 ein Wartungsfenster anlegen
- [ ] Trigger-Abhängigkeiten (Proxy, `dockerd`), damit ein Ausfall nicht sieben Einzelalarme auslöst
- [ ] Teams-Workflow läuft unter Kaylees Konto, auf ein Dienstkonto umziehen
- [ ] Bei Übernahme: persönliches Admin-Konto mit MFA, Standardkonto `Admin` deaktivieren

## Testumfang
| Bereich | Was getestet wird |
|---|---|
| Proxy | Lokaler Zabbix-Proxy auf docker01 (aktiv), Ausfall des Proxys löst Alarm aus, Pufferung bei Internetausfall |
| Windows-Server | Agent 2 im aktiven Modus (PSK/Zertifikat) auf Terminal01, DC, sage |
| Terminal01 | Port 3389 von außen, Dienst `TermService`, Laufzeit, unerwartete Neustarts (Event-ID 41, 6008), RDP-Ereignisprotokolle, RAM/Handles/Speicher/Sitzungen |
| sage | Dienst `dlservice`, Port 3400, Zeitabweichung zum DC |
| Datenbanken | MSSQL per Agent 2 + Plugin (nachladen), ODBC über den Proxy, PostgreSQL und MySQL |
| Netzwerk | SNMP: ein Switch, LANCOM-Firewall, APC-USV, Synology-NAS, ein Drucker |
| Alarmierung | M365-Mail, Teams-Webhook, Weg unabhängig vom lokalen Netz |
| API / alkiINFRA | `host.get`, `problem.get` mit IP-Filter; Webhook an interne Ziele |

## Bewertungskriterien (Entscheidungsgrundlage)
1. **Echte NVPS** messen: reicht Micro (100) oder braucht es Small (250)? Kosten damit belastbar.
2. **Proxy-Kosten:** Kostet ein eigener Proxy extra? (Preisrechner/Zabbix fragen)
3. **Cloud-Einschränkungen** im Alltag: keine Alert-/External-Skripte, keine Remote-Commands, keine SNMP-Traps am Server-Node. Fehlt uns etwas Konkretes?
4. **Alarmierung:** Kommen Alarme zuverlässig an, auch bei Ausfall des Standorts? Sind Webhooks an interne Ziele möglich?
5. **Datenbank-Monitoring** mit den fertigen Vorlagen praktikabel (MSSQL, PostgreSQL, MySQL)?
6. **Vorlagenqualität:** Wie viel Handarbeit, bis ein Windows-Server und ein SNMP-Gerät sinnvolle Werte liefern?
7. **Sicherheit:** SSO/MFA fürs Frontend, Rollen mit wenig Rechten, API-Zugriff per IP-Filter, verschlüsselte Agent-Verbindung.
8. **Datenschutz:** Welche personenbezogenen Daten landen in der Cloud (Benutzernamen, Gerätenamen, Logs)? AVV-Stand.
9. **Aufwand und Pflege:** Zeitbedarf im Test, Einschätzung für den laufenden Betrieb im Vergleich zu On-Prem.
10. **Abhängigkeit vom Internet:** Verhalten bei Verbindungsverlust.
11. **MCS:** Sollen Alarme zusätzlich an MCS gehen? (Rückmeldung von Markus steht aus)

## Nach der Testphase
- [ ] Ergebnis und Entscheidung (Cloud Micro/Small vs. On-Prem) im Vault festhalten
- [ ] Bei Entscheidung für Cloud: Testinstanz in Abo überführen oder sauber beenden
- [ ] [[Monitoring]] aktualisieren, Echt-NVPS eintragen
