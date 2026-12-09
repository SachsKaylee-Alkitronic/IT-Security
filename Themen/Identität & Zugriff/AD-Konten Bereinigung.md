---
title: AD-Konten Bereinigung
datum: 2026-12-08
autor: Kaylee Sachs (IT)
status: Idee – Bestandsaufnahme offen
tags: [it-security, ad, offboarding, konten, gruppen]
---

# AD-Konten Bereinigung

> [!summary] Kernaussage
> Ausgeschiedene Mitarbeitende behalten offenbar ihr AD-Konto. Ein solches Konto hatte über die Gruppe `200_Extern` sogar lokale Adminrechte auf einem Server, der per SSH aus dem Internet erreichbar war.

Herkunft: Nebenbefund bei der Analyse des [[eMundo-Server]]s (2026-12-08). Verwandt: In Entra gibt es ebenfalls möglicherweise ausgeschiedene Konten, siehe [[M365 Lizenzbereinigung]].

## Befunde
- `Oliver.Hihn`: Laut Teams eingestiegen im November 2023, letzte Nachricht April 2024, kein Entra-Konto mehr. Das AD-Konto war bis 2026-12-08 **aktiv** (Kennwort von 2023-10-30, läuft nie ab, letzte Anmeldung 2024-04-24). Am 2026-12-08 deaktiviert.
- Domänenlokale Gruppe `200_Extern` (Mitglieder `andreas.breu`, `Oliver.Hihn`) ist lokaler Administrator auf dem eMundo-Server. Zweck der Gruppe unbekannt.
- Es gibt AD-Konten `test` und `user`. Beide wurden am 2026-11-22 über den offenen SSH-Zugang des eMundo-Servers per Passwort angegriffen (81 bzw. 37 Versuche, alle mit falschem Kennwort).
- Konten mit „Kennwort läuft nie ab“ und alten Kennwörtern sind offenbar üblich.

## Idee / SOLL
- Offboarding-Prozess: Austritt löst Deaktivierung in AD und Entra am letzten Arbeitstag aus (Info von HR an IT), Löschen nach einer Frist.
- Regelmäßige Prüfung (z. B. quartalsweise): Konten ohne Anmeldung seit 90 Tagen, Abgleich mit der Mitarbeiterliste.
- Gruppen mit Adminrechten nur mit bekanntem Zweck und benannten Mitgliedern.

## Offene Punkte
- [ ] AD-Konten exportieren (`Get-ADUser -Filter * -Properties LastLogonDate,PasswordLastSet,PasswordNeverExpires,Enabled`) und mit der aktuellen Mitarbeiterliste abgleichen
- [x] `test` („Test Benutzer“, Kaylee unbekannt) am 2026-12-08 deaktiviert
- [ ] `test` löschen, wenn sich bis Mitte Januar niemand meldet
- [x] AD-Konto `user` am 2026-12-08 deaktiviert. Laut Christoph (2026-12-09) diente es zum Einrichten neuer Laptops, wenn es für ein Poolgerät noch keinen Benutzer gab; MCS informieren, falls sie es dafür noch nutzen. Das Empfangstelefon nutzt das Entra-Konto `user@alkitronic.com` (reines Cloud-Konto, kein AD-Sync), nicht das AD-Konto. Beide wurden am 2024-06-27 für Praktikanten angelegt.
- Entra-Konto `user@alkitronic.com` (Empfangstelefon, mit SharePoint-Admin-Rollen) → eigene Notiz [[Konto user Empfang]]
- [ ] `200_Extern` (nur auf EMUNDO Administrator; Christoph kennt die Gruppe nicht, Andi weiß nicht, warum er drin ist): Andi aus der Gruppe nehmen bzw. Gruppe aus den Administratoren von EMUNDO entfernen. Zweck von `200_Extern` klären; auf welchen Servern ist die Gruppe Administrator? Braucht `andreas.breu` die Rechte?
- [ ] Offboarding-Ablauf mit HR vereinbaren (wer informiert IT, wann)
- [ ] „Kennwort läuft nie ab“ für normale Benutzer prüfen; Kennwortrichtlinie mit dem [[Passwort Manager]]-Rollout abstimmen
