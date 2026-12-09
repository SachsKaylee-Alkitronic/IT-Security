---
title: Briefing Umstellung ChatGPT Marina 09.12.2026
datum: 2026-12-09
autor: Kaylee Sachs (IT)
status: Briefing
tags: [briefing, ki, claude]
---

# Briefing Umstellung ChatGPT Marina - 09.12.2026

Zeitraum/Grundlage: Ersttermin. Einladung „Umstellung ChatGPT“ von Marina Fisch, 14:00–14:30, Büro Kaylee; direkt danach 14:30–15:00 „Bitwarden onboarding“ mit Marina. Quellen: [[KI-Richtlinie]], [[Claude Team Härtung]], [[Christoph Schmid Termin 2026-11-30 Protokoll]], alkiINFRA `claude` und `chat-gpt`, Entra ID (Lokka, Stand 09.12.), Asana.

> [!summary] Auf einen Blick
> - **Marina hat noch keinen Zugang:** Sie ist nicht in der Gruppe „Claude Zugriff“. Die SSO-App „Anthropic“ und der M365-Connector sind nur dieser Gruppe zugewiesen. **Vor 14:00 aufnehmen** und Marina in die Claude-Organisation einladen.
> - **Entscheidung Copilot-Lizenz:** Marina hat eine bezahlte Lizenz „Microsoft 365 Copilot Business“. Regel seit 30.11.: eine Person, ein KI-Tool. Copilot-Lizenz nach dem Umstieg zurückgeben?
> - **ChatGPT-Daten:** Chats, die sie behalten will, aus ChatGPT exportieren; danach Konto kündigen bzw. löschen. Bezahltes Abo über Firmenkreditkarte? (laut Steckbrief Q2/26 zahlt jeder sein ChatGPT-Abo über die Firmenkreditkarte)
> - **Regeln mitgeben:** nur im Team-Konto arbeiten, Datenklassen (keine Personal- und Zugangsdaten), kein Daumen-Feedback mehr möglich, Stichtag Netzwerksperre für private KI-Anbieter 01.04.2027.
> - **Erster Nutzer aus Inside Sales:** Erfahrungen für die weiteren Umzüge mitnehmen (bezahlte ChatGPT-Abos zuerst).

## 1. Vorbereitung (vor 14:00)
- [ ] Marina in die Entra-Gruppe „Claude Zugriff“ aufnehmen (gibt Zugang zur SSO-App „Anthropic“ und zum M365-Connector) → [[Claude Team Härtung#Microsoft-365-Connector (eingerichtet 30.11.2026)]]
→ Notizen:
- [ ] Freien Platz im Team-Plan prüfen, ggf. Platz dazubuchen (Christoph ist Primary Owner, Rechnungen); Marina als „User“ einladen
→ Notizen:
- [ ] Lizenzantrag nach KI-Richtlinie: Wer hat freigegeben (Christoph)? → [[KI-Richtlinie#Entscheidungen 30.11.2026]]
→ Notizen:

## 2. Entscheidung: Copilot oder Claude
- [ ] Entscheidung: Marina wechselt auf Claude – bezahlte Copilot-Business-Lizenz zurückgeben (Copilot Basic bleibt allen)? Mit Christoph abstimmen
→ Notizen:
- [ ] Wofür nutzt Marina ChatGPT heute (Texte, Übersetzungen, Angebote, Recherche)? Geht das mit Claude?
→ Notizen:

## 3. Umzug aus ChatGPT
- [ ] Welches ChatGPT-Konto: privat/kostenlos oder bezahlt über Firmenkreditkarte? Mit Firmenadresse angelegt?
→ Notizen:
- [ ] Wichtige Chats/Prompts sichern (ChatGPT → Einstellungen → Datenkontrollen → Daten exportieren); eigene GPTs bzw. Anweisungen als Text notieren und in Claude als Projekt-Anweisungen anlegen
→ Notizen:
- [ ] Abo kündigen und Konto löschen bzw. Firmenadresse dort entfernen; Kündigung an Christoph melden (Kreditkarte)
→ Notizen:

## 4. Einrichtung Claude
- [ ] Anmeldung mit Firmenkonto über SSO (Entra) auf claude.ai und in der Desktop-App; prüfen, dass nur die alkitronic-Organisation erscheint (kein „Persönlich“-Konto)
→ Notizen:
- [ ] Microsoft 365 verbinden (Customize → Connectors): nur lesend, Antwort-Entwürfe möglich, Senden ist gesperrt
→ Notizen:
- [ ] HubSpot-Connector zeigen (Marina hat HubSpot-Zugang, CRM-Migration läuft)
→ Notizen:
- [ ] Kurz zeigen: Projekte mit Anweisungen (z. B. Angebots- oder Mailvorlagen Inside Sales), Dateien hochladen, Add-Ins in M365
→ Notizen:

## 5. Regeln
- [ ] Firmendaten nur im Team-Konto; Firmenadresse nicht für private KI-Konten
→ Notizen:
- [ ] Datenklassen: Öffentlich, Intern, Vertraulich (mit Bedacht) ja; Personaldaten, Gesundheitsdaten, Zugangsdaten nein → [[KI-Richtlinie#Entscheidungen 30.11.2026]]
→ Notizen:
- [ ] Nutzung wird alle 2 Monate geprüft (Christoph, Kaylee); erster KI-Workshop Di 12.01.2027, 14:00
→ Notizen:

# Notizen

- 

> [!warning] Intern (nicht für die Runde)
> - In [[Claude Team Härtung]] steht noch der offene Punkt „SSO-App Anthropic: Gruppe Claude Zugriff zuweisen (bisher nur Kaylee)“. Laut Entra (09.12.) ist die Gruppe „Claude Zugriff“ bereits zugewiesen und Zuweisung erforderlich ist aktiv – Punkt prüfen und ggf. als erledigt übernehmen.
> - alkiINFRA `claude` nennt 7 Nutzer; nach Marinas Aufnahme dort aktualisieren (Liste und Gruppe „Claude Zugriff“). `chat-gpt` hat noch den alten Stand aus dem Steckbrief (4 Lizenzen, Firmenkreditkarte).
> - Timebox: Bitwarden-Onboarding startet direkt um 14:30 – Einrichtung Claude ggf. dort zu Ende bringen.
> - Vault-Repo ist 68 Commits vor `origin`, fremde offene Änderungen (HubSpot-Sage Briefing, E-Mail-Sicherheit, E-Mail-Signaturen) wurden nicht mitcommittet.
