---
title: eMundo-Server
datum: 2026-12-08
autor: Kaylee Sachs (IT)
status: Analyse weitgehend abgeschlossen, SSH abgeschaltet – Härtung offen
tags: [it-security, server, emundo, gofore, ssh, incident]
---

# eMundo-Server

> [!summary] Kernaussage
> Der eMundo-Server (VM `EMUNDO-APPLICATION`, 192.168.0.29) führt stündlich den Zertifikats-Sync der alkitronic-App nach Firebase aus (Skript von Gofore). Bis 2026-12-08 war SSH aus dem Internet offen, und jedes Domänenkonto konnte sich mit seinem Passwort anmelden. Weiterleitung und `sshd` sind seit 2026-12-08 aus. Offen ist vor allem, ob der Zugang missbraucht wurde.

IST-Stand, Konten, Befunde: alkiINFRA `emundo-application-server` (mit Subnote `Zertifikats-Sync`), `router`, `dc`, `gofore`. Skripte: `Skripte/emundo-inspect.ps1`, `Skripte/emundo-evtx-analyse.ps1`. Ausgaben (`Skripte/*.txt`) und kopierte Protokolle (`%USERPROFILE%\emundo-evtx`, außerhalb des Vaults) werden nicht committet.

## Chronik 2026-12-08
- VM hing seit etwa 2026-11-22 (C: voll durch rund 70 GB Sync-Logs). Standard-Prüfpunkt „Analyse vor Reset 2026-12-08“ angelegt, Hard Reset.
- Logs auf je 20.000 Zeilen gekürzt (66,9 GB frei).
- Bestätigt: Jedes Domänenkonto kommt per SSH rein. Weiterleitung 2222 am Router aus, danach `sshd` gestoppt und deaktiviert.
- `Oliver.Hihn` (ausgeschieden, AD-Konto aktiv, über `200_Extern` lokaler Admin) im AD deaktiviert.
- Admin-Prüfung per WinRM/Kerberos mit dem Domänenadmin (Netzwerkanmeldung, keine interaktive Anmeldung). Dienst `EventLog` gestoppt; `.evtx` kopiert.

- 09.12.2026: Vorfall mit GF und internem Datenschutz besprochen (telefonisch), Bewertung mit externer Datenschutzprüferin am Nachmittag. Bericht: [[Vorfall eMundo-Server 2026-12-08 Bericht]]. Antworten von Gofore und MCS stehen aus. Zeljko prüft, ob die Zertifikate aus der Ausfallzeit in der App angekommen sind. Laut Christoph hat vermutlich MCS den Server samt SSH-Weiterleitung eingerichtet.

## Nächste Schritte (Analyse)
- [x] `.evtx` mit `emundo-evtx-analyse.ps1` ausgewertet (2026-12-08): Im Zeitraum 2026-11-22 bis 2026-12-07 tausende Fehlversuche, **keine erfolgreiche Anmeldung von außen**; keine verdächtigen Dienste, keine Konto-/Gruppenänderungen. Die „Admin-Anmeldung“ 06:38 war eine Kontoprüfung von `sshd` mit falschem Kennwort. Für die Zeit davor fehlen Protokolle (zu klein, überschrieben) – eine ältere Kompromittierung ist nicht beweisbar ausgeschlossen.
- [ ] AD-Konten `test` und `user` prüfen (existieren, wurden per Passwort angegriffen): Zweck, Kennwortalter, wo genutzt – deaktivieren, wenn nicht gebraucht
- [ ] Dienst `EventLog` starten und prüfen, warum er nicht lief; Protokollgrößen erhöhen (Security z. B. 512 MB, OpenSSH/Operational 64 MB)
- [ ] Ergibt die Auswertung Hinweise auf Missbrauch: betroffene Konten zurücksetzen, Server neu aufsetzen statt bereinigen, Sparrow42/MCS einbeziehen
- [ ] Prüfpunkt „Analyse vor Reset 2026-12-08“ löschen, sobald die Analyse abgeschlossen ist (wächst auf D: des Hyper-V-Hosts, dort nur ~70 GB frei)

