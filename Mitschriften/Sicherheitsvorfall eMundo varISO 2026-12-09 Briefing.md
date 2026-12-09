---
title: Briefing Sicherheitsvorfall eMundo-Server mit varISO 09.12.2026
datum: 2026-12-09
autor: Kaylee Sachs (IT)
status: Briefing
tags: [briefing, vorfall, emundo, datenschutz, variso]
---

# Briefing Sicherheitsvorfall eMundo-Server mit varISO - 09.12.2026

Zeitraum/Grundlage: Vorfall vom 08.12.2026 (15:00–15:30, Teams; Kreiti, Fr. Titze und Fr. Pariona-Hartings von varISO). Quellen: [[Vorfall eMundo-Server 2026-12-08 Bericht]], [[eMundo-Server]], alkiINFRA `emundo-application-server`, Mails bis 09.12.2026 mittags.
Agenda laut Einladung: Vorfall, Meldung an die Landesdatenschutzbehörde (ja/nein), weiteres Vorgehen.

> [!summary] Auf einen Blick
> - Server für den Zertifikats-Sync der App war vermutlich seit 2021 per SSH aus dem Internet erreichbar; **jedes AD-Konto** konnte sich mit Passwort anmelden, **ohne MFA**.
> - Massive Passwort-Angriffe (über 4.500 Versuche allein am 22.11.2026, auch auf echte Kontonamen).
> - Protokolle 22.11.–07.12.2026: **keine erfolgreiche Anmeldung von außen**. Davor keine Protokolle, ein früherer Zugriff ist **nicht beweisbar ausgeschlossen**.
> - Zugang seit 08.12.2026 geschlossen, verwaiste Konten deaktiviert, Sync läuft wieder.
> - **Entscheidung varISO/Datenschutz: Meldung nach Art. 33 DSGVO ja/nein?** Kenntnis am 08.12.2026 → 72-Stunden-Frist läuft voraussichtlich bis 11.12.2026. IT empfiehlt mindestens interne Dokumentation.

## 1. Was ist passiert (kurz)
- [ ] Server `EMUNDO-APPLICATION` (Windows, seit 2021) lädt stündlich Kalibrierzertifikate aus `Office\Technik\Schrauberdaten` in die alkitronic-App (Firebase). Betreut das Skript: Gofore; den Server: niemand. → [[eMundo-Server]]
→ Notizen:
- [ ] SSH über Portweiterleitung am Router für Gofore freigegeben; Server ist Domänenmitglied, daher Anmeldung mit allen AD-Konten möglich. Wer es eingerichtet hat: laut Christoph vermutlich MCS (nicht bestätigt).
→ Notizen:
- [ ] Angriffe ab 22.11.2026 03:00 (u. a. `root`, `administrator`, `test`, `user`); Kontoabfragen schon am 17. und 19.11. Festplatte lief durch Sync-Logs voll, Server hing bis 08.12.
→ Notizen:

## 2. Was war gefährdet (Grundlage für die Risikobewertung)
- [ ] Netzlaufwerke `Office` und `QM`: alle Mitarbeitenden haben Vollzugriff (Lesen, Ändern, Löschen). Ein erratenes Mitarbeiterpasswort hätte Zugriff bzw. Verschlüsselung ermöglicht.
→ Notizen:
- [ ] `Geschaeftsleitung`, `Personal`, `HR`, `Buchhaltung`: nur Abteilungsgruppen, `900_GF` und Domänen-Administrator. Risiko nur, wenn ein Passwort dieser Personen oder des Domänen-Admins erraten worden wäre (Domänen-Admin wurde angegriffen, kein Erfolg in den vorhandenen Protokollen).
→ Notizen:
- [ ] Auf `Office`/`QM` liegen Passwörter in Dateien → Folgezugänge möglich. Ablösung durch Bitwarden und Rotation laufen.
→ Notizen:
- [ ] Frage an varISO: Welche Kategorien personenbezogener Daten liegen auf `Office`/`QM` (z. B. Kundendaten, Mitarbeiterdaten)? IT kann den Inhalt nicht abschließend bewerten.
→ Notizen:

