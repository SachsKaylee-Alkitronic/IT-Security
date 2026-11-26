---
title: IT-Fahrplan
datum: 2026-11-26
autor: Kaylee Sachs (IT)
status: Entwurf – Vorstellung im IT Jour Fixe
tags: [it-security, fahrplan, übersicht]
---

# IT-Fahrplan

Die großen geplanten Veränderungen der IT bei alkitronic, angefragt im [[Jour Fixe 2026-11-12 Protokoll|Jour Fixe am 12.11.2026]]. Kleinere Projekte laufen parallel und stehen in [[00 Übersicht]].

> [!summary] Auf einen Blick
> - **11 Stationen** und ein Meilenstein (CyberRisikoCheck ab KW 10/2027).
> - **Zuerst:** Bitwarden läuft im Hintergrund weiter, parallel werden die lokalen Adminrechte entzogen.
> - **Grundlage für Intune und 2FA:** Lizenzumstellung auf Business Premium.
> - **Schulung:** Jede Station, die Arbeitsabläufe der Mitarbeitenden ändert, endet mit einer Schulung.

## Stationen

Reihenfolge nur dort fest, wo es eine Abhängigkeit gibt (Spalte „Voraussetzung“).

| #   | Station                            | Ziel                                                             | Voraussetzung   | Details                                                     |
| --- | ---------------------------------- | ---------------------------------------------------------------- | --------------- | ----------------------------------------------------------- |
| 1   | Bitwarden im ganzen Unternehmen    | Keine Passwörter mehr in Dateien, auf Zetteln oder im Kopf       | – (Pilot läuft) | [[Passwort Manager]]                                        |
| 2   | Lokale Adminrechte entziehen       | Keine Benutzer mit Adminrechten, Notfallzugang über LAPS         | parallel zu 1   | [[Lokale Admins und LAPS]]                                  |
| 3   | Backup härten und Notfallplan      | Wiederherstellung auch nach einem Angriff auf uns **und** MCS    | –               | [[Backup und Notfallplan]]                                  |
| 4   | Sichere KI-Nutzung                 | KI sicher erlauben und damit Prozesse erleichtern                | –               | [[Claude Team Härtung]], [[KI-Richtlinie]]                  |
| 5   | Monitoring mit Zabbix              | Störungen bemerken, bevor Anwender anrufen                       | –               | [[Monitoring]]                                              |
| 6   | Lizenzumstellung                   | Business Premium (Intune, Entra P1, Defender for Office 365)     | –               | [[M365 Lizenzbereinigung]]                                  |
| 7   | Intune (MDM) inkl. Patchmanagement | Geräte zentral einrichten, verwalten und aktualisieren           | 6               | [[MDM Anbietervergleich]], [[Werkstatt Tablets]]            |
| 8   | 2FA                                | Zweiter Faktor für alle, ohne Privatgeräte                       | 6               | –                                                           |
| 9   | Netzwerk trennen                   | Privatgeräte, Altsysteme und Geräte-Netze vom Firmennetz trennen | –               | [[WLAN und Privatgeräte]], [[Prüfboxen Werkstatt]]          |
| 10  | Altlasten aufräumen                | Lizenzen, Server und Zugänge ohne Zweck abbauen                  | –               | [[Passwort-Rotation Altlisten]], [[M365 Lizenzbereinigung]] |
| 11  | Reparaturprozess überarbeiten      | Von der Fotoaufnahme bis zum KI-Sprachassistenten                | –               | [[Werkstatt Tablets]], [[Servicefalldokumentation KI]]      |

**Meilenstein:** [[CyberRisikoCheck]] (Haupttermin ab KW 10/2027). Externes Ergebnis zur Bestätigung der Prioritäten; daraus abgeleitete neue Maßnahmen sind über den Digitalbonus Bayern förderfähig.

**Querschnitt Schulung:** Jede Station, die Arbeitsabläufe der Mitarbeitenden ändert, schließt mit einer Schulung ab.

## 1. Bitwarden im ganzen Unternehmen
- Rollout nach dem Pilot abteilungsweise. Läuft eher im Hintergrund: Der Takt hängt davon ab, wann Anwender testen und migrieren.
- Regel nach dem kompletten Rollout: Wird ein Passwort außerhalb von Bitwarden gefunden (Klartext in Dateien, handschriftlich), wird der Anwender informiert.
  - [ ] Regel mit Kreiti abstimmen und überarbeiten. Bisheriger Entwurf: 1 Tag Frist, danach löscht oder vernichtet die IT die Datei bzw. Akte. Offen: Aufbewahrungspflichten (z. B. GoBD, Personalakten), Vertretung bei Urlaub/Krankheit, Passwort schwärzen und rotieren statt vernichten.

## 2. Lokale Adminrechte entziehen
- Direkt nach bzw. parallel zu Bitwarden, weil Bitwarden wenig durchgehende Arbeitszeit bindet.
- Stand: Alle Benutzer sind lokale Admins, gemeinsames lokales Konto `sysadmin` mit der IT unbekanntem Kennwort, LAPS nicht aktiv, Rechner in keiner OU.
- MCS unterstützt das Ziel; Zwischenschritt UAC aktivieren. Mehraufwand bei MCS einplanen.
- Windows LAPS lässt sich per GPO über das AD einführen, also auch vor Intune.

## 3. Backup härten und Notfallplan
- Risiko: Ein gleichzeitiger Angriff auf uns und MCS wäre fatal. Wer die C2-Zugangsdaten hat, kann die Cloud-Kopie heute löschen.
- Ziele: unveränderbare Kopie (Immutable/Versionierung), Verschlüsselung mit Schlüssel bei uns, regelmäßiger Restore-Test, einfacher Notfallplan.

## 6./7. Lizenzumstellung und Intune
- Die Lizenzumstellung muss **vor** Intune passieren (Intune ist nur in Business Premium enthalten, nicht in Office 365 E3).
- Patchmanagement: MCS hat von Intune abgeraten und ein manuelles Vorgehen („Turnschuh-Admin“) empfohlen, weil alkitronic mit ca. 40 Mitarbeitenden relativ klein sei. Sicht IT: dafür sind wir bereits zu groß, die Anwendersysteme unterscheiden sich schon jetzt stark.

## 8. 2FA
- Keine Privatgeräte: Firmenhandys oder YubiKeys.

## Offene Punkte
- [x] Fahrplan im IT Jour Fixe vorstellen ✅ 2026-11-26 (viel Anklang; Alex nicht anwesend → [[Jour Fixe 2026-11-26 Protokoll]])
- [ ] Freigabe durch Alex (nächster Jour Fixe oder 1:1)
- [ ] Bitwarden-Fundregel mit Kreiti abstimmen (siehe 1.)
