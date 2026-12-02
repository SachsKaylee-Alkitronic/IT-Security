---
title: Protokoll WAF-Besprechung 02.12.2026
datum: 2026-12-02
autor: Kaylee Sachs (IT)
status: Protokoll
tags: [protokoll, waf, webshop, sucuri, domainfactory]
---

# Protokoll WAF-Besprechung – 02.12.2026

Teilnehmende: Philipp Textor, Johann „Hans“ Westner (MCS), Kaylee. Vorbereitung und Mitschrift: [[WAF Besprechung 2026-12-02 Briefing]]. IST-Stand in alkiINFRA: [DNS alkitronic.com](https://infra.internal.alkitronic.com/#/provider/domainfactory/DNS-alkitronic.com?expand=detail), [oxid-fdi](https://infra.internal.alkitronic.com/#/app/oxid-fdi?expand=detail), [wordpress](https://infra.internal.alkitronic.com/#/app/wordpress?expand=detail).

## Ergebnisse

### Ursache der Sperre bei Havasis
- Hakan wird von einem **Rate-Limit auf seine IP** geblockt. Laut MCS:
  - Er hat eine dynamische IP.
  - Die IPs wechseln das Land (mal ein Land, dann ein anderes, teils auch ein gesperrtes).
  - Über einige dieser IPs laufen parallel DDoS-Angriffe, deshalb wird er mitgesperrt.
- Türkei, China und Chile sind geografisch freigegeben.
- Unbekannt: ob Hakan eine Sperrseite der WAF oder eine Fehlermeldung des Shops sieht; IP, Uhrzeit und Screenshot von ihm liegen nicht vor.

### Entscheidung
- **Havasis wird gebeten, sich eine statische IPv4-Adresse zu besorgen.** Die Regel aufzuweichen kommt aus Sicht von MCS nicht in Frage, ohne die Sicherheit zu gefährden.
- „Prüfen statt sperren“ (CAPTCHA/Browser-Check) wird nur geprüft, falls die statische IP nicht hilft oder nicht möglich ist.
- Ziel der Angriffe ist nicht das Login-Formular: Es sind allgemeine DDoS-Angriffe, die den Shop offline bringen sollen. Vor der WAF ist das auch schon gelungen.

### Bestandsaufnahme WAF
- **Produkt:** Sucuri-WAF über DomainFactory, vor Website und Shop.
- **Hosting:** DomainFactory hostet beides. FDI betreut den OXID-Shop; WordPress pflegen wir selbst, Sicherheitsupdates und Incident Response macht FDI.
- **Admin- und Log-Zugriff:** MCS und IT.
- **Kosten/Vertrag:** unbekannt, in den DomainFactory-Rechnungen prüfbar.
- **Alternativen wie Cloudflare abgelehnt:** DomainFactory bietet Ähnliches, sitzt in Deutschland, und Cloudflare hat in der Vergangenheit wiederholt Probleme mit DNS/VPN verursacht.

### Kommunikation
- Mit Havasis spricht **nicht die IT**, sondern Carmen oder Philipp.
- Botschaft an den Kunden: Andere, mit denen sie sich manche IPs teilen, fahren über diese Adressen Angriffe – nicht Havasis selbst.
- Die Folgeaufgaben aus dem Userwerk-Termin (28.08.: Bestandsaufnahme, schrittweiser Ausbau in Testphasen) sind **nicht erfolgt**.

## Aufgaben
- [ ] WAF: Havasis um statische IPv4 bitten und die Adresse an MCS zum Freischalten geben (Carmen/Philipp)
- [ ] WAF: Vorher bei Hakan nachfragen, ob er VPN, einen Proxy oder iCloud Private Relay nutzt (siehe Nachbetrachtung) (Carmen/Philipp)
- [ ] WAF: Kosten der Sucuri-WAF in den DomainFactory-Rechnungen prüfen
- [ ] WAF: Fragen aus der Nachbetrachtung mit MCS/DomainFactory klären (Kaylee)

## Nachbetrachtung (IT, nach dem Termin)

Grundlage: Sucuri-Wochenbericht 20.–26.11.2026 (PDF) und DNS-Übersicht aus der DomainFactory-Verwaltung (Screenshot).

**1. Die Adresse hinter der WAF ist öffentlich sichtbar.** `sucuriip.alkitronic.com` und `sucuriip.shop.alkitronic.com` zeigen auf 92.205.52.200. Auf dieselbe Adresse zeigte bei der Prüfung am 17.11. auch der Platzhalter `*.alkitronic.com`. Ist das der Server hinter der WAF, können Angreifer die WAF umgehen und den Server direkt angreifen, egal wie streng die WAF eingestellt ist.
- [ ] WAF: Bei DomainFactory klären, ob 92.205.52.200 der Ursprungsserver ist und ob er nur Anfragen von Sucuri annimmt. Falls nicht: Zugriff auf Sucuri beschränken lassen.
- [ ] WAF: Klären, wofür die `sucuriip.*`-Einträge gebraucht werden; ggf. entfernen und den Platzhalter `*.alkitronic.com` umstellen.

**2. „IPs wechseln das Land“ spricht eher für VPN oder Proxy.** Eine dynamische IP vom Internetanbieter bleibt in aller Regel im selben Land. Wechselnde Länder sind typisch für VPN-Dienste, Proxys, Browser-VPNs oder iCloud Private Relay. Nutzt Hakan so etwas, hilft eine statische IP nur, wenn er es für den Shop abschaltet. (Einschätzung, nicht geprüft.)

**3. Zahlen aus dem Wochenbericht (20.–26.11.):**
- 52.740 Seitenaufrufe, davon **24.403 geblockt (rund 46 %)**. Die in der Runde genannten 21 % entsprechen im Bericht dem Anteil der 4xx-Antworten (21,27 %), nicht dem Anteil geblockter Angriffe.
- 79 % der Blocks fallen auf „Emergency DDoS Protection“ (19.388). Nach meiner Kenntnis ist das bei Sucuri ein Modus für akute Angriffe, der Besucher pauschal schärfer prüft. Prüfen, ob er dauerhaft aktiv ist und ob Hakan genau daran scheitert.
- 35,6 % der Aufrufe kommen mit einer Internet-Explorer-Kennung (13.872). Der IE wird nicht mehr genutzt; das sind fast sicher Bots. Eine Regel gegen veraltete Browser-Kennungen wäre ein günstiger Hebel.
- Nur 0,54 % der Seiten kommen aus dem Cache der WAF. Praktisch jede Anfrage landet beim Server, was DDoS-Angriffe wirksamer macht. Caching für statische Inhalte (Bilder, CSS, JS) einschalten.
- Singapur und Hongkong werden fast vollständig geblockt; das deckt sich mit der Userwerk-Analyse vom August (Alibaba Cloud).
- [ ] WAF: Mit MCS durchgehen: Emergency-DDoS-Modus, Regel gegen veraltete Browser-Kennungen, Caching

**4. DNS-Aufräumen (nicht WAF):** `test.alkitronic.com` zeigt auf 1.1.1.1; `imap`, `pop3` und `smtp` zeigen noch auf DomainFactory, obwohl die Mail über Microsoft 365 läuft. → [[E-Mail-Sicherheit SPF DKIM DMARC]]
