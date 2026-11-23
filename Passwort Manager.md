---
title: Passwort Manager
datum: 2026-10-16
aktualisiert: 2026-11-12
autor: Kaylee Sachs (IT)
status: Angenommen (2026-11-03)
tags:
  - it-security
  - passwortmanager
  - entra
  - m365
---

# Passwortmanager für alkitronic – Briefing

> [!summary] Kernaussage
> **Empfehlung: Bitwarden Enterprise (EU-Cloud) mit Microsoft-SSO.**
> Erfüllt alle Anforderungen, praktisch kein Wartungsaufwand, ca. **3.240 $/Jahr** für 45 Nutzer.
> Umsetzbar **ohne** vorherige Intune-Einführung, AD/Entra-Sync oder Lizenzumstellung. Diese Themen folgen danach.

> [!success] Projektstatus: Angenommen (2026-11-03)
> Der Vorschlag wurde angenommen. Abweichung vom Briefing: Die Pilotgruppe wird auf **6 Personen** erweitert, weil die **Geschäftsführung** selbst teilnehmen möchte (siehe 8.).

---

## 1. Ausgangslage

- Keine zentrale Passwortverwaltung. Zugangsdaten werden teils sehr unsicher abgelegt, z. B. RDP-Passwörter für den Terminalserver.
- Viele geteilte Admin-Zugänge: LANCOM-Router und -APs, Switches, NAS, Drucker, USV, lokale Konten auf dem Hyper-V-Host, über 30 Cloud- und Web-Anwendungen.
- Zugangswissen ist verteilt auf Mitarbeitende und externe Dienstleister (v. a. MCS). Beispiel: Für viele Server ist beim Onboarding unklar gewesen (und ist bis heute Teils noch unklar), wer Zugang hat und wo die Zugangsdaten liegen.
- Microsoft 365 / Entra ID ist bereits vorhanden. Die IT-Abteilung ist faktisch eine Person, der laufende Betrieb liegt bei MCS.

## 2. Anforderungen

| Anforderung | Bedeutung für uns |
|---|---|
| **Integrationen** | Primär Browser (Edge/Chrome/Firefox), zusätzlich Desktop und Mobil |
| **Geringer Verwaltungsaufwand** | Kein weiteres System, das selbst gewartet werden muss |
| **Kosten** | Angemessen für ca. 45 Nutzer |
| **SSO mit Microsoft** | Anmeldung über Entra ID, ohne die Sicherheit (Zero Knowledge) aufzugeben |

## 3. Betrachtete Optionen

|                                 | **Bitwarden (Cloud)**                                                                                | **Keeper**                                                                                              | **Vaultwarden (selbst gehostet)**                           |
| ------------------------------- | ---------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------- |
| Kosten pro Nutzer/Monat         | Teams 4 $, Enterprise 6 $                                                                            | Business ca. 3,75–4 $, Enterprise ca. 5–6 $, Zusatzmodule extra                                         | Lizenz 0 $, dafür eigener Betrieb                           |
| SSO mit Entra ID                | Enterprise; Anmeldung ohne Master-Passwort über „Trusted Devices“                                    | Enterprise; Gerätefreigabe durch Nutzer oder Admin, automatisch nur mit selbst betriebenem Zusatzdienst | Per OIDC; Master-Passwort bleibt nötig                      |
| Kontoübernahme aus Entra (SCIM) | Ja, ab Teams                                                                                         | Ja, Enterprise                                                                                          | Nein                                                        |
| Integrationen                   | Browser, Desktop, Mobil, Kommandozeile, sicheres Teilen per „Send“, Secrets Manager (gegen Aufpreis) | Browser, Desktop, Mobil, Kommandozeile, KeeperPAM (separat)                                             | Nutzt die offiziellen Bitwarden-Apps                        |
| Verwaltungsaufwand              | Sehr gering                                                                                          | Sehr gering                                                                                             | Hoch: Updates, TLS, Backup, Erreichbarkeit von außen        |
| Weitere Punkte                  | Open Source, regelmäßig auditiert, EU-Region, kostenloser Familien-Tarif für alle Mitarbeitenden     | Geschlossener Code, ausgereifte Admin-Oberfläche, EU-Region                                             | Inoffizielles Community-Projekt, kein Support, keine Audits |

### Bewertung

