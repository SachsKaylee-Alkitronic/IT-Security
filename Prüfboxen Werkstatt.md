---
title: Prüfboxen Werkstatt (Windows 7)
datum: 2026-11-19
autor: Kaylee Sachs (IT)
status: Planung
tags: [it-security, werkstatt, legacy, windows7, ot]
---

# Prüfboxen Werkstatt (Windows 7)

> [!summary] Kernaussage
> Die beiden Kalibrier-Prüfboxen (Prüfbox 01/02, WITTENSTEIN electronics, Software Calibra 100) laufen auf **Windows 7 ohne Upgrade-Pfad** und **hängen im Firmennetz**. Ihre Kalibrierzertifikate (XML) sind nicht portabel und werden ausgedruckt und wieder eingescannt.
> **Kurzfristig:** portable Zertifikatsdateien. **Langfristig:** Windows 11 o. ä.

IST in alkiINFRA: [Prüfbox 01](https://infra.internal.alkitronic.com/#/device/pruefbox-01?expand=detail), [Prüfbox 02](https://infra.internal.alkitronic.com/#/device/pruefbox-02?expand=detail), [Calibra 100](https://infra.internal.alkitronic.com/#/app/calibra-100-wittenstein?expand=detail)

Siehe auch: [[Werkstatt Tablets]], [[Monitoring]], [[CyberRisikoCheck]]

## Ausgangslage (Begehung 2026-11-19)

- Prüfbox 01 und 02: gleicher Hersteller, gleiches System. Box 01 ist das ältere, etwas schwächere Modell (Typenschild: „AGTCUN_SLS_Prüfbox – Entwicklungsmuster“).
- Fertige Industrie-PCs mit Spezialsoftware, Windows 7, kein Upgrade-Pfad vom Hersteller.
- Beide hängen im Firmennetz (Box 02 im Scan als `Pruefbox-02`, 192.168.0.91).
- Kalibrierzertifikate entstehen als XML → aktuell Medienbruch: drucken, einscannen.

## Ziele

1. **Kurzfristig:** Zertifikate als portable Dateien (z. B. PDF) aus der Box bekommen, ohne Drucken/Scannen.
2. **Langfristig:** Ablösung von Windows 7 (Windows 11 o. ä.).
3. **Bis dahin:** Risiko der Altsysteme im Netz begrenzen.

## Ideen / Brainstorming (Vorschläge, nicht entschieden)

**Netzwerk**
- Klären, *warum* die Boxen im Netz hängen (Zertifikatsablage? Fernwartung durch Hersteller? Zeitsync? Lizenz?). Ohne echten Grund: Kabel ziehen.
- Wird Netz gebraucht: eigenes Segment/VLAN für Werkstatt-Altgeräte, kein Internet, nur genau die nötige Verbindung zu einem Ablageziel erlauben (Firewall-Regel), keine Domänenmitgliedschaft, kein Zugriff aus dem Büronetz außer IT.
- Box im [[Monitoring]] aufnehmen (Erreichbarkeit, ungewöhnliche Verbindungen).

**Portable Zertifikate (kurzfristig)**
- XML ist bereits maschinenlesbar → Umwandlung **außerhalb** der Box: XML wird auf eine dedizierte, nur-schreibende Ablage exportiert und dort per Skript (z. B. XSLT/Python auf docker01 oder n8n) in ein PDF mit alkitronic-Layout umgewandelt und ins DMS gelegt.
- Vorteil: An der Box selbst muss nichts installiert werden (keine Herstellerfreigabe nötig).
- Vorher prüfen: Welche Daten enthält das XML, und ist das gedruckte Zertifikat 1:1 daraus erzeugbar? Muss das Zertifikat formal (Normen/Kunden) bestimmte Anforderungen erfüllen?

**Ablösung Windows 7 (langfristig)**
- Beim Hersteller (WITTENSTEIN, siehe Ansprechpartner in alkiINFRA-Notiz Calibra 100, klären) nach Nachfolgesystem/Retrofit fragen, auch wenn es keinen Upgrade-Pfad gibt.
- Prüfen, ob die Software unter neuerem Windows (z. B. Windows 10/11 IoT Enterprise LTSC) auf gleicher/neuer Beckhoff-Hardware läuft. Hängt an Treibern für die Messtechnik.
- Alternativ: Eigenentwicklung? (Calibra 100 ist alkitronic-gebrandet.)

## Vergleich: Windows-7-Systeme bei Vollnhals (Kreiti)

- Kreiti hat bei Vollnhals (Schwesterfirma) ebenfalls alte Windows-7-Systeme. Diese hängen **nicht** im Netzwerk, sondern werden per **USB-Stick** versorgt.
- Kreiti hat die Sorge, dass selbst das zu unsicher ist.
- Einschätzung (Vorschlag): Berechtigte Sorge – USB ist ein klassischer Infektionsweg für Offline-Systeme. Mögliche Maßnahmen: dedizierte, gekennzeichnete USB-Sticks nur für diesen Zweck; vor jeder Nutzung an einem aktuellen Rechner scannen ("Schleuse"); Autorun aus; nur Daten, keine Programme übertragen; Sticks nicht privat/anderweitig nutzen. Gilt auch für uns, falls wir die Prüfboxen vom Netz nehmen.

## Offene Fragen

- [ ] Wofür brauchen die Prüfboxen die Netzwerkverbindung?
- [ ] Wo landen die XML-Dateien heute (lokal, Netzlaufwerk)?
- [ ] Ist Prüfbox 01 tatsächlich im Netz? (Im Scan bisher nicht eindeutig gefunden.)
- [ ] Wer ist Ansprechpartner beim Hersteller (MQS vs. Wittenstein/Mathias Essig)?
- [ ] Haben die Boxen Virenschutz / sind sie in der Domäne?
- [ ] Labeldrucker Werkstatt: Notiz von der Begehung – was ist das Thema? (in alkiINFRA gibt es mehrere Einträge: GoDEX 192.168.0.47–49, Zebra ZD420, ZD421)
