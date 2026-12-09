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
- **SharePoint Advanced Management Administrator:** Andreas Breu, Kaylee (normales Konto).
- Andreas Breu zusätzlich: Teams Administrator, Groups Administrator, Guest Inviter (insgesamt sechs Adminrollen, Stand 2026-12-09). Kaylees normales Konto hat dieselben sechs Rollen (vermutlich von Andi übernommen).
- **Partnerbeziehungen (GDAP):** MCS-Gruppe „Teams Vertrieb“, sieben Gruppen von Power Partners AG (darunter „All Users“ und „Everybody“) und Pax8 haben Adminrollen im Mandanten, MCS und Power Partners u. a. Privileged Role Administrator (= können sich selbst Global Admin geben). Details in alkiINFRA `ms365`.
- `user@` (gemeinsames Konto) hatte drei SharePoint-Rollen, am 2026-12-08 entzogen.

## Idee / SOLL
- Persönliche Admin-Konten statt eines geteilten Domänenadmins (z. B. `adm-kaylee`, je eins für die MCS-Techniker), getrennt nach Ebene: Domäne/DC, Server, Clients. Der eingebaute Administrator nur noch als Notfallkonto mit langem Kennwort im Passwortmanager.
- Mit Admin-Konten nie interaktiv auf Servern oder Clients anmelden, wenn eine Netzwerkanmeldung reicht (WinRM/PowerShell, MMC remote). Keine Laufwerke, kein Mail, kein Browser mit Admin-Konten.
- Admin-Konten in „Protected Users“ (nach Test).
- Anmeldeeinschränkungen per GPO: Domänen-Admins dürfen sich nur am DC (und an einer Admin-Workstation) interaktiv anmelden („Lokal anmelden verweigern“ / „Anmelden über Remotedesktopdienste verweigern“ auf Servern und Clients).

## Offene Punkte
- [ ] Gofore fragen: Wofür wird `gofore2@alkitronic.com` als Global Administrator gebraucht? Rolle auf das Nötige reduzieren (vermutlich keine Adminrolle oder eine eng begrenzte)
- [ ] **Zielbild Entra-Admins MCS (Entscheidung Kaylee 2026-12-08):** MCS nutzt weiter `mcs@` als Arbeitskonto, sicher eingerichtet; `admin@` wird ausschließlich Notfallkonto von alkitronic.
  - [ ] `mcs@`: Kennwort neu setzen, Temporary Access Pass an MCS, MCS registriert MFA (Authenticator-Push oder Passkey); bis dahin Anmeldung ggf. sperren, damit niemand mit dem alten Kennwort eine eigene MFA registriert
  - [ ] Mit MCS klären, was heute an `admin@` hängt (Dienste, Skripte, Geräte; Grund für die Ausnahme bei MFA und Legacy-Authentifizierung), und auf `mcs@` umziehen
  - [ ] `admin@` zum Notfallkonto umbauen: Lizenzen entfernen, MCS-Kontaktdaten und Markus' Handynummer entfernen, FIDO2-Schlüssel registrieren (bei alkitronic hinterlegt), langes Kennwort in Bitwarden, Ausnahme von der MFA-Pflicht durch Pflicht zu phishingresistenter MFA ersetzen bzw. bewusst als Break-Glass belassen, Alarm bei jeder Anmeldung
- [ ] SharePoint-Adminrollen bereinigen (`user@` erledigt 2026-12-08): Kaylees normales Konto entziehen (Admin nur über `admin.kaylee.sachs`), Andreas Breu die drei SharePoint-Rollen entziehen (Admin vermutlich für alkiBib, Backup-Admin ohne bekannten Grund; Andi einverstanden, 2026-12-09) und klären, ob er Teams-, Gruppen- und Gastadmin braucht, Gruppe „MCS-Computer e.K. - Teams Vertrieb“ als Rolleninhaber prüfen
- [ ] Partnerbeziehungen prüfen (M365 Admin Center → Einstellungen → Partnerbeziehungen): Wer ist Power Partners AG (Lizenzlieferant?), wer Pax8/Resello? Beziehungen ohne Bedarf beenden, bei MCS und Power Partners die Rollen auf das Nötige reduzieren und die Gruppen auf benannte Admin-Gruppen statt „All Users“/„Everybody“ einschränken lassen
- [ ] Konto `powerpartners.alki@alkitronic.com` (Power Platform Administrator) klären
- [ ] Kaylees normales Konto: alle sechs Adminrollen entziehen
- [ ] Mittelfristig PIM (Entra ID P2) oder zumindest regelmäßige Rollen-Überprüfung
- [ ] Bestandsaufnahme: Auf welchen Servern hat `administrator` ein Profil (`C:\Users\administrator*`) und wann zuletzt genutzt? Wer nutzt das Konto im Alltag (MCS fragen)?
- [ ] Mitglieder von `Domänen-Admins`, `Organisations-Admins`, `Schema-Admins` auflisten und auf das Nötige reduzieren (Schema-/Organisations-Admins im Normalfall leer)
- [ ] Persönliche Admin-Konten mit MCS abstimmen und anlegen
- [ ] Kennwort des eingebauten Domänenadmins ändern, sobald die persönlichen Konten laufen (siehe auch [[Lokale Admins und LAPS]])
- [ ] GPO mit Anmeldeeinschränkungen für Domänen-Admins planen und testen
