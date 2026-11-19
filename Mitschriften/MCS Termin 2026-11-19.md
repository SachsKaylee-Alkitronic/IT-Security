---
title: MCS-Termin 19.11.2026 – Klingelanlage und offene Fragen
datum: 2026-11-19
autor: Kaylee Sachs (IT)
status: Mitschrift
tags: [mcs, mitschrift, klingelanlage]
---

# MCS-Termin – 19.11.2026

Teilnehmende:
Anlass: Klingelanlage; danach offene Fragen an MCS, nach Dringlichkeit sortiert.

> [!tip] Antworten jeweils hinter `→` eintragen. Erledigtes abhaken.

## Bereits beantwortet (vor bzw. zu Beginn des Termins)

- [x] **Backup-Konzept:** Active Backup for Business auf der Backup-NAS sichert die VMs über den Hyper-V-Host → Hyper Backup kopiert verschlüsselt in die Synology C2 Cloud. Zusätzlich wird das Backup der Vollnhals-NAS über VPN auf unsere NAS gesichert. (alkiINFRA `hyper-v/Backup`)
- [x] **USV angeschlossen?** War nie angeschlossen, ist es jetzt. (alkiINFRA `usv`, `sage/Nicht-Erreichbar`)
- [x] **Lokale Adminrechte:** Jeder Benutzer hat selbst lokale Adminrechte. (teilweise beantwortet, siehe 4)
- [x] **Monitoring bei MCS:** Monitoring mit Alarmen per E-Mail an MCS, läuft in einem CRM-Modul. Jeder Monitor kostet und wird mit uns abgerechnet → Entscheidung: eigenes Tool. ([[Monitoring]])

## 1. Klingelanlage

- [ ] Was genau ist das technische Problem? Steht der Termin mit Fürbacher schon?
  →
- [ ] Wer hat die Admin-Zugangsdaten für das Webinterface (192.168.0.134)? Ist das Standard-Passwort geändert?
  →
- [ ] Wofür ist Port 9999?
  →
- [ ] Ist die Anlage von außen oder aus dem Gast-WLAN erreichbar?
  →
- [ ] Lässt sich HTTPS für das Admininterface aktivieren? Wer spielt Firmware-Updates ein?
  →
- [ ] Wer ist bei Störungen zuständig (MCS, Fürbacher, easyBell)? Wie ist der zweite easyBell-Trunk eingerichtet?
  →
- [ ] Unterstützt die Anlage SNMP (für das Monitoring)?
  →
- [ ] Hat die Anlage eine feste IP und ist sie dauerhaft eingeschaltet? (im letzten Scan nicht gesehen, Hostname fbi612x)
  →

## 2. Backup

- [ ] Ist die C2-Kopie gegen Löschen geschützt (Versionierung, unveränderbare Sicherungen)? Kann ein gekapertes NAS-Konto sie löschen?
  →
- [ ] Wer hat den Verschlüsselungsschlüssel von Hyper Backup und die Zugangsdaten zu C2 und zur NAS?
  →
- [ ] Wann wurde zuletzt eine Wiederherstellung getestet, auch direkt aus C2?
  →
- [ ] Wie oft wird gesichert, wie lange aufbewahrt (lokal und in C2)?
  →
- [ ] Mit welchem Konto und welchen Rechten greift Active Backup auf den Hyper-V-Host zu? Ist die NAS vom übrigen Netz getrennt?
  →
- [ ] Werden fehlgeschlagene Backups gemeldet, und an wen?
  →
- [ ] Ist die Backup-NAS die `nas01` (192.168.0.66)?
  →
- [ ] Was ist die Vollnhals-NAS, und wer ist dafür zuständig?
  →
- [ ] Wird Microsoft 365 (Exchange, SharePoint, OneDrive) gesichert?
  →

## 3. USV und Hyper-V-Host

- [ ] Was hängt jetzt an der USV (beide Netzteile DL560, Router, Switch)?
  →
- [ ] Welches USV-Modell, wie alt ist der Akku, reicht die Kapazität?
  →
- [ ] Wer hat die Zugangsdaten für die USV-Netzwerkkarte (192.168.0.247)?
  →
- [ ] Angebot für PowerChute Network Shutdown?
  →
- [ ] Wann wird die BIOS-Zeitzone des Hyper-V-Hosts korrigiert (steht auf UTC+2)?
  →

## 4. Lokale Adminrechte

- [ ] Gibt es zusätzlich ein gemeinsames lokales Admin-Konto (eingebauter Administrator oder MCS-Konto)? Name? Überall gleiches Passwort?
  →
- [ ] Wie werden die Adminrechte vergeben: per GPO oder pro Gerät von Hand?
  →
- [ ] Wofür brauchen die Benutzer die Adminrechte im Alltag?
  →

## 5. AVV / TOM

- [ ] AV-Vertrag und TOM (angefordert am 07.07.2025): wann kommen sie?
  →

## 6. Weitere Themen (ggf. eigener Termin)

- [ ] **Monitoring:** Was überwacht MCS heute bei uns? Sollen Alarme aus unserem Tool auch an MCS gehen? Reaktionszeit, Kosten?
  →
- [ ] **Passwort-Rotation:** Welche Zugänge aus den Altlisten rotiert MCS, welche wir?
  →
- [ ] **Crew-WLAN:** Welche Geräte hängen dort?
  →
- [ ] **RDS-CALs:** Wer hat das 500er-Paket auf Terminal01 installiert, und wann?
  →
- [ ] **M365:** Wurde E3 bewusst wegen einer bestimmten Funktion gewählt?
  →
- [ ] **alkiAGENT:** Was kosten die Tokens, berechnet MCS einen Aufschlag?
  →
- [ ] **RemoteApp:** Ist Terminal01 Teil einer RDS-Bereitstellung?
  →
- [ ] **Entra:** Wer stimmt als globaler Administrator zu (MCS oder wir)?
  →
- [ ] **Claude-GPO:** Kann MCS sie auf alle Clients ausrollen?
  →
- [ ] **Telefonanlage:** Wann ist der Ausbau? Nimmt MCS die Altgeräte mit?
  →
- [ ] **Hyper-V:** Wofür ist der „Interner Switch“ da?
  →

## Sonstiges / Notizen

-

## Aufgaben

| Aufgabe | Wer | Bis |
|---|---|---|
| | | |