## SOLL / Härtung
- [ ] Gofore (Marco Reisinger, Support-Adresse in Cc) informieren: Internetzugang und `sshd` aus, Sync läuft weiter
- [ ] Bis zum Neuaufbau: `sshd` bleibt aus. Braucht Gofore vorher dringend Zugriff, nur zeitlich begrenzt über VPN und mit `AllowUsers ALKITRONIC\emundo.user` und neuem Passwort
- [ ] Passwort von `emundo.user` rotieren (lang, Bitwarden) und in der Aufgabe `sync-service` nachziehen
- [ ] Rechte von `emundo.user` auf der Freigabe `Office` auf Leserecht für `Technik\Schrauberdaten` reduzieren (besser: eigenes Dienstkonto, das nicht zur Anmeldung dient)
- [ ] Gofore: Log-Level senken (nicht jede übersprungene Datei protokollieren) und Log-Rotation einbauen; bis dahin regelmäßig kürzen oder Monitoring-Alarm auf C:
- [ ] Server ins Monitoring ([[Zabbix Testphase]]): Plattenplatz C:, Dienst `EventLog`, Alter von `sync_service_exitcode.txt` (läuft der Sync?)
- [ ] Zuständigkeit klären: Updates (letzte 2026-09-22, sehr unregelmäßig), Backup der VM, Konfiguration – alkitronic IT oder MCS
- [ ] TeamViewer auf dem Server: Wer nutzt es (vermutlich MCS-Fernwartung)? Wenn nicht nötig, deinstallieren
- [ ] Lokalen `Administrator` (Kennwort von 2021, niemand kennt es) per LAPS verwalten oder neu setzen und in Bitwarden ablegen, siehe [[Lokale Admins und LAPS]]
- [ ] Java 11.0.12 (2021) mit Gofore auf eine aktuelle LTS-Version heben
- [ ] Neu aufsetzen statt weiter flicken (Begründung: jahrelang offen erreichbar, Protokolle vor 2026-11-22 verloren, grundlegend unsicher aufgesetzt), siehe [[#Zielbild Neuaufbau]]

## Zielbild Neuaufbau
Entscheidung Kaylee (2026-12-08): Der Sync läuft künftig als **Container auf docker01**, nicht mehr als eigene Windows-VM. Gewinn: 8 GB RAM auf dem Hyper-V-Host frei, keine Windows-VM mehr zu pflegen.
- Kein Domänenmitglied: Die Anmeldung mit AD-Konten entfällt vollständig.
- Zugriff auf docker01 bekommt niemand außer IT (und höchstens MCS). **Gofore erhält keinen Zugang**, sondern liefert Updates als fertiges Container-Image (Registry oder Datei); IT spielt es ein.
- Netzlaufwerk als CIFS-Volume, **nur lesend**, auf `\\192.168.0.20\Office\Technik\Schrauberdaten`, mit eigenem Dienstkonto (nur Leserecht auf `Schrauberdaten`, keine interaktive Anmeldung).
- Zeitsteuerung im Container oder per Scheduler/Cron statt Windows-Aufgabe; Logs über Docker (Größe begrenzt), Cache (`cache.store`) als persistentes Volume.
- Ausgehend nur HTTPS zu Firebase.
- Überwachung über Zabbix: Container läuft, letzter erfolgreicher Lauf.

Mit Gofore zu klären:
- [ ] Quellpfad konfigurierbar (heute `Z:\EB\...`) und Lauf unter Linux möglich?
- [ ] Umlaute in Dateinamen (Kundennamen) mit CIFS-Mount (`iocharset=utf8`) testen
- [ ] Bereitstellung als Image (Dockerfile, Registry) und Ablauf für Updates ohne Fernzugang
- [ ] `cache.store` übernehmen, sonst lädt der Sync alles erneut nach Firebase (Free-Plan-Limit)
- [ ] Danach Windows-VM `EMUNDO-APPLICATION` abschalten und nach einer Frist löschen

## Nebenbefunde für später
Beim eMundo-Server aufgefallen, betreffen aber die ganze Umgebung:
- Domänenadmin wird interaktiv auf Servern genutzt (Profil mit Laufwerken H: bis N:) → [[Domänenadmin und Admin-Tiering]]
- Ausgeschiedene Mitarbeitende mit aktivem AD-Konto, Gruppe `200_Extern` mit Adminrechten → [[AD-Konten Bereinigung]]
