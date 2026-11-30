---
title: M365 Lizenzbereinigung
datum: 2026-10-16
autor: Kaylee Sachs (IT)
status: Entwurf, nachgelagert zu [[Passwort Manager]]
tags: [it-security, m365, lizenzen, intune]
---

# Microsoft-365-Lizenzbereinigung

> [!summary] Kernaussage
> Heute haben nur **10 von ca. 45 Mitarbeitenden** Intune, Entra ID P1 und Defender for Business.
> Mit einer Umstellung aller Mitarbeitenden auf **Business Premium** und einer Bereinigung doppelter und unnötiger Lizenzen geht das **praktisch kostenneutral (ca. +250 $/Jahr)**.
> Voraussetzung für die Intune-Einführung und für Bedingten Zugriff für alle.

Datenbasis: Lizenzexporte aus dem M365 Admin Center vom 15.10.2026 (in alkiINFRA unter `ms365` angehängt).

## 1. Bestand

| Lizenz | Zugewiesen | Intune / Entra ID P1 / Defender |
|---|---|---|
| Microsoft 365 Business Premium | 10 / 10 | Ja |
| Microsoft 365 Business Standard | 19 / 19 | Nein |
| Office 365 E3 | 16 / 16 | Nein |
| Exchange Online Plan 1 | 6 / 8 | Nein |
| Exchange Online Plan 2 | 4 / 4 | Nein |
| Teams Essentials | 3 / 3 | Nein |
| OneDrive for Business Plan 1 | 2 / 2 | Nein |
| Copilot Business | 9 / 10 | – |
| Microsoft 365 Apps for business | 0 / 1 | – |

### Warum E3?

Vermutlich historisch gewachsen. **Office 365 E3 enthält keine KI-Funktionen.** Copilot läuft separat über „Copilot Business“, und diese Zusatzlizenz ist laut Microsoft nur mit Business Basic, Business Standard oder Business Premium kombinierbar.
Bei **A. Kipfelsberger** (E3 + Copilot Business) ist die Kombination deshalb vermutlich unzulässig. Mit dem Wechsel auf Business Premium ist das behoben.

## 2. Auffälligkeiten

### Doppelte oder unnötige Lizenzen

- **Exchange Plan 2 zusätzlich zur Business-Lizenz:** Stein, Albedyhll, Fisch. Nur bei Postfächern über 50 GB sinnvoll; Business Premium enthält ohnehin ein Archiv.
- **Funktionspostfächer mit Lizenz:** info@, jobs@, marketing@, shop@, social@ (Exchange Plan 1), support@ (Plan 2). Prüfen, ob daraus lizenzfreie Shared Mailboxes werden können (bis 50 GB kostenlos).
- **admin@** (MCS) und **entwicklung@** haben je eine Business-Standard-Lizenz.
- **Ungenutzt:** 1× Microsoft 365 Apps for business, 2× Exchange Plan 1, 1× Copilot Business.
- **info@, shop@, Einkauf@** haben Lizenzen für Teams-Telefon-Ressourcenkonten, obwohl es normale Postfächer sind. Mit MCS klären.

### Sicherheit

- **Admin-Konto mit Office-Lizenz:** admin@ sollte durch personenbezogene Admin-Konten ohne Lizenz und ohne Postfach, mit MFA, ersetzt werden. MCS hat zusätzlich mcs@ und zwei Gastkonten (Westner, Stampfer).
- **Geteilte Logins:** user@ (Praktikanten), werkstatt@ und entwicklung@. Dadurch ist nicht nachvollziehbar, wer was getan hat, und MFA ist praktisch nicht sauber umsetzbar.
- **Funktionskonten mit offener Anmeldung:** Bei rund 20 Konten ohne Lizenz ist die Anmeldung nicht gesperrt, z. B. billing@, finance@, datenschutz@, krank@, kv@, monitoring@, Besprechungsräume, Fahrzeuge, alibaba@, test01@. Die Anmeldung sperren; test01@ löschen.
- **Möglicherweise ausgeschiedene Mitarbeitende:** Silke Aigner, Saurabh Pande, Daniel Aulbach (ohne Lizenz, Konto aktiv), Thiago Richter (nur Exchange Plan 1, Passwort von 2022). cs@ ist ein Zweitkonto von Christoph Schmid. Es wird laut Christoph weiter genutzt (30.11.).
- **Ca. 45 Gastkonten**, einige von 2020/21 (sellmore, sii.group, wijp.cn u. a.). Einmal durchgehen und Überflüssige entfernen.

> [!warning] Anmeldezeitpunkte fehlen
> Die Exporte zeigen keine letzte Anmeldung. Bevor Konten gesperrt werden, in Entra unter *Benutzer → Spalte „Letzte Anmeldung“* prüfen.

## 3. Vorschlag: alle Mitarbeitenden auf Business Premium