- **Bitwarden Enterprise:** Erfüllt alle vier Anforderungen. Preis planbar, kaum Zusatzmodule. Selbst-Hosting wäre später ohne Datenmigration möglich.
- **Keeper:** Gleichwertig, aber ohne klaren Vorteil für uns. Geschlossener Code, einige Funktionen nur gegen Aufpreis.
- **Vaultwarden:** Nur als Notlösung. Ein öffentlich erreichbarer, selbst betriebener Tresor widerspricht den Zielen *weniger Systeme* und *mehr Sicherheit*. Liefe er auf dem Hyper-V-Host, kämen weitere Risiken dazu, weil dort auch der Domaincontroller läuft.
- **KeePassXC:** Für ca. 45 Nutzer ungeeignet als zentrale Lösung, aber gut als Offline-Ablage für Notfallzugänge (siehe 3.1).

### 3.1 KeePassXC (Empfehlung aus dem Umfeld der Geschäftsführung)

Die vorliegende Anleitung beschreibt ausdrücklich einen **privaten Zwei-Personen-Haushalt**: je eine persönliche `.kdbx`-Datei plus eine gemeinsame, abgelegt in SharePoint/OneDrive. KeePassXC selbst ist ein solides, quelloffenes Werkzeug. Das Modell skaliert aber nicht auf ein Unternehmen.

| Anforderung        | KeePassXC                                                                              | Problem bei alkitronic                                                                                                                 |
| ------------------ | -------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------- |
| Integrationen      | Browser-Erweiterung, Passkeys; iOS/Android nur über Fremd-Apps (KeePassium, Strongbox) | Mehrere Apps pro Plattform, teils mit kostenpflichtigen Zusatzfunktionen                                                               |
| Verwaltungsaufwand | Keine zentrale Verwaltung                                                              | Installation und Updates auf jedem PC von Hand (noch kein Intune). Pro Berechtigungsgruppe eine eigene Datei (IT, MCS, jede Abteilung) |
| Kosten             | 0 €                                                                                    | Dafür hoher interner Aufwand                                                                                                           |
| SSO mit Microsoft  | Nicht vorhanden                                                                        | Jede gemeinsame Datei hat ein **geteiltes Master-Passwort**, das alle Berechtigten kennen                                              |

**Kritische Punkte im Unternehmenseinsatz:**

- **Austritt von Mitarbeitenden:** Ein geteiltes Master-Passwort lässt sich nicht entziehen. Bei jedem Austritt müssten das Master-Passwort jeder betroffenen Datei **und** alle darin enthaltenen Passwörter geändert werden, da eine Kopie der Datei mitgenommen worden sein kann.
- **Kein Protokoll:** Es ist nicht nachvollziehbar, wer wann welches Passwort angesehen oder geändert hat.
- **Gleichzeitiges Bearbeiten:** Schon die Anleitung warnt bei zwei Personen vor Konflikten. Bei geteilten Dateien mit vielen Nutzern ist das ein Dauerproblem.
- **Keine Wiederherstellung:** Vergisst jemand sein Master-Passwort, ist die persönliche Datei verloren. Es gibt keine Admin-Wiederherstellung.
- **Keine Rechte pro Eintrag:** Unterschiedliche Rechte gehen nur über getrennte Dateien.

**Sinnvoller Einsatz bei uns:** Als **Offline-Notfallablage**, z. B. eine einzelne `.kdbx` auf einem verschlüsselten USB-Stick im Tresor mit den Notfallzugängen (Bitwarden-Notfallkonto, Entra-Notfalladmin, lokale Admin-Konten des Hyper-V-Hosts). Diese Zugänge dürfen gerade **nicht** von Bitwarden oder Entra abhängen.

## 4. Kosten

### Platzbedarf Bitwarden

| Gruppe | Plätze |
|---|---|
| Mitarbeitende (Business Premium / Standard / E3) | 41 |
| MCS (2 persönliche Konten) | 2 |
| Reserve (Praktikanten, Neueinstellungen) | 2 |
| **Summe** | **45** |

Funktionskonten wie info@ oder werkstatt@ brauchen keinen eigenen Platz. Ihre Zugangsdaten liegen in geteilten Sammlungen.

### Kosten pro Jahr (Listenpreise USD, netto)

