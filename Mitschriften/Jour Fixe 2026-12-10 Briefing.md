---
title: Briefing IT Jour Fixe 10.12.2026
datum: 2026-12-10
autor: Kaylee Sachs (IT)
status: Briefing
tags: [briefing, jour-fixe]
---

# Briefing IT Jour Fixe - 10.12.2026

Zeitraum/Grundlage: seit dem letzten Jour Fixe am 03.12.2026 ([[Jour Fixe 2026-12-03 Protokoll]]). Quellen: Commits im IT-Security-Vault (49 seit 03.12.), alkiINFRA-Änderungen (41 Einträge: 7 neu, 32 geändert, 2 umbenannt) und offene ISSUEs, Asana (offene Aufgaben), Kalender, [[Vorfall eMundo-Server 2026-12-08 Bericht]], [[Sicherheitsvorfall eMundo varISO 2026-12-09 Briefing]], [[Sparrow42 2026-12-07 Protokoll]], [[Telefon KI Andi 2026-12-10 Protokoll]], [[Umstellung ChatGPT Marina 2026-12-09 Briefing]].

Termin: 13:00–13:30, Teams. Eingeladen: Andi, Christoph, Alex, Kaylee.

> [!summary] Auf einen Blick
> - **Sicherheitsvorfall eMundo-Server:** Der Server war vermutlich seit 2021 per SSH aus dem Internet erreichbar, jede Firmenanmeldung funktionierte ohne MFA, über 4.500 Angriffe allein am 22.11. Kein Nachweis eines Einbruchs, aber für die Zeit vor dem 22.11. nicht ausschließbar. Zugang seit 08.12. zu. **Meldung nach Art. 33 DSGVO: Frist endet voraussichtlich morgen, 11.12.** Ergebnis der Bewertung mit varISO ist im Vault nicht dokumentiert.
> - **Alle Zugänge aus dem Internet ins Firmennetz sind jetzt abgeschaltet** (7 Portweiterleitungen, u. a. iLO des Hyper-V-Hosts, CAS, XRM, NAS). Zwei Server (CAS, XRM) haben **seit über einem Jahr keine Sicherheitsupdates** bekommen.
> - **Adminrechte in Microsoft 365 zu breit:** Externe Firmen (Power Partners, Pax8, MCS) können sich über Partnerbeziehungen selbst Global Admin geben; ein Gofore-Konto ist Global Admin; zwei MCS-Adminkonten ohne bzw. mit ausgenommener MFA.
> - **Freigaben vom 03.12. laufen an:** Zabbix-Test läuft seit 07.12. (endet ca. 12.12.), Lokale Admins: Bestandsaufnahme Server fertig, Backup: weiter keine Antwort von MCS.
> - **Entscheidungen:** Neuaufbau des Zertifikats-Syncs freigeben, Zuständigkeit für Server ohne Betreuer, Teilnahme an der Sparrow42-Angebotsbesprechung.

## 1. Sicherheitsvorfall eMundo-Server (Entscheidungen)
- [ ] **Meldung an die Aufsichtsbehörde (Art. 33 DSGVO):** Was hat die Bewertung mit varISO am 09.12. ergeben? Kenntnis am 08.12. → 72 Stunden enden voraussichtlich **morgen, 11.12.** Wer meldet bzw. dokumentiert? → [[Vorfall eMundo-Server 2026-12-08 Bericht]]
→ Notizen:
- [ ] Kurzstand: Zugang geschlossen, verwaiste Konten (`test`, `user`, ehemaliger Mitarbeiter mit Adminrechten) deaktiviert, Zertifikats-Sync in die App läuft wieder (stand vom 22.11. bis 08.12. still). Offen: Antworten von Gofore und MCS; Zeljko prüft, ob die Zertifikate aus der Ausfallzeit in der App angekommen sind. → [[eMundo-Server]]
→ Notizen:
- [ ] Entscheidung: **Neuaufbau des Syncs** als Container auf dem vorhandenen Docker-Server freigeben (kein Windows-Server mehr, kein Domänenmitglied, kein Fernzugang für Gofore, Updates liefert Gofore als fertiges Paket)? Bis dahin braucht Gofore laut Marco einen eingeschränkten Zugang (VPN oder feste IPs).
→ Notizen:
- [ ] Entscheidung: **Wer ist für solche Server zuständig** (Updates, Backup, Überwachung)? Beim eMundo-Server war es niemand; Gofore pflegt nur das Skript. IT oder MCS?
→ Notizen:
- [ ] Was gefährdet war: Netzlaufwerke `Office` und `QM` (alle Mitarbeitenden haben Vollzugriff), dort liegen auch Passwörter in Dateien. Ablösung durch Bitwarden und Rotation laufen.
→ Notizen:

## 2. Internet-Zugänge ins Firmennetz geschlossen
- [ ] Alle **7 Portweiterleitungen** im Router sind seit 09.12. deaktiviert: iLO (Fernwartung des Hyper-V-Hosts, laut MCS nur temporär gedacht und vergessen, seit 03.12. zu, Passwort rotiert), eMundo-SSH, CAS, XRM, NAS, alte Telefonanlage. → alkiINFRA `router`
→ Notizen:
- [ ] Anlass CAS/XRM: aktuelle IIS-/.NET-Lücken (Microsoft-Updates vom 08.12.). **CAS-Server und XRM-Server haben laut eigener Prüfung seit 31.10.2025 kein Sicherheitsupdate bekommen.** Wer spielt Updates ein (vermutlich MCS, zu klären)? Auf Applications-Server 2 ist die Festplatte voll.
→ Notizen:
- [ ] Frage an die Runde: **Braucht jemand XRM (Webportal/Mobile) oder CAS von außen?** Wenn ja: erst nach Updates und nur eingeschränkt (VPN) wieder öffnen.
→ Notizen:
- [ ] **VPN-Zugänge:** 64 Einträge im Router, für etwa 13 aktive gibt es keinen aktiven Mitarbeiter mehr in Microsoft 365. Abgleich mit Christoph heute 10:30 (Ergebnis noch nicht dokumentiert). → alkiINFRA `vpn`
→ Notizen:
- [ ] Hinweis: Das Wildcard-Zertifikat `*.alkitronic.com` läuft am **13.01.2027** ab; Verlängerung über PSW Group, Mails gehen an Markus (MCS).
→ Notizen:

## 3. Adminrechte Microsoft 365 und AD
- [ ] **Partnerbeziehungen:** Power Partners AG (u. a. für „All Users“ und „Everybody“), Pax8 und MCS haben Adminrollen im Mandanten, MCS und Power Partners können sich selbst Global Admin geben. Frage an Alex: **Wer ist Power Partners / Pax8** (Lizenzlieferant)? Passt zum Thema Lizenzen über Drittanbieter. Beziehungen ohne Bedarf beenden.
→ Notizen:
- [ ] Konto `gofore2@` ist **Global Administrator** und aktiv genutzt, Zweck unbekannt. Gofore fragen, Rolle reduzieren (wer fragt: Andi?).
→ Notizen:
- [ ] MCS-Konten: `admin@` ist von der MFA-Pflicht ausgenommen, `mcs@` hat keine MFA. Zielbild: `mcs@` wird das Arbeitskonto von MCS mit MFA, `admin@` nur noch Notfallkonto von alkitronic. Umsetzung mit MCS. → [[Domänenadmin und Admin-Tiering]]
→ Notizen:
- [ ] Info Andi: SharePoint-Adminrollen werden wie besprochen entzogen; offen, ob Teams-, Gruppen- und Gastadmin nötig sind.
→ Notizen:
- [ ] Domänenadmin wird als Alltagskonto genutzt (auch interaktiv auf Servern). SOLL: persönliche Admin-Konten, Kennwort des Domänenadmins ändern, mit MCS abstimmen.
→ Notizen:

## 4. Umsetzung der Freigaben vom 03.12.
- [ ] **Monitoring (Zabbix):** Testphase läuft seit 07.12., Alarme kommen in Teams an. Test endet ca. 12.12., danach Entscheidung Cloud oder eigener Server. AVV mit Zabbix noch nicht geklärt (Kreiti). → [[Zabbix Testphase]]
→ Notizen:
- [ ] **Lokale Adminrechte:** Bestand der Server-Admins erhoben (08.12.). Pilot der UAC-Abfrage noch nicht gestartet (OU-Struktur fehlt), Praxistest mit MCS über TeamViewer steht aus. → [[Lokale Admins und LAPS]]
→ Notizen:
- [ ] **Backup:** Keine Bewegung. Antwort von Hans (MCS) zu Rhythmus/Aufbewahrung seit 23.11. offen; Backup unverschlüsselt, Cloud-Kopie löschbar, Backup-NAS fast voll (Asana, fällig 31.12.). → [[Backup und Notfallplan]]
→ Notizen:
- [ ] **CyberRisikoCheck:** MCS am 03.12. eingeladen, Rückmeldung offen. Haupttermin 09.03.2027. → [[CyberRisikoCheck]]
→ Notizen:

