---
title: KI-gestützte Servicefalldokumentation
datum: 2026-11-03
aktualisiert: 2026-11-06
autor: Kaylee Sachs (IT)
status: Idee – Bewertung, nicht entschieden
tags: [ki, service, sage, alkiagent, norizon, datenschutz]
---

# KI-gestützte Servicefalldokumentation

> [!summary] Kernaussage
> Servicetechniker dokumentieren ihre Reparaturen mündlich, eine KI macht daraus einen strukturierten Servicebericht. Getestet wird gerade das Tool von **Norizon**, die Lizenz wird voraussichtlich teuer.
> **Plan:** Selbst nachbauen über den alkiAGENT und direkt in SAGE integrieren.
> **Hauptziel laut Termin am 05.11.:** Rückfragen minimieren und schnell dokumentieren. Größter Hebel ist die **Reibung im Alltag** (Login, extra Tab, Standardfälle, Tippen), nicht die KI.
> **Bewertung:** Ein Eigenbau ist nur sinnvoll, wenn er **in die neue Reparaturverwaltung** eingebettet wird statt ein weiteres Tool zu sein. Vorher müssen Zielformat (intern/extern) und die Schnittstelle der Reparaturverwaltung bzw. SAGE geklärt sein.

Protokoll: [[Servicefalldokumentation Termin 2026-11-05]]
Siehe auch: [[Claude Team Härtung]], [[RemoteApp SAGE]], [[M365 Lizenzbereinigung]] (Intune)

## IST

### Problem
- Die Servicefalldokumentation hat keine einheitliche Struktur.
- Oft werden Daten vergessen.
- Die Qualität unterscheidet sich von Mitarbeiter zu Mitarbeiter.

### Testphase Norizon
- Anbieter: Norizon (norizon.de), „Das Gedächtnis für Ihren technischen Service“. Positioniert sich als **Wissenserfassung** für den Maschinenbau-Service (Maschine, Fehlerbild, Ursache, Lösungsweg), nicht als Abrechnungsdoku.
- Laut Website: EU-Hosting, Betrieb auch in der Cloud des Kunden oder On-Premise möglich, „DSGVO-konform“. Keine Angaben zu KI-Modellen, API oder ERP-Anbindung.
- Web-App, passwortlose Anmeldung per Code. Geführter Modus (mit teils deterministischen Verzweigungen) und einfacher Diktiermodus.
- Testphase endet bald, Lizenzkosten voraussichtlich relativ hoch.
- Die Techniker haben das mündliche Dokumentieren **sehr gut angenommen**.
- **Inside Sales** (schreibt aus der Doku die Rechnung) ist noch nicht überzeugt. Das Team soll stärker einbezogen werden, damit der Output ihrem Format entspricht.
- Daten liegen in einer eigenen Datenbank des Tools und werden **manuell ins SAGE übertragen** (Button „Für SAGE kopieren“).
- In SAGE gibt es pro Fall nur **zwei Textfelder (intern/extern)**. Die Trennung intern/extern ist essenziell.
- **Neue Reparaturverwaltung:** ein neues **SAGE-Modul** mit besserer, anpassbarer Web-Oberfläche und mehr Feldern. Fertigstellung angesetzt für **Q1 2027**.

### Beteiligte
- **Andi:** Leiter Customer Service, hat Norizon ins Haus geholt.
- **Angi:** Inside Sales, schreibt die Texte in SAGE und stimmt das Format ab.
- **Nina, Lisa:** Ansprechpartnerinnen bei Norizon.
- **Nora:** Name der KI von Norizon.
- **Toni Torque:** nach außen präsentierter Name des alkiAGENT.
- **alkiBib:** interne Wissensdatenbank, wird nicht gepflegt. Inhalt und Technik der IT noch unbekannt.
- Mit Norizon besteht ein **AV-Vertrag**.

