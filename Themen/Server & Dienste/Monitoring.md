---
title: Monitoring
datum: 2026-10-19
autor: Kaylee Sachs (IT)
status: Entwurf – Toolentscheidung offen (Cloud vs. On-Prem)
tags: [it-security, monitoring, zabbix, defender, azure]
---

# Monitoring

> [!summary] Kernaussage
> Bisher gibt es kein Monitoring. Ausfälle bemerken die Anwender, nicht die IT oder MCS.
> **Vorschlag:** Die Aufgaben werden geteilt:
> - **Betriebs-Monitoring** mit **Zabbix** (self-hosted, auf eigener Hardware). Alternative: Checkmk Raw.
> - **Sicherheit** mit **Defender for Business** auf Clients und Servern (kommt mit [[M365 Lizenzbereinigung|Business Premium]]).
> - **Azure Monitor** ist vorerst nicht vorgesehen. Neu bewerten, sobald mehr in Azure läuft oder Sentinel kommt.
>
> **Jour Fixe 2026-11-12:** Zabbix wird als sinnvoll gesehen. Vor der Umsetzung soll ein **IT-Fahrplan** mit allen großen geplanten Änderungen erstellt werden, in den das Monitoring eingeordnet wird.
>
> **Jour Fixe 2026-11-26:** [[IT-Fahrplan]] vorgestellt, Monitoring nur angeschnitten. Entscheidung wartet auf Alex.
>
> **Neu (2026-11-10):** Statt self-hosted wird auch **Zabbix Cloud mit lokalem Proxy** geprüft, siehe [[#Zabbix Cloud vs. On-Prem]].
>
> **Testphase Zabbix Cloud läuft seit 2026-12-07:** Proxy auf docker01 und erster Host (docker01) sind angebunden. Stand und offene Punkte in [[Zabbix Testphase]].

## Anlass

Terminal01 ist wiederholt per RDP nicht erreichbar (14.10. und 19.10.2026, siehe Incident-Notiz in alkiINFRA). Bereits angemeldete Sitzungen laufen dabei weiter. Bisher half jedes Mal ein Neustart. Am Wochenende davor gab es offenbar einen unbemerkten Neustart. Ein Monitoring hätte beides früher gezeigt.

## Anforderungen

- Server (Windows, mindestens ein Linux-Server: eMundo) und Hyper-V-Host überwachen
- Netzwerkgeräte über SNMP: Switches, LANCOM-Firewall, APC-USV, Synology-NAS, Drucker, Klingelanlage
- **Prüfung von außen**, z. B. ob RDP-Port 3389 auf Terminal01 erreichbar ist
- Alarmierung über einen Weg, der nicht vom lokalen Netz abhängt (M365-Mail, Teams, Push/SMS)
- MCS kann Alarme mitbekommen, aber das Wissen und die Konfiguration liegen bei alkitronic
- Datenbanken: **PostgreSQL, MySQL und MSSQL** sind im Einsatz
- Wenig Pflegeaufwand und geringe Kosten

## Bewertete Optionen

| Option | Pro | Contra |
|---|---|---|
| **Zabbix** (self-hosted) | kostenlos; Vorerfahrung vorhanden; gute Windows-Vorlagen (Agent 2); SNMP; Port-Checks; API (Abgleich mit alkiINFRA möglich) | Einrichtung und Pflege liegen bei uns |
| **Checkmk Raw** | kostenlos; sehr gute automatische Erkennung von Diensten und SNMP-Geräten; aus München | kein Vorwissen, müsste neu gelernt werden |
| **PRTG** | Windows-Tool mit Klick-Oberfläche | Lizenzkosten, Abhängigkeit von einem Anbieter |
| **Azure Monitor + Arc** | Alarmierung aus der Cloud (meldet auch Totalausfall des Standorts); Linux unterstützt; KQL | **kein SNMP**; **keine internen Port-Checks** (Verfügbarkeitstests laufen aus Azure); laufende Kosten pro GB |
| **Monitoring von MCS** | vorhanden: Monitoring mit Alarmen per E-Mail an MCS, läuft in einem Modul ihres CRM (Antwort MCS, 2026-11-19) | Jeder einzelne Monitor kostet MCS Geld und würde direkt mit uns abgerechnet; Wissen bliebe beim Dienstleister. **Verworfen:** langfristig ist ein eigenes Tool sinnvoller. |

### Azure Monitor im Detail (Stand 10/2026, Listenpreise USD)

- So funktioniert es: Azure Arc auf jedem Server → Azure Monitor Agent → Log Analytics Workspace → Alarmregeln in KQL
- Arc-Grundfunktionen: kostenlos
- Log Analytics (Analytics Logs): 2,30 $/GB, die ersten 5 GB/Monat kostenlos, 31 Tage Aufbewahrung inklusive
- Metrik-Alarme: 10 Zeitreihen kostenlos, danach 0,10 $ pro Zeitreihe und Monat
- Change Tracking / Machine Configuration: 6 $ pro Server und Monat (kostenlos bei Windows Server mit Software Assurance)
- **Schätzung für ca. 12 Server:** 15–35 GB/Monat, also etwa 25–70 $/Monat zuzüglich Alarme
- Linux: wird unterstützt (Ubuntu, Debian, RHEL, SUSE usw.)

### Defender vs. Monitoring

Defender for Business ist **Sicherheit** (Virenschutz, EDR, Schwachstellen), kein Betriebs-Monitoring. Es meldet keinen RDP-Ausfall und keinen USV-Alarm.
- Clients: in Business Premium enthalten
- Server: Add-on **3 $ pro Server und Monat** (Windows und Linux, bis 60 Server), also ca. 36 $/Monat für ca. 12 Server
- Der Vorteil „gleicher Hersteller“ für das Monitoring ist deshalb klein. Spürbar wird er erst mit Sentinel (SIEM).

### Zabbix Cloud vs. On-Prem

Stand 2026-11-10, Listenpreise. Cloud-Preise sind Einstiegspreise, Speicher kommt je nach Bedarf dazu.

**Begriffe:** Die Cloud-Tarife heißen Nano, Micro, Small usw. **Silver, Gold und Platinum sind keine Cloud-Tarife**, sondern Support-Verträge für selbst betriebenes Zabbix.

**Zabbix Cloud (gehostet von Zabbix)**

| Tarif | NVPS | ab |
|---|---|---|
| Nano | 50 | 50 $/Monat |
| Micro | 100 | 100 $/Monat |
| Small | 250 | 250 $/Monat |
| Medium | 1.000 | 750 $/Monat |

- 10 % Rabatt bei jährlicher Zahlung, 5 Tage kostenlos testen, Tarif jederzeit wechselbar
- Region **Frankfurt** verfügbar
- Support deckt nur die Plattform ab (Node anlegen, Zugang). Hilfe bei der Konfiguration kostet extra.
- **API** (`api_jsonrpc.php`) vorhanden, Zugriff per IP-Filter auf „Frontend/API“ einschränkbar. Damit kann alkiINFRA Hosts und Störungen abrufen (`host.get`, `problem.get`). Zabbix kann alkiINFRA nicht per Skript anstoßen, nur per Webhook (in der Testphase prüfen).
- Einschränkungen gegenüber On-Prem: keine Alert- und External-Skripte, keine Remote-Commands auf dem Server, keine SNMP-Traps auf dem Server-Node, ODBC auf dem Server nur für PostgreSQL und MySQL. Ohne Internetverbindung kein Monitoring.

**Interne Systeme in der Cloud überwachen**
- **Server mit Agent 2** (aktiver Modus): Der Agent verbindet sich von innen nach außen zur Cloud. Kein Proxy und keine eingehende Firewall-Regel nötig.
- **Geräte ohne Agent** (Switches, USV, Drucker, Firewall, APs, Hyper-V über SNMP/ICMP): brauchen einen **lokalen Zabbix-Proxy**, z. B. als Container auf docker01. Er fragt intern ab und schickt die Daten nach außen. Die Cloud unterstützt aktive und passive Proxies sowie Proxy-Gruppen. Ob ein eigener Proxy extra kostet: in der Testphase oder im Preisrechner prüfen.

**On-Prem-Support (für selbst betriebenes Zabbix)**

| | Silver | Gold |
|---|---|---|
| Preis | 245 €/Monat (jährlich) | ab 660 €/Monat (jährlich) |
| Zeiten / erste Antwort | 8x5 / 1 Tag | 8x5 / 4 Stunden |
| Support-Fälle | 8 | unbegrenzt |
| Server / Proxies | 1 Server, **keine Proxies** | pro Server und Proxy berechnet |

„Silver ohne Proxy“ heißt: Proxies sind nicht vom **Support** abgedeckt. Die Software kann Proxies trotzdem.

**Größenschätzung** (aus alkiINFRA, noch nicht gemessen): ca. 15 Server/VMs und ca. 15 Netzwerk-, USV- und Druckergeräte ergeben grob 60–100 NVPS, also **Micro**. Mit ca. 40 Clients eher **Small**.

**Gegenüberstellung**

| | On-Prem ohne Support | On-Prem + Silver | Cloud Micro + lokaler Proxy |
|---|---|---|---|
| Kosten | 0 € (eigene Zeit, Hardware) | ca. 245 €/Monat | ab ca. 100 $/Monat + Speicher |
| Proxy | ja | ja, aber nicht im Support | ja |
| Betrieb, Updates, Datenbank | selbst | selbst | Zabbix |
| Alarm bei Totalausfall des Standorts | nein (nur mit externem Heartbeat) | nein (nur mit externem Heartbeat) | ja, Ausfall des Proxys löst Alarm aus |
| Daten bleiben im Haus | ja | ja | nein (Region Frankfurt) |
| Eigene Skripte, Remote-Commands | ja | ja | nein |

**Einschätzung (Claude):** Cloud Micro mit lokalem Proxy ist günstiger als On-Prem mit Silver, es gibt keinen eigenen Plattformbetrieb, und die Überwachung läuft von außen. Das passt zur Anforderung „Alarmierung unabhängig vom lokalen Netz“. Ein Silver-Vertrag lohnt sich bei unserer Größe kaum. Für On-Prem ohne Support spricht die Vorerfahrung. Die Entscheidung ist offen.

### Datenbank-Monitoring

Im Einsatz: PostgreSQL, MySQL, MSSQL.

- **Empfohlen: Zabbix Agent 2 mit DB-Plugins** direkt auf dem DB-Server, mit fertigen Vorlagen (z. B. „MSSQL by Zabbix agent 2“). Kein ODBC-Treiber und kein DB-Zugang über das Netz nötig, nur ein lokaler Monitoring-Login mit Leserechten. Das MSSQL-Plugin ist ein nachladbares Plugin und muss auf Windows separat installiert werden.
- **ODBC in der Cloud:** Auf dem Cloud-Server gibt es nur Treiber für PostgreSQL und MySQL. ODBC-Checks laufen aber auf der Instanz, die den Host überwacht. Hosts hinter dem **lokalen Proxy** können deshalb jeden Treiber nutzen, der im Proxy installiert ist (z. B. Microsoft ODBC Driver für SQL Server).
- On-Prem gibt es diese Einschränkung nicht.

## Docker-Container überwachen

**Entscheidung 2026-12-07:** vorerst **Variante C**, der Agent bekommt keinen Zugriff auf die Docker-API.

| Variante | Beschreibung | Bewertung |
|---|---|---|
| A | Benutzer `zabbix` in die Gruppe `docker`, Template „Docker by Zabbix agent 2“ | verworfen |
| B | gefilterter Unix-Socket über einen Proxy-Container (z. B. `wollomatic/socket-proxy`), nur lesende Pfade, ohne `inspect` | später testen; ob das Zabbix-Plugin damit läuft, ist nicht belegt |
| **C** | **Dienste hinter Caddy per HTTPS prüfen** (inkl. Zertifikat), Prozess `dockerd` | **umgesetzt als Erstes** |

Begründung:
- Das Docker-Plugin von Agent 2 kann nur einen Unix-Socket nutzen, kein TCP. Übliche Socket-Proxys fallen damit weg.
- Schon **lesender** API-Zugriff zeigt über `inspect` die Umgebungsvariablen der Container, also Geheimnisse (Postgres, n8n, Activepieces). Welche Items der Agent abfragt, legt der Server fest. Jeder Admin in Zabbix (und der Cloud-Betreiber) könnte sie so auslesen, ohne eine Sicherheitslücke.
- Mit der Gruppe `docker` wäre der Agent zudem root-gleich. Root bräuchte aber zusätzlich eine Lücke im Agent oder eine spätere Freigabe von `system.run`/`UserParameter` auf docker01. Gleiche Abwägung wie bei der n8n-Sandbox (eigene VM).
- Nachteil von C: Neustarts einzelner Container und Werte je Container (CPU/RAM) fallen nur indirekt auf.

## Zielarchitektur (Entwurf)

- Zabbix-Server auf **eigener Hardware** (z. B. Mini-PC), **nicht** auf dem Hyper-V-Host. Sonst fällt das Monitoring zusammen mit allem anderen aus.
- Zabbix Agent 2 auf allen Servern, Verbindung mit **PSK oder Zertifikat** verschlüsselt
- SNMP**v3** für Netzwerkgeräte, wo möglich (nicht v2c mit „public“)
- Eigene Konten mit wenig Rechten; Weboberfläche nur intern erreichbar, mit MFA bzw. SSO
- Alarme per M365-Mail und Teams-Webhook, bei kritischen Fällen zusätzlich Push oder SMS
- Ein externer Heartbeat (Totmannschalter) meldet, wenn das Monitoring selbst ausfällt

## TLS für das Webinterface

Es gibt eine interne PKI mit step-ca (keine AD CS) unter `internal.alkitronic.com`.

## Rollout

### Phase 1 – Terminal01
- [x] Bei MCS nachfragen, ob schon ein RMM- oder Monitoring-Tool im Einsatz ist → Ja, Monitoring mit Alarmen per E-Mail an MCS (Modul in deren CRM); einzelne Monitore kostenpflichtig. Entscheidung: eigenes Tool.
- [ ] Entscheidung Zabbix Cloud vs. On-Prem: Cloud 5 Tage testen (Proxy auf docker01, einige Server und Switches, MSSQL-Host per Agent 2, `host.get` von alkiINFRA aus), dabei echte NVPS messen
  - Testphase gestartet 2026-12-07, siehe [[Zabbix Testphase]]
- [ ] Nur bei On-Prem: Hardware für den Zabbix-Server beschaffen
- [ ] Zabbix installieren (aktuelle LTS-Version)
- [ ] Terminal01:
  - [ ] Port 3389 von außen prüfen (`net.tcp.service`)
  - [ ] Dienst `TermService`
  - [ ] Laufzeit und unerwartete Neustarts (Event-ID 41, 6008)
  - [ ] Ereignisprotokolle `TerminalServices-RemoteConnectionManager` / `LocalSessionManager`
  - [ ] Office-Click-to-Run-Ereignisse
  - [ ] RAM, Handles, freier Speicherplatz, CPU, Anzahl Sitzungen

### Phase 2 – Kernsysteme
- [ ] DC (AD, DNS, DHCP), Hyper-V-Host, SQL, SAGE, DATEV
  - [ ] SAGE-DMS (Lehre aus dem Incident vom 2026-11-17, siehe alkiINFRA `sage/Nicht-Erreichbar`):
    - [ ] Dienst `dlservice` (d.ecs license server) ist Running (Alarm, wenn länger als 5 Minuten nicht)
    - [ ] Port 3400 (d.3 gateway) auf sage erreichbar
  - [ ] Zeitabweichung aller Server zum DC (Alarm ab ca. 1 Minute)
  - [ ] Unerwartete Neustarts (Event-ID 41, 6008) auch für Hyper-V-Host und sage
- [ ] APC-USV (Batterie, Stromausfall; siehe [[USV Stromversorgung]]), Synology-NAS (RAID, Speicherplatz)
- [ ] Backups (Erfolg und Alter des letzten Backups)
  - Hinweis (2026-11-17): Auf sage ist der SQL Server-Agent (`SQLAgent$SAGESQL`) deaktiviert. Geplante SQL-Backup-Jobs laufen also nicht über den Agent. Klären, wie das „SQL Backup“ der Sage-Datenbanken tatsächlich läuft und was hier überwacht werden muss.
- [ ] PKI: step-ca-Container (Health-Endpunkt), Ablauf von Intermediate und Root, Zertifikate der internen Dienste (siehe [[PKI step-ca]])

### Phase 3 – Netzwerk und Rest
- [ ] Switches, LANCOM-Firewall, WLAN-APs
- [ ] Linux-Server eMundo (Zugang klären)
- [ ] Alarmregeln nach 2–4 Wochen Beobachtung scharf schalten

### Parallel – Sicherheit
- [ ] Defender for Business auf alle Clients (nach Wechsel auf Business Premium)
- [ ] Servers-Add-on lizenzieren und Server onboarden

## Offene Fragen
- ~~Hat MCS ein RMM- oder Monitoring-Tool?~~ → Ja, Monitoring mit Alarmen per E-Mail an MCS (CRM-Modul), kostenpflichtig pro Monitor (2026-11-19). Eigenes Tool ist langfristig sinnvoller.
- Sollen Alarme aus unserem eigenen Tool (z. B. per E-Mail) zusätzlich an MCS gehen? Welche Reaktionszeiten gelten dann, und kostet das extra?
  - Termin 2026-11-19: Markus klärt das im Nachgang. Er findet Zabbix sinnvoller als alles über MCS laufen zu lassen. MCS bleibt nur bei den für sie relevanten Grundfunktionen.
- Was überwacht MCS heute schon bei uns? Doppelte Alarme vermeiden bzw. bewusst ablösen.
- Wer reagiert außerhalb der Arbeitszeit?
- Hat Windows Server bei uns Software Assurance? (Relevant für kostenlose Arc-Funktionen)
- Zabbix Cloud: Kostet ein eigener Proxy extra? Funktionieren Webhooks an interne Ziele?
- Zabbix Cloud: **AVV nach Art. 28 DSGVO** bei Zabbix anfragen (Stand 2026-11-10 nicht öffentlich auffindbar), **bevor** echte Daten angebunden werden. Bekannt: Anbieter Zabbix SIA (Riga, Lettland, lettisches Recht), Hosting bei AWS als Unterauftragsverarbeiter, Kundendaten in der gewählten Region (Frankfurt), Kontodaten in EU-Rechenzentren. Monitoring-Daten enthalten personenbezogene Daten (Benutzernamen, Gerätenamen wie „Laptop – Name“, IPs, Ereignisprotokolle).
- Auf welchen Servern laufen MySQL und MSSQL?

## Quellen
- [Azure Arc pricing](https://azure.microsoft.com/en-us/pricing/details/azure-arc)
- [Log Analytics pricing](https://azure.microsoft.com/pricing/details/log-analytics/)
- [Azure Monitor pricing – ManageEngine](https://www.manageengine.com/it-operations-management/blog/azure-monitor-pricing.html)
- [Defender for Business FAQ](https://learn.microsoft.com/en-us/defender-business/mdb-faq)
- [Zabbix Cloud](https://zabbix.com/cloud)
- [Zabbix Support-Tarife](https://www.zabbix.com/de/support)
- [Zabbix Cloud – Key differences](https://www.zabbix.com/documentation/8.0/en/cloud/key_differences)
- [Zabbix Summit 2024 – Zabbix Cloud](https://assets.zabbix.com/files/events/2024/zabbix_summit_2024/day1/3_Dmitrijs_Lamberts.pdf)
- [Zabbix Blog – What's new in Zabbix Cloud](https://blog.zabbix.com/you-asked-we-delivered-whats-new-in-zabbix-cloud/33608/)
- [Zabbix API](https://www.zabbix.com/documentation/8.0/en/manual/api)
- [Zabbix Cloud Privacy Policy](https://cloud.zabbix.com/privacy)
- [Zabbix Cloud Terms of Service](https://cloud.zabbix.com/terms)
