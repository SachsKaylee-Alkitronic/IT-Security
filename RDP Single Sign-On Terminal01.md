---
title: RDP Single Sign-On Terminal01
datum: 2026-10-16
autor: Kaylee Sachs (IT)
status: Idee, umsetzbar
tags: [it-security, rdp, terminalserver, gpo, sage]
---

# RDP-Anmeldung ohne Passworteingabe für Terminal01

> [!summary] Kernaussage
> Viele Mitarbeitende verbinden sich per RDP auf **Terminal01**, um mit SAGE zu arbeiten, und verwalten das Passwort dafür unsicher.
> Da alle Client-PCs in der AD-Domäne `alkitronic.local` sind, kann Windows die Anmeldung automatisch übernehmen. **Niemand muss das Passwort mehr eingeben oder notieren.**
> Kostet nichts, braucht kein neues System und ist unabhängig vom Entra-Sync und vom Passwortmanager.

## Voraussetzung

- Der Mitarbeitende ist am Client mit **demselben AD-Konto** angemeldet, das er auf Terminal01 nutzt.
- Die Verbindung erfolgt über den **vollständigen Namen** (`terminal01.alkitronic.local`), nicht über die IP-Adresse, sonst greift Kerberos nicht.

## Umsetzung

1. **Gruppenrichtlinie** (auf die OU der Client-PCs):
   *Computerkonfiguration → Administrative Vorlagen → System → Delegierung von Anmeldeinformationen → „Delegierung von Standardanmeldeinformationen zulassen“* aktivieren.
   Serverliste: `TERMSRV/terminal01.alkitronic.local`
2. **Verknüpfung verteilen:** Eine `.rdp`-Datei per Gruppenrichtlinie auf den Desktop legen, mit
   `full address:s:terminal01.alkitronic.local` und `prompt for credentials:i:0`.
3. **Optional, als RemoteApp:** Nur SAGE veröffentlichen statt des ganzen Desktops. Dann öffnet sich SAGE wie ein lokales Programm. Details: [[RemoteApp SAGE]]
4. **Aufräumen:** Gespeicherte RDP-Passwörter in der Windows-Anmeldeinformationsverwaltung der Clients entfernen (`cmdkey /list`). Mitarbeitende auf Zettel und Textdateien hinweisen.

## Test

- [ ] Gruppenrichtlinie zuerst auf einem Test-PC (z. B. dem IT-Laptop) anwenden, `gpupdate /force`
- [ ] Verbindung über die `.rdp`-Datei: keine Passwortabfrage mehr?
- [ ] Optional: SAGE als RemoteApp mittesten, siehe [[RemoteApp SAGE]]
- [ ] Danach ausrollen

## Grenzen

- Funktioniert nur an PCs in der Domäne. Für Homeoffice oder private Geräte bleibt das Passwort nötig; dafür ist es im Passwortmanager hinterlegt.
- Bei der späteren Umstellung auf reine Entra-Geräte über Intune muss das erneut getestet werden (dann per Kerberos-Ticket aus der Cloud).

## Lizenzen

- RDS-CALs (pro Benutzer, Server 2019) sind vorhanden. SSO und RemoteApp brauchen keine zusätzlichen Lizenzen.
- Offen: Ist die installierte Anzahl auch gekauft? Siehe [[RDS-Lizenzierung Terminal01]].