### Eigene Einschätzung
- Die Idee ist gut, technisch „macht das Tool nicht viel“: im Kern ein Wrapper um ein Sprachmodell und ein Audio-Modell.

## SOLL: Geplanter Eigenbau

- KI läuft über den **alkiAGENT** und kann so Unternehmenswissen einbeziehen.
  - alkiAGENT (laut alkiINFRA): Azure OpenAI, von **Gofore** entwickelt und betrieben. **Berechtigungsprüfung seit 11/2026 implementiert** (Rechte aus dem Teams-Account, von uns getestet). Token-Kosten laufen über MCS.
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

## Bewertung nach dem Termin (06.11.)

- **Das Ziel hat sich verschoben.** Nicht die Rechnung (Inside Sales) steht im Vordergrund, sondern schnelles Dokumentieren, weniger Rückfragen und Wissen für den Customer Service.
- **Rückfragen aus dem Büro: maximal ca. 1 pro Tag.** Das ist wenig. Der Zeitgewinn liegt eher bei der Dokumentationszeit (manchmal länger als die Reparatur) und beim Frontdesk. Die 80/20-Analyse sollte zeigen, ob sich der Aufwand lohnt.
- **Nutzungshürden sind überwiegend keine KI-Themen:** Login, extra Tab, kein Autostart, Standardfälle, kein Tablet. Ein Eigenbau löst sie nur, wenn er in die Reparaturverwaltung (SAGE-Modul, Q1 2027) eingebettet ist und Entra-ID-SSO nutzt. Das spricht dafür, bis Q1 2027 mit Norizon zu überbrücken und den Eigenbau auf die neue Oberfläche auszurichten. Ein weiteres eigenständiges Tool hätte dieselben Probleme.
- **Standardfälle** (Wartung) brauchen keine KI, sondern einen Button „alles in Ordnung“ mit Checkliste in der Reparaturverwaltung.
- **Intern/extern ist auch ein Sicherheitsthema:** Die KI darf interne Infos nie in den externen Text mischen. Getrennte, strukturierte Felder; der externe Text wird vor der Weitergabe von einem Menschen bestätigt.
- **Der Wert von Norizon** liegt laut Termin auch in der Gesprächsführung (wie Fragen gestellt werden, deterministischer geführter Modus). Das ist Fachwissen über die Fragen, nicht Technik, und beim Eigenbau nicht automatisch vorhanden.
- **alkiAGENT als Basis:** Er wird von Gofore betrieben (nicht im Haus). Die fehlende Berechtigungsprüfung ist seit 2026-11-12 behoben (Rechte aus dem Teams-Account). Für Servicedaten trotzdem prüfen, dass interne Notizen und Aufnahmen nur für Berechtigte sichtbar sind.

## Vorgehen

> [!important] Zeitkritisch
> Die Testphase endet bald. Schritt 1 sollte sofort laufen, die anderen danach bzw. parallel.

