---
title: Konto „user“ (Empfang)
datum: 2026-12-08
autor: Kaylee Sachs (IT)
status: Idee – ersetzen
tags: [it-security, entra, m365, empfang, gemeinsames-konto, admin-rollen]
---

# Konto „user“ (Empfang)

> [!summary] Kernaussage
> Das Empfangstelefon hängt am Entra-Konto `user@alkitronic.com`, einem ehemaligen Praktikantenkonto mit nichtssagendem, leicht erratbarem Namen. Es hat drei **SharePoint-Administratorrollen** und wird auch interaktiv im Browser genutzt, unter anderem von außerhalb der Firma. Das Konto soll durch ein sauberes, beschränktes Konto ersetzt werden.

Herkunft: Beim [[eMundo-Server]] wurde das gleichnamige AD-Konto `user` per SSH angegriffen (2026-12-08). Das AD-Konto ist ein anderes Konto (kein AD-Sync) und wurde am 2026-12-08 deaktiviert, siehe [[AD-Konten Bereinigung]].

## IST (Graph, 2026-12-08)
- `user@alkitronic.com`, Anzeigename „User“, Position „Praktikant / Auszubildender“, angelegt 2024-06-27, reines Cloud-Konto, Kennwort zuletzt geändert 2025-11-03.
- Lizenzen: Microsoft 365 Business Premium, Teams Phone Standard (`MCOEV`), Power Automate Free.
- **Verzeichnisrollen: SharePoint-Administrator, SharePoint Advanced Management Administrator, SharePoint Backup Administrator.**
- Gruppen: „alki TECHNIK GmbH“, „Alle Benutzer“, „alkiBib“, „Teams - Zentrale“, „alki TECHNIK GmbH - Doortello Verwaltung“ (Klingelanlage).
- Anmeldungen: laufend im Browser (OfficeHome, Power Automate „Microsoft Flow Portal“), von der Firmen-IP und am 2026-12-07 von einer privaten IPv6-Adresse; MFA wird erfüllt. Mit wessen Gerät die MFA läuft, ist unbekannt.

## Probleme
- Ein gemeinsam genutztes Konto mit Admin-Rollen: Jeder, der das Kennwort und den MFA-Faktor hat, kann SharePoint mandantenweit verwalten (Freigaben, Websites, Wiederherstellung). Keine Zuordnung zu einer Person.
- Der Name `user` ist eines der ersten Ziele bei Passwort-Angriffen (siehe eMundo-Protokolle).
- Vermutlich hängen Power-Automate-Flows (Klingelanlage/Doortello?) an dem Konto; beim Ersetzen brechen sie, wenn man sie nicht umzieht.

## SOLL
- Telefon am Empfang: eigenes Ressourcen-/Gerätekonto (z. B. `empfang@alkitronic.com`), nur Teams Phone, keine Admin-Rollen, keine Office-Lizenz, Anmeldung per Conditional Access auf das Telefon bzw. die Firmen-IP beschränkt. Teams-Telefone können als „Gemeinsam genutztes Gerät“ (Common Area Phone) mit passender Lizenz betrieben werden.
- Power-Automate-Flows auf ein Dienstkonto oder die verantwortliche Person umziehen.
- SharePoint-Admin-Rollen nur für benannte Admin-Konten.

## Offene Punkte
- [ ] Klären, wer das Konto im Browser nutzt (Empfang? Wer arbeitet am 2026-12-07 von zu Hause damit?) und auf wessen Gerät die MFA eingerichtet ist
- [ ] Die drei SharePoint-Admin-Rollen entziehen (vorher klären, warum sie vergeben wurden)
- [ ] Power-Automate-Flows des Kontos auflisten (Doortello/Klingelanlage?) und Umzug planen
- [ ] Neues Konto für das Empfangstelefon anlegen (Common Area Phone prüfen), Telefon umstellen, Conditional Access
- [ ] Danach `user@alkitronic.com` deaktivieren und Lizenzen freigeben, siehe [[M365 Lizenzbereinigung]]