## 5. Sparrow42, KI, Customer Service
- [ ] **Sparrow42** (Erstgespräch 07.12.): Begleitung bis ca. 98 % der Lücken geschlossen, Start nach dem CyberRisikoCheck. Schriftliches Angebot kommt. **Alex entscheidet final.** Entscheidung: Wer nimmt an der Angebotsbesprechung teil, Kreiti oder Christoph? → [[Sparrow42 2026-12-07 Protokoll]]
→ Notizen:
- [ ] **KI:** Umfrage im Team-Meeting am 07.12. (Ergebnis nicht dokumentiert). Erste Umstellung ChatGPT → Claude mit Marina am 09.12. Erster KI-Workshop Di 12.01.2027, Netzwerksperre private KI-Anbieter ab 01.04.2027. → [[KI-Richtlinie]]
→ Notizen:
- [ ] **Telefon-KI** (heute mit Andi): Pilot beim go!Institut, läuft komplett beim Anbieter, AVV liegt vor. IT prüft zuerst AVV und Unterlagen, für eine Anbindung an eigene Systeme fehlt in den nächsten 1–2 Monaten die Kapazität. Keine geschützten Informationen (z. B. Ersatzteillisten) für die KI. → [[Telefon-KI]]
→ Notizen:
- [ ] **Support-Postfach:** Umstellung auf Delegation, Andis Test erfolgreich. Heute 14:30 Feinschliff (Gesendete Mails doppelt, Absenderauswahl).
→ Notizen:

## 6. Offen vom 03.12. (kurz)
- [ ] Microsoft-Lizenzen über Drittanbieter: Infos von Alex? (Wichtig für Lizenzbereinigung und Intune.)
→ Notizen:
- [ ] Norizon: Kauf freigegeben? Vorher klären: Betrieb, Updates, Datenhaltung, KI-Anbieter.
→ Notizen:
- [ ] Cyberversicherung und Priorisierung OKR-Projekte Customer Service: weiter offen.
→ Notizen:

# Notizen

- 

# Liegen geblieben

| Thema | Offen | Wer |
|---|---|---|
| Backup | Rhythmus, Aufbewahrung, Verschlüsselung, unveränderbare Cloud-Kopie; Mail an Hans seit 23.11. unbeantwortet; Backup-NAS fast voll (fällig 31.12.) | Hans (MCS) / Kaylee |
| NAS | Standard-Admin mit schwachem Passwort noch aktiv und überall verwendet | MCS |
| UAC / Lokale Admins | OU-Struktur, Pilot auf Kaylees Laptop, Praxistest über TeamViewer | Kaylee / MCS |
| Microsoft-Lizenzen | Infos zur Lizenzierung über Drittanbieter | Alex |
| Intune | Vorhandene Lizenzen und Kosten der Umstellung prüfen | Kaylee |
| Norizon | Betrieb, Updates im Fair-Use-Rahmen, Datenhaltung, KI-Anbieter vor der Kaufentscheidung | Kaylee / Andi |
| Auftragsabwicklung | Digitalisierung beim nächsten OKR ansprechen | Andi |
| Klingelanlage | Anruf in Teams ohne Ton, Türöffner ungetestet | MCS (Hans) |
| Bitdefender | Keine Bearbeitungsrechte für die IT auf die Richtlinien; am 08.12. bei MCS angefragt | MCS |
| Starke DMS | Server startet für Updates während der Arbeitszeit neu; Ticket bei Reitzner offen | MCS / Kaylee |
| HubSpot–Sage | Schätzung bei Softfolio, Vorgabe „kein Zugriff aus dem Internet auf Sage“ | Kaylee / Inside Sales |
| Vollnhals | Datenaustausch über SharePoint mit Phil klären (Asana, fällig 02.12.) | Kaylee / Phil |
| AVVs | Zabbix, FDI, Logisoft, Bewertung „MCS hält AVV für nicht nötig“ | Kreiti |
| Gofore | Kopie des Sync-Codes anfordern; Abschluss Gofore-Projekt | Kaylee / Andi |

> [!warning] Intern (nicht für die Runde)
> - Vault-Repo ist **75 Commits vor `origin`** (nicht gepusht). Uncommittete Änderungen: E-Mail-Signaturen, SPF/DKIM/DMARC, HubSpot-Sage-Briefing, Kopfzeile im eMundo-Bericht (Ablageort Doku Datenschutzverletzung); untracked: `Skripte/Check-NemesIIS.ps1`, Anhänge HubSpot-Sage.
> - Zabbix: Echte Daten (docker01) sind schon angebunden, obwohl der AVV offen ist; Region der Cloud-Node prüfen (vorausgewählt war N. Virginia statt Frankfurt).
> - Asana überfällig u. a.: „KRITISCH: Portweiterleitungen im LANCOM prüfen“ (fällig heute, laut alkiINFRA erledigt → abschließen), „KI Richtlinien / Härtung“ (07.12.), Cyberversicherung (26.11.).
