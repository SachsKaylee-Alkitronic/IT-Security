---
title: KI-Richtlinie
datum: 2026-10-20
aktualisiert: 2026-11-30
autor: Kaylee Sachs (IT)
status: Planung – Entscheidungen 30.11., Freigabe durch Andreas Breu offen
tags: [it-security, ki, richtlinie, ai-act, schulung]
---

# KI-Richtlinie

Herkunft: Onboarding-Notizen vom 2026-10-01, ausgelagert aus [[Offene Themen Onboarding]]. Siehe auch [[Claude Team Härtung]], [[Claude Wissensdatenbank]].

**IST:** Es werden private und kostenlose ChatGPT-Konten genutzt (siehe alkiINFRA `chat-gpt`). Wunsch nach Copilot, Claude und ChatGPT ist in der Firma da.

Claude ist über den Team-Plan geregelt. Offen ist der Rahmen für alles andere:
- **KI-Richtlinie:** Welche Tools sind freigegeben, welche Daten dürfen hinein, private Konten für Firmendaten verboten.
- **Welches Tool wofür:** Copilot für Arbeit in M365 (Outlook, Teams, Word, Excel), Claude für Texte, Analyse, Code. Klären, ob ChatGPT dann noch nötig ist oder ersetzt wird.
- **Schulung:** Der EU AI Act verlangt seit Februar 2025 ausreichende KI-Kompetenz der Mitarbeitenden, die KI einsetzen. Eine kurze Schulung mit der Richtlinie deckt das ab.

## Jour Fixe 2026-11-26: KI-Lizenzen

Anlass: Jenny möchte Copilot. → [[Jour Fixe 2026-11-26 Protokoll]]
- KI-Nutzung muss **auditierbar** sein (Christoph: ungenutzte Lizenzen kosten ein paar hundert Euro umsonst). Abos für jeden sind zu teuer.
- Copilot-Nutzung wirkt konstant, weil die meisten mit Copilot Free arbeiten (Andi).
- Ideen: API-Abrechnung nach Verbrauch (Kaylee), KI-Anbieter aus Deutschland/EU prüfen (Andi).
- Problem: Viele verschiedene KI-Anbieter im Einsatz, niemand kennt deren Datenschutzbedingungen. Das Verbot, Firmendaten in z. B. ChatGPT einzufügen, wird nicht eingehalten.
- [ ] Voraussetzungen und Antragsweg für KI-Lizenzen festlegen
→ 30.11.: Lizenzen werden beantragt, eine Person bekommt ein KI-Tool (Copilot oder Claude), siehe unten
- [ ] Übersicht der genutzten KI-Anbieter mit Datenschutzbedingungen

## Entscheidungen 30.11.2026

Aus dem [[Christoph Schmid Termin 2026-11-30 Protokoll|Termin mit Christoph 30.11.]]:

- **Freigegebene Tools:** Claude (Team-Konto) und Copilot. **Eine Person, ein KI-Tool:** entweder Copilot oder Claude, nicht beides. Keine ChatGPT-Lizenzen oder andere Anbieter.
- **ChatGPT wird verboten.** Private Konten für Firmendaten sind verboten, die Firmenadresse wird nicht für private KI-Konten genutzt.
- **Lizenzen werden beantragt.** Nutzungsprüfung durch Christoph und Kaylee alle 2 Monate (siehe [[Claude Team Härtung]]).
- **Datenregeln:**

| Datenklasse | Beispiele | Claude Team | Private/kostenlose KI-Konten |
|---|---|---|---|
| Öffentlich | Website, Prospekte, öffentliche Doku | ✓ | ✓ |
| Intern | Prozesse, interne Mails, Notizen | ✓ | ✗ |
| Vertraulich | Kunden-, Preis-, Vertragsdaten, Konstruktion | ✓ mit Bedacht (nur Team-Konto) | ✗ |
| Personenbezogen / streng vertraulich | Personaldaten, Gesundheitsdaten, Zugangsdaten | ✗ (bzw. nur nach Freigabe Datenschutz) | ✗ |

- **AVV:** Der DPA von Anthropic ist Teil der Commercial Terms und enthält TOMs (Schedule 2), EU-Standardvertragsklauseln (Schedule 3) und die Unterauftragsverarbeiter (Schedule 4). Vertragspartner im EWR: Anthropic Ireland, Limited. Quelle: [Data Processing Addendum](https://www.anthropic.com/legal/data-processing-addendum)
- **Schulung:** Eine KI-Schulung existiert bereits und erklärt die Grundlagen rechtskonform. Die Auflistung der KI-Nutzung bei alkitronic ist veraltet (Claude ganz untersagt, Copilot nur über alkiAGENT erwähnt), agentisches Arbeiten fehlt.
- **Freigabe:** verantwortlich ist Andreas Breu, Termin erst nach dem Team-Meeting, in dem der Plan vorgestellt wird.

### Weg zum ChatGPT-Verbot

1. KI-Umfrage (KI-Nutzung aller Mitarbeitenden) auswerten und im Team-Meeting am 07.12. präsentieren.
2. Mitarbeitende auffordern, sich bei Christoph oder Kaylee zu melden, um auf Copilot oder Claude umzuziehen. Wer ein bezahltes ChatGPT-Abo hat, kommt zuerst.
3. Netzwerksperre für alle KI-Anbieter außer Claude und Copilot, mit Weiterleitung auf eine Hinweisseite (nicht mehr erlaubt, so bekommt man eine KI-Lizenz).

- [ ] KI-Umfrage auswerten und im Team-Meeting präsentieren 📅 2026-12-07
- [ ] Mitarbeitende auf Copilot/Claude umziehen, bezahlte ChatGPT-Abos zuerst
→ Christoph / Kaylee
- [ ] Netzwerksperre für KI-Anbieter außer Claude und Copilot, mit Hinweisseite
- [ ] Datenschutz (Kreiti) einbinden: DPA, TOMs, Unterauftragsverarbeiter, Eintrag im Verzeichnis der Verarbeitungstätigkeiten
→ Kaylee. Mail an Kreiti am 30.11. gesendet (Links zu DPA/TOMs, Unterauftragsverarbeitern, Trust Center; Datenregeln; Fragen: Lücken, VVT-Eintrag, Anbindung Mail/Teams). Antwort ausstehend
- [ ] KI-Schulung aktualisieren: Claude, Copilot, agentisches Arbeiten
- [ ] Richtlinie ausformulieren (Tools, Datenregeln, Antragsweg, private Konten)
- [ ] Termin mit Andreas Breu zur Freigabe (nach dem Team-Meeting)
→ Kaylee
