---
title: Offene Themen aus dem Onboarding
datum: 2026-10-20
autor: Kaylee Sachs (IT)
status: Backlog
tags: [it-security, backlog]
---

# Offene Themen aus dem Onboarding

Quelle: eigene Notizen „Aufgefallene Probleme oder Impulse“ vom 2026-10-01. Hier ist festgehalten, was davon schon eine eigene Notiz hat und was neu ist.

## Übersicht

| # | Thema | Stand im Vault | Notiz |
|---|---|---|---|
| 1 | Passwortmanager | Entschieden (Bitwarden) | [[Passwort Manager]] |
| 1a | Lokale Admin-Passwörter pro Gerät | **Neu** | unten |
| 2 | Berechtigungen auf Netzlaufwerken | **Neu** | unten |
| 3 | Zugriffe auditieren | **Neu** | unten, gehört zu 2 |
| 4 | Scam-Mails und Fake-Webshops im Namen der Firma | **Neu** | unten |
| 5 | Notfallplan, Desasterplan, Backup | **Neu** (nur USV und Notfallkonto bisher) | unten, [[USV Stromversorgung]] |
| 6 | Monitoring | In Arbeit | [[Monitoring]] |
| 7 | KI-Nutzung (private ChatGPT-Konten) | Teilweise (nur Claude) | [[Claude Team Härtung]], [[Claude Wissensdatenbank]] |
| 8 | Privatgeräte im Firmen-WLAN | **Neu** | unten |
| 9 | MDM, auch andere Anbieter als Microsoft | Teilweise (Intune als Ziel) | [[M365 Lizenzbereinigung]] |

---

## 1a. Lokale Admin-Passwörter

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
> - [ ] UAC aktivieren (Vorschlag Markus), dann schrittweise Adminrechte entziehen.

**Einordnung:** LAPS allein bringt wenig, solange alle Benutzer lokale Admins sind. Der größere Hebel ist der Entzug der Adminrechte. LAPS ist dann der Notfallzugang für IT und MCS.

## 2. Berechtigungen auf Netzlaufwerken

**IST:** Vermutlich hat jeder Zugriff auf alle Laufwerke, zumindest auf alles innerhalb eines Laufwerks. Privatgeräte werden teilweise angeschlossen (siehe 8). Ein einzelnes infiziertes Gerät kann so per Ransomware alle Freigaben verschlüsseln.

**Idee:**
- Erst aufnehmen: Welche Freigaben gibt es, auf welchem Server, wer hat welche Rechte?
- Berechtigungskonzept nach Abteilung: AD-Gruppe pro Abteilung und Zugriffsstufe (Lesen / Ändern), Rechte nur an Gruppen, nie an einzelne Personen.
- Transparenz erhalten: Ein gemeinsames Laufwerk für alle bleibt möglich, aber sensible Bereiche (Personal, Rechnungswesen, Geschäftsführung) werden getrennt.
- Ändern mit MCS planen und vorher ankündigen, sonst fehlen am nächsten Morgen Zugriffe.

## 3. Zugriffe auditieren

**Ziel:** Nachvollziehen können, wer wann auf welche Daten zugegriffen oder sie gelöscht hat, und Anmeldungen von Admin-Konten sehen.

**Idee:**
- Windows-Überwachung (Dateisystem-Audit, Anmeldeereignisse) gezielt für sensible Freigaben aktivieren.
- Die Ereignisse zentral sammeln, z. B. über das [[Monitoring]] oder Defender.
- M365: Prüfen, ob das Microsoft-Purview-Überwachungsprotokoll aktiv ist.
- Sinnvoll erst nach 2, sonst sind die Protokolle voll von Zugriffen, die eigentlich gar nicht erlaubt sein sollten.

## 4. Scam-Mails und Fake-Webshops

**IST:** Es werden Scam-Mails im Namen der Firma verschickt. Es gibt Webshop-Scams.

Zwei verschiedene Probleme:

1. **Mails mit unserer echten Absenderdomain (Spoofing):** Dagegen helfen **SPF, DKIM und DMARC**. Das sind DNS-Einträge, keine Lizenzfrage. Ziel ist am Ende DMARC `p=reject`. Erst prüfen, welche Dienste in unserem Namen Mails schicken (M365, HubSpot, Webshop, Newsletter …), sonst landen deren Mails im Spam.
2. **Ähnliche Domains und gefälschte Shops:** Lassen sich technisch nicht verhindern. Möglich sind: auffällige Tippfehler-Domains selbst registrieren, Fake-Shops beim Hoster/Registrar melden, auf der eigenen Website und gegenüber Kunden auf die echte Domain hinweisen.

