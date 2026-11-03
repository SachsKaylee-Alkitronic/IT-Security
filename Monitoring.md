---
title: Monitoring
datum: 2026-10-19
autor: Kaylee Sachs (IT)
status: Entwurf – Toolentscheidung vorläufig
tags: [it-security, monitoring, zabbix, defender, azure]
---

# Monitoring

> [!summary] Kernaussage
> Bisher gibt es kein Monitoring. Ausfälle bemerken die Anwender, nicht die IT oder MCS.
> **Vorschlag:** Die Aufgaben werden geteilt:
> - **Betriebs-Monitoring** mit **Zabbix** (self-hosted, auf eigener Hardware). Alternative: Checkmk Raw.
> - **Sicherheit** mit **Defender for Business** auf Clients und Servern (kommt mit [[M365 Lizenzbereinigung|Business Premium]]).
> - **Azure Monitor** ist vorerst nicht vorgesehen. Neu bewerten, sobald mehr in Azure läuft oder Sentinel kommt.

## Anlass

Terminal01 ist wiederholt per RDP nicht erreichbar (14.10. und 19.10.2026, siehe Incident-Notiz in alkiINFRA). Bereits angemeldete Sitzungen laufen dabei weiter. Bisher half jedes Mal ein Neustart. Am Wochenende davor gab es offenbar einen unbemerkten Neustart. Ein Monitoring hätte beides früher gezeigt.

## Anforderungen

- Server (Windows, mindestens ein Linux-Server: eMundo) und Hyper-V-Host überwachen
- Netzwerkgeräte über SNMP: Switches, LANCOM-Firewall, APC-USV, Synology-NAS, Drucker, Klingelanlage
- **Prüfung von außen**, z. B. ob RDP-Port 3389 auf Terminal01 erreichbar ist
- Alarmierung über einen Weg, der nicht vom lokalen Netz abhängt (M365-Mail, Teams, Push/SMS)
- MCS kann Alarme mitbekommen, aber das Wissen und die Konfiguration liegen bei alkitronic
- Wenig Pflegeaufwand und geringe Kosten

## Bewertete Optionen

| Option | Pro | Contra |
|---|---|---|
| **Zabbix** (self-hosted) | kostenlos; Vorerfahrung vorhanden; gute Windows-Vorlagen (Agent 2); SNMP; Port-Checks; API (Abgleich mit alkiINFRA möglich) | Einrichtung und Pflege liegen bei uns |
| **Checkmk Raw** | kostenlos; sehr gute automatische Erkennung von Diensten und SNMP-Geräten; aus München | kein Vorwissen, müsste neu gelernt werden |
| **PRTG** | Windows-Tool mit Klick-Oberfläche | Lizenzkosten, Abhängigkeit von einem Anbieter |
| **Azure Monitor + Arc** | Alarmierung aus der Cloud (meldet auch Totalausfall des Standorts); Linux unterstützt; KQL | **kein SNMP**; **keine internen Port-Checks** (Verfügbarkeitstests laufen aus Azure); laufende Kosten pro GB |
| **RMM von MCS** | evtl. schon vorhanden | Wissen bliebe beim Dienstleister. **Bei MCS nachfragen.** |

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

## Zielarchitektur (Entwurf)

- Zabbix-Server auf **eigener Hardware** (z. B. Mini-PC), **nicht** auf dem Hyper-V-Host. Sonst fällt das Monitoring zusammen mit allem anderen aus.
- Zabbix Agent 2 auf allen Servern, Verbindung mit **PSK oder Zertifikat** verschlüsselt
- SNMP**v3** für Netzwerkgeräte, wo möglich (nicht v2c mit „public“)
- Eigene Konten mit wenig Rechten; Weboberfläche nur intern erreichbar, mit MFA bzw. SSO
- Alarme per M365-Mail und Teams-Webhook, bei kritischen Fällen zusätzlich Push oder SMS
- Ein externer Heartbeat (Totmannschalter) meldet, wenn das Monitoring selbst ausfällt

## TLS für das Webinterface

