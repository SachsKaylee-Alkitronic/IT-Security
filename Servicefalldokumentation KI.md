---
title: KI-gestützte Servicefalldokumentation
datum: 2026-11-03
autor: Kaylee Sachs (IT)
status: Idee – Bewertung, nicht entschieden
tags: [ki, service, sage, alkiagent, datenschutz]
---

# KI-gestützte Servicefalldokumentation

> [!summary] Kernaussage
> Servicetechniker dokumentieren ihre Reparaturen mündlich, eine KI macht daraus einen strukturierten Servicebericht. Getestet wird gerade das Tool „Norizen“, die Lizenz wird voraussichtlich teuer.
> **Plan:** Selbst nachbauen über den alkiAGENT und direkt in SAGE integrieren.
> **Bewertung:** Sinnvoll. Der eigentliche Mehrwert ist die **SAGE-Integration** (kein manueller Übertrag mehr), nicht das Sprachmodell. Vorher müssen mit **Inside Sales** Zielformat und Pflichtfelder feststehen, und die **SAGE-Schnittstelle** muss geklärt sein.

Siehe auch: [[Claude Team Härtung]], [[RemoteApp SAGE]], [[M365 Lizenzbereinigung]] (Intune)

## IST

### Problem
- Die Servicefalldokumentation hat keine einheitliche Struktur.
- Oft werden Daten vergessen.
- Die Qualität unterscheidet sich von Mitarbeiter zu Mitarbeiter.

### Testphase „Norizen“
- Anbieter online kaum auffindbar (Suchen werden zu „Notizen“ korrigiert).
- Testphase endet bald, Lizenzkosten voraussichtlich relativ hoch.
- Die Techniker haben das mündliche Dokumentieren **sehr gut angenommen**.
- **Inside Sales** (schreibt aus der Doku die Rechnung) ist noch nicht überzeugt. Das Team soll stärker einbezogen werden, damit der Output ihrem Format entspricht.
- Daten liegen in einer eigenen Datenbank des Tools und werden **manuell ins SAGE übertragen**.

### Eigene Einschätzung
- Die Idee ist gut, technisch „macht das Tool nicht viel“: im Kern ein Wrapper um ein Sprachmodell und ein Audio-Modell.

## SOLL: Geplanter Eigenbau

- KI läuft über den **alkiAGENT** und kann so Unternehmenswissen einbeziehen.
- Die KI arbeitet mit einem **Skript bzw. einer Checkliste der Pflichtangaben** und stellt Rückfragen.
- Rückfragen laufen **asynchron**, kein Echtzeit-Sprachdialog.
- Techniker wechseln frei zwischen **Text und Audio**. Falsch verstandene Fachbegriffe können eingetippt werden.
- **Sprachaufnahmen werden mitgespeichert**, um spätere Unklarheiten zu klären.
- **SAGE-Integration:** Vorfälle werden ins SAGE geschrieben, bestehende Vorfälle können daraus fortgesetzt werden. Voraussichtlich der größte Teil des Projekts.

### MVP-Ablauf
1. Techniker spricht frei oder tippt.
2. Transkription und Extraktion gegen ein festes Schema.
3. App zeigt Zusammenfassung und fehlende Pflichtfelder an.
4. Techniker ergänzt und bestätigt → **Entwurf** in SAGE.

## Vorgehen

> [!important] Zeitkritisch
> Die Testphase endet bald. Schritt 1 sollte sofort laufen, die anderen danach bzw. parallel.

1. **Zeit gewinnen:** Testphase verlängern oder Lizenz für wenige Monate nachverhandeln. Beim Anbieter nach API und Datenexport fragen. Eine Übergangslösung (Anbieter-Erfassung + eigener SAGE-Connector) ist legitim.
2. **Workshop mit Inside Sales:** Zielformat und Pflichtfelder festlegen. Das Ergebnis ist das Datenmodell für SAGE und gilt unabhängig von Kaufen oder Bauen.
3. **SAGE-Spike:** SAGE-Variante klären. Prüfen, ob eine nutzbare Schnittstelle für Serviceaufträge existiert (Lesen, Schreiben, Fortsetzen). **Go/No-go-Risiko.**
4. **Messgrößen festlegen:** z. B. Nacharbeit bei Inside Sales pro Fall, Anteil fehlender Pflichtangaben, Zeit bis zur Rechnung. Werte aus der Testphase als Vergleich.
5. **TCO-Vergleich:** Lizenz vs. Entwicklungszeit + Betrieb (Tokens, STT, Hosting) + Wartung.
6. **MVP in Stufen:** zuerst nur *neue* Fälle als Entwurf in SAGE anlegen, „Fall fortsetzen“ erst in Stufe 2.

## Aufwände, die leicht unterschätzt werden