**Microsoft-Lizenz:** Für **eingehende** Phishing-Mails (z. B. Mails, die sich als Geschäftsführung ausgeben) gibt es *Defender for Office 365 Plan 1* mit Schutz vor Identitätswechsel und Safe Links. Das ist in **Business Premium** enthalten, in Office 365 E3 nicht. Passt zur geplanten Umstellung in [[M365 Lizenzbereinigung]]. Gegen Mails, die Fremde von fremden Servern verschicken, hilft nur DMARC.

**Erster Schritt:** Aktuellen SPF-/DMARC-Eintrag der Domain prüfen (z. B. `nslookup -type=txt _dmarc.alkitronic.com`).

## 5. Notfallplan und Desasterplan

**IST:** Es gibt einen Notfallplan. Er ist sehr allgemein, ob er befolgt wird, ist fraglich.

**SOLL:**
- **Grundsatz:** Kein Lösegeld bei Ransomware. Schriftlich festhalten und von der Geschäftsführung bestätigen lassen.
- **Aushang (physisch):** Eine Seite für alle Mitarbeitenden: Was tun bei Verdacht (Gerät vom Netz, nicht ausschalten, wen anrufen). Vorlage: IT-Notfallkarte des BSI.
- **Notfallplan für IT/GF:** Wer entscheidet, wer wird informiert (MCS, Versicherung, Datenschutz, ggf. Polizei), Telefonnummern auf Papier, weil Teams und Mail dann ggf. nicht gehen.
- **Desasterplan „alles weg“:** Was brauchen wir in welcher Reihenfolge wieder (SAGE, Mail, DATEV …)? Wie lange dauert das? Ist das mit den Backups überhaupt möglich?
- **Backups:** Grundlage für alles. Mindestens eine Kopie offline oder unveränderbar, damit Ransomware sie nicht mitverschlüsselt. Wiederherstellung regelmäßig testen.
- Notfallzugänge offline (siehe [[Passwort Manager]], KeePassXC im Tresor).

**Antwort MCS (Mail, 2026-11-19), siehe alkiINFRA `hyper-v/Backup`:**
1. Active Backup for Business auf der Backup-NAS sichert die VMs direkt über den Hyper-V-Host.
2. Hyper Backup kopiert die Sicherung danach verschlüsselt in die Synology C2 Cloud.
3. Zusätzlich wird das Backup der Vollnhals-NAS über VPN auf unsere NAS gesichert.

Damit gibt es eine Kopie außer Haus (C2). **Antworten MCS im Termin 2026-11-19** (alkiINFRA `hyper-v/Backup`):
- [x] Backup-NAS ist `nas01` (192.168.0.66). Hyper-V pusht zur NAS.
- [x] C2-Kopie ist **nicht** schreibgeschützt. Die NAS hat in C2 keine Löschrechte, Zugangsdaten zu C2 hat nur MCS (gutes Kennwort + 2FA).
- [x] NAS-Zugangsdaten liegen in Bitwarden. **Das Backup ist unverschlüsselt** (widerspricht der Mail: „verschlüsselt in die C2 Cloud“).
- [x] Fehlgeschlagene Backups werden an MCS gemeldet.
- [x] Vollständige Desaster-Wiederherstellung wurde getestet. Neuer Test sinnvoll → 2027 Q2/Q3.
- [x] M365 wird gesichert, inkl. Sicherung pro Postfach, ca. 2 TB.
- [ ] Wie oft wird gesichert, wie lange aufbewahrt? → Hans fragen. → 2026-11-23 per Mail an Hans (MCS) gefragt, Antwort ausstehend.
- [ ] Was ist die Vollnhals-NAS, und wer ist dafür zuständig?
- [ ] Wie und wohin wird M365 gesichert?

**Einordnung / Folgepunkte:**
- [ ] **Verschlüsselung klären:** Mail und Termin widersprechen sich. Ist die C2-Kopie unverschlüsselt, liegen alle Firmendaten (inkl. Personal- und Finanzdaten) im Klartext beim Cloudanbieter. Hyper-Backup-Verschlüsselung (clientseitig) aktivieren, Schlüssel in den Notfalltresor.
- [ ] **Löschschutz:** Das Risiko liegt jetzt beim C2-Konto von MCS. Ein gekapertes MCS-Konto könnte die Cloud-Kopie löschen. Prüfen, ob C2 Storage unveränderbare Sicherungen (Immutable Backup) für unseren Tarif anbietet.

