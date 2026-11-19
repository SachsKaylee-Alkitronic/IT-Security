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

**Frage an MCS:** Wie heißt das lokale Admin-Konto auf den Clients und ist das Passwort überall gleich?

**Antwort MCS (2026-11-19):** Jeder Benutzer hat selbst lokale Adminrechte. Name und Passwort eines gemeinsamen lokalen Admin-Kontos sind damit noch nicht beantwortet.

**Noch offen an MCS:**
- [ ] Wie bekommen die Benutzer die Adminrechte: per GPO (z. B. „Domänen-Benutzer“ in der lokalen Gruppe Administratoren) oder pro Gerät von Hand?
- [ ] Gibt es zusätzlich ein aktives lokales Admin-Konto (eingebauter Administrator oder eigenes Konto), mit dem MCS arbeitet? Wenn ja: Name, und ist das Passwort überall gleich?
- [ ] Wofür brauchen die Benutzer die Adminrechte im Alltag (Software-Installationen, bestimmte Programme, Treiber)? Das ist die Liste, die vor dem Entzug gelöst werden muss.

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

Damit gibt es eine Kopie außer Haus (C2). **Noch offen an MCS:**
- [ ] Wie oft wird gesichert, wie lange aufbewahrt (lokal und in C2)?
- [ ] Ist die C2-Kopie unveränderbar (Immutable/WORM) bzw. versioniert, sodass Ransomware oder ein kompromittiertes NAS-Konto sie nicht löschen kann?
- [ ] Wer hat die Zugangsdaten zur NAS, zum C2-Konto und den Verschlüsselungsschlüssel von Hyper Backup? Ohne Schlüssel ist die Cloud-Kopie wertlos → in den Passwortmanager/Notfalltresor.
- [ ] Welche Rechte hat das Konto, mit dem ABB auf den Hyper-V-Host zugreift? Ist die NAS vom übrigen Netz bzw. von der Domäne getrennt?
- [ ] Werden Fehler gemeldet, und an wen?
- [ ] Wann wurde zuletzt eine Wiederherstellung getestet (einzelne VM, Datei, aus C2)?
- [ ] Ist die NAS die `nas01` (192.168.0.66)?
- [ ] Was ist die Vollnhals-NAS, und wer ist dafür zuständig?
- [ ] Was ist mit Daten außerhalb der VMs (M365/SharePoint/OneDrive/Exchange)?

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
