---
title: USV und Stromversorgung
datum: 2026-10-20
autor: Kaylee Sachs (IT)
status: In Umsetzung – USV angeschlossen, PowerChute und Zugangsdaten offen
tags: [it-security, verfuegbarkeit, usv, hyper-v, quick-win]
---

# USV und Stromversorgung

> [!summary] Kernaussage
> Die APC-USV im Serverschrank läuft, versorgt aber **nichts** (Last 0 VA). Der Hyper-V-Host und mit ihm alle VMs (DC, SAGE, SQL, Terminal01 …) hängen direkt am Netz und fahren bei Stromausfall **nicht** geordnet herunter.
> **Ziel:** Server, Router und Core-Switch an die USV hängen und bei Stromausfall automatisch herunterfahren.
> Schneller Gewinn: wenig Aufwand, hohe Wirkung.

## IST (siehe alkiINFRA: Notes `usv`, `hyper-v`, `serverschrank`)

Messung am USV-Display am 2026-10-20:

| Wert | Anzeige |
|---|---|
| Eingang | 229,7 V |
| Ausgang | 229,8 V, 50,0 Hz |
| Last | **0 VA** |
| Laufzeit | 24:00 h (Anzeigemaximum) |

- Auf dem Hyper-V-Host ist **kein APC PowerChute** installiert.
- Die USV hat eine Netzwerkkarte (APC Network Management Card, 192.168.0.247, SSH und HTTPS). Zugangsdaten sind unbekannt, vermutlich bei MCS.
- Die Rückseite des Schranks ist nicht zugänglich (steht im Eck an der Wand). Die Stromwege lassen sich deshalb nicht selbst prüfen.

## Risiko

- Ein harter Stromausfall trifft alle VMs gleichzeitig. Mögliche Folgen: beschädigte SQL-/SAGE-Datenbanken, Probleme im Active Directory, Dateisystemfehler.
- Kurze Spannungseinbrüche (Sekunden) reichen bereits für einen ungeplanten Neustart.
- Ein jahrelang unbelasteter Akku kann schwach sein, ohne dass es jemand bemerkt.

## SOLL

1. **An die USV:** beide Netzteile des DL560, LANCOM 1906VA-4G und Aruba-1960-Switch.
   - Der Switch gehört dazu, weil das Herunterfahr-Signal von der USV-Netzwerkkarte über das Netzwerk zum Server läuft.
   - Telefonanlage optional, falls die Kapazität reicht.
2. **Automatisches Herunterfahren** mit *PowerChute Network Shutdown* (über die Netzwerkkarte, kein USB-Kabel nötig) auf dem Hyper-V-Host.
   - Reihenfolge: zuerst die VMs, dann der Host.
   - Die „Automatische Stoppaktion“ der VMs in Hyper-V prüfen: *Herunterfahren* statt *Speichern* für die DB-Server.
   - Auslösen bei einer festen Restlaufzeit (z. B. 10 Minuten), nicht erst bei leerem Akku.
3. **Kapazität prüfen:** Modell und VA/Watt der USV laut Typenschild mit der Last vergleichen. Die tatsächliche Last des DL560 zeigt das iLO unter *Power Meter*.
4. **Akku testen:** Nach dem Anschließen einen Selbsttest über Display oder Webinterface machen und das Akku-Alter prüfen.
5. **Überwachen:** USV per SNMP ins [[Monitoring]] aufnehmen (Netzausfall, Akkuzustand, Last).
6. **Zugang sichern:** Standard-Passwort der Netzwerkkarte ändern und die Zugangsdaten im Passwortmanager ablegen.

## Fragen an MCS

- [x] War die USV jemals angeschlossen? → Nein. Inzwischen ist sie angeschlossen (Stand 2026-11-19). Beim Anschließen am 17.11.2026 fiel der Hyper-V-Host kurz aus, siehe alkiINFRA `sage/Nicht-Erreichbar`.
- [x] Welche Geräte hängen jetzt an der USV? → Hyper-V, LANCOM, Switch, also alles außer dem DATEV-Lizenzserver (Termin 2026-11-19).
- [x] Akku und Kapazität → Akku vor knapp einem Monat getauscht, im Regelbetrieb ca. 1:30 h Laufzeit.
- [ ] USV-Modell (Typenschild) → selbst ablesen.
- [ ] Zugangsdaten für die USV-Netzwerkkarte (192.168.0.247) → hat laut Markus Hans, nachfassen. → 2026-11-23 per Mail an Hans (MCS) gefragt, Antwort ausstehend.
- [ ] PowerChute Network Shutdown → MCS prüft, Nachverfolgung im Dezember. → 2026-11-23 per Mail an Hans (MCS) gefragt, Antwort ausstehend.
- [ ] BIOS-Zeitzone des Hyper-V-Hosts (UTC+2) → übernimmt MCS, Nachverfolgung im neuen Jahr. Laut Markus auch über das iLO einstellbar. → 2026-11-23 per Mail an Hans (MCS) gefragt, Antwort ausstehend.

## Umsetzung

- [x] Antwort von MCS (Termin 2026-11-19)
- [ ] Wartungsfenster festlegen (der Server muss für das Umstecken vermutlich kurz aus, außer die beiden Netzteile werden nacheinander umgesteckt)
- [x] Umbau durchführen (durch MCS, 17.11.2026)
- [ ] PowerChute einrichten und den Ablauf einmal testen (simulierter Stromausfall)
- [ ] alkiINFRA aktualisieren (`usv`, `hyper-v`)
