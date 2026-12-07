---
title: Zabbix Agent 2 auf einem Linux-Host einrichten
datum: 2026-12-07
autor: Kaylee Sachs (IT), Entwurf mit Claude
status: Erprobt an docker01 – für weitere Hosts fehlt noch der Proxy-Port im LAN
tags: [it-security, monitoring, zabbix, linux, anleitung]
---

# Zabbix Agent 2 auf einem Linux-Host einrichten

> [!summary] Kernaussage
> Linux-Server bekommen **Zabbix Agent 2** aus dem **offiziellen Zabbix-Repo**, direkt auf dem Host (nicht als Container). Der Agent arbeitet **nur aktiv**: Er meldet sich verschlüsselt (**PSK**) beim lokalen Proxy `proxy01` und öffnet selbst **keinen Port**. Erprobt am 2026-12-07 auf docker01, siehe [[Zabbix Testphase]].

## Warum so

| Entscheidung | Grund |
|---|---|
| Zabbix-Repo statt Ubuntu-Paket (universe) | Aktuelle 7.0.x passend zu Proxy und Server, Sicherheitsfixes direkt von Zabbix. Das universe-Paket bekommt ohne Ubuntu Pro keine zuverlässigen Sicherheitsupdates. |
| Agent auf dem Host, nicht als Container | Ein Container sieht nur sich selbst, nicht CPU, RAM, Platten und Dienste der VM. |
| Nur aktiv, `Server` auskommentiert | Der Agent lauscht auf keinem Port, es gibt keine eingehende Verbindung zum Host. Ohne `Server` deaktiviert Agent 2 die passiven Prüfungen. |
| PSK je Host | Verschlüsselte Verbindung, ein kompromittierter Schlüssel betrifft nur einen Host. Entspricht der Zielarchitektur in [[Monitoring]]. |
| Template `Linux by Zabbix agent active` | Gleiche Werte wie die passive Variante, braucht aber kein Interface und keinen offenen Port. Die Variante ohne „active“ würde bei uns fehlschlagen. |

## Konventionen

| Was | Wert |
|---|---|
| Hostname in Zabbix und `Hostname=` im Agent | wie die ID in alkiINFRA, z. B. `docker01` (Vorschlag) |
| PSK-Identity | `<host>-agent`, z. B. `docker01-agent` |
| PSK-Datei | `/etc/zabbix/zabbix_agent2.psk`, Besitzer `zabbix`, Rechte `400` |
| Hostgruppe | `Linux servers` |
| Überwacht von | Proxy `proxy01` |

Der PSK kommt zusätzlich in den Passwortmanager, nicht in den Vault.

## Voraussetzungen

- [ ] **Proxy im LAN erreichbar machen** (nur für Hosts außer docker01): Der Proxy-Container veröffentlicht Port 10051 bisher nur auf `127.0.0.1` von docker01. Für andere Hosts muss er auf der LAN-Adresse von docker01 erreichbar sein, z. B. `192.168.0.50:10051:10051` in `/opt/zabbix-proxy/compose.yaml`. Das weicht von der Regel „auf docker01 veröffentlichen nur Caddy und PKI Ports“ ab und ist noch zu entscheiden. Optional ein DNS-Name für den Proxy, damit die Agents nicht an der IP der VM hängen.
- Der Host erreicht den Proxy auf TCP 10051 (Host-Firewall, ggf. VLAN-Regeln).
- Zabbix-Repo für die Distribution vorhanden: Liste unter `https://repo.zabbix.com/zabbix/7.0/`. Bei neuen Ubuntu-Versionen kam das Repo anfangs verspätet bzw. fehlerhaft (26.04).

## 1. Repo und Agent installieren

Beispiel Ubuntu 26.04. Für andere Versionen das passende `zabbix-release`-Paket aus dem Repo nehmen.

```bash
wget https://repo.zabbix.com/zabbix/7.0/ubuntu/pool/main/z/zabbix-release/zabbix-release_latest_7.0+ubuntu26.04_all.deb
dpkg -i zabbix-release_latest_7.0+ubuntu26.04_all.deb
apt update
apt install zabbix-agent2
```

Die Plugin-Pakete (PostgreSQL, MSSQL, MongoDB) waren unter 26.04 zunächst nicht verfügbar. Für die Grundüberwachung werden sie nicht gebraucht.

## 2. PSK erzeugen

