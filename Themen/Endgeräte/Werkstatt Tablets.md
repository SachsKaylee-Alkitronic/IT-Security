---
title: Werkstatt-Tablets
datum: 2026-11-18
autor: Kaylee Sachs (IT)
status: Planung
tags: [it-security, werkstatt, mdm, intune]
---

# Werkstatt-Tablets

> [!summary] Kernaussage
> Die Tablets (Samsung Galaxy Tab Active3, Knox) sind da. Einsatz für die neue Reparaturverwaltung und Norizon. Gleichzeitig erster kleiner **MDM-Pilot**.

Siehe auch: [[Servicefalldokumentation KI]], [[WLAN und Privatgeräte]] (Privatgeräte, QA-Fotos), [[MDM Anbietervergleich]], [[Jour Fixe 2026-11-12 Protokoll]]

## Kontomodell

Problem: Viele Schritte (z. B. Warenausgang) erfordern, dass das Tablet weitergereicht wird. Ständiges An- und Abmelden ist unpraktisch, ein gemeinsames Konto ist unsicher.

| Option | Vorteil | Nachteil |
|---|---|---|
| Gemeinsames Konto (werkstatt@) | einfachstes Weiterreichen | nicht nachvollziehbar, kein sauberes MFA (siehe [[M365 Lizenzbereinigung]]) |
| Persönliche Konten, normales An-/Abmelden | sicher | im Alltag zu umständlich |
| **Entra Shared Device Mode** (Intune, Android dedicated) | persönliche Anmeldung, globales Abmelden, Auto-Abmeldung | Apps müssen Entra-Anmeldung unterstützen |

**Vorschlag:** Shared Device Mode, Anmeldung per **YubiKey über NFC** (passt zu 2FA-Plan „Firmenhandy oder YubiKey“). Im Pilot testen.

## MDM-Pilot

- **Entscheidung (Jour Fixe 2026-11-19): Intune** als MDM akzeptiert.
- Android-Geräte lassen sich direkt in Intune/Entra aufnehmen, unabhängig vom lokalen AD.
- Automatische Einrichtung über Samsung Knox Mobile Enrollment (kostenlos).
- Admin-Rechte: geklärt, Admin-Konto mit vollen Rechten vorhanden.
- Alternativen zu Intune: siehe [[MDM Anbietervergleich]].

## Offene Fragen

- [x] Muss pro Schritt nachvollziehbar sein, **welche Person** ihn gemacht hat? → **Ja**, zu Dokumentationszwecken wichtig (2026-11-18). Gemeinsames Konto ohne Personenbezug scheidet damit aus.
- [ ] Lizenzen: Werkstatt-Nutzer ohne Business Premium? Lizenzmodell für Geräte ohne Nutzerzuordnung prüfen.
- [ ] Patch-Stand der Geräte prüfen. Tab Active3 ist von 2020: Wie lange liefert Samsung noch Sicherheitsupdates?
- [x] Welche Apps laufen auf den Tablets? Anmeldung heute (2026-11-18):
  - **Norizon:** Einmal-Code per Mail. → Bei Norizon (Nina/Lisa) Entra-SSO anfragen. Sonst Code über Outlook auf dem Tablet; jeder Wechsel kostet dann einen Mail-Code. Norizon ist ohnehin nur Brücke bis Q1 2027.
  - **alki App:** keine Anmeldung, konfiguriert lokale Testhardware. Personenbezug hier nicht relevant. Offen: Verteilung (Play Store/APK) und wie sie die Testhardware erreicht (Bluetooth/USB/Netz).
  - **Neue Reparaturverwaltung:** Anmeldung noch unbekannt. → **Entra-SSO als Muss-Anforderung** an das SAGE-Modul stellen, solange es noch entwickelt wird.
- [ ] Wer ist Ansprechpartner für die Entwicklung der neuen Reparaturverwaltung?
  → Andi (alkiINFRA `reparaturverwaltung`). Laut Andi (Jour Fixe 2026-11-26) ist das System aus IT-Sicht live, es fehlt nur die Konfiguration.
- [ ] Welche und wie viele Tablets werden gebraucht? Pilotphase der Reparaturverwaltung im Januar 2027 soll mit den Tablets laufen (Jour Fixe 2026-11-26)
- [ ] QA-Fotos: direkter Upload nach SharePoint/OneDrive, keine Kopien in der Galerie. Danach Privatgeräte ablösen.
- [ ] WLAN: `alkitronic`, nicht Crew-WLAN. Später Zertifikat (step-ca, siehe [[PKI step-ca]]).
- [ ] Verlust/Diebstahl (Fernlöschung), Ladestation, Inventarisierung in alkiINFRA (Anzahl, Seriennummern).
- [ ] Datenschutz: Kreiti informieren (Nachvollziehbarkeit pro Person).
- [ ] Anforderungen mit Finki klären (Aufgabe aus Jour Fixe 2026-11-12).
