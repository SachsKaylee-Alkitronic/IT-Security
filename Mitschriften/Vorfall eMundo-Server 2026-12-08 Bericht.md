---
title: Vorfallsbericht eMundo-Server 08.12.2026
datum: 2026-12-08
autor: Kaylee Sachs (IT)
status: An GF und Datenschutz übergeben
tags: [vorfall, incident, emundo, ssh, bericht]
---
Datenschutzmanagementsystem Punkt 15 - Doku Datenschutzverletzung
Kreiti: Wo? "24-03-14" varISO: Alkitronic Doku Datenschutzverletzung im Austuasch Order unter "alki TECHNIK an varISO"
# Vorfallsbericht: offener SSH-Zugang am eMundo-Server

**Für:** Alex (Geschäftsführung), Kreiti (Datenschutz/Compliance) · **Von:** Kaylee Sachs (IT) · **Stand:** 08.12.2026
Technische Details: [[eMundo-Server]], alkiINFRA `emundo-application-server`.

**Verlauf:** 09.12.2026 vormittags telefonisch mit GF und internem Datenschutz besprochen; Bewertung mit einer externen Datenschutzprüferin am 09.12.2026 nachmittags.

## Kurzfassung
- Ein Server, der die Kalibrierzertifikate der Werkstatt für die alkitronic-App bereitstellt („eMundo-Server“), war **vermutlich seit Jahren (Server von 2021) per SSH aus dem Internet erreichbar**. Anmelden konnte sich dort **jedes Firmenkonto aus dem AD mit seinem Passwort, ohne zweiten Faktor**.
- Der Zugang wurde massiv angegriffen: Allein am 22.11.2026 gab es **über 4.500 automatisierte Anmeldeversuche** aus dem Internet, darunter gezielt auf echte Kontonamen. Die Protokolle reichen nur bis zu diesem Tag zurück, weil sie sich nach Stunden bzw. Tagen selbst überschreiben. **Die Angriffe liefen sehr wahrscheinlich schon deutlich länger:** Die AD-Konten zeigen Kontoabfragen vom 17. und 19.11., und offene SSH-Zugänge werden im Internet erfahrungsgemäß rund um die Uhr angegriffen.
- In den vorhandenen Protokollen (22.11. bis 07.12.2026) gibt es **keinen Hinweis auf eine erfolgreiche Anmeldung von außen**. Für die Zeit davor gibt es keine Protokolle mehr; ein früherer Zugriff ist unwahrscheinlich, aber **nicht beweisbar ausgeschlossen**.
- Der Zugang ist seit 08.12.2026 **geschlossen**. Die Zertifikats-Übertragung in die App stand vom **22.11. bis 08.12.2026** still (volle Festplatte) und läuft wieder.

## Was ist passiert (Zeitachse)
| Zeitpunkt           | Ereignis                                                                                                                                                                                                                                                                                               |
| ------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| 31.08.2021          | Server installiert, SSH-Dienst am 02.09.2021 eingerichtet. Für Gofore wurde SSH per Portweiterleitung am Router ins Internet freigegeben (seit wann genau, ist unbekannt). Benutzer `emundo.user` mit leicht erratbarem Kennwort; der Server ist Domänenmitglied, daher funktionierten alle AD-Konten. |
| bis 11/2026         | Niemand bei alkitronic zuständig: keine Überwachung, Protokolle zu klein (überschreiben sich nach Stunden/Tagen), Sync-Logs ohne Begrenzung.                                                                                                                                                           |
| 22.11.2026 ab 03:00 | Massiver Passwort-Angriff über SSH (u. a. `root`, `administrator`, `test`, `user`). Gegen 04:30 läuft die Festplatte durch 70 GB Sync-Logs voll; Virenschutz stürzt 07:28 ab, Zertifikats-Sync läuft 06:49 zum letzten Mal. Danach hängt der Server weitgehend.                                        |
| 08.12.2026          | Analyse, Sicherung des Zustands (Prüfpunkt), Neustart, Platz freigeräumt. Zugang geschlossen, betroffene Konten deaktiviert (siehe unten). Protokolle ausgewertet.                                                                                                                                     |

