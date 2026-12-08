---
title: Lokale Admins und LAPS
datum: 2026-10-20
aktualisiert: 2026-11-23
autor: Kaylee Sachs (IT)
status: In Klärung – höchste Priorität
tags: [it-security, lokale-admins, laps, ad, gpo]
---

# Lokale Admins und LAPS

> [!summary] Kernaussage
> Alle Benutzer sind lokale Admins, es gibt ein gemeinsames lokales Admin-Konto (`sysadmin`), Windows LAPS ist nicht aktiv. Größter Hebel ist der Entzug der Adminrechte, LAPS ist danach der Notfallzugang für IT und MCS.

Herkunft: Onboarding-Notizen vom 2026-10-01, ausgelagert aus [[Offene Themen Onboarding]].

**IST:** Passwörter, besonders von Admin-Konten, werden wiederverwendet. Alle Nutzer sind lokale Admins auf ihren Geräten.

**Idee:**
- **Windows LAPS** (in Windows enthalten, kostenlos): Jedes Gerät bekommt ein eigenes, zufälliges Passwort für das lokale Admin-Konto. Es wird automatisch gewechselt und im AD gespeichert. Funktioniert mit der heutigen lokalen AD-Domäne, ohne Intune.
- Admin-Zugänge zu Geräten (Switches, NAS, USV …) jeweils mit eigenem Passwort im Passwortmanager.
- Lokale Adminrechte der Nutzer entziehen. Langfristig über Intune, vorher ggf. per Gruppenrichtlinie.

**Frage an MCS:** Wie heißt das lokale Admin-Konto auf den Clients und ist das Passwort überall gleich? → Auf Kaylees Laptop heißt es `sysadmin` (Stichprobe 2026-11-23, siehe unten). Ob das Kennwort überall gleich ist, ist offen.

**Antwort MCS (2026-11-19):** Jeder Benutzer hat selbst lokale Adminrechte. Name und Passwort eines gemeinsamen lokalen Admin-Kontos sind damit noch nicht beantwortet.

**Antworten MCS im Termin 2026-11-19** (siehe [[MCS Termin 2026-11-19]], alkiINFRA `dc` → Clients):
- [x] Adminrechte und Ersteinrichtung: alles von Hand, keine GPO.
- [x] Gemeinsames lokales Admin-Konto: Laut MCS **ja, mit demselben Kennwort wie der Domänenadmin** (Aussage im Termin; auf Kaylees Laptop am 2026-11-23 **widerlegt**, siehe Stichprobe unten). Genutzt, wenn ein MA ausscheidet, der DC down ist oder Admin-Aufgaben in Abwesenheit des MA nötig sind.
- [x] Ziel: alle lokalen Adminrechte entziehen. Markus findet das Ziel sehr gut; vorher war es unrealistisch, weil MCS sonst für alles anfahren müsste. Erster Zwischenschritt laut Markus: UAC aktivieren.
- [ ] Wofür brauchen die Benutzer die Adminrechte im Alltag? (noch nicht geklärt)

**Stichprobe 2026-11-23 (Kaylees Laptop `5CD55266CX`):**
- Eingebauter `Administrator` deaktiviert. Aktiv ist das lokale Konto **`sysadmin`** (RID 1001 = bei der Einrichtung angelegt), Mitglied der lokalen Administratoren, Kennwort gesetzt 2026-09-29 (Einrichtung des Laptops).
- Lokale Admins: `Administrator`, `sysadmin`, `Domänen-Admins`, `Kaylee.Sachs` (einzeln eingetragen, passt zu „alles von Hand“).
- `runas` an `sysadmin` mit dem Domänenadmin-Kennwort **schlägt fehl**. Die MCS-Aussage stimmt zumindest hier nicht.
- **LAPS nicht aktiv:** keine Richtlinie (Windows LAPS GPO/CSP, altes AdmPwd), altes LAPS nicht installiert. Windows LAPS ist im OS enthalten (Build 26200), Ereignis 10024 „Richtlinie deaktiviert“ stündlich.
- Computer-GPOs: nur Default Domain Policy, „PKI - Alkitronic Root CA“, „Bitwarden“.
- Computerobjekt liegt im Standardcontainer `CN=Computers` (keine OU). **Wichtig für den LAPS-Rollout:** An `CN=Computers` lassen sich keine GPOs verknüpfen. Entweder OU-Struktur für Clients anlegen und Rechner verschieben (sauber, auch für spätere GPOs) oder die LAPS-GPO an die Domäne verknüpfen und per Sicherheitsfilter auf Clients begrenzen.
- [ ] Bei MCS klären: Gibt es `sysadmin` auf allen Clients? Überall dasselbe Kennwort? Wo ist es dokumentiert? (Gleiches Kennwort überall = Seitwärtsbewegung per Pass-the-Hash auf alle Clients möglich, auch ohne Domänenadmin.)
- [ ] Prüfen, ob das `sysadmin`-Kennwort in den Altlisten steht ([[Passwort-Rotation Altlisten]])
- [ ] Stichprobe auf 2–3 weiteren Clients (älterer Rechner, Kirks neuer Rechner)
- [ ] Windows LAPS so konfigurieren, dass es das Konto `sysadmin` verwaltet (Richtlinie „Name des zu verwaltenden Administratorkontos“), statt eines neuen Kontos
  - [ ] Voraussetzungen: AD-Schema für Windows LAPS erweitern (`Update-LapsADSchema`), Leserechte auf das Kennwort nur für IT/MCS-Gruppe, Client-OU anlegen