| Variante                                 | Pro Jahr                                      | Einschränkung                                                                                       |
| ---------------------------------------- | --------------------------------------------- | --------------------------------------------------------------------------------------------------- |
| **Bitwarden Enterprise** (45 × 6 $ × 12) | **3.240 $**                                   | –                                                                                                   |
| Bitwarden Teams (45 × 4 $ × 12)          | 2.160 $                                       | Kein SSO; Umstieg auf Enterprise später ohne Migration möglich                                      |
| Vaultwarden                              | 0 $ Lizenz, dafür regelmäßiger Arbeitsaufwand | Plus Betriebs- und Sicherheitsrisiko. (Sicherheits-) Updates, PKI Infrastruktur, Serverwartung, ... |

Die Microsoft-365-Lizenzbereinigung ist hier bewusst nicht eingerechnet, weil sie ein eigenes, nachgelagertes Projekt ist (siehe 6.).

## 5. Sicherheitskonzept SSO

1. **MFA für alle erzwingen:** Für die 10 Nutzer mit Business Premium (Entra ID P1) per Bedingtem Zugriff auf die Bitwarden-App. Für alle anderen über die Sicherheitsstandards von Entra oder MFA pro Benutzer (siehe 6.).
2. **Geräte manuell freigeben:** Neue Geräte nur durch einen Admin oder ein bereits vertrautes Gerät zulassen, keine automatische Freigabe.
3. **Notfallkonto:** Ein Owner-Konto mit eigenem Master-Passwort, das nicht an SSO hängt und dessen Zugang offline hinterlegt ist. Geeignet dafür: eine KeePassXC-Datei offline im Tresor (siehe 3.1). So bleibt der Tresor auch bei einer Entra-Störung zugänglich.
4. **Geteilte Tresore klar trennen:** z. B. „IT-Infrastruktur“, „MCS“ und je eine Sammlung pro Abteilung. MCS sieht nur seine eigene Sammlung.
5. **Persönliche Konten statt geteilter Logins:** Die Sammelkonten user@, werkstatt@ und entwicklung@ schrittweise ablösen.

> [!info] Kein Intune nötig
> Die Gerätefreigabe ist eine Funktion von Bitwarden selbst. Bitwarden hinterlegt pro Gerät einen eigenen Schlüssel, die Freigabe erfolgt in der Bitwarden-Adminkonsole oder von einem bereits freigegebenen Gerät. Intune ist dafür **nicht** erforderlich.
> Erst eine Regel wie „Zugriff nur von verwalteten, konformen Geräten“ bräuchte Intune. Diese Ausbaustufe kommt nach der Intune-Einführung.
> Voraussetzungen in Bitwarden: SSO, die Richtlinie „Single Organization“ und für die Admin-Freigabe die Richtlinie „Account Recovery“.

> [!info] Kein AD/Entra-Sync nötig
> Bitwarden-SSO und die Kontoübernahme (SCIM) laufen gegen die vorhandenen Entra-Konten. Wird später das AD mit Entra synchronisiert, bleiben die Konten erhalten, sofern sich die E-Mail-Adressen nicht ändern.

## 6. Microsoft-365-Lizenzen: nachgelagert

**Entscheidung:** Die Lizenzbereinigung ist **nicht Teil** dieses Projekts. Sie folgt danach, zusammen mit der Intune-Einführung. Details: [[M365 Lizenzbereinigung]].

**Bitwarden-SSO funktioniert mit allen vorhandenen Lizenzen** (Business Standard, Business Premium, Office 365 E3). Die Anmeldung per Unternehmensanwendung ist in jeder Entra-Lizenz enthalten.

Einschränkungen, solange nur 10 Nutzer Entra ID P1 haben:

| Funktion | Ohne P1 | Übergangslösung |
|---|---|---|
| Bedingter Zugriff (MFA nur für Bitwarden, Standort, Risiko) | Nicht verfügbar | Sicherheitsstandards von Entra oder MFA pro Benutzer, dann gilt MFA für alle Microsoft-Dienste |
| Bitwarden-App über **Gruppen** zuweisen (inkl. Gruppen-Sync per SCIM) | Formal nur mit P1 | Nutzer einzeln zuweisen (bei 45 Nutzern machbar) oder P1 abwarten |
| Gerätekonformität als Bedingung | Braucht Intune | Kommt mit der Intune-Einführung |

