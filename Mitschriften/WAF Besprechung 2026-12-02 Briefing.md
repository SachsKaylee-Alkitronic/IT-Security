---
title: Briefing WAF-Besprechung 02.12.2026
datum: 2026-12-02
autor: Kaylee Sachs (IT)
status: Briefing (Mitschrift)
tags: [briefing, waf, webshop, oxid, mcs, havasis]
---

# Briefing WAF-Besprechung – 02.12.2026, 09:30–10:00

Teilnehmende: Philipp Textor (Marketing, Key User Shop), Johann „Hans“ Westner (MCS), Kaylee. Ort: kleiner Besprechungsraum / Teams.
Anlass: Havasis (Händler Türkei, Hakan Yerlice) kommt seit Anfang November nicht in den Shop. Grundlage: Mail-Kette „Havasis – TR“ (09.11.–01.12.) und alkiINFRA ([oxid-fdi](https://infra.internal.alkitronic.com/#/app/oxid-fdi?expand=detail)).

> [!summary] Auf einen Blick
> 1. **Ursache klären:** Die Türkei ist laut MCS seit 12.11. geografisch freigeschaltet. Hakan wird also von einer **anderen WAF-Regel** geblockt. Welche?
> 2. **Philipps 3 Optionen** (Land freischalten / statische IPs / manuell bearbeiten) behandeln nur das Länder-Symptom. Vorschlag: **Prüfen statt sperren** plus gezielter Schutz des Logins.
> 3. **Bestandsaufnahme WAF:** Welches Produkt, wie vor den Shop (Hosting FDI) geschaltet, wer hat Log-Zugriff? Bisher nirgends dokumentiert.
> 4. **Kommunikation:** Carmen hat das Thema an IT/Marketing übergeben. Wer spricht ab jetzt mit Havasis?

## Agenda-Vorschlag

1. Stand und Ursache (10 min)
2. Lösungsoptionen und Entscheidung (10 min)
3. Bestandsaufnahme WAF und Dokumentation (5 min)
4. Nächste Schritte und Kommunikation (5 min)

## Hintergrund (zur Info)

- **Warum es eine WAF gibt:** Website und Shop werden laut Philipp täglich von Bots angegriffen; früher gab es Ausfälle und teure Eingriffe nach Hacking- und Phishing-Angriffen. Seit Einführung der WAF mit MCS deutlich weniger Angriffe.
- **Shop:** OXID eShop (shop.alkitronic.com), Implementierung und Hosting durch FDI, Key User Philipp.
- **Verlauf:**
  - 09.11. Hakan meldet: Login in den Shop schlägt weiterhin fehl.
  - 11.11. Philipp fragt bei MCS nach, ob die Türkei freigeschaltet ist.
  - 12.11. MCS: „Die Türkei ist frei, aber schadhafte Anfragen werden trotz allem noch geblockt.“ Chile ebenso.
  - 01.12. Hakan: weiterhin kein Login. Philipp nach Telefonat mit Hans: drei Optionen (siehe unten). Laut Philipp betrifft dasselbe Problem auch **China**.
  - 01.12. Carmen hat Hakan geschrieben, dass er Bestellungen solange per Mail schicken soll (es gehen keine verloren). Die weitere Kommunikation gibt sie an uns ab.

## 1. Stand und Ursache

Wenn das Land freigeschaltet ist und Hakan trotzdem geblockt wird, greift eine andere Regel. Wahrscheinliche Kandidaten:
- **IP-Reputation:** Viele Internetanbieter (auch türkische) lassen hunderte Kunden über dieselbe öffentliche IP-Adresse laufen (Carrier-Grade NAT). Fällt einer davon negativ auf, landet die Adresse auf Sperrlisten, und Havasis wird „mitbestraft“. Die Aussage „Angriffe kommen nachweislich über die IPs der Partner“ ist deshalb mit Vorsicht zu lesen.
- **Bot-Erkennung** (z. B. Browser-Fingerprint, fehlendes JavaScript, VPN/Proxy auf Havasis-Seite)
- **Begrenzung der Anfragen beim Login** (Rate Limit, z. B. nach mehreren Fehlversuchen)

- [ ] WAF: Welche Regel blockt Hakan konkret? Hat MCS die Log-Einträge zu seinen Versuchen schon angesehen? (Regel-ID, IP, Zeitpunkt)
- [ ] WAF: Falls noch nicht: Hakan um öffentliche IP-Adresse (z. B. whatismyip.com), genaue Uhrzeit und Screenshot der Fehlermeldung (Block-/Request-ID) bitten. Wer schreibt ihn an?
- [ ] WAF: Sieht Hakan eine Sperrseite der WAF oder eine Fehlermeldung des Shops? (Unterscheidet WAF-Problem von Login-/Kontoproblem im OXID)
- [ ] WAF: Ist bei den Partnern in China (und Chile?) dieselbe Regel die Ursache?

## 2. Lösungsoptionen

Philipps drei Optionen aus dem Telefonat mit Hans (01.12.) und meine Einschätzung:

| Option | Bewertung |
|---|---|
| 1. Land komplett freischalten | Ist laut MCS-Mail vom 12.11. bereits passiert und löst das Problem offenbar nicht. Nachfragen, ob es um etwas anderes geht (z. B. Reputationsregeln für das Land abschalten). |
| 2. Partner nutzen nur noch statische IPs, die wir whitelisten | Für Händler mit Außendienst und Mobilfunk kaum durchsetzbar, hoher Pflegeaufwand, falsches Signal an Kunden. Höchstens für einzelne Partner mit fester Büro-IP. |
| 3. Bestellungen aus TR/CN manuell bearbeiten | Sinnvoll als **Übergangslösung** (läuft bereits per Mail), aber keine Dauerlösung: Der Shop verliert für diese Märkte seinen Zweck. |

Mein Vorschlag (abhängig davon, was die WAF kann):
- **Prüfen statt sperren:** Bei mittlerer Verdachtsstufe eine Prüfung anzeigen (JavaScript-Challenge/CAPTCHA) statt hart blocken. Bots scheitern, echte Kunden kommen durch. Hartes Blocken nur bei klar bösartigen Anfragen (Angriffsmuster, bekannte Botnetze).
- **Login gezielt schützen:** Begrenzung der Login-Versuche pro Konto und IP; prüfen, ob OXID eine Zwei-Faktor-Anmeldung für B2B-Konten unterstützt.
- **Ausnahme über das Kundenkonto statt über IPs:** Eingeloggte Sitzungen bekannter Kunden ggf. von Bot-Regeln ausnehmen, falls die WAF das kann.
- **Geoblocking** nur noch für Länder, mit denen wir nachweislich keine Geschäfte machen.

- [ ] WAF: Kann die eingesetzte WAF Challenges (CAPTCHA/JS) statt Blocks? Für welche Regeln?
- [ ] WAF: Was genau versuchen die Angreifer (Login knacken, Scraping, Schwachstellen-Scans, Spam über Formulare)? Davon hängt ab, welche Regel streng bleiben muss.
- [ ] WAF: Welche Variante probieren wir zuerst, wer setzt sie um, bis wann?

## 3. Bestandsaufnahme WAF

In alkiINFRA ist zur WAF bisher nichts dokumentiert. Laut Philipp betreibt MCS sie, der Shop wird aber von FDI gehostet.

- [ ] WAF: Welches Produkt/welcher Dienst (z. B. Cloud-WAF/Reverse Proxy, Hosting-Feature von FDI, Sophos o. ä.)?
- [ ] WAF: Wie ist sie vorgeschaltet (DNS auf Proxy umgestellt? nur Shop oder auch Website alkitronic.com?) und seit wann?
- [ ] WAF: Wer hat Admin- und Log-Zugriff? Bekommt IT einen Lesezugang zu Logs/Dashboard?
- [ ] WAF: Gibt es Berichte/Statistiken (geblockte Anfragen pro Land/Regel), um die Bot-Lage einschätzen zu können?
- [ ] WAF: Kosten und Vertrag (über MCS?)
- [ ] WAF: Ergebnisse anschließend in alkiINFRA eintragen (Provider MCS, App oxid-fdi bzw. neue App „WAF“)

## 4. Nächste Schritte und Kommunikation

- [ ] WAF: Wer übernimmt die Kommunikation mit Havasis, nachdem Carmen abgegeben hat (Philipp als Key User oder IT)?
- [ ] WAF: Kurze Info an Havasis, sobald es eine Lösung oder einen Testtermin gibt; dabei ihre IP-Adressen nicht als „schädlich“ bezeichnen.
- [ ] WAF: Gemeinsamer Test mit Hakan nach der Regeländerung (Login und Bestellung)

## Notizen