- Robuste Aufnahme im Feld: schlechtes Netz beim Kunden, Lärm, Offline-Puffer, abgebrochene Uploads.
- Fachvokabular: Produktbezeichnungen, Artikel- und Seriennummern, Messwerte, ggf. Dialekt.
- **Halluzinationen:** Fehler (z. B. Arbeitsstunden) landen direkt in Rechnungen. Bestätigung durch den Techniker vor der Übernahme ist Pflicht.
- Mobile Oberfläche, Pflege, Modell-Updates, Anwender-Support.
- **Bus-Faktor:** Wer pflegt das System, wenn die Entwicklerin ausfällt? Dokumentation und Übergabe einplanen.

## Fachvokabular (ohne eigenes Training)

Ein eigenes Modell zu trainieren steht in keinem Verhältnis zum Nutzen. Stattdessen drei Ebenen:

1. **STT-Vokabular:** Phrase Lists, Custom Vocabulary, Keyword Boosting oder Kontext-Prompt, je nach Anbieter. Listen nur begrenzt lang, zu viele Begriffe erzeugen Fehlerkennungen.
2. **LLM-Nachkorrektur:** Transkript + Glossar ans Sprachmodell zur Normalisierung. Anbieterunabhängig, das STT-Modell bleibt austauschbar.
3. **Glossar aus Daten:**
   - Basis-Glossar aus dem SAGE-Artikelstamm erzeugen.
   - Kontextabhängig filtern: Bei fortgesetzten Fällen sind Kunde und Gerät bekannt, nur das passende Vokabular mitgeben.
   - Manuelle Korrekturen der Techniker als Glossar-Kandidaten protokollieren, **nur nach Freigabe** übernehmen.

**Seriennummern und Typenbezeichnungen** nicht per Sprache erfassen, sondern per **Foto vom Typenschild** (Vision-Modell oder Barcode).

## IT-Security und Datenschutz

> [!warning] Keine Rechtsberatung
> Die Punkte muss der Datenschutzbeauftragte prüfen.

### Sprachaufnahmen
- Sprachaufnahmen sind personenbezogene Daten der Techniker, ggf. auch von Kunden im Hintergrund.
- **Datensparsamkeit:** Audio nicht dauerhaft aufheben, sondern mit fester Löschfrist (z. B. bis Rechnung gestellt und Reklamationsfrist abgelaufen). Das bestätigte Transkript bleibt.
- **Zweckbindung schriftlich festhalten:** Aufnahmen dienen nur der Dokumentation, nicht der Leistungs- oder Verhaltenskontrolle. Es gibt keinen Betriebsrat, die Mitarbeitenden sollten trotzdem transparent informiert werden (Art. 13 DSGVO).
- Regel für Techniker: Keine Gespräche mit Kunden aufnehmen, nur eigene Diktate.
- Eintrag im Verzeichnis der Verarbeitungstätigkeiten, Zugriffsregelung auf die Aufnahmen.

### Anbieter
- **AV-Verträge** mit STT- und LLM-Anbietern, Datenstandort klären.
- Option für STT ohne Drittanbieter: selbst gehostetes Open-Source-Modell (z. B. Whisper). Das Audio verlässt dann das Haus nicht, das Vokabular lässt sich über einen Kontext-Prompt mitgeben.

### SAGE-Schreibzugriff
- SAGE läuft intern (Terminal01). **SAGE nicht aus dem Internet erreichbar machen.** Ein Connector im internen Netz holt bestätigte Entwürfe ab (nur ausgehende Verbindungen).
- Eigener Service-Account mit minimalen Rechten.
- KI schreibt nur **Entwürfe**, Freigabe durch einen Menschen.
- Audit-Log für jede Schreibaktion.

### Endgeräte
- Zwischengespeicherte Aufnahmen verschlüsselt ablegen und nach erfolgreichem Upload löschen.
- App und Geräte über Intune verwalten, passt zum Intune-Zielbild. Intune kommt aber erst nach der Lizenzbereinigung, bis dahin muss die App ohne MDM sicher sein.

## Offene Fragen

- [ ] Welche SAGE-Variante ist im Einsatz (z. B. Sage 100 oder Sage X3)? Gibt es eine Schnittstelle für Serviceaufträge?
- [ ] Wie liegen Servicefälle heute in SAGE (eigenes Service-Modul, Auftrag, Vorgang)?
- [ ] Testphase verlängerbar? API oder Export bei Norizen?
- [ ] Welche Pflichtfelder und welches Format braucht Inside Sales?
- [ ] alkiAGENT: Wo läuft er, welches Sprachmodell, wo liegen die Daten?
- [ ] Firmenhandys oder Privatgeräte bei den Technikern?
- [ ] Löschfrist für Sprachaufnahmen (mit Datenschutzbeauftragtem)