## Was war gefährdet
- **Zugang ins Firmennetz ohne MFA:** Wer ein AD-Passwort errät, ist im internen Netz und hat die Rechte dieses Kontos auf den Netzlaufwerken.
- **Geschäftsleitungs- und HR-Laufwerke:** Über den Zugang war jedes AD-Konto nutzbar. Auf `Geschaeftsleitung`, `Personal`, `HR` und `Buchhaltung` haben laut Berechtigungsprüfung (08.12.2026) nur die jeweiligen Abteilungsgruppen, die Gruppe `900_GF` und der Domänen-Administrator Zugriff; `emundo.user` und allgemeine Domänenbenutzer nicht. Ein Risiko für diese Laufwerke bestand damit, wenn das Passwort eines Mitglieds dieser Gruppen oder des Domänen-Administrators erraten worden wäre.
- **Allgemeine Laufwerke:** Auf `Office` und `QM` haben alle Mitarbeitenden (`100_Mitarbeiter`) Vollzugriff, also Lesen, Ändern und Löschen. Dazu gehörte auch das angegriffene, verwaiste Konto `test`. Ein erratenes Mitarbeiterpasswort hätte damit z. B. das Verschlüsseln dieser Laufwerke (Ransomware) ermöglicht. `emundo.user` selbst hat auf `Office` nur Leserecht.
- **Gespeicherte Passwörter:** Auf `Office` und `QM` liegen nachweislich Passwörter in Dateien. Ein Zugriff auf diese Laufwerke hätte damit weitere Zugänge offengelegt, auch außerhalb des AD. Die Ablösung durch Bitwarden und die Rotation der betroffenen Passwörter laufen bereits ([[Passwort Manager]], [[Passwort-Rotation Altlisten]]).
- Angegriffen wurden u. a. die Konten `test` und `user`, die seit 2024 niemand mehr nutzt, sowie `administrator`.
- Ein ehemaliger Mitarbeiter (ausgeschieden 2024) hatte noch ein **aktives AD-Konto mit Adminrechten** auf diesem Server.
- **Bewertung Datenschutz (Vorschlag IT, Entscheidung Datenschutz):** Kein Nachweis eines Zugriffs auf personenbezogene Daten. Der Zugang hätte aber Zugriff auf Netzlaufwerke ermöglichen können. Bitte prüfen, ob eine Dokumentation als Datenschutzvorfall bzw. eine Meldung nötig ist (Art. 33 DSGVO: Meldung binnen 72 Stunden nur bei Verletzung mit Risiko; Dokumentationspflicht unabhängig davon). IT empfiehlt mindestens die interne Dokumentation.

## Was wurde am 08.12.2026 bereits getan
- Portweiterleitung am Router abgeschaltet, SSH-Dienst auf dem Server gestoppt und deaktiviert.
- Im AD deaktiviert: Konto des ehemaligen Mitarbeiters (Oliver Hihn), `test`, `user`.
- Beim gemeinsam genutzten Empfangskonto `user@alkitronic.com` (Microsoft 365) drei **SharePoint-Administratorrollen entzogen** (Herkunft unbekannt, älter als 6 Monate).
- Festplatte freigeräumt (70 GB Logs), Server läuft wieder, Sync aktiv.
- Protokolle gesichert und ausgewertet (keine erfolgreiche Anmeldung von außen ab 22.11.).

## Mögliche Auswirkungen der Änderungen
- Gofore kann das Sync-Skript vorerst nicht aus der Ferne aktualisieren (Zugang muss neu und sicher eingerichtet werden).
- Falls am Empfangskonto Abläufe (z. B. Power Automate, Klingelanlage) die SharePoint-Adminrechte brauchten, können sie ausfallen; wird dann gezielt behoben.

