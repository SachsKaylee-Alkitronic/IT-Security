---
title: MCS-Termin 19.11.2026 – Klingelanlage und offene Fragen
datum: 2026-11-19
autor: Kaylee Sachs (IT)
status: Mitschrift
tags: [mcs, mitschrift, klingelanlage]
---
# MCS/Führbacher-Termin – 19.11.2026

Teilnehmende:
Anlass: Klingelanlage; danach offene Fragen an MCS, nach Dringlichkeit sortiert.
## 1. Klingelanlage

- [ ] Was genau ist das technische Problem? Steht der Termin mit Fürbacher schon?
  →14:00, siehe Mail für Problem
- [ ] Wer hat die Admin-Zugangsdaten für das Webinterface (192.168.0.134)? Ist das Standard-Passwort geändert?
  →Ja wurde geändert. Markus MCS hat PW -> Anfragen
- [ ] Wofür ist Port 9999?
  →
- [ ] Ist die Anlage von außen oder aus dem Gast-WLAN erreichbar?
  →
- [ ] Lässt sich HTTPS für das Admininterface aktivieren? Wer spielt Firmware-Updates ein?
  →
- [ ] Wer ist bei Störungen zuständig (MCS, Fürbacher, easyBell)? Wie ist der zweite easyBell-Trunk eingerichtet?
  →
- [ ] Unterstützt die Anlage SNMP (für das Monitoring)?
  →
- [ ] Hat die Anlage eine feste IP und ist sie dauerhaft eingeschaltet? (im letzten Scan nicht gesehen, Hostname fbi612x)
  →Der Scan ist von VOR dem Erlaubt der Klingelanlage, er kann sie also nicht gesehen haben.

Die Klingelanlage geht auch nach dem Termin noch nicht -> Führbacher muss neue Relays bestellen. -> Daher Fragen warten bis danach
Führbacher hat meine Kontaktdaten und meldet sich bei mir um für nächste Woche einen Termin zum Einbau dieser zu koordinieren. MCS ist für diesen Termin nicht anwesend, da sie sonst nur gegenseitig auf einander warten. ASANA Termin an passender Stelle für Nachverfolgung nächste woche.
## 2. Backup

- [ ] Ist die C2-Kopie gegen Löschen geschützt (Versionierung, unveränderbare Sicherungen)? Kann ein gekapertes NAS-Konto sie löschen?
  → Nein es ist nicht schreibgeschützt. Die NAS selbst hat jedoch keine Löschrechte. Nur MCS hat Zugangsdaten. Gutes Kennwort + 2FA
- [ ] Wer hat den Verschlüsselungsschlüssel von Hyper Backup und die Zugangsdaten zu C2 und zur NAS?
  → NAS Zugangsdaten in Bitwarden, Backup ist unverschlüsselt
- [ ] Wann wurde zuletzt eine Wiederherstellung getestet, auch direkt aus C2?
  → Ja, vollständige Desasterrecovery ist getestet. Ein neuer Test wäre mal wieder sinnvoll. -> ASANA 2027 Q2/Q3
- [ ] Wie oft wird gesichert, wie lange aufbewahrt (lokal und in C2)?
  → Hans fragen -> ASANA Task nächste Woche Mittwoch
- [ ] Mit welchem Konto und welchen Rechten greift Active Backup auf den Hyper-V-Host zu? Ist die NAS vom übrigen Netz getrennt?
  → Hyper-V pusht zu NAS
- [ ] Werden fehlgeschlagene Backups gemeldet, und an wen?
  → Ja, an MCS
- [ ] Ist die Backup-NAS die `nas01` (192.168.0.66)?
  → Ja
- [ ] Was ist die Vollnhals-NAS, und wer ist dafür zuständig?
  → 
- [ ] Wird Microsoft 365 (Exchange, SharePoint, OneDrive) gesichert?
  → Ja inkl pro Postfach Sicherung. Etwa 2TB

## 3. USV und Hyper-V-Host

- [ ] Was hängt jetzt an der USV (beide Netzteile DL560, Router, Switch)?
  → Hyper-V, Lancom, Switch -> Alles außer der DATEV Lizenzserver
- [ ] Welches USV-Modell, wie alt ist der Akku, reicht die Kapazität?
  → Akku erst vor knapp einem Monat getauscht, Kapazität im Regelbetrieb reicht für 1:30h USV aus. Modell: ?
- [ ] Wer hat die Zugangsdaten für die USV-Netzwerkkarte (192.168.0.247)?
  → Laut Markus hat Hans von MCS die Daten -> Nächste Woche Freitag weiterverfolgen -> ASANA
