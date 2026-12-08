---
title: Domänenadmin und Admin-Tiering
datum: 2026-12-08
autor: Kaylee Sachs (IT)
status: Idee – Bestandsaufnahme offen
tags: [it-security, ad, domänenadmin, tiering, admin-konten]
---

# Domänenadmin und Admin-Tiering

> [!summary] Kernaussage
> Der eingebaute Domänenadmin `ALKITRONIC\administrator` wird offenbar als Alltagskonto benutzt, auch interaktiv auf Servern. Wo er sich interaktiv anmeldet, liegen seine Anmeldedaten im Speicher; ein einziger kompromittierter Server reicht dann für die ganze Domäne.

Herkunft: Nebenbefund bei der Analyse des [[eMundo-Server]]s (2026-12-08).

## Befunde
- Auf dem eMundo-Server hat `ALKITRONIC\administrator` ein Profil mit dauerhaft verbundenen Laufwerken H: bis N: auf dem DC: `Gebietsverkaufsleiter_Deutschland`, `Office`, `Geschaeftsleitung`, `Personal`, `QM`, `Buchhaltung`, `HR`. Das Konto wurde dort also interaktiv genutzt, mit Zugriff auf alle sensiblen Freigaben.
- Das Kennwort des Domänenadmins kennen mehrere Personen (MCS, intern) und es ist evtl. in den Altlisten, siehe [[Lokale Admins und LAPS]] und [[Passwort-Rotation Altlisten]].

## Idee / SOLL
- Persönliche Admin-Konten statt eines geteilten Domänenadmins (z. B. `adm-kaylee`, je eins für die MCS-Techniker), getrennt nach Ebene: Domäne/DC, Server, Clients. Der eingebaute Administrator nur noch als Notfallkonto mit langem Kennwort im Passwortmanager.
- Mit Admin-Konten nie interaktiv auf Servern oder Clients anmelden, wenn eine Netzwerkanmeldung reicht (WinRM/PowerShell, MMC remote). Keine Laufwerke, kein Mail, kein Browser mit Admin-Konten.
- Admin-Konten in „Protected Users“ (nach Test).
- Anmeldeeinschränkungen per GPO: Domänen-Admins dürfen sich nur am DC (und an einer Admin-Workstation) interaktiv anmelden („Lokal anmelden verweigern“ / „Anmelden über Remotedesktopdienste verweigern“ auf Servern und Clients).

## Offene Punkte
- [ ] Bestandsaufnahme: Auf welchen Servern hat `administrator` ein Profil (`C:\Users\administrator*`) und wann zuletzt genutzt? Wer nutzt das Konto im Alltag (MCS fragen)?
- [ ] Mitglieder von `Domänen-Admins`, `Organisations-Admins`, `Schema-Admins` auflisten und auf das Nötige reduzieren (Schema-/Organisations-Admins im Normalfall leer)
- [ ] Persönliche Admin-Konten mit MCS abstimmen und anlegen
- [ ] Kennwort des eingebauten Domänenadmins ändern, sobald die persönlichen Konten laufen (siehe auch [[Lokale Admins und LAPS]])
- [ ] GPO mit Anmeldeeinschränkungen für Domänen-Admins planen und testen