Vorab prüfen: Ist MFA heute für alle aktiv? Das zeigt Entra unter *Übersicht → Eigenschaften → Sicherheitsstandards verwalten* bzw. unter *Benutzer → MFA pro Benutzer*.

## 7. Verwandte Themen (nicht Teil dieser Entscheidung)

- **RDP-Zugang zu Terminal01 (SAGE):** Anmeldung ohne Passworteingabe per Gruppenrichtlinie. Da alle Client-PCs in der lokalen AD-Domäne sind, ist das sofort und unabhängig vom Entra-Sync umsetzbar. Details: [[RDP Single Sign-On Terminal01]].
- **KeeperPAM:** Interessant für Admin-Zugänge, z. B. Hyper-V-Host und MCS-Fernzugriff statt TeamViewer, mit Sitzungsaufzeichnung. Aber ca. 85 $ pro Nutzer/Monat und ein eigenes Gateway im Netz. Als eigenes, späteres Projekt betrachten.
- **AD/Entra-Synchronisierung:** Möglich, ohne neue Benutzerkonten anzulegen; vorhandene Konten werden zugeordnet. Für den Passwortmanager nicht nötig, aber Voraussetzung für eine einheitliche Identität und die volle Nutzung von Intune.

## 8. Nächste Schritte

1. [x] Projektentscheidung: angenommen am 2026-11-03 (Empfehlung: Bitwarden Enterprise)
2. [ ] MFA-Status in Entra prüfen und ggf. Sicherheitsstandards aktivieren
3. [x] 14-tägigen Test von Bitwarden Enterprise mit dem Entra-Tenant starten (EU-Region)
   - [x] SSO: Enterprise Application „Bitwarden SSO“ in Entra eingerichtet (SAML 2.0, Namens-ID `user.objectid` / Beständig, Entschlüsselung über vertrauenswürdige Geräte), 2026-11-12.
   - [x] Anmeldung per SSO getestet; bestehendes Bitwarden-Konto wurde über die E-Mail-Adresse verknüpft
   - [x] Domain `alkitronic.com` in Bitwarden verifiziert; SSO-Kennung: `alkitronic` (muss wegen der verifizierten Domain nicht eingegeben werden)
   - [x] „Signierte Assertions erwarten“ aktiviert und getestet
   - [x] Bitwarden-Richtlinie „Zweistufige Anmeldung erforderlich“ aktiviert
   - [ ] Klären: Bitwarden-2FA-Richtlinie wieder deaktivieren und MFA über Microsoft erzwingen (Bitwarden rät bei reinem SSO von der Richtlinie ab); Bitwarden-2FA nur für Owner/Admins pro Konto
   - [x] SCIM-Bereitstellung aus Entra eingerichtet (2026-11-12): `externalId` ← `objectId` (Rang 1), `userName` ← `mail` (Rang 2). Zuweisung über die Entra-Gruppe „Bitwarden Zugriff“, die automatisch als Gruppe in Bitwarden angelegt wurde.
   - [ ] Später (nach [[M365 Lizenzbereinigung]], wenn alle Entra ID P1 haben): Abteilungsgruppen in Entra anlegen, der App zuweisen und in Bitwarden mit den Sammlungen verknüpfen. Dann reicht die Gruppenmitgliedschaft in Entra für Zugriff und Rechte. Bis dahin ist die Gruppenzuweisung lizenzrechtlich nur für Nutzer mit P1 sauber.
4. [ ] Struktur der geteilten Sammlungen und Rollen definieren (IT, MCS, Abteilungen)
5. [ ] Notfallkonto einrichten und Zugang offline hinterlegen
   - [x] **AVV (Art. 28 DSGVO) inkl. TOMs (Art. 32 DSGVO) mit Bitwarden abschließen:** Auf der Website ist kein Self-Service-AVV zu finden. Beim Account Executive bzw. über bitwarden.com/contact anfragen; Kopie ablegen und ins Verzeichnis der Verarbeitungstätigkeiten aufnehmen. Unterlagen an den Datenschützer geben. Optional (vom Datenschützer nicht gefordert): ISO-27001-Zertifikat bzw. SOC-2-Type-II-Bericht als unabhängiger Nachweis zu den TOMs.
     - Stand 2026-11-12: AVV und TOMs von Bitwarden **erhalten**, Prüfung durch den Datenschützer (Kreiti) läuft.
