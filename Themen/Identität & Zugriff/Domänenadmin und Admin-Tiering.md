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

## Entra ID / Microsoft 365 (Stand 2026-12-08)
Auch in der Cloud sind Adminrollen breit und dauerhaft verteilt (kein PIM), Details in alkiINFRA `ms365` → Entra ID – Anwendungen und Einwilligung:
- **Global Administrator:** `admin.kaylee.sachs`, `admin@` (MCS), `mcs@` (MCS), **`gofore2@` („GOFORE 2“, aktiv genutzt, Zweck unbekannt)**.
- **SharePoint Administrator:** `mcs@`, Andreas Breu, Kaylee (normales Konto), Gruppe „MCS-Computer e.K. - Teams Vertrieb“.
- **SharePoint Backup Administrator:** Andreas Breu, Kaylee (normales Konto).
- `user@` (gemeinsames Konto) hatte drei SharePoint-Rollen, am 2026-12-08 entzogen.

## Idee / SOLL
- Persönliche Admin-Konten statt eines geteilten Domänenadmins (z. B. `adm-kaylee`, je eins für die MCS-Techniker), getrennt nach Ebene: Domäne/DC, Server, Clients. Der eingebaute Administrator nur noch als Notfallkonto mit langem Kennwort im Passwortmanager.
- Mit Admin-Konten nie interaktiv auf Servern oder Clients anmelden, wenn eine Netzwerkanmeldung reicht (WinRM/PowerShell, MMC remote). Keine Laufwerke, kein Mail, kein Browser mit Admin-Konten.
- Admin-Konten in „Protected Users“ (nach Test).
- Anmeldeeinschränkungen per GPO: Domänen-Admins dürfen sich nur am DC (und an einer Admin-Workstation) interaktiv anmelden („Lokal anmelden verweigern“ / „Anmelden über Remotedesktopdienste verweigern“ auf Servern und Clients).

## Offene Punkte
- [ ] Gofore fragen: Wofür wird `gofore2@alkitronic.com` als Global Administrator gebraucht? Rolle auf das Nötige reduzieren (vermutlich keine Adminrolle oder eine eng begrenzte)
- [ ] `mcs@` (Global Admin, keine MFA registriert, seit 2024-04 ungenutzt) deaktivieren, nach Rückmeldung MCS
- [ ] `admin@` (Global Admin, aktiv genutzt, von MFA-Pflicht und Legacy-Sperre im bedingten Zugriff ausgenommen): mit MCS klären, wer es nutzt; MCS ein benanntes Admin-Konto mit MFA geben; `admin@` zum Notfallkonto von alkitronic machen (ohne Lizenz, FIDO2-Schlüssel, Kennwort in Bitwarden, Anmeldungen überwachen)
- [ ] SharePoint-Adminrollen bereinigen (`user@` erledigt 2026-12-08): Kaylees normales Konto entziehen (Admin nur über `admin.kaylee.sachs`), Andreas Breu klären, Gruppe „MCS-Computer e.K. - Teams Vertrieb“ als Rolleninhaber prüfen
- [ ] Mittelfristig PIM (Entra ID P2) oder zumindest regelmäßige Rollen-Überprüfung
- [ ] Bestandsaufnahme: Auf welchen Servern hat `administrator` ein Profil (`C:\Users\administrator*`) und wann zuletzt genutzt? Wer nutzt das Konto im Alltag (MCS fragen)?
- [ ] Mitglieder von `Domänen-Admins`, `Organisations-Admins`, `Schema-Admins` auflisten und auf das Nötige reduzieren (Schema-/Organisations-Admins im Normalfall leer)
- [ ] Persönliche Admin-Konten mit MCS abstimmen und anlegen
- [ ] Kennwort des eingebauten Domänenadmins ändern, sobald die persönlichen Konten laufen (siehe auch [[Lokale Admins und LAPS]])
- [ ] GPO mit Anmeldeeinschränkungen für Domänen-Admins planen und testen
