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
- [x] Welche WAF-Regel blockt Hakan konkret (IP-Reputation, Bot-Erkennung, Login-Rate-Limit)? Hat MCS die Log-Einträge schon angesehen? ✅ 2026-12-02
→ Notizen: Rate-Limit dieser IP. A) Der Kunde hat eine dynamische IP B) Diese IPs "teleportieren" sich von Land zu Land (mal eine IP in einem Land, dann eine in einem anderen, teils auch gesperrten) C) Über einige der IPs die er dynamisch bekommt laufen parallel DDOS Attacken, weshalb er direkt mitgesperrt wird
Das können wir nicht wirklich aufweichen ohne unsere Sicherheit zu kompromittieren
Kude soll sich eine statische IPv4 holen
- [ ] Sieht Hakan eine Sperrseite der WAF oder eine Fehlermeldung des Shops? (WAF-Problem vs. Konto-/Login-Problem im OXID)
→ Notizen: Unbekannt
- [ ] Falls keine Log-Daten: Hakan um öffentliche IP-Adresse, genaue Uhrzeit und Screenshot (Block-/Request-ID) bitten. Wer schreibt ihn an?
→ Notizen: Unbekannt
- [x] Ist bei China (und Chile) dieselbe Regel die Ursache? ✅ 2026-12-02
→ Notizen: China/Chile/Türkei ist freigegeben

## 2. Lösung für den Händlerzugang
Philipps drei Optionen aus dem Telefonat mit Hans (01.12.):
1. Land komplett freischalten: laut MCS-Mail vom 12.11. schon passiert, löst das Problem offenbar nicht
2. Partner nutzen statische IPs, die wir freischalten: für Außendienst und Mobilfunk kaum durchsetzbar, hoher Pflegeaufwand
3. Bestellungen aus TR/CN manuell bearbeiten: läuft als Übergangslösung, als Dauerlösung verliert der Shop für diese Märkte seinen Zweck

- [x] Kann die WAF bei Verdacht eine **Prüfung (CAPTCHA/Browser-Check) statt eines harten Blocks** anzeigen? Bots scheitern, echte Kunden kommen durch. ✅ 2026-12-02
→ Notizen: Falls statische IP nicht hilft/geht prüfen
- [x] Login gezielt schützen: Begrenzung der Login-Versuche pro Konto/IP; Registrierungs-Bots (laut August 40–100 pro Tag) gezielt am Formular abfangen ✅ 2026-12-02
→ Notizen: Er handelt sich um allgemeine DDOS Angriffe, das Login Formular ist nicht das Ziel. Es wird aktiv versucht den Shop offline zu bringen, ist vor der WAF auch bereits schon gelungen
- [x] Entscheidung: Welche Variante probieren wir zuerst, wer setzt sie um, bis wann, und wie testen wir mit Hakan? ✅ 2026-12-02
→ Notizen: Statische IP erbitten

## 3. Bestandsaufnahme WAF
- [x] Welches Produkt/welcher Dienst ist im Einsatz, seit wann, und deckt er Shop **und** Website ab? ✅ 2026-12-02
→ Notizen: DomainFactory Sucuri WAF
- [x] Wer hostet den Shop? alkiINFRA nennt FDI, laut Userwerk-Termin (28.08.) liegen WordPress und OXID bei Domain Factory. Klären. ✅ 2026-12-02
→ Notizen: DF hostet beides, FDI OXID Shop, wir machen WordPress (FDI macht Sicherheitsupdates da auch oder Incident Response)
- [x] Wer hat Admin- und Log-Zugriff? Lesezugang für IT zu Logs/Dashboard ✅ 2026-12-02
→ Notizen: MCS & IT
- [x] Gibt es Statistiken zu geblockten Anfragen (pro Land, pro Regel), um die Bot-Lage einzuschätzen? ✅ 2026-12-02
→ Notizen: 21% aller Aufrufe sind als DDOS Attacke geblockt
- [x] Vertrag und Kosten (über MCS?) ✅ 2026-12-02
→ Notizen: Unbekannt, in DF Rechnungen prüfbar

## 4. Nächste Schritte und Kommunikation
- [x] Wer spricht ab jetzt mit Havasis? (Carmen hat am 01.12. an IT/Marketing abgegeben) ✅ 2026-12-02
→ Notizen: Nicht IT, Carmen oder Philipp
- [x] Kurze Info an Havasis, sobald es eine Lösung oder einen Testtermin gibt, ohne ihre IPs als „schädlich“ zu bezeichnen ✅ 2026-12-02
→ Notizen: Wird von Person übernommen die sie kontaktiert. Wir teilen dem Kunden mit dass jemand anderes mit dem sie sich manche IPs teilen über diese IP Angriffe fahren, aber nicht sie selbst.
- [ ] Offene Folgeaufgaben aus dem Userwerk-Termin (28.08.) mit einbeziehen: Bestandsaufnahme der Systeme, schrittweiser Ausbau der Schutzmaßnahmen in Testphasen
→ Notizen: Nicht erfolgt

# Notizen

- Überlegung Richtung Cloudflare, etc: Abgelehnt, DomainFactory ist bereits ähnlich zu Cloudflare
	- DF hat ebenfalls den Vorteil aus Deutschland zu sein
	- Cloudflare wurde bereits in der Vergangenheit versucht, hatte immer wieder zu Problemen mit DNS/VPN bei uns geführt

> [!warning] Intern (nicht für die Runde): `www.alkitronic.com` zeigt laut alkiINFRA auf 192.124.249.12. Dieser Adressbereich gehört nach meiner Kenntnis zu Sucuri (Website-Firewall von GoDaddy). Das ist eine **Vermutung**, nicht geprüft. Wenn Hans das Produkt nennt, gegenprüfen und das Ergebnis anschließend in alkiINFRA eintragen.