## Nebenbefunde (nicht akut, eingeplant)
- **Microsoft 365:** Ein Konto „GOFORE 2“ (`gofore2@alkitronic.com`) ist **globaler Administrator** des gesamten Microsoft-365-Mandanten und wird aktiv genutzt. Zweck unbekannt – wird mit Gofore geklärt.
- Der Domänen-Administrator wird offenbar im Alltag auf Servern benutzt (mit verbundenen Laufwerken zu Geschäftsleitung, Personal, HR, Buchhaltung). Ziel: persönliche Admin-Konten, siehe [[Domänenadmin und Admin-Tiering]].
- Ausgeschiedene Mitarbeitende behalten offenbar AD-Konten; ein Offboarding-Prozess mit HR fehlt, siehe [[AD-Konten Bereinigung]].
- Auf dem Server läuft TeamViewer (Fernwartung), installiert am 25.08.2026. Vermutlich ist das die Fernwartung von MCS (MCS nutzt TeamViewer), für diesen Server aber nicht bestätigt.

## Entscheidungen / Bitte an die Geschäftsführung
1. **Kenntnisnahme** des Vorfalls und der Sofortmaßnahmen.
2. **Neuaufbau des Zertifikats-Syncs** statt weiter flicken, geplant als Container auf dem vorhandenen Docker-Server (kein eigener Windows-Server mehr, kein Domänenmitglied, kein Fernzugang für Gofore; Updates liefert Gofore als fertiges Paket). Begründung: Eine Kompromittierung vor dem 22.11.2026 lässt sich mangels Protokollen nicht ausschließen, und ein bereinigter Server bleibt im Zweifel unsicher. Zudem ist der Server grundlegend unsicher aufgesetzt (Domänenmitglied, Anmeldung mit beliebigen AD-Konten, schwaches Kennwort, Fernwartungssoftware, keine Wartung). Ein neuer Server macht nur den Sync, mit eigenem Konto mit reinem Leserecht und Zugang für Gofore nur über VPN. Aufwand mit Gofore/MCS zu klären.
3. **Zuständigkeit** für Updates, Backup und Überwachung dieses Servers festlegen (IT intern oder MCS).
4. Freigabe, Gofore die globale Administratorrolle zu entziehen, falls sie keinen zwingenden Zweck hat.
5. Hinweis Cyber-Versicherung: Die Antworten im Fragebogen (Fernzugänge, MFA, Adminkonten) müssen den tatsächlichen Stand wiedergeben.

## Offene Rückfragen (Stand 08.12.2026)
- **Gofore (Marco Reisinger):** Zugang per VPN, Zweck von `gofore2`, Log-Rotation im Sync, Java-Update, Kopie des Codes.
- **MCS:** TeamViewer auf dem Server, Herkunft der SharePoint-Rollen, zwei MCS-Global-Admins, Update- und Backup-Stand der VM, Nutzung des Domänen-Administrators.
- **Christoph Schmid:** Hintergrund zu Einrichtung 2021, Konten `test`/`user`, Gruppe `200_Extern`.
- **Zeljko (Key-User App):** Sync stand 22.11.–08.12.; prüfen, ob in dieser Zeit erstellte Zertifikate jetzt in der App sind.
- **IT (Kaylee):** Rechte unterhalb von `Office` prüfen (`Technik\Schrauberdaten`, `Technik\Entwicklung`); Freigaben der obersten Ebene am 08.12.2026 geprüft.
- **Andreas Breu:** Wofür Adminrechte auf dem Server (`200_Extern`) und SharePoint-Admin-/Backup-Admin-Rollen?
- **Empfang:** Wer nutzt `user@alkitronic.com` im Browser, wem gehören die zwei eingetragenen Authenticator-iPhones?