> [!note] Neu bewerten (2026-11-03)
> Inzwischen gibt es eine interne PKI mit step-ca (keine AD CS) unter `internal.alkitronic.com`. Die Gründe gegen AD CS unten gelten für step-ca nicht. Abwägung und Vorschlag: [[PKI step-ca#Verhältnis zur Monitoring-Entscheidung]]. Subdomain vereinheitlichen (`internal.` statt `int.`).

**Entscheidung:** Ein öffentliches Zertifikat von **Let's Encrypt über die DNS-Prüfung (DNS-01)**, **keine** eigene AD-CA.
- Name unter der öffentlichen Domain, z. B. `zabbix.int.alkitronic.com`. Er wird nur intern aufgelöst (DNS-Eintrag auf dem DC).
- Der Server muss nicht aus dem Internet erreichbar sein. Das Zertifikat ist auf allen Geräten gültig, auch auf Intune-Geräten ohne Domäne, auf Handys und bei MCS.
- Hat der DNS-Anbieter keine API: `_acme-challenge` einmalig per CNAME an einen Anbieter mit API delegieren (acme-dns, deSEC, Hetzner DNS).
- Der Hostname erscheint in den öffentlichen Certificate-Transparency-Logs. Alternative: Wildcard `*.int.alkitronic.com`.
- nginx mit TLS 1.2/1.3, Port 80 nur als Weiterleitung, HSTS; automatische Erneuerung mit acme.sh oder certbot und anschließendem Neustart von nginx.

**Warum keine eigene CA:** Stand 2026-10-19 gibt es keine AD-CS-CA in der Domäne (`certutil -TCAInfo`). Eine Enterprise-CA wäre automatisch für die Anmeldung an der Domäne vertrauenswürdig (NTAuth). Fehlkonfigurationen (ESC1, ESC4, ESC8) führen deshalb direkt zu Domain Admin, und ausgestellte Zertifikate überleben einen Passwortwechsel. Das sind vermeidbare Risiken für vergleichsweise wenig Nutzen. Eine eigene PKI wird erst neu bewertet, wenn sie wirklich gebraucht wird (z. B. 802.1X, LDAPS).

## Rollout

### Phase 1 – Terminal01
- [ ] Bei MCS nachfragen, ob schon ein RMM- oder Monitoring-Tool im Einsatz ist
- [ ] Hardware für den Zabbix-Server beschaffen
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
- [ ] APC-USV (Batterie, Stromausfall; siehe [[USV Stromversorgung]]), Synology-NAS (RAID, Speicherplatz)
- [ ] Backups (Erfolg und Alter des letzten Backups)
- [ ] PKI: step-ca-Container (Health-Endpunkt), Ablauf von Intermediate und Root, Zertifikate der internen Dienste (siehe [[PKI step-ca]])

### Phase 3 – Netzwerk und Rest
- [ ] Switches, LANCOM-Firewall, WLAN-APs
- [ ] Linux-Server eMundo (Zugang klären)
- [ ] Alarmregeln nach 2–4 Wochen Beobachtung scharf schalten

### Parallel – Sicherheit
- [ ] Defender for Business auf alle Clients (nach Wechsel auf Business Premium)
- [ ] Servers-Add-on lizenzieren und Server onboarden

## Offene Fragen
- Hat MCS ein RMM- oder Monitoring-Tool? Sollen sie Alarme bekommen? Reaktionszeiten?
- Wer reagiert außerhalb der Arbeitszeit?
- Hat Windows Server bei uns Software Assurance? (Relevant für kostenlose Arc-Funktionen)

## Quellen
- [Azure Arc pricing](https://azure.microsoft.com/en-us/pricing/details/azure-arc)
- [Log Analytics pricing](https://azure.microsoft.com/pricing/details/log-analytics/)
- [Azure Monitor pricing – ManageEngine](https://www.manageengine.com/it-operations-management/blog/azure-monitor-pricing.html)
- [Defender for Business FAQ](https://learn.microsoft.com/en-us/defender-business/mdb-faq)