- [ ] PowerChute Network Shutdown Termin vereinbaren / macht MCS es alleine / etc?
  → Wird MCS prüfen -> Nachgefolgung im Dezember ASANA!
- [ ] Wann wird die BIOS-Zeitzone des Hyper-V-Hosts korrigiert (steht auf UTC+2)?
  → Übernimmt MCS -> Nachverfolgung im neuen Jahr von uns ASANA! -> Markus was skeptisch, das muss eigentlich via iLO konfigurierbar sein

## 4. Lokale Adminrechte

- [ ] Gibt es zusätzlich ein gemeinsames lokales Admin-Konto (eingebauter Administrator oder MCS-Konto)? Name? Überall gleiches Passwort?
  → Ja, selbes Kennwort wie der Domänenadmin. Dieser wird genutzt falls ein MA ausscheidet oder der DC down ist oder admin aufgaben in Abwesenheit des MA getätigt werden müssen.
- [ ] Wie werden die Adminrechte vergeben: per GPO oder pro Gerät von Hand? / Wie läuft die Ersteinrichtung eines Rechners?
  → Alles von Hand.
- [ ] Wofür brauchen die Benutzer die Adminrechte im Alltag?
  → Ziel von Kaylee: Alle lokalen Rechte ertziehen. Markus: Sehr gutes Ziel, war vor mir unrealistisch da sonst die Kosten für MCS (Anfahrt für alles) explodiert werden. Ein erster Zwischenschritt wäre mindestens schonmal UAC zu aktivieren.

## 5. AVV / TOM

- [ ] AV-Vertrag und TOM (angefordert am 07.07.2025): wann kommen sie?
  → Laut Markus: Nicht erforderlich, MCS verarbeitet nicht gezielt personenbezogene Daten. TOMs sind vorhanden.

## 6. Weitere Themen (ggf. eigener Termin)

- [ ] **Monitoring:** Was überwacht MCS heute bei uns? Sollen Alarme aus unserem Tool auch an MCS gehen? Reaktionszeit, Kosten?
  → Klärt Markus im Nachgang, aber er fand meinen Vorschlag Zabbix einzuführen sinnvoller als alles über MCS zu machen. Die bleiben nur bei den für sie relevanten Essentials.
- [ ] **Passwort-Rotation:** Welche Zugänge aus den Altlisten rotiert MCS, welche wir?
  →
- [ ] **Crew-WLAN:** Welche Geräte hängen dort?
  → Wild geteilt. Crew = eigentlich für MA Privatgeräte gedacht, jedoch hält sich da keiner dran. Wird irgendwann abgeschafft.
- [ ] **RDS-CALs:** Wer hat das 500er-Paket auf Terminal01 installiert, und wann?
  →
- [ ] **M365:** Wurde E3 bewusst wegen einer bestimmten Funktion gewählt?
  →
- [ ] **alkiAGENT:** Was kosten die Tokens, berechnet MCS einen Aufschlag?
  →
- [ ] **RemoteApp:** Ist Terminal01 Teil einer RDS-Bereitstellung?
  →
- [ ] **Entra:** Wer stimmt als globaler Administrator zu (MCS oder wir)?
  → ? Frage unklar
- [ ] **Telefonanlage:** Wann ist der Ausbau? Nimmt MCS die Altgeräte mit?
  → Telefonanlage wurde im Termin von MCS ausgebaut. Altgeräte wurden mitgenommen.
- [ ] **Hyper-V:** Wofür ist der „Interner Switch“ da?
  → Wird von MCS genutzt wenn sie neue Maschinen anlegen: Sie wird zuerst auf den Internal Switch gelegt um sie zu testen und wenn da alles läuft wird sie erst für das Firmennetz verfügbar gemacht.

## Nachfassen

- 2026-11-23: Mail an Hans (MCS) mit den offenen Fragen: Backup-Häufigkeit und Aufbewahrung, Zugangsdaten und Modell der USV, PowerChute Network Shutdown (Termin, Reihenfolge, Test im Wartungsfenster), BIOS-Zeitzone des Hyper-V-Hosts (gemeinsam mit dem PowerChute-Test). Antwort ausstehend.

## Sonstiges / Notizen

- MCS ist Bitwarden Reseller -> Sie Kontaktieren, über sie bekommen wir Bitwarden Lizenzen günstiger
- MCS hätte gerne ein Funktionskonto für Bitwarden Zugriff

## Aufgaben

| Aufgabe | Wer | Bis |
|---|---|---|
| | | |