## 3. Meldung an die Aufsichtsbehörde
- [ ] Entscheidung: Meldung nach Art. 33 DSGVO – ja / nein / vorsorglich vorläufig (Art. 33 Abs. 4)?
→ Notizen:
- [ ] Bewertung IT: kein Nachweis eines Zugriffs auf personenbezogene Daten; Möglichkeit bestand, Zeitraum vor 22.11. nicht prüfbar.
→ Notizen:
- [ ] Frist: Kenntnis am 08.12.2026 (Analyse am Nachmittag) → Ende der 72 Stunden voraussichtlich 11.12.2026. Genaue Zeit festhalten.
→ Notizen:
- [ ] Wer meldet, wer liefert welche Angaben zu (IT: technische Beschreibung, Maßnahmen; Bericht liegt vor)?
→ Notizen:
- [ ] Interne Dokumentation (Art. 33 Abs. 5): Vorfallsbericht vom 08.12. als Grundlage ausreichend, oder Formular von varISO?
→ Notizen:

## 4. Maßnahmen und weiteres Vorgehen
- [ ] Erledigt 08.12.: Portweiterleitung aus, SSH-Dienst aus, AD-Konten des ehemaligen Mitarbeiters (Adminrechte auf dem Server), `test`, `user` deaktiviert; SharePoint-Adminrollen am Empfangskonto entzogen; Protokolle gesichert und ausgewertet. Gofore am 08.12. informiert.
→ Notizen:
- [ ] Geplant: Neuaufbau des Syncs als Container auf docker01 (kein Domänenmitglied, kein Fernzugang für Gofore, nur Leserecht auf `Schrauberdaten`). Freigabe GF steht aus.
→ Notizen:
- [ ] Offen: Zuständigkeit für den Server (IT oder MCS), Passwort `emundo.user` rotieren, Rechte reduzieren, Monitoring.
→ Notizen:
- [ ] Nebenbefund: Konto `gofore2` ist globaler Administrator im Microsoft-365-Mandanten. Laut Andi gehört es zum Gofore-KI-Projekt (Fiete, Dennis) und soll bis zur Übergabe des Azure-Workshops bleiben. Frage an varISO: Ist das datenschutzrechtlich abgedeckt (AV-Vertrag mit Gofore)?
→ Notizen:
- [ ] Nebenbefunde mit Datenschutzbezug: ausgeschiedene Mitarbeitende behalten AD-Konten (Offboarding mit HR fehlt); Domänen-Admin im Alltag genutzt. → [[AD-Konten Bereinigung]], [[Domänenadmin und Admin-Tiering]]
→ Notizen:
- [ ] Hinweis Cyber-Versicherung: Angaben im Fragebogen (Fernzugänge, MFA, Adminkonten) müssen den tatsächlichen Stand wiedergeben. → [[Cyber-Versicherung]]
→ Notizen:

## 5. Falls Zeit: BEO-Vorfall
- [ ] Separater Vorfall beim Dienstleister BEO (Sanktionsprüfung/Präferenz, SaaS), Information von BEO am 03.12.2026. Kreiti hat am 09.12. bei BEO nachgefragt, welche Daten abgeflossen sind und welche Nutzerkonten wir haben (nach unserem Stand zwei). Stand der Meldung klären.
→ Notizen:

# Notizen

- 

> [!warning] Intern (nicht für die Runde)
> - alkiINFRA `emundo-application-server` ist teils überholt: TODO „Anmeldung lokaler Administrator 22.11. 06:38 klären“ – laut Protokollauswertung war das eine Kontoprüfung von `sshd` mit falschem Kennwort; TODO „Gofore informieren“ ist per Mail vom 08.12. erledigt. Nach dem Termin nachziehen.
> - Vault: drei fremde offene Änderungen und zwei ungetrackte Anhänge (HubSpot-Sage) nicht mitcommittet.
