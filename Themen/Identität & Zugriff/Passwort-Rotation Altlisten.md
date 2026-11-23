---
title: Passwort-Rotation Altlisten
datum: 2026-11-11
autor: Kaylee Sachs (IT)
status: Neu – Umfang wird erhoben
tags: [it-security, passwoerter, rotation, passwortmanager]
---
# Passwort-Rotation nach Fund der Altlisten

> [!summary] Kernaussage
> In zwei alten IT-Dokumentationen (letzte Pflege Q2/2026) standen Passwörter **im Klartext**, und **jeder Mitarbeitende hat Zugriff** auf diese Dateien.
> Alle dort genannten Passwörter gelten als **kompromittiert** und werden rotiert. Die neuen Passwörter landen direkt im Passwortmanager ([[Passwort Manager]]).

## 1. Anlass

Betroffene Dateien:

| Datei | Inhalt | Zuletzt geändert |
|---|---|---|
| `EDV Übersicht Steckbrief_IT.xlsx` | Steckbriefe aller Programme (PC/Server, Cloud), Dienstleister | 17.07.2026 (Christian Kreitmair), angelegt 05.06.2025 (Martin Wilhelm) |
| `EDV_Dienstleister_Uebersicht.xlsx` | Dienstleister, Domains/Schnittstellen, IP-Liste | angelegt 04.09.2024 |

Die Fakten daraus sind am 2026-11-11 in alkiINFRA übernommen worden (markiert mit *[Quelle: …, Stand Q2/26]*).

## 2. Restfunde in der bereinigten Kopie

Trotz Bereinigung waren noch enthalten:

- **IP-Liste, Zeilen EPSON WF-C878RB/WF-C879RB** (192.168.0.43 Werkstatt, 192.168.0.45 1. OG): Benutzername/Passwort der Drucker-Weboberfläche im Klartext. Beide Drucker nutzen **dasselbe** Passwort.
- **Steckbrief, Personio, Feld „Kundennummer“**: eine zufällig aussehende 16-stellige Zeichenkette. Kann eine echte Kunden-ID sein, sieht aber aus wie ein Passwort oder Token → prüfen.

Nicht gefunden: Kommentare, versteckte Zeilen/Spalten/Blätter oder verwaiste Zellinhalte mit Passwörtern. Der einzige Kommentar enthält einen Screenshot der M365-Lizenzen.

## 3. Sofortmaßnahmen (vor der Rotation)

- [ ] Originaldateien auf den **Netzlaufwerken** (laut Kaylee, 2026-11-11) finden und den Zugriff auf IT beschränken.
- [ ] Vorgängerversionen der Netzlaufwerke prüfen (Schattenkopien/„Vorherige Versionen“) – dort liegen ggf. noch Stände mit Passwörtern.
- [ ] Falls Kopien auch in SharePoint/OneDrive liegen: **Versionsverlauf** bereinigen, denn dort bleiben alte Versionen mit den Passwörtern erhalten.
- [ ] Kopien suchen: E-Mail-Anhänge, lokale Downloads, Papierausdrucke, Sicherungen (NAS, Hyper-V-Backup).
- [ ] Wenn verfügbar: Zugriffsprotokolle prüfen (wer hat die Dateien geöffnet/heruntergeladen?).

## 4. Umfang erheben

- [ ] Aus den **Originalen** eine Liste aller enthaltenen Zugänge erstellen (System, Konto, wer nutzt es). Die Liste selbst nur im Passwortmanager bzw. ohne Passwörter führen.
- [ ] Für jeden Zugang klären: Wer darf ihn rotieren (wir selbst, MCS, Hersteller/Partner)?

## 5. Reihenfolge der Rotation (Vorschlag)

1. **Zugang von außen und Infrastruktur-Admin**: LANCOM-Gateway/VPN, Fernwartung (TeamViewer, pcvisit), Hyper-V-Host, DC/Domänen-Admins, Terminalserver, Switches, NAS, USV, Telefonanlage.
2. **Geld und Finanzdaten**: SFirm (Zahlungsverkehr), DATEV, SAGE, Pleo, Banking-Zugänge.
3. **Cloud-Admin und Außenauftritt**: M365-Admins, DomainFactory (Domains, FTP), OXID-Shop/FDI, WordPress, Cookiebot, Meta Business, Rapidmail.
4. **Fachanwendungen**: Personio, Pipedrive, Asana, Ecovium (Z-Atlas, S-Check), Edenred, Nürnberger, KNIME, Miro, Canva, Adobe usw.
5. **Geräte**: Drucker (u. a. die beiden EPSON), Infranor-Messstation, Label-Drucker.

Wo möglich: statt neuem geteiltem Passwort auf persönliche Konten bzw. SSO (Entra ID) umstellen und MFA aktivieren.

## 6. Abhängigkeiten

- Passwortmanager (Bitwarden) muss mindestens für die IT bereitstehen, damit neue Passwörter nicht wieder in Dateien landen.
- Zugänge, die MCS oder Partner (Bauknecht Softfolio, reitzner, FDI, DPS, Power Partners) verwalten, nur abgestimmt rotieren.

## 7. Weitere Befunde aus den Altlisten (nicht Passwörter)

- Mehrere Dienstleister haben laut Liste **Zugriff auf unsere Systeme** (Bauknecht Softfolio inkl. Umgang mit Echtdaten-Dumps, Power Partners, reitzner, DPS „temporär“, Google Firebase). Fernzugänge inventarisieren.
- **AVV fehlt oder ist offen** laut Liste: Power Partners (Zugriff ja, AVV nein), MCS und FDI (AV/TOM im Juli 2025 angefordert, Status unbekannt; MCS laut Markus am 2026-11-19: AVV nicht erforderlich, da keine gezielte Verarbeitung personenbezogener Daten, TOMs vorhanden → mit Datenschutz prüfen, da MCS Admin-Zugriff auf alle Systeme, Postfächer und Backups hat), Bauknecht (DSB-Kontakt fehlt).
- „Kamerasoftware Produktion/Warenausgang“: Liste fordert eine **DSFA** – ungeklärt.
- IP-Liste: feste IP 192.168.0.90 „Marina Fisch – Feste IP RDP Homeoffice“. Stand 2026-11-11: keine DHCP-Reservierung, keine Portweiterleitung nach außen; Zugriff vermutlich über VPN, evtl. durch Umstieg auf Laptops entfallen. Offen: lokal fest konfiguriert und noch aktiv?
- `webapi.alkitronic.com` (aus der Domain-Liste) zeigt auf unsere öffentliche IP und antwortet mit einem IIS. Es gibt also eine Weiterleitung vom LANCOM auf einen internen IIS, Ziel unbekannt. → Portweiterleitungen im LANCOM inventarisieren: Was ist von außen erreichbar?
- Infranor-Messstation: Admin-Oberfläche über unverschlüsseltes HTTP (Port 8080).
- „Interne Prüfung zum Datenschutz“ wurde laut Spaltenüberschrift per „Check über Google/ChatGPT“ gemacht; die Speicherort- und Backup-Angaben der Cloud-Dienste sind daher allgemeine Herstellerangaben und nicht geprüft.
