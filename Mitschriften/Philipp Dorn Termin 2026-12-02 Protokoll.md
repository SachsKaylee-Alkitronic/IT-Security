---
title: Protokoll Philipp Dorn Termin 02.12.2026
datum: 2026-12-02
autor: Kaylee Sachs (IT)
status: Protokoll
tags: [protokoll, vollnhals, sharepoint, datenaustausch, claude, ki]
---

# Protokoll Philipp Dorn Termin – 02.12.2026

Teilnehmende: Philipp Dorn (Phil), Kaylee Sachs (IT). Vorbereitung und Mitschrift: [[Philipp Dorn Termin 2026-12-02 Briefing]]. Themen-Notizen: [[Datenaustausch Vollnhals]], [[Claude Team Härtung]]. alkiINFRA: [SolidWorks](https://infra.internal.alkitronic.com/#/app/solid-works?expand=detail), [Claude](https://infra.internal.alkitronic.com/#/app/claude?expand=detail), [Azure DevOps](https://infra.internal.alkitronic.com/#/app/azure-devops?expand=detail).

## Ergebnisse

### Datenaustausch mit Vollnhals (Ersatzteilordner)
- Anlass (Wunsch von Kreiti nach Zugriff für Michel auf `I:\Technik`) und die Gründe gegen einen direkten Netzlaufwerkzugriff wurden besprochen.
- **Heutiger Ablauf:** Phil arbeitet mit SolidWorks-Projektdateien direkt auf dem Netzlaufwerk. Mit Michel tauscht er über OneDrive aus: hochladen, Link per Mail schicken, Michel lädt herunter, arbeitet lokal, lädt wieder hoch und schickt den Link zurück. Das ist viel Aufwand, und die Ordnerstruktur wird doppelt gepflegt – darin ist Michel weniger geübt als Phil.
- **Bedarf:** Lesen und Schreiben in beide Richtungen, vor allem SolidWorks-Dateien, teils auch Dokumentation. Wie oft ausgetauscht wird und welche Ordner genau, ist offen.
- Ein Test mit einer einzelnen Datei über OneDrive hat funktioniert. Ob es bei Baugruppen mit Referenzen Probleme gibt, ist nicht geklärt; sie treten vermutlich nicht immer auf.
- **Stand IT:** Am besten ist eine gemeinsame Austausch-Ablage in SharePoint, die Phil und Michel jeweils in ihren OneDrive-Ordner einbinden. Offen war, ob das für Michel als Externen geht (siehe Nachbetrachtung).
- **Den Austausch pflegt auf alkitronic-Seite Phil.**
- Abstimmung mit Michel und Rückmeldung an Kreiti stehen noch aus.

### Claude-Zugriff für Roland
- **Roland bekommt Claude.**

### Azure DevOps und Quellcode
- Phil verweist auf Zeljko. Welche Organisationen und Repos es gibt und wer Admin ist, bleibt offen.

### Claude-Nutzung (weitere Gesprächspunkte)
- **Phil hat ebenfalls ein privates Claude-Konto** und muss auf das Firmenkonto umziehen. Für die IT heißt das: die Sperre privater Konten bald umsetzen.
- Phil fragte, ob Claude komplett selbstständig für ihn arbeiten und z. B. selbst Mails versenden kann. Kaylee: Nein. Claude kann über die Integrationen (Microsoft 365, Asana usw.) aber sehr viel übernehmen. Eine Anbindung an die IT-Doku (alkiINFRA) ist möglich. Produktwissen gibt es derzeit nur über alkiAGENT, dafür wird auf Gofore gewartet.
- **Vereinbart:** Phil legt erst einmal los. Stößt er wiederholt an Grenzen, wird es neu betrachtet.
- Phil wandte ein, dass er nicht erkennen kann, wann er an Grenzen stößt. **Kaylee schickt ihm eine Liste aller gesperrten Werkzeuge** und einen Vorschlag für eine globale Anweisung („System-Prompt“), damit Claude meldet und begründet, wenn ein fehlendes Werkzeug den Ablauf deutlich erleichtern würde.
- **Grundsatz (Kaylee):** Der Mensch bleibt in der Kommunikation. KI-Entwürfe müssen fast immer nachgebessert werden. Die Verantwortung, z. B. bei einer Datenpanne, liegt immer beim Menschen. Und es ist der Anspruch der Firma, den Menschen an erste Stelle zu setzen, intern wie gegenüber Kunden.
- **Keine Power-User-Gruppe ohne Einschränkungen:** Im Team-Plan vermutlich nicht möglich, nicht im Sinne der Firma, und es fehlt ein konkreter Anwendungsfall.
- Selbstständige Agenten, die miteinander arbeiten: Teilweise gibt es das (Subagents in Claude Code, geplante Aufgaben, länger laufende Recherchen). Ob dauerhaft laufende Agenten möglich sind, ist unbekannt. Phils Idee: ein Agent als Projektmanager für ein Teilprojekt, der nur mit Ergebnissen und Entscheidungen auf ihn zukommt. Auch dafür braucht es zuerst einen konkreten Anwendungsfall.
- **Geplant:** ein regelmäßiges KI-Treffen in der Firma, in dem man Ansätze teilen kann.

## Aufgaben
- [ ] Vollnhals: Bedarf mit Michel abstimmen (welche Ordner, wie oft, Lesen/Schreiben) (Kaylee)
- [ ] Vollnhals: Rückmeldung an Kreiti mit Lösungsvorschlag SharePoint-Austausch (Kaylee)
- [ ] Claude: Roland in die Organisation aufnehmen (Platz zuweisen, Gruppe „Claude Zugriff“)
- [ ] Claude: Privates Konto ins Firmenkonto umziehen (Phil)
- [ ] Claude: Sperre privater Konten bald umsetzen (Kaylee) → [[Claude Team Härtung]]
- [ ] Claude: Liste der gesperrten Werkzeuge und Vorschlag für eine globale Anweisung an Phil schicken (Kaylee)
- [ ] KI: Regelmäßiges KI-Treffen in der Firma organisieren
- [ ] Azure DevOps: Zeljko zu Organisation, Admin, Projekten und Repos befragen (Kaylee)

## Nachbetrachtung (IT, nach dem Termin)

**Geht ein eingebundener SharePoint-Ordner für Externe?** Laut Microsoft ja, als „B2B Sync“: Gäste können für sie freigegebene Bibliotheken oder Ordner mit dem OneDrive-Client synchronisieren. Voraussetzungen:
- Externe Freigabe ist für den Tenant und für die Site aktiviert.
- Freigabe auf Site- oder Ordnerebene, bei Ordnern nur über einen Link mit Anmeldung (kein „Jeder“-Link). Einzelne Dateien lassen sich nicht synchronisieren.
- Michel braucht ein **Geschäftskonto in Microsoft 365/Entra ID** (kein privates Microsoft-Konto). Ob Vollnhals einen eigenen M365-Tenant hat, ist nicht geprüft (Vermutung: ja, Kreiti schreibt von einer Vollnhals-Adresse, und Vollnhals nutzt Teams-Telefonie).
- Bedingte-Zugriffs-Richtlinien müssen mit Gästen funktionieren.
- Michel nutzt dafür die Schaltfläche „Synchronisieren“ in der Bibliothek. „Verknüpfung zu Meine Dateien hinzufügen“ steht laut einer Antwort im Microsoft-Q&A nur internen Nutzern zur Verfügung (nicht offiziell geprüft). Für Phil gehen beide Wege.

Damit wäre Vollnhals nicht Teil unserer Entra-Struktur, sondern Michel bekäme ein Gastkonto mit Zugriff nur auf diese eine Site, inkl. MFA und Protokollierung.

Quelle: [B2B Sync for SharePoint and OneDrive](https://learn.microsoft.com/sharepoint/b2b-sync)

- [ ] Vollnhals: Klären, ob Vollnhals einen eigenen M365-Tenant hat und Michel ein Geschäftskonto (Kaylee)
- [ ] Vollnhals: Gast- und Freigabeeinstellungen im Tenant prüfen (externe Freigabe, Bedingter Zugriff für Gäste) (Kaylee)
- [ ] Vollnhals: Prüfen, mit welcher Link-Art Phil heute über OneDrive freigibt („Jeder“-Links wären ohne Anmeldung zugänglich) (Kaylee)