| Maßnahme | Pro Jahr |
|---|---|
| 16× Office 365 E3 → Business Premium (26 $ → 22 $) | −768 $ |
| 17× Business Standard → Business Premium (14 $ → 22 $; ohne admin@, entwicklung@) | +1.632 $ |
| admin@ und entwicklung@ ohne Lizenz (2 × 14 $ × 12) | −336 $ |
| 3× doppeltes Exchange Plan 2 streichen (3 × 6,90 € × 12) | −248 € |
| **Summe** | **ca. +250 $** |

Listenpreise seit Juli 2026, netto. Business Premium kostet 19,06 €, Business Standard 12,13 €. Für Office 365 E3 lag kein EUR-Preis vor. Weitere Einsparungen durch umgewandelte Funktionspostfächer sind nicht eingerechnet.

### Vor der Umstellung prüfen

- [ ] Postfächer über 50 GB (siehe 4.)
- [ ] Mit MCS klären, ob E3 bewusst wegen einer bestimmten Funktion gewählt wurde
- [ ] Teams-Variante (EU: mit oder ohne Teams). Teams und Teams Phone müssen weiterlaufen.
- [ ] Vertragslaufzeiten und Händlerpreise (CSP) der bestehenden Lizenzen

## 4. Postfachgrößen prüfen

**Variante A: Admin Center (ohne Skript)**

1. *admin.microsoft.com → Berichte → Nutzung → Exchange → Postfachnutzung*.
2. Die Tabelle zeigt pro Postfach den belegten Speicher. Nach „Verwendeter Speicher“ sortieren.
3. Sind statt Namen nur zufällige Kennungen zu sehen: *Einstellungen → Organisationseinstellungen → Berichte* öffnen und „Verborgene Benutzer-, Gruppen- und Websitenamen in allen Berichten anzeigen“ deaktivieren. Danach kann es einige Minuten dauern.

**Variante B: PowerShell (genauer, inkl. Archiv)**

```powershell
Install-Module ExchangeOnlineManagement -Scope CurrentUser   # einmalig
Connect-ExchangeOnline

# Primäre Postfächer, größte zuerst
Get-EXOMailbox -ResultSize Unlimited |
  Get-EXOMailboxStatistics |
  Sort-Object TotalItemSize -Descending |
  Select-Object DisplayName, TotalItemSize, ItemCount |
  Export-Csv postfachgroessen.csv -NoTypeInformation -Encoding UTF8

# Archivpostfächer (falls vorhanden)
Get-EXOMailbox -ResultSize Unlimited -Archive |
  Get-EXOMailboxStatistics -Archive |
  Select-Object DisplayName, TotalItemSize
```

Relevant sind Postfächer, die sich **40–50 GB** nähern. Die müssen vor dem Wechsel auf Business Premium ins Archiv verschoben werden, zum Beispiel per Aufbewahrungsrichtlinie.

## 5. Reihenfolge

1. Passwortmanager einführen ([[Passwort Manager]])
2. Kontenbereinigung: Anmeldungen sperren, Leichen entfernen, Gäste prüfen. Kostet nichts und sofort möglich.
3. Lizenzumstellung auf Business Premium (zum Vertragsende)
4. Bedingter Zugriff für alle, danach Intune-Einführung
5. Parallel bzw. danach: AD/Entra-Synchronisierung

## 6. Offene Fragen / Annahmen

- ~~Exchange-Plan-2-Preis~~ – geklärt: 6,90 €/Nutzer/Monat (Microsoft-Listenpreis DE, jährliche Abrechnung).
## Quellen

- [Microsoft 365 Preiserhöhung 2026 (Hagel IT)](https://www.hagel-it.de/microsoft-365-insights/microsoft-365-preiserhoehung-2026)
- [Microsoft 365 Business Price Increase 2026 (Office Watch)](https://office-watch.com/2026/microsoft-365-business-price-increase-2026/)
- [Exchange Online – Pläne und Preise (Microsoft DE)](https://www.microsoft.com/de-de/microsoft-365/exchange/exchange-online-business-plans-and-pricing?market=de)
- [Microsoft 365 Copilot License (Petri)](https://petri.com/microsoft-365-copilot-license/)

## Gofore-Konten (Stand 30.11.2026)

Für den Dienstleister Gofore gibt es drei Mitgliedskonten im Tenant (keine Gastkonten): `gofore@` (seit 02/2026, mehrere Lizenzen), `gofore2@` (seit 04/2026) und `gofore3@` (seit 08/2026). `gofore2@` meldet sich an Azure DevOps an. Ob die Konten gebraucht werden und mit diesen Rechten, ist unbekannt ([[Christoph Schmid Termin 2026-11-30 Protokoll|Termin mit Christoph 30.11.]]).

- [ ] Gofore-Konten: Bedarf, Lizenzen und Rechte prüfen; geteilte Konten durch personalisierte Gastkonten ersetzen
→ Kaylee
