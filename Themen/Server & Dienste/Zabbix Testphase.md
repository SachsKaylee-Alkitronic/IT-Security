---
title: Zabbix Testphase
datum: 2026-12-04
autor: Kaylee Sachs (IT)
status: Vorbereitung – Testphase geplant 2026-12-14 bis 2026-12-18
tags: [it-security, monitoring, zabbix]
---

# Zabbix Testphase

Zugehörig zu [[Monitoring]] (Freigabe im Jour Fixe 2026-12-03) und [[IT-Fahrplan]] (Station 5). Zabbix Cloud kann 5 Tage kostenlos getestet werden. Ziel: die Entscheidung **Cloud vs. On-Prem** belegen.

> [!warning] Die Uhr läuft ab Anlage der Instanz
> Cloud-Instanz erst anlegen, wenn alles vorbereitet ist (siehe Vorbereitung). Blocker im Kalender: Mo 2026-12-14 bis Fr 2026-12-18.

## Vorbereitung (vor dem Start)
- [ ] **AVV nach Art. 28 DSGVO** bei Zabbix anfragen und mit Kreiti abstimmen. Bis zur Klärung nur minimierte Daten anbinden (keine Klarnamen in Hostnamen, keine Ereignisprotokolle mit Benutzernamen).
- [ ] Hostliste für den Test festlegen (siehe Testumfang)
- [ ] Proxy-Container für docker01 vorbereiten, ausgehende Verbindung zur Cloud (Frankfurt) in der Firewall klären
- [ ] SNMP-Zugangsdaten der Testgeräte bereitlegen (möglichst SNMPv3)
- [ ] Lesende Monitoring-Logins für MSSQL (und PostgreSQL/MySQL) vorbereiten
- [ ] Klären, auf welchen Servern MySQL und MSSQL laufen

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