**Prüfen:** Gibt es eine Cyber-Versicherung? Die hat oft eigene Vorgaben und eine Notfall-Hotline.

## 7. KI-Nutzung

**IST:** Es werden private und kostenlose ChatGPT-Konten genutzt (siehe alkiINFRA `chat-gpt`). Wunsch nach Copilot, Claude und ChatGPT ist in der Firma da.

Claude ist über den Team-Plan geregelt. Offen ist der Rahmen für alles andere:
- **KI-Richtlinie:** Welche Tools sind freigegeben, welche Daten dürfen hinein, private Konten für Firmendaten verboten.
- **Welches Tool wofür:** Copilot für Arbeit in M365 (Outlook, Teams, Word, Excel), Claude für Texte, Analyse, Code. Klären, ob ChatGPT dann noch nötig ist oder ersetzt wird.
- **Schulung:** Der EU AI Act verlangt seit Februar 2025 ausreichende KI-Kompetenz der Mitarbeitenden, die KI einsetzen. Eine kurze Schulung mit der Richtlinie deckt das ab.

## 8. Privatgeräte im Firmen-WLAN

**IST:**
- Drei WLANs: `alkitronic` (Firma), `alkitronic-crew` (für Privatgeräte gedacht, hat aber Zugriff auf die Netzlaufwerke), `alkitronic-gast` (Gäste).
- Im Crew-WLAN vergibt offenbar nicht der DC die Adressen (siehe alkiINFRA `dc` → DHCP).
- Privatgeräte im Netz, z. B. Boomboxen mit chinesischer Firmware.
- In der Werkstatt werden private Handys und PCs angeschlossen, weil so die QA-Fotos erstellt werden.

**SOLL:**
- `alkitronic-crew` abschaffen. Privatgeräte, wenn überhaupt, ins Gast-WLAN: nur Internet, Geräte untereinander isoliert.
- `alkitronic` nur für Firmengeräte. Später Anmeldung per Zertifikat statt gemeinsamem WLAN-Passwort (braucht Intune bzw. AD CS).
- Firmenhandys müssen nicht ins Firmen-WLAN, Gast oder ein eigenes Netz reicht.
- **QA-Fotos:** Firmengerät für die Werkstatt (z. B. ein Tablet oder Handy) mit Upload direkt nach SharePoint/OneDrive. Erst danach Privatgeräte verbieten, sonst steht der Prozess.
- Vorher mit MCS klären: Was hängt alles im Crew-WLAN? Wer wäre betroffen?
  - Antwort MCS (2026-11-19): Wild gemischt. Das Crew-WLAN ist eigentlich für Privatgeräte der MA gedacht, daran hält sich aber niemand. Wird irgendwann abgeschafft. → Geräte selbst erfassen (z. B. über die DHCP-Leases im Crew-WLAN).

## 9. MDM

**Stand:** Intune ist das langfristige Ziel (nach AD/Entra-Sync und Business Premium). Intune ist in Business Premium bereits enthalten.

**Impuls der GF:** Auch andere Anbieter als Microsoft prüfen.

**Für den Vergleich:**
- Andere Anbieter kosten zusätzlich, Intune ist mit Business Premium schon bezahlt.
- Kandidaten z. B. baramundi (deutscher Anbieter), Matrix42, NinjaOne, ManageEngine Endpoint Central.
- Kriterien: Windows und Handys, Softwareverteilung und Updates, Zusammenspiel mit Entra (Bedingter Zugriff), Hosting/Datenstandort, Aufwand für eine Person plus MCS, Erfahrung von MCS mit dem Produkt.
- Recherche vom 2026-11-18: [[MDM Anbietervergleich]]

---

## Vorschlag Reihenfolge

1. **Schnell und günstig:** DMARC/SPF prüfen (4), Fragen zu Backup und lokalem Admin an MCS (5, 1a), Aushang Notfallkarte (5), KI-Richtlinie (7).
2. **Nach dem Passwortmanager:** Windows LAPS (1a), WLAN-Umbau inkl. Firmengerät für QA-Fotos (8).
3. **Größer:** Berechtigungskonzept Laufwerke (2) mit Audit (3), Desasterplan (5).
4. **Mit der Lizenzumstellung:** Defender for Office 365 (4), MDM-Entscheidung (9).
