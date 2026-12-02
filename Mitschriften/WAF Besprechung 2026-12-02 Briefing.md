---
title: Briefing WAF-Besprechung 02.12.2026
datum: 2026-12-02
autor: Kaylee Sachs (IT)
status: Briefing
tags: [briefing, waf, webshop]
---

# Briefing WAF-Besprechung - 02.12.2026

Zeitraum/Grundlage: Ersttermin, 09:30–10:00 (30 min) mit Philipp Textor und Johann „Hans“ Westner (MCS). Quellen: Mail-Kette „Havasis – TR“ (09.11.–01.12.), Asana-Aufgabe „IT Sicherheit alkitronic – Websiteattacken / schädlicher Traffic / next steps“ (Termin mit Userwerk am 28.08.2026), alkiINFRA ([oxid-fdi](https://infra.internal.alkitronic.com/#/app/oxid-fdi?expand=detail), [wordpress](https://infra.internal.alkitronic.com/#/app/wordpress?expand=detail), [domainfactory](https://infra.internal.alkitronic.com/#/provider/domainfactory/DNS-alkitronic.com?expand=detail)). Im Vault gibt es noch keine Themen-Notiz zur WAF.

> [!summary] Auf einen Blick
> - Havasis (Händler Türkei) kommt seit Anfang November nicht in den Shop, laut Philipp betrifft es auch China. Bestellungen laufen übergangsweise per Mail (Carmen, 01.12.).
> - Die Türkei ist laut MCS seit 12.11. **geografisch freigeschaltet**. Hakan wird also von einer **anderen WAF-Regel** geblockt. Welche, ist ungeklärt.
> - Die Analyse von Userwerk (28.08.) ordnet die großen Angriffe der **Alibaba Cloud** zu (485 IPs, Layer-7-Bot-Flooding), nicht der Türkei. Die Aussage „Angriffe kommen über die IPs der Partner“ ist damit nicht belegt.
> - Schon im August blockierte eine strengere Firewall-Einstellung legitime Kundenaufträge, und ein Cloudflare-Test im Juni störte VPN-Clients. Es fehlt eine abgestimmte, schrittweise Konfiguration.
> - **Entscheidung:** Wie lösen wir den Zugang für Händler, ohne den Schutz aufzugeben (Philipps 3 Optionen vs. „prüfen statt sperren“)?
> - Welches Produkt die WAF ist, wo sie sitzt und wer Log-Zugriff hat, ist nirgends dokumentiert.

## 1. Ursache der Sperre bei Havasis
- [ ] Welche WAF-Regel blockt Hakan konkret (IP-Reputation, Bot-Erkennung, Login-Rate-Limit)? Hat MCS die Log-Einträge schon angesehen?
→ Notizen:
- [ ] Sieht Hakan eine Sperrseite der WAF oder eine Fehlermeldung des Shops? (WAF-Problem vs. Konto-/Login-Problem im OXID)
→ Notizen:
- [ ] Falls keine Log-Daten: Hakan um öffentliche IP-Adresse, genaue Uhrzeit und Screenshot (Block-/Request-ID) bitten. Wer schreibt ihn an?
→ Notizen:
- [ ] Ist bei China (und Chile) dieselbe Regel die Ursache?
→ Notizen:

## 2. Lösung für den Händlerzugang
Philipps drei Optionen aus dem Telefonat mit Hans (01.12.):
1. Land komplett freischalten: laut MCS-Mail vom 12.11. schon passiert, löst das Problem offenbar nicht
2. Partner nutzen statische IPs, die wir freischalten: für Außendienst und Mobilfunk kaum durchsetzbar, hoher Pflegeaufwand
3. Bestellungen aus TR/CN manuell bearbeiten: läuft als Übergangslösung, als Dauerlösung verliert der Shop für diese Märkte seinen Zweck

- [ ] Kann die WAF bei Verdacht eine **Prüfung (CAPTCHA/Browser-Check) statt eines harten Blocks** anzeigen? Bots scheitern, echte Kunden kommen durch.
→ Notizen:
- [ ] Login gezielt schützen: Begrenzung der Login-Versuche pro Konto/IP; Registrierungs-Bots (laut August 40–100 pro Tag) gezielt am Formular abfangen
→ Notizen:
- [ ] Entscheidung: Welche Variante probieren wir zuerst, wer setzt sie um, bis wann, und wie testen wir mit Hakan?
→ Notizen:

## 3. Bestandsaufnahme WAF
- [ ] Welches Produkt/welcher Dienst ist im Einsatz, seit wann, und deckt er Shop **und** Website ab?
→ Notizen:
- [ ] Wer hostet den Shop? alkiINFRA nennt FDI, laut Userwerk-Termin (28.08.) liegen WordPress und OXID bei Domain Factory. Klären.
→ Notizen:
- [ ] Wer hat Admin- und Log-Zugriff? Lesezugang für IT zu Logs/Dashboard
→ Notizen:
- [ ] Gibt es Statistiken zu geblockten Anfragen (pro Land, pro Regel), um die Bot-Lage einzuschätzen?
→ Notizen:
- [ ] Vertrag und Kosten (über MCS?)
→ Notizen:

## 4. Nächste Schritte und Kommunikation
- [ ] Wer spricht ab jetzt mit Havasis? (Carmen hat am 01.12. an IT/Marketing abgegeben)
→ Notizen:
- [ ] Kurze Info an Havasis, sobald es eine Lösung oder einen Testtermin gibt, ohne ihre IPs als „schädlich“ zu bezeichnen
→ Notizen:
- [ ] Offene Folgeaufgaben aus dem Userwerk-Termin (28.08.) mit einbeziehen: Bestandsaufnahme der Systeme, schrittweiser Ausbau der Schutzmaßnahmen in Testphasen
→ Notizen:

# Notizen

- 

> [!warning] Intern (nicht für die Runde): `www.alkitronic.com` zeigt laut alkiINFRA auf 192.124.249.12. Dieser Adressbereich gehört nach meiner Kenntnis zu Sucuri (Website-Firewall von GoDaddy). Das ist eine **Vermutung**, nicht geprüft. Wenn Hans das Produkt nennt, gegenprüfen und das Ergebnis anschließend in alkiINFRA eintragen.