6. [ ] Pilotgruppe mit **6 Personen**, darunter IT und Geschäftsführung; danach Rollout pro Abteilung mit kurzer Schulung
   - [x] GPO „Bitwarden“ an alle Benutzer und Computer ausgerollt (2026-11-16): EU-Server für Edge-Erweiterung (Registry) und Desktop-App (`data.json`). Anlass: Pilotnutzer landeten auf bitwarden.com statt .eu.
   - [ ] Kurzanleitung für Nutzer: „Single Sign-On verwenden“ statt „Weiter“ klicken; beim ersten Login PIN oder Windows Hello einrichten; Handy-App: Region bitwarden.eu wählen
   - [x] Pilotgruppe in Entra der App zugewiesen (2026-11-12)
   - Stand Jour Fixe 2026-11-19: Pilot wird von allen Pilot-Usern gut akzeptiert. Onboarding von Christian Regensburger fehlt noch.
   - [x] Kirk (neuer Mitarbeiter) in den Pilot aufnehmen (erledigt, Stand 2026-11-23) (Entscheidung Alex, Jour Fixe 2026-11-19), damit er es von Anfang an richtig macht
   - Teilnehmende benennen und Pilotzeitraum festlegen
   - Für die Konten der Geschäftsführung vor dem Start prüfen, dass MFA aktiv ist (besonders schützenswerte Zugänge)
   - Feedback der Pilotgruppe vor dem Rollout auswerten
7. [ ] Geteilte Admin-Zugänge in den Tresor übernehmen und dabei die Passwörter ändern
8. [ ] Danach: [[M365 Lizenzbereinigung]] und Intune-Einführung

## 9. Offene Punkte / Annahmen

- Keeper-Preise sind in den Quellen widersprüchlich; ein verbindliches Angebot gibt es nur über den Vertrieb.
- Alle Preise sind Listenpreise. Händlerpreise (CSP) können abweichen.
- ~~Ob alle Client-PCs in der Domäne sind~~ – geklärt: Alle Clients sind in der lokalen AD-Domäne, aber nicht mit Entra synchronisiert.
- **MCS ist Bitwarden-Reseller** (Termin 2026-11-19): Lizenzen über MCS wären günstiger als direkt. → Angebot bei MCS anfragen.
- **MCS wünscht ein Funktionskonto** für den Zugriff auf unser Bitwarden (Termin 2026-11-19). Abwägen gegen die bisher geplanten 2 persönlichen MCS-Konten: Ein geteiltes Konto macht nicht nachvollziehbar, wer bei MCS was abgerufen hat.

---

## Quellen

- [Bitwarden – Business-Preise](https://bitwarden.com/pricing/business/)
- [Keeper – Business & Enterprise](https://www.keepersecurity.com/pricing/business-and-enterprise.html)
- [Keeper – Preisänderungen 2026 (PricingSaaS)](https://pricingsaas.com/companies/keepersecurity/diffs/2026W10)
- [Keeper SSO Connect Cloud – Dokumentation](https://docs.keeper.io/sso-connect-cloud/readme.md)
- [Keeper mit Entra ID](https://docs.keeper.io/sso-connect-cloud/identity-provider-setup/azure-o365-keeper)
- [KeeperPAM (FitGap)](https://us.fitgap.com/products/keeperpam)
- [Vaultwarden SSO (server.camp)](https://docs.server.camp/en/services/vaultwarden/vaultwarden-sso/)
- [Microsoft 365 Preiserhöhung 2026 (Hagel IT)](https://www.hagel-it.de/microsoft-365-insights/microsoft-365-preiserhoehung-2026)
- [Microsoft 365 Business Price Increase 2026 (Office Watch)](https://office-watch.com/2026/microsoft-365-business-price-increase-2026/)
- [Exchange Online – Pläne und Preise (Microsoft DE)](https://www.microsoft.com/de-de/microsoft-365/exchange/exchange-online-business-plans-and-pricing?market=de)
- [Microsoft 365 Copilot License (Petri)](https://petri.com/microsoft-365-copilot-license/)
- [Entra Connect vs Cloud Sync 2026 (TechyGeeksHome)](https://techygeekshome.info/entra-connect-vs-cloud-sync-2026/)
