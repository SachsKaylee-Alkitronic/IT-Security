---
title: E-Mail-Signaturen zentral verwalten (Set-OutlookSignatures)
datum: 2026-11-27
aktualisiert: 2026-11-27
autor: Kaylee Sachs (IT)
status: Idee – nächster Schritt: Entra-Attribute prüfen, Test mit Pilotnutzern
tags: [m365, outlook, signatur, exchange-online, set-outlooksignatures]
---

# E-Mail-Signaturen zentral verwalten (Set-OutlookSignatures)

**Anlass:** Es gibt neue Firmen-Signaturen. Sie bei jedem Anwender von Hand einzurichten, klappt nicht gut: Nicht jeder weiß, wie es geht, und bei manchen geht die Formatierung kaputt.

**SOLL:** Die IT (oder das Marketing) pflegt die Signaturen zentral in einer Vorlage. Die Daten der Person (Name, Position, Telefon …) werden automatisch eingesetzt. Die Anwender müssen nichts tun.

## Entscheidung (2026-11-27)

Wir nehmen **[Set-OutlookSignatures](https://set-outlooksignatures.com/)** (Open Source, PowerShell).

Gründe:
- Die Mails laufen weiter direkt über Exchange Online, nicht über einen Fremdanbieter. Laut Hersteller gibt es keine Telemetrie und keine Datenübertragung nach außen.
- Die Vorlagen sind Word-Dateien (DOCX). Das Marketing kann sie selbst gestalten.
- Der Kern ist kostenlos, das Add-on ist günstig (siehe unten).

Verworfene Alternativen:
- **Transportregel in Exchange Online:** Die Signatur ist beim Schreiben nicht sichtbar, steht bei Antworten unter dem zitierten Verlauf, und Bilder sind umständlich.
- **Kommerzielle Dienste (CodeTwo, Exclaimer, Letsignit …):** teurer, und je nach Modus laufen die Mails oder die Verzeichnisdaten über den Anbieter.

## Kostenlos oder Benefactor Circle?

| | Kostenloser Kern | Benefactor Circle (Add-on) |
|---|---|---|
| Classic Outlook für Windows | ✅ | ✅ |
| Neues Outlook, Outlook im Web, Mac, iOS, Android | ❌ | ✅ |
| Geteilte Postfächer, Stellvertretungen | ❌ | ✅ |
| Abwesenheitsnotizen zentral | ❌ | ✅ |
| Zeitgesteuerte Banner (z. B. Messe) | ❌ | ✅ |
| Alte bzw. selbst angelegte Signaturen automatisch entfernen | ❌ | ✅ |

- **Preis (Stand 2026-11-27):** 0,26 € pro Postfach und Monat, jährlich im Voraus, ohne automatische Verlängerung. Jede Rechnung muss aber **mindestens 210 € netto** betragen. Bei uns (ca. 50–60 Postfächer, also ca. 160–190 € rechnerisch) zahlen wir damit effektiv die **210 €/Jahr**.
- Lizenziert wird über eine **Gruppe in Entra ID oder AD** mit einer Höchstzahl an Mitgliedern. Einzelne Postfächer werden nicht registriert. Auch geteilte Postfächer brauchen eine Lizenz, wenn sie Add-on-Funktionen nutzen.
- Updates sind inklusive. Technischer Support kostet extra (außer bei Fehlern in der Software), das Team sitzt in Österreich.
- Es gibt eine **14-Tage-Testlizenz** für bis zu 20 Postfächer. Sie kann nicht verlängert werden und läuft ab der Ausstellung, also erst anfordern, wenn der Test vorbereitet ist.
- **Einschätzung IT:** Ohne Add-on bekommen Outlook im Web und Handy keine Signatur. Außerdem stellt Microsoft für Unternehmen voraussichtlich im März 2027 auf das neue Outlook um, das der kostenlose Kern nicht abdeckt. Das Add-on ist also faktisch Pflicht.

Quellen: [Benefactor Circle](https://set-outlooksignatures.com/benefactorcircle), [Quickstart](https://set-outlooksignatures.com/quickstart), [GitHub](https://github.com/Set-OutlookSignatures/Set-OutlookSignatures)

## Was bei uns dafür nötig ist

- **Postfächer in Exchange Online, Entra ID nicht mit dem lokalen AD synchronisiert:** Das Skript läuft deshalb im Modus `-GraphOnly true` und liest die Personendaten aus Entra ID, nicht aus dem AD.
- **Daten in Entra müssen stimmen:** Position, Abteilung, Telefon, Mobil usw. kommen aus Entra. Was dort fehlt oder falsch ist, steht so in jeder Mail.
- **Entra-App-Registrierung:** Wird mit dem mitgelieferten `Create-EntraApp.ps1` angelegt (Global Admin nötig). Die Graph-Berechtigungen vorher prüfen, siehe Abschnitt „Security considerations“ der Doku.
- **Vorlagen-Ablage:** eine normale SMB-Freigabe. Anwender dürfen nur lesen, Schreibrechte haben nur IT und Marketing.
- **Verteilung auf die Clients:** Ohne Intune als **GPO-Anmeldeskript über das lokale AD** (Ausführung versteckt bei der Anmeldung). Später, mit Intune, als Intune-Skript. Für das neue Outlook, Outlook im Web und Handys braucht es eine Lösung ohne Client oder über das Add-in (Benefactor Circle).
- **Signierte Skripte:** Prüfen, dass das Paket per Authenticode signiert ist und die Hashes stimmen, bevor es auf die Freigabe kommt.

## Ablauf (Entwurf)

1. Entra-Attribute aller Postfächer prüfen und ergänzen (Abfrage über Lokka).
2. Neue Signatur als DOCX-Vorlage anlegen und in `_Signatures.ini` zuweisen.
3. Test im Simulationsmodus mit 1–2 Pilotnutzern, Logs prüfen.
4. Testlizenz Benefactor Circle anfordern, mit den Pilotnutzern Outlook im Web und Handy testen.
5. Entscheidung Add-on, Lizenz kaufen, Lizenzgruppe in Entra anlegen.
6. Verteilung per GPO für alle, dazu eine kurze Info an die Anwender (selbst angelegte Signaturen werden ersetzt).

## Offene Punkte

- [ ] TODO Entra-Attribute (Position, Abteilung, Telefon, Mobil) aller Postfächer über Lokka prüfen und Lücken auflisten
- [ ] TODO Mit dem Marketing klären, wer die Vorlage künftig pflegt und wie die neue Signatur genau aussieht
- [ ] TODO Graph-Berechtigungen der Entra-App aus der Doku („Security considerations“) prüfen und festlegen
- [ ] TODO Ablageort der SMB-Freigabe für die Vorlagen festlegen (Server, Berechtigungen)
- [ ] TODO Klären, wie das Anmeldeskript Benutzer ohne Entra-Sync dem richtigen Postfach zuordnet (Pilot, Log prüfen)
- [ ] TODO Testlizenz Benefactor Circle erst anfordern, wenn der Pilot steht (14 Tage ab Ausstellung)
- [ ] TODO Budget 210 €/Jahr für Benefactor Circle freigeben lassen