```bash
openssl rand -hex 32 > /etc/zabbix/zabbix_agent2.psk
chown zabbix:zabbix /etc/zabbix/zabbix_agent2.psk
chmod 400 /etc/zabbix/zabbix_agent2.psk
```

## 3. Agent konfigurieren

In `/etc/zabbix/zabbix_agent2.conf` setzen. `Server`, `ServerActive` und `Hostname` stehen in der Standarddatei schon aktiv drin, also ersetzen und nicht doppelt eintragen.

```ini
# Server=127.0.0.1                 ← auskommentieren, nicht leer lassen
ServerActive=<Proxy-Adresse>:10051
Hostname=<host>
TLSConnect=psk
TLSPSKIdentity=<host>-agent
TLSPSKFile=/etc/zabbix/zabbix_agent2.psk
```

`<Proxy-Adresse>`:
- auf **docker01** selbst: `127.0.0.1`
- auf **allen anderen Hosts**: LAN-Adresse bzw. DNS-Name des Proxys (siehe Voraussetzungen)

`ListenIP` und `TLSAccept` werden nicht gebraucht, sie gelten nur für eingehende Verbindungen.

```bash
systemctl enable --now zabbix-agent2
systemctl restart zabbix-agent2
ss -tlnp | grep zabbix        # muss leer sein: kein offener Port
```

## 4. Host im Zabbix-Frontend anlegen

Data collection → Hosts → Create host:
- **Host name:** genau wie `Hostname` in der Agent-Konfiguration (Groß-/Kleinschreibung zählt)
- **Templates:** `Linux by Zabbix agent active`
- **Host groups:** `Linux servers`
- **Interfaces:** keine
- **Monitored by:** Proxy → `proxy01`
- **Encryption:** „Connections from host“ nur **PSK**, Identity und PSK wie oben. „Connections to host“ spielt keine Rolle.

## 5. Prüfen

Nach 1–2 Minuten in Zabbix (oder über den Zabbix-MCP in Claude):
- „Active agent availability“ = verfügbar, „Zabbix agent ping“ = 1
- erste Werte für CPU, Uptime, Dateisysteme
- `agent.hostname`, `agent.version`, Betriebssystem kommen später, das Template fragt sie nur selten ab

## Fehlersuche

| Symptom | Ursache / Prüfung |
|---|---|
| Keine Werte, Verfügbarkeit 0 | Agent erreicht den Proxy nicht: `ss -tlnp \| grep 10051` auf docker01, Port veröffentlicht? Agent-Log lesen. |
| Agent-Log meldet `connection refused` | Proxy-Port nicht veröffentlicht oder Firewall dazwischen |
| Meldungen zu PSK/TLS | Identity oder Schlüssel im Frontend weichen von der Agent-Konfiguration ab |
| Proxy-Log meldet `host [...] not found` | Hostname weicht ab, oder der Proxy hat die Konfiguration noch nicht (1–2 Minuten warten) |
| Agent lauscht doch auf Port 10050 | `Server=` ist noch aktiv (oder leer statt auskommentiert) |

**Logs:**
- Agent: `/var/log/zabbix/zabbix_agent2.log`. Agent 2 schreibt **nicht** ins Journal, `journalctl -u zabbix-agent2` zeigt nur Start und Stopp.
- Proxy: `cd /opt/zabbix-proxy && docker compose logs --tail 50 zabbix-proxy`

## 6. Dokumentieren

- [ ] In alkiINFRA beim Gerät eine Unterseite „Monitoring“ anlegen (Vorlage: `docker01/Monitoring`): Agent-Version, Quelle, nur aktiv, PSK-Identity, Template, Hostgruppe
- [ ] PSK im Passwortmanager ablegen

## Noch nicht abgedeckt

- **Docker-Container überwachen:** Entscheidung 2026-12-07: vorerst **keine Docker-API** für den Agent, siehe [[Monitoring#Docker-Container überwachen]]. Die Dienste werden stattdessen über HTTPS-Checks hinter Caddy überwacht.
- **Auf Hosts mit Agent tabu:** `AllowKey=system.run[*]` und `UserParameter` nur nach bewusster Entscheidung. Damit könnte jeder Admin in Zabbix Befehle auf dem Host ausführen.
- **Datenbanken** (PostgreSQL usw.) per Agent-2-Plugin, sobald die Plugin-Pakete für die Distribution verfügbar sind
- Windows-Server: eigene Anleitung, wenn Terminal01 angebunden ist
