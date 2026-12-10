---
title: E-Mail-Signaturen zentral verwalten (Set-OutlookSignatures)
datum: 2026-11-27
aktualisiert: 2026-12-01
autor: Kaylee Sachs (IT)
status: "Idee – nächster Schritt: Entra-Attribute prüfen, Test mit Pilotnutzern"
tags: [m365, outlook, signatur, exchange-online, set-outlooksignatures]
---

# E-Mail-Signaturen zentral verwalten (Set-OutlookSignatures)

**Anlass:** Es gibt neue Firmen-Signaturen. Sie bei jedem Anwender von Hand einzurichten, klappt nicht gut: Nicht jeder weiß, wie es geht, und bei manchen geht die Formatierung kaputt.

**SOLL:** Die IT (oder das Marketing) pflegt die Signaturen zentral in einer Vorlage. Die Daten der Person (Name, Position, Telefon …) werden automatisch eingesetzt. Die Anwender müssen nichts tun.

## Entscheidung (2026-11-27)

Wir nehmen **[Set-OutlookSignatures](https://set-outlooksignatures.com/)** (Open Source, PowerShell).

Gründe:
- Die Mails laufen weiter direkt über Exchange Online, nicht über einen Fremdanbieter. Laut Hersteller gibt es keine Telemetrie und keine Datenübertragung nach außen.
- Die Vorlagen sind Word-Dateien (DOCX). Das Marketing kann sie selbst gestalten. **→ Nachtrag 2026-11-30: so nicht umsetzbar, siehe „Befund neue Signatur“. Wir nutzen HTM-Vorlagen.**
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

## Befund neue Signatur (2026-11-30)

Am 27.11. hat das Marketing (Philipp) eine neue Signatur mit Foto, 5 Social-Icons, Logo und Weihnachtsbanner an alle verschickt. Am 30.11. wurde sie wieder zurückgezogen. Problem: Bei anderen Mailprogrammen und vor allem bei **Antworten von Kunden** wird sie verzerrt und durcheinander angezeigt.

### Ursachen (aus dem HTML der Mail ausgelesen)

- **Schwebende Grafiken statt Tabelle:** Die Signatur wurde direkt in Outlook/Word gebaut. Foto, Linie, Icons und Logo sind „vor/hinter dem Text“ gesetzt. Word speichert das als VML-Formen mit festen Koordinaten (nur Classic Outlook versteht das). Alle anderen Clients bekommen ein Ersatz-HTML mit `position:absolute`, das von Gmail, Apple Mail, OWA, neuem Outlook usw. entfernt wird. Spätestens beim Antworten aus einem anderen Client ist das Layout weg.
- **Icons als Image-Map:** Word hat die 5 Icons für Nicht-Outlook-Clients zu *einem* Bild mit `usemap` zusammengefasst. Image-Maps werden von vielen Clients nicht unterstützt, dann fehlen die Links.
- **Viel zu große Bilder:** Jedes Icon ist 1264 × 1264 px und ca. 500 KB groß, angezeigt werden ca. 35 px. Zusammen mit dem Banner sind das **ca. 3 MB pro Mail**, die bei jeder Antwort erneut eingebettet werden.
- **Schrift ohne Ersatz:** `font-family:Barlow` ohne Ersatzschrift → bei Empfängern meist Times New Roman.
- **Pflichtangaben mit Leerzeichen ausgerichtet** (dutzende `&nbsp;`) → bricht bei anderer Schrift oder Breite um.
- **Verteilung per Copy & Paste:** Anleitung war „Mail weiterleiten, eigene Daten überschreiben, kopieren, mit ursprünglicher Formatierung einfügen“. Jede Person hat damit eine eigene, leicht abweichende Kopie mit demselben Ballast.

### Erstellungspipeline passt nicht zur zentralen Verwaltung

Die Signaturen werden aktuell so erstellt: **Foto in PowerPoint rund zuschneiden → Layout in Outlook/Word mit frei positionierten Grafiken zusammenbauen → per Mail verteilen → jeder kopiert selbst.** Das passt nicht zu Set-OutlookSignatures:

- Eine DOCX-Vorlage, die wie bisher mit schwebenden Grafiken gebaut wird, wandelt Word beim Erzeugen der Signatur wieder in dasselbe VML-HTML um. **Das Problem wäre dann zentral für alle ausgerollt.**
- Die Personendaten (Name, Position, Telefon, Foto) kommen bei Set-OutlookSignatures aus Entra und nicht aus einer manuell überschriebenen Kopie.
- Entra-Fotos sind quadratisch. Den runden Zuschnitt aus PowerPoint gibt es so nicht. `border-radius` macht das Foto in den meisten Clients rund, aber nicht in Classic Outlook für Windows.

**Neue Pipeline (Vorschlag):**
1. Marketing gestaltet das Layout in einem Grafikprogramm (Schablone mit Abständen gibt es schon).
2. Marketing exportiert die Bilder in **doppelter Anzeigegröße** (Icons 64×64, Logo 268×80, Banner 1160 px breit, Foto 300×300), Ziel: ganze Signatur unter ca. 150 KB.
3. Die Signatur wird **einmal** als HTML-Tabelle mit Inline-CSS gebaut (HTM-Vorlage, `UseHtmTemplates true`) und liegt auf der Vorlagen-Freigabe.
4. Danach tauscht das Marketing nur noch Bilder (gleiche Pixelmaße) und Texte. Am Layout im HTML ändert nur die IT etwas.
5. Die HTM-Datei darf **nicht** im Outlook-Signatureditor bearbeitet werden, sonst speichert Word sie wieder im Word-Format.

### Testvorlage

Am 2026-11-30 wurde aus Philipps Schablone eine Tabellen-Vorlage erstellt (Bilder ca. 115 KB statt ca. 3 MB). Sie gibt es in zwei Fassungen: eine Testversion mit festen Daten für den Outlook-Signaturordner und eine HTM-Vorlage mit Set-OutlookSignatures-Platzhaltern (`$CurrentMailbox…$`, Foto über `$CurrentMailboxPhoto$` / `…PhotoDELETEEMPTY$` im alt-Text). Testanleitung und Checkliste liegen im Paket (`LIESMICH.md`).

### Erkenntnisse aus dem Test in Classic Outlook (2026-12-01)

Die Testversion wurde als Datei in `%APPDATA%\Microsoft\Signatures` abgelegt und per Mail an Philipp getestet. Dabei kam Folgendes heraus:

- **Leerzeichen in Bildpfaden müssen als `%20` stehen.** Outlook schreibt die Pfade so (`Signatur%20Alt%20(…)-Dateien/image001.jpg`). Mit rohen Leerzeichen findet der Editor die Bilder nicht („Das verknüpfte Bild kann nicht angezeigt werden“).
- **Bilder müssen im Outlook-Format stehen, sonst werden sie nicht mitgeschickt.** Ein schlichtes `<img src>` übernimmt Outlook als *verknüpftes* Bild: Im Editor ist es sichtbar, beim Senden fällt es weg (Test 1, keine Bilder angekommen). Outlook schreibt jedes Bild doppelt:
  - als Inline-VML-Form (`<v:shape>` mit `<v:imagedata src="…">`)
  - als normales `<img … v:shapes="…">` für alle anderen Clients
  
  Dazu gehören die Word-Kennung im Kopf (`<meta name="ProgId" content="Word.Document">`, `<link rel="File-List">`) und eine `filelist.xml` im Bilderordner. Mit diesem Aufbau kamen in Test 2 alle 8 Bilder als eingebettete Inline-Anhänge an. Die Signatur hat insgesamt ca. 100 KB statt ca. 3 MB.
- **Wichtig:** Die VML-Formen sind hier *inline* gesetzt, nicht schwebend (`position:absolute`) wie in Philipps Version. Das Layout bleibt die Tabelle, andere Clients sehen nur das `<img>`.
- **Dateinamen mit Mailadresse:** Outlook nennt Signaturen „Name (Mailadresse).htm“, wenn sie in Outlook angelegt werden. Das liegt an den Roaming Signatures (siehe unten). Dateien, die man selbst ablegt, funktionieren auch ohne Adresse. Zu jeder Signatur gehören `.htm`, `.rtf` („Rich-Text“) und `.txt` („Nur Text“, UTF-16 mit Windows-Zeilenumbrüchen).
- **Nicht im Outlook-Signatureditor bearbeiten**, sonst speichert Word die Datei neu.
- **Claude-Desktop-App kann nicht in `AppData\Roaming` schreiben.** Schreibzugriffe werden in den App-Paketordner umgeleitet (Windows-Virtualisierung). Die Dateien müssen von Hand kopiert werden.
- **Alte Signatur „Signatur Alt“:** Die Social-Links zeigen auf Safe-Links-URLs (`deu01.safelinks.protection.outlook.com/?url=…`) mit Kaylees Mailadresse darin. Die Signatur wurde offenbar aus einer empfangenen Mail kopiert.

**Offen für die HTM-Vorlage von Set-OutlookSignatures:** Das Programm ersetzt das Foto über `src`/`alt` des `<img>`. Ob es die Bilder selbst im Outlook-Format einbettet (`EmbedImagesInHtml`) oder ob die Vorlage schon VML enthalten muss, ist ungeklärt. Das muss der Pilot mit einer echten gesendeten Mail zeigen.

### Roaming Signatures (offene Entscheidung)

Classic Outlook speichert Signaturen zusätzlich im Postfach (Exchange Online) und synchronisiert sie. Das neue Outlook kennt nur noch die Cloud-Signaturen, keine lokalen Dateien. Folgen:

- Signaturen, die man lokal ablegt, können vom Sync überschrieben werden. Das gilt z. B. für eine leer angelegte Signatur mit gleichem Namen.
- `Set-MailboxMessageConfiguration -SignatureHtml` funktioniert laut Microsoft **nicht**, solange Roaming aktiv ist (nur per Support-Ticket wieder aktivierbar).
- Microsoft bietet keine offizielle API für Roaming Signatures. Set-OutlookSignatures hat `MirrorLocalSignaturesToCloud`, laut Doku experimentell und standardmäßig aus.
- Per Registry (`DisableRoamingSignatures` bzw. `DisableRoamingSignaturesTemporaryToggle` = 1) arbeitet Classic Outlook wieder nur mit Dateien.

Varianten:
- **A: Roaming in der Organisation zurückstellen** (`Set-OrganizationConfig -PostponeRoamingSignaturesUntilLater` bzw. Support-Ticket). Classic Outlook nutzt dann die Dateien, OWA bekommt die Signatur über `Set-MailboxMessageConfiguration`. Offiziell unterstützt. Zu prüfen: Bekommt das neue Outlook die Signatur dann auch?
- **B: Roaming anlassen und `MirrorLocalSignaturesToCloud` nutzen.** Bequemer, hängt aber an einer inoffiziellen Schnittstelle.

Einschätzung IT: Im Pilot zuerst A prüfen, wegen der Umstellung auf das neue Outlook voraussichtlich im März 2027.

## Ablauf (Entwurf)

1. Entra-Attribute aller Postfächer prüfen und ergänzen (Abfrage über Lokka).
2. Neue Signatur als **HTM-Vorlage** (Tabellenlayout) anlegen, `-UseHtmTemplates true` setzen und in `_Signatures.ini` zuweisen.
3. Test im Simulationsmodus mit 1–2 Pilotnutzern, Logs prüfen.
4. Testlizenz Benefactor Circle anfordern, mit den Pilotnutzern Outlook im Web und Handy testen.
5. Entscheidung Add-on, Lizenz kaufen, Lizenzgruppe in Entra anlegen.
6. Verteilung per GPO für alle, dazu eine kurze Info an die Anwender (selbst angelegte Signaturen werden ersetzt).

## Offene Punkte

- [ ] TODO Entra-Attribute (Position, Abteilung, Telefon, Mobil) aller Postfächer über Lokka prüfen und Lücken auflisten
- [ ] TODO Mit dem Marketing klären, wer die Vorlage künftig pflegt und wie die neue Signatur genau aussieht
- [ ] TODO Mit dem Marketing die neue Erstellungspipeline abstimmen (keine schwebenden Grafiken, Bildmaße, nur Bilder/Texte tauschen)
- [x] Testvorlage in Classic Outlook: Bilder kommen eingebettet an (Test 2, 2026-12-01)
- [ ] TODO Testvorlage weiter testen: Antwort aus Classic Outlook und OWA/Handy, Antwortkette über Gmail/GMX, Dark Mode
- [ ] TODO Entscheidung Roaming Signatures: Variante A (zurückstellen) oder B (`MirrorLocalSignaturesToCloud`); bei A prüfen, ob das neue Outlook die Signatur bekommt
- [ ] TODO Im Pilot prüfen, ob Set-OutlookSignatures die Bilder der HTM-Vorlage so einbettet, dass sie beim Senden ankommen (Testmail an Kollegen)
- [ ] TODO Klären: Foto aus Entra (quadratisch) oder vorab rund zugeschnittene Fotos; Fotoqualität mind. 300×300 px
- [ ] TODO Im Pilot prüfen: Variablennamen, Bildordner der HTM-Vorlage und Umgang mit leeren Feldern (z. B. kein Mobil) laut aktueller Doku
- [ ] TODO Graph-Berechtigungen der Entra-App aus der Doku („Security considerations“) prüfen und festlegen
- [ ] TODO Ablageort der SMB-Freigabe für die Vorlagen festlegen (Server, Berechtigungen)
- [ ] TODO Klären, wie das Anmeldeskript Benutzer ohne Entra-Sync dem richtigen Postfach zuordnet (Pilot, Log prüfen)
- [ ] TODO Testlizenz Benefactor Circle erst anfordern, wenn der Pilot steht (14 Tage ab Ausstellung)
- [ ] TODO Budget 210 €/Jahr für Benefactor Circle freigeben lassen
