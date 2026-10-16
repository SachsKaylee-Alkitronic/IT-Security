---
title: RemoteApp SAGE
datum: 2026-10-16
autor: Kaylee Sachs (IT)
status: Idee, Test ausstehend
tags: [it-security, rdp, terminalserver, remoteapp, sage]
---

# SAGE als RemoteApp auf Terminal01

> [!summary] Kernaussage
> Statt des ganzen Server-Desktops wird nur das SAGE-Fenster übertragen. SAGE wirkt wie ein lokales Programm (eigenes Fenster, eigenes Taskleisten-Icon), läuft aber weiterhin vollständig auf Terminal01.
> Das Single Sign-On aus [[RDP Single Sign-On Terminal01]] funktioniert unverändert, es ändert sich nur, was nach der Anmeldung angezeigt wird.

## Variante A: Schlank (nur Sitzungshost)

- Terminal01 hat bereits die Rolle „RD-Sitzungshost“.
- SAGE auf dem Server in der Registry freigeben:
  `HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Terminal Server\TSAppAllowList\Applications\SAGE`
  mit den Werten `Name`, `Path` (Pfad zur SAGE-Startdatei) und `CommandLineSetting`.
- Die verteilte `.rdp`-Datei um diese Zeilen ergänzen:

```
remoteapplicationmode:i:1
remoteapplicationprogram:s:||SAGE
remoteapplicationname:s:SAGE
disableremoteappcapscheck:i:1
```

- Keine Kosten, aber keine zentrale Verwaltung. Gepflegt wird alles von Hand.

## Variante B: Offizielle RDS-Bereitstellung

- Im Server-Manager eine RDS-Bereitstellung mit **Connection Broker** und **Web Access** einrichten (beide können auf Terminal01 laufen), eine Sammlung anlegen und SAGE als RemoteApp veröffentlichen.
- Vorteile: Verwaltung über eine Oberfläche, automatisch erzeugte `.rdp`-Dateien, optional RemoteApp-Feed ins Startmenü der Clients, Lastverteilung bei einem späteren zweiten Terminalserver.
- [ ] Mit MCS klären, ob Terminal01 bereits Teil einer RDS-Bereitstellung ist (Server-Manager → Remotedesktopdienste).

## In beiden Fällen nötig

- **Lizenzen:** Keine zusätzlichen nötig, es gelten die vorhandenen RDS-CALs. Details unter [[RDS-Lizenzierung Terminal01]].
- **`.rdp`-Datei signieren:** mit `rdpsign.exe` und einem Zertifikat, sonst zeigt Windows eine Sicherheitswarnung. Per Gruppenrichtlinie den Fingerabdruck dieses Zertifikats als vertrauenswürdigen RDP-Herausgeber hinterlegen.
- **SAGE im RemoteApp-Modus testen:**
  - [ ] Startet SAGE über eine Startdatei mit Parametern? `Path` und `CommandLineSetting` entsprechend setzen.
  - [ ] Exporte nach Excel oder Word öffnen Office **auf dem Server**. Ist Office dort installiert?
  - [ ] Drucker, Zwischenablage und lokale Laufwerke in der `.rdp`-Datei umleiten.
  - [ ] Verhalten sich mehrere SAGE-Fenster und Dialoge sauber?

## Grenze

RemoteApp ändert die Darstellung, ist aber **keine Sicherheitsgrenze**. Über „Datei öffnen“-Dialoge oder verknüpfte Programme kommen Mitarbeitende weiterhin an den Server. Soll der Zugriff wirklich auf SAGE beschränkt werden, braucht es zusätzlich AppLocker oder Software-Restriction-Richtlinien auf Terminal01.

## Vorgehen

1. Variante A zusammen mit dem SSO-Test auf dem IT-Laptop ausprobieren.
2. Läuft SAGE als RemoteApp sauber, mit MCS entscheiden, ob sich Variante B lohnt.
