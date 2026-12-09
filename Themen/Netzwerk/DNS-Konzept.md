---
title: DNS-Konzept
datum: 2026-12-09
autor: Kaylee Sachs (IT)
status: Idee – Prüfung im Büro-WLAN offen
tags: [it-security, netzwerk, dns, lancom, vpn]
---

# DNS-Konzept

Anlass: Fehlersuche alkiINFRA über VPN am 2026-12-09 (Ursache war die Split-DNS-Liste im LANCOM Advanced VPN Client, siehe alkiINFRA `vpn` → Client und DNS). Dabei sind die folgenden Nebenbefunde aufgefallen. IST-Details in alkiINFRA `router` → DNS-Server / IP-Netzwerke und `dc` → DHCP.

**IST (Kurzfassung):**
- Kabel/LAN: Clients fragen den DC (192.168.0.20), als Zweitserver **8.8.8.8**. Der DC leitet externe Anfragen an das LANCOM weiter, das LANCOM leitet alles (`*`) an Google (8.8.8.8/8.8.4.4) weiter.
- WLAN `alkitronic-crew` = LANCOM-Netz `GASTNETZ` (VLAN 100): Clients fragen das LANCOM (192.168.100.10), Zweitserver 1.1.1.1.
- Das LANCOM hat als eigene Domäne `alkitronic.local` (= AD-Domäne) und beantwortet Anfragen darauf mit der eigenen IP.

**Vermutete Auswirkung (noch nicht geprüft):** Domänen-Laptops im Crew-WLAN finden den DC nicht per DNS (Kerberos, GPOs, `\\alkitronic.local\SYSVOL`).

**Prüfung im Büro, im WLAN `alkitronic-crew`:**
```powershell
nslookup alkitronic.local
nslookup -type=SRV _ldap._tcp.dc._msdcs.alkitronic.local
nltest /dsgetdc:alkitronic.local
```
Ebenso in `alkitronic` und `alkitronic-guest` prüfen, welches Netz und welchen DNS-Server die Geräte bekommen (`ipconfig /all`).

**SOLL (Vorschlag, Reihenfolge):**
1. LANCOM: eigene Domäne neutral setzen (z. B. zurück auf `intern`), damit es `alkitronic.local` nicht mehr für sich beansprucht.
2. LANCOM-Weiterleitung `*`: datenschutzfreundlicher Resolver statt Google (Kandidaten: Quad9 mit Blockliste für Schadsoftware-Domains, DNS4EU). Vor der Entscheidung prüfen.
3. DHCP am DC: Zweitserver 8.8.8.8 durch das LANCOM (192.168.0.10) ersetzen. Domänenrechner fragen nie direkt nach außen, Internet geht bei DC-Ausfall trotzdem.
4. Firmengeräte nur im Hausnetz bzw. WLAN `alkitronic` mit dem DC als DNS, siehe [[WLAN und Privatgeräte]].
5. `HAUSNETZ-OLD` (192.168.1.253) im LANCOM entfernen, wenn dort nichts mehr hängt.
6. VPN: Rollout der korrigierten Split-DNS-Liste (`alkitronic.local,alkitronic.com`, ohne Leerzeichen) an alle VPN-Profile.