> [!danger] Höchste Priorität
> Jeder Benutzer ist lokaler Admin, und es gibt ein gemeinsames lokales Admin-Konto (`sysadmin`), dessen Kennwort vermutlich auf allen Clients gleich ist (noch zu bestätigen). Ein einziger kompromittierter Client reicht dann, um den Hash auszulesen und sich per Pass-the-Hash auf allen anderen Clients als Admin anzumelden. Meldet sich dort irgendwann ein Domänen-Admin an, ist auch die Domäne verloren. Das ist der klassische Weg, auf dem Ransomware ein ganzes Netz übernimmt.
>
> MCS gab an, das lokale Admin-Kennwort sei identisch mit dem des Domänenadmins. Auf Kaylees Laptop trifft das **nicht** zu (2026-11-23). Für ältere Clients ist es nicht ausgeschlossen.
> - [ ] **Bald:** Kennwort des Domänenadmins ändern (lang, einzigartig, nur im Passwortmanager), mit MCS abstimmen. Weiterhin sinnvoll: Es ist mehreren Personen bekannt, steht evtl. in den Altlisten und könnte auf älteren Clients noch als lokales Kennwort dienen.
> - [ ] **Danach:** Windows LAPS für das lokale Admin-Konto einführen (eigenes Kennwort pro Gerät, im AD gespeichert). Löst auch den Notfallzugang bei ausgeschiedenen MA und DC-Ausfall.
> - [ ] UAC aktivieren (Vorschlag Markus), dann schrittweise Adminrechte entziehen. Plan siehe [[#UAC-Abfrage einschalten]].
>   - [ ] Prüfen, ob die UAC-Abfrage über TeamViewer bedienbar ist (Fernwartung MCS). TeamViewer läuft auf den Clients als Dienst, sollte also gehen. Praxistest mit MCS steht aus.
>
> **Jour Fixe 2026-11-26:** Von den Teilnehmenden als sinnvoll gesehen, Mehraufwand für MCS überschaubar (Kaylee übernimmt vor Ort viel selbst). **Freigabe durch die Geschäftsführung steht aus.** → [[Jour Fixe 2026-11-26 Protokoll]]

## Server: lokale Administratoren (Bestand 2026-12-08)
Abgefragt per WinRM (`Invoke-Command`, Gruppe S-1-5-32-544) auf allen aktiven Windows-Servern der Domäne. Überall zusätzlich der lokale `Administrator`; überall außer SAGE zusätzlich `ALKITRONIC\Domänen-Admins` (bei SAGE ebenfalls vorhanden).

| Server | Weitere Mitglieder |
|---|---|
| APPLICATION01 | `ALKITRONIC\SQLAdmin`, lokal `SQLAdmin` |
| APPLICATION02 | `ALKITRONIC\SQLAdmin`, lokal `SQLAdmin` |
| DATEV | `ALKITRONIC\datev` |
| EMUNDO | `ALKITRONIC\200_Extern` |
| FINANCE | – |
| SAGE | `ALKITRONIC\TIA.Administrator`, `ALKITRONIC\SQLAdmin`, `ALKITRONIC\sage`, `ALKITRONIC\Christian.Kreitmair`; lokal `Backoffice`, `Softfolio`, `SAGEAdministrator`, `dps.administrator` |
| SAGE-TEST | lokal `Softfolio` |
| SQL | `ALKITRONIC\Christoph.Schmid`, `ALKITRONIC\TIA.Administrator`, `ALKITRONIC\sage`, `ALKITRONIC\SQLAdmin`; lokal `Christoph.Schmid`, `SQLAdmin`, `Softfolio` |
| STARKE-DMS | lokal `reitzner` |
| TERMINAL01 | lokal `Softfolio` |
| XRM | lokal `Softfolio` |

Nicht erfasst: DC (keine lokale Gruppe), ausgeschaltete VMs (TERMINAL, TIME), DOCKER01 (Linux), Hyper-V-Host.

**Auffällig:**
- `200_Extern` ist nur auf EMUNDO Administrator.
- Domänen-Dienstkonten mit Adminrechten auf mehreren Servern: `SQLAdmin` (4 Server), `sage` und `TIA.Administrator` (SAGE, SQL). Wer eines dieser Kennwörter kennt, ist Admin auf allen diesen Servern.
- Persönliche Alltagskonten mit Serveradminrechten: `Christian.Kreitmair` (SAGE), `Christoph.Schmid` (SQL, zusätzlich als lokales Konto).
- Lokales Konto `Softfolio` auf fünf Servern (vermutlich Hersteller-/Dienstleisterzugang xRM/SAGE); ob überall dasselbe Kennwort, ist unbekannt.
- Lokales Konto `reitzner` auf STARKE-DMS (Herkunft unbekannt).

- [ ] Für jedes Konto klären: Wer nutzt es, wofür braucht es Adminrechte, ist das Kennwort bekannt/rotiert ([[Passwort-Rotation Altlisten]])?
- [ ] Dienstkonten (`SQLAdmin`, `sage`, `TIA.Administrator`) auf die Server beschränken, die sie brauchen; Kennwörter in Bitwarden
- [ ] Persönliche Konten (Kreiti, Christoph) aus den Serveradmins nehmen; falls nötig, eigene Admin-Konten (siehe [[Domänenadmin und Admin-Tiering]])
- [ ] `Softfolio` und `reitzner`: Dienstleister zuordnen, Kennwörter je Server unterschiedlich (LAPS deckt nur den eingebauten bzw. ein Konto ab)
- [ ] Windows LAPS auch für Server (lokaler `Administrator` auf jedem Server)

**Einordnung:** LAPS allein bringt wenig, solange alle Benutzer lokale Admins sind. Der größere Hebel ist der Entzug der Adminrechte. LAPS ist dann der Notfallzugang für IT und MCS.

## UAC-Abfrage einschalten

**IST (Kaylees Laptop, 2026-12-01):** `EnableLUA=1`, `ConsentPromptBehaviorAdmin=0`, `PromptOnSecureDesktop=0`. UAC ist also aktiv, erhöht die Rechte aber ohne jede Abfrage. Das Einschalten der Abfrage braucht keinen Neustart und ändert nichts an der Dateivirtualisierung.

**SOLL (GPO, Computerkonfiguration → Sicherheitsoptionen):**
- „Alle Administratoren im Administratorbestätigungsmodus ausführen“: Aktiviert
- „Verhalten der Benutzeraufforderung … für Administratoren“: **Aufforderung zur Eingabe der Anmeldeinformationen auf dem sicheren Desktop** (`ConsentPromptBehaviorAdmin=1`). Entscheidung Kaylee 2026-12-01: Kennwort eingeben zwingt zum kurzen Nachdenken, „Ja“ ist zu schnell geklickt. Die Benutzer tippen dabei ihr eigenes Kennwort, das auf dem Gerät ohnehin schon verwendet wird.
- Nach dem Rechteentzug: „Verhalten der Benutzeraufforderung … für Standardbenutzer“: Aufforderung zur Eingabe der Anmeldeinformationen auf dem sicheren Desktop (`ConsentPromptBehaviorUser=1`).
- „Zum sicheren Desktop wechseln“: Aktiviert (`PromptOnSecureDesktop=1`)

**Voraussetzung vor dem Rechteentzug: getrennte Admin-Konten (Tiering)**
In die Anmeldeabfrage auf einem Client wird **nie** der Domänenadmin eingetippt: Die Anmeldedaten liegen danach im Speicher des Clients (LSASS) und als zwischengespeicherte Anmeldung auf der Platte und können von einem kompromittierten Client abgegriffen werden.
- [ ] Eigene Client-Admin-Konten anlegen (z. B. `adm-kaylee`, eins für MCS), nur auf Clients lokale Admins, kein Zugriff auf Server/DC
- [ ] Alternativ bzw. als Notfallzugang: LAPS-verwaltetes `sysadmin` (Kennwort nur auf dem einen Gerät gültig)
- [ ] Mit MCS vereinbaren, welches Konto sie per TeamViewer eintippen
- [ ] Admin-Konten in die Gruppe „Protected Users“ aufnehmen (kein NTLM, keine zwischengespeicherte Anmeldung), vorher testen
- [ ] Prüfen, ob Credential Guard auf den Clients verfügbar/aktiv ist (hängt an der Windows-Edition)

**OU-Struktur (auch Voraussetzung für LAPS):**
- `OU=alkitronic` mit `Clients`, `Clients-Pilot`, `Server`. Server, Terminalserver und die Win7-Prüfboxen nicht nach `Clients`.
- Die GPOs „PKI - Alkitronic Root CA“ und „Bitwarden“ gelten domänenweit, gehen beim Verschieben also nicht verloren.
- MCS nimmt Rechner mit dem Domänenadmin auf, keine Rechteanpassung an der OU nötig.
- `redircmp` auf `OU=Clients` setzen, sonst landen neue Rechner weiter in `CN=Computers`. Neue Server danach von Hand nach `Server` verschieben.

**Ablauf:**
- [ ] OU-Struktur anlegen
- [ ] Kaylees Laptop nach `Clients-Pilot`, UAC-GPO verknüpfen, `gpupdate /force`
- [ ] Praxistest mit MCS über TeamViewer
- [ ] 2–3 Pilotnutzer; notieren lassen, wann die Abfrage kommt (Grundlage für den Rechteentzug)
- [ ] Mail an MCS vorbereiten (OUs, `redircmp`, UAC-GPO, Bitte um Rückmeldung zu Software mit AD-Abgleich), sobald alles geklärt ist
- [ ] `redircmp` setzen, restliche Clients in Wellen verschieben

