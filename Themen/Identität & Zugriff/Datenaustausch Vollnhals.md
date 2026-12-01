---
title: Datenaustausch alkitronic – Vollnhals (Entwicklung)
datum: 2026-12-01
autor: Kaylee Sachs (IT)
status: Klärung mit Phil offen
tags: [vollnhals, sharepoint, netzlaufwerke, b2b, datenaustausch]
---

# Datenaustausch alkitronic – Vollnhals (Entwicklung)

## Anlass

Mail von Kreiti (Christian Kreitmair, als GF Vollnhals) vom 2026-12-01, 11:49, Phil (Philipp Dorn) in CC:
Vollnhals kann beim Entwicklungsthema nicht auf die entsprechenden Ordner der alkitronic zugreifen. Kreitis Vorschlag: Michel (Vollnhals) bekommt Zugriff auf
- `I:\Technik\SolidWorksKonstruktion\Ersatzteile`
- Phils Entwicklungsbereich `I:\Technik`

Ich soll mit Phil und Michel klären, was genau gebraucht wird.

## Bewertung

Direkter Netzlaufwerkzugriff für Vollnhals kommt nicht in Frage:
- Vollnhals ist eine Schwesterfirma mit eigenen, anderen Sicherheitsstandards.
- Es bräuchte SMB-Zugriff aus dem Vollnhals-Netz auf unseren Fileserver (z. B. über den bestehenden VPN, siehe [[Backup und Notfallplan]]). Damit wird ein fremdes Netz zum möglichen Einfalltor für Schadsoftware (Ransomware über SMB).
- Die Berechtigungen auf den Laufwerken sind noch nicht sauber getrennt (siehe [[Netzlaufwerke Berechtigungen und Audit]]). „Nur ein Unterordner“ lässt sich derzeit nicht verlässlich garantieren.

## Lösungsrichtung: SharePoint

Austausch über eine SharePoint-Site bzw. einen Teams-Kanal mit Gastzugang (Entra B2B) für Michel:
- Kein Netzwerkzugriff ins LAN, nur auf die freigegebene Bibliothek.
- MFA und Protokollierung über M365.
- Passt zum Ziel, die Netzlaufwerke nach SharePoint zu migrieren. Phils Entwicklungsbereich könnte dafür ein erster Pilot sein.

Zu beachten: SolidWorks-Baugruppen mit Referenzen vertragen OneDrive-Sync nicht immer gut. Einzelne Dateien (STEP, PDF, Einzelteile) sind unkritisch.

## Zu klären mit Phil

- Wie sieht sein Prozess aus, wofür nutzt er `I:\Technik`?
- Was braucht Vollnhals konkret: nur Lesen oder auch Schreiben? Welche Dateitypen, welche Ordner, wie oft?
- Arbeitet er mit SolidWorks-Baugruppen direkt vom Laufwerk (Referenzen, Pfade)?
- Würde ein Umzug seines Bereichs nach SharePoint jetzt schon gehen? Was spricht dagegen?
- Wer pflegt die Freigabe für Vollnhals (Ansprechpartner Michel)?

## Offene Punkte

- [ ] Gespräch mit Phil (geplant 2026-12-02)
- [ ] Danach Bedarf mit Michel (Vollnhals) abstimmen
- [ ] Rückmeldung an Kreiti mit Lösungsvorschlag
- [ ] Prüfen, ob Gastzugang (B2B) im Tenant erlaubt und passend eingeschränkt ist
- [ ] Mit MCS klären, was der bestehende VPN-Tunnel zu Vollnhals heute erlaubt