1. **Zeit gewinnen:** Testphase verlängern oder Lizenz für wenige Monate nachverhandeln. Beim Anbieter nach API und Datenexport fragen. Eine Übergangslösung (Anbieter-Erfassung + eigener SAGE-Connector) ist legitim.
2. **Format festlegen:** Die ca. 20 Beispielnotizen (für Norizon) sind auch das Zielformat für einen Eigenbau. Getrennt nach intern und extern, mit Angi und Inside Sales abgestimmt.
3. **Reparaturverwaltung und SAGE klären:** Welche Felder hat die neue Reparaturverwaltung, wann kommt sie, gibt es eine Schnittstelle (Lesen, Schreiben, Fortsetzen, Fotos)? **Go/No-go-Risiko.**
4. **80/20-Analyse:** Tickets nach Art und Rückfragen (intern/extern) auswerten, sofern die Daten vorliegen.
5. **Messgrößen festlegen:** z. B. Nacharbeit bei Inside Sales pro Fall, Anteil fehlender Pflichtangaben, Zeit bis zur Rechnung. Werte aus der Testphase als Vergleich.
6. **TCO-Vergleich:** Lizenz vs. Entwicklungszeit + Betrieb (Tokens, STT, Hosting) + Wartung.
7. **MVP in Stufen:** zuerst nur *neue* Fälle als Entwurf in SAGE anlegen, „Fall fortsetzen“ erst in Stufe 2.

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
- **Datensparsamkeit:** Audio nicht dauerhaft aufheben, sondern mit fester Löschfrist (z. B. bis die Rechnung gestellt und Reklamationsfrist abgelaufen). Das bestätigte Transkript bleibt.
- **Zweckbindung schriftlich festhalten:** Aufnahmen dienen nur der Dokumentation, nicht der Leistungs- oder Verhaltenskontrolle. Es gibt keinen Betriebsrat, die Mitarbeitenden sollten trotzdem transparent informiert werden (Art. 13 DSGVO).
- Regel für Techniker: Keine Gespräche mit Kunden aufnehmen, nur eigene Diktate.
- Eintrag im Verzeichnis der Verarbeitungstätigkeiten, Zugriffsregelung auf die Aufnahmen.

### Anbieter
- **Azure Speech, Free-Tier F0** (Stand 11/2026, laut Microsoft-Doku): 5 Audiostunden STT pro Monat (Standard und Custom zusammen), **1 gleichzeitige Anfrage**, kein Batch und kein Fast Transcription, 1 Custom-Speech-Modell (wird nach 7 Tagen ohne Nutzung entfernt), TTS 0,5 Mio. Zeichen pro Monat bei 20 Anfragen pro 60 s. Limits nicht erhöhbar. Reicht für einen Prototyp, nicht für den Betrieb. Für den Betrieb S0 (nutzungsbasiert).
- **Azure Speech S0, Preise** (Preisseite, Stand 11/2026, EUR): Echtzeit-STT Standard **0,898 €/h**, Custom **1,078 €/h** (Abrechnung pro Sekunde). Endpoint-Hosting für Custom-Modelle wird zusätzlich berechnet, Preis auf der Seite nicht angezeigt. Batch und Fast Transcription ohne Preisangabe. Commitment Tiers erst ab 2.000 h/Monat (ab ca. 1.436 €), für uns irrelevant.
  - Beispiel 15 h/Monat: ca. 13,50 € (Standard) bzw. 16,20 € (Custom). **STT ist kein relevanter Kostenfaktor.** Der TCO wird von Entwicklung, Wartung und Betrieb bestimmt.
  - Voice Live (Echtzeit-Sprachdialog) wird nicht benötigt, da Rückfragen asynchron laufen. TTS ebenfalls nicht.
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
- [ ] alkiBib: Wo liegt sie, was steht drin? Kandidat als Ziel für das Servicewissen oder ablösen?
- [ ] Wie liegen Servicefälle heute in SAGE (eigenes Service-Modul, Auftrag, Vorgang)?
- [ ] Testphase verlängerbar? API oder Export bei Norizon? Betrieb in eigener Azure-Umgebung möglich (laut Website)?
- [ ] Welche Pflichtfelder und welches Format braucht Inside Sales?
- [ ] Lässt sich die Web-Oberfläche der neuen Reparaturverwaltung erweitern (eigene Komponenten, API), und wer entwickelt das Modul?
- [ ] Wer baut den Eigenbau: IT intern (Kaylee) oder Gofore? Entscheidung, sobald der Norizon-Preis bekannt ist.
  - Gofore: 85 €/h, alkiAGENT bisher ca. 6.000–10.000 € gesamt (Jour Fixe 2026-11-12). Offen: Wie viele Stunden hat Gofore investiert?
- [ ] Firmenhandys oder Privatgeräte bei den Technikern?
- [ ] Löschfrist für Sprachaufnahmen (mit Datenschutzbeauftragtem)
