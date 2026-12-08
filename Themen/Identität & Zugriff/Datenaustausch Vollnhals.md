---
title: Datenaustausch alkitronic – Vollnhals (Entwicklung)
datum: 2026-12-01
autor: Kaylee Sachs (IT)
status: Umsetzung läuft (Phil)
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

## Ergebnis Gespräch mit Phil (02.12.)

Protokoll: [[Philipp Dorn Termin 2026-12-02 Protokoll]]

- **Heutiger Ablauf:** Phil arbeitet mit SolidWorks-Projektdateien direkt auf dem Netzlaufwerk `I:\Technik`. Den Austausch mit Michel macht er über OneDrive: hochladen, Link per Mail an Michel, Michel lädt herunter, arbeitet lokal, lädt wieder hoch und schickt den Link zurück. Das ist viel Aufwand, und die Ordnerstruktur wird doppelt gepflegt.
- **Bedarf:** Lesen und Schreiben in beide Richtungen, vor allem SolidWorks-Dateien, teils Dokumentation. Häufigkeit und genaue Ordner sind offen.
- **Baugruppen:** Ein Test mit einer einzelnen Datei über OneDrive hat geklappt. Ob es bei Baugruppen mit Referenzen Probleme gibt, ist nicht geklärt.
- **Pflege auf alkitronic-Seite:** Phil. Ansprechpartner bei Vollnhals: Michel.
- Ein Umzug des ganzen Bereichs `I:\Technik` nach SharePoint wurde nicht entschieden. Zunächst geht es um eine Austausch-Ablage.

## Umsetzung (Absprache mit Phil, 08.12.)

- **Austausch-Site:** Genutzt wird die bestehende SharePoint-Site **„alkitronic/Vollnhals Austausch“**, keine neue Site. Die Mitglieder wurden bereinigt.
- **Einbindung:** Phil und Michel binden die Site per OneDrive ein. Die Ordner stehen auf **„Immer auf diesem Gerät behalten“**, damit SolidWorks die Dateien lokal verfügbar hat.
- **Michel** hat ein Gastkonto im alkitronic-Tenant. Phil richtet die Verknüpfung gemeinsam mit ihm ein.
- **Übrige Entwicklungsdaten:** Phil verschiebt sie in nächster Zeit von `I:\Technik` in die SharePoint-Site **„Entwicklung“** und meldet sich, wenn alles umgezogen ist. Gibt es keine Probleme, werden die Daten **nach ein paar Monaten vom Netzlaufwerk gelöscht**. Das ist der erste Bereich der [[Netzlaufwerke Berechtigungen und Audit|Netzlaufwerke]], der nach SharePoint umzieht.

## Lösungsvorschlag: Austausch-Site mit B2B Sync

Eine eigene SharePoint-Site (bzw. Bibliothek) nur für den Austausch mit Vollnhals. Phil und Michel binden sie jeweils in ihren OneDrive-Ordner ein, die doppelte Pflege per Link entfällt.

Für Michel als Externen geht das als **B2B Sync** ([Microsoft Learn](https://learn.microsoft.com/sharepoint/b2b-sync)):
- Michel bekommt ein **Gastkonto** im alkitronic-Tenant mit Zugriff nur auf diese Site. Vollnhals wird nicht Teil unserer Entra-Struktur.
- Voraussetzungen: externe Freigabe für Tenant und Site aktiviert; Freigabe auf Site- oder Ordnerebene mit Anmeldung (kein „Jeder“-Link); Michel hat ein **Geschäftskonto in M365/Entra ID** (kein privates Microsoft-Konto); Bedingter Zugriff funktioniert mit Gästen.
- Michel nutzt in der Bibliothek „Synchronisieren“. „Verknüpfung zu Meine Dateien hinzufügen“ steht laut Microsoft-Q&A nur internen Nutzern zur Verfügung (nicht offiziell geprüft). Phil kann beides nutzen.
- Ob Vollnhals einen eigenen M365-Tenant hat, ist nicht geprüft (Vermutung: ja, Vollnhals-Mailadressen und Teams-Telefonie).

## Offene Punkte

- [x] Gespräch mit Phil (geplant 2026-12-02) ✅ 2026-12-02
- [x] Bedarf mit Michel (Vollnhals) abstimmen: welche Ordner, wie oft, Lesen/Schreiben ✅ 2026-12-08
→ Übernimmt Phil beim gemeinsamen Einrichten
- [x] Mitglieder der Austausch-Site bereinigen ✅ 2026-12-08
- [ ] Klären, ob Vollnhals einen eigenen M365-Tenant hat und Michel ein Geschäftskonto
- [ ] Prüfen, ob Gastzugang (B2B) im Tenant erlaubt und passend eingeschränkt ist (externe Freigabe, Bedingter Zugriff für Gäste)
- [ ] Alte OneDrive-Freigaben aus dem bisherigen Austausch prüfen und aufräumen („Jeder“-Links wären ohne Anmeldung zugänglich)
- [ ] Rückmeldung an Kreiti mit Lösungsvorschlag
- [x] Austausch-Site einrichten ✅ 2026-12-08
→ Bestehende Site „alkitronic/Vollnhals Austausch“ wird genutzt
- [ ] Einbindung bei Michel (Phil richtet mit ihm ein); Rückmeldung, ob es auch mit Baugruppen klappt
- [ ] Phil meldet sich, wenn die Entwicklungsdaten nach „Entwicklung“ umgezogen sind
- [ ] Nach ein paar Monaten ohne Probleme: Entwicklungsdaten auf `I:\Technik` löschen (vorher Sicherung prüfen)
- [ ] Mit MCS klären, was der bestehende VPN-Tunnel zu Vollnhals heute erlaubt
