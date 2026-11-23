---
title: RDS-Lizenzierung Terminal01
datum: 2026-10-16
autor: Kaylee Sachs (IT)
status: Geprüft, ein Punkt offen
tags: [it-security, rds, lizenzen, terminalserver]
---

# RDS-Lizenzierung Terminal01

> [!summary] Kernaussage
> Technisch ist alles stimmig: Server 2019, Modus „pro Benutzer“, 2019-CALs pro Benutzer, Lizenzserver ist Terminal01 selbst.
> **Offen:** Ob das installierte 500er-Paket tatsächlich gekauft wurde. Bei einem Lizenz-Audit zählen die gekauften CALs, nicht die installierten.

## Stand (geprüft am 2026-10-16)

| Punkt | Ergebnis |
|---|---|
| Betriebssystem Terminal01 | Windows Server 2019 Datacenter |
| Lizenzmodus | Pro Benutzer (`LicensingType` 4) |
| Lizenzserver | TERMINAL01 (selbst) |
| Integrierte TS-CAL „Windows 2000 Server“ | wird automatisch angelegt, ohne Bedeutung |

### Installierte CAL-Pakete (Windows Server 2019, pro Benutzer)

| Paket | Gesamt | Ausgegeben | Verfügbar |
|---|---:|---:|---:|
| 1 | 5 | 5 | 0 |
| 2 | 10 | 10 | 0 |
| 3 | 500 | 7 | 493 |
| **Summe** | **515** | **22** | **493** |

22 vergebene CALs bedeuten: 22 verschiedene Benutzer haben sich bisher per RDP angemeldet.

## Bewertung

- **Version passt:** 2019-CALs gelten für Server 2019 und älter.
- **Funktionierende Verbindungen beweisen keine korrekte Lizenzierung.** Im Modus „pro Benutzer“ setzt Windows die CALs technisch nicht durch.
- **Das 500er-Paket ist für die Unternehmensgröße auffällig.** Bei bestimmten Lizenzverträgen gibt man die Anzahl bei der Installation selbst ein, und der Lizenzserver prüft sie nicht. Möglich sind ein Tippfehler (50 statt 500), ein Volumenlizenzvertrag oder ein falscher Eintrag.
- Falls tatsächlich nur 15 CALs gekauft wurden, sind 22 vergebene bereits zu viele. Durch SSO und RemoteApp können es weitere Benutzer werden.
- RemoteApp braucht **keine zusätzlichen Lizenzen**.

## Offene Punkte

- [ ] Bei MCS nachfragen, wer die CAL-Pakete wann installiert hat, besonders das 500er-Paket.
- [ ] Mit Volumenlizenzportal, Microsoft 365 Admin Center oder Rechnungen abgleichen.
- [ ] Vergebene CALs mit der Zahl der Mitarbeitenden vergleichen, die Terminal01 nutzen (Gruppe „Remotedesktopbenutzer“).

## Planung

- Für Server 2019 gibt es noch bis **9. Januar 2029** Sicherheitsupdates.
- Ein Umstieg auf Server 2022 oder 2025 erfordert **neue CALs** und gehört in die Budgetplanung.
- Ein späterer zweiter Sitzungshost muss ebenfalls auf TERMINAL01 als Lizenzserver zeigen.

## Prüfbefehle (PowerShell, als Admin)

Auf Terminal01:

```powershell
$ts = Get-CimInstance -Namespace root/cimv2/TerminalServices -ClassName Win32_TerminalServiceSetting
$ts | Select-Object LicensingType, LicensingName                          # Modus (2 = Gerät, 4 = Benutzer)
($ts | Invoke-CimMethod -MethodName GetSpecifiedLicenseServerList).SpecifiedLSList  # Lizenzserver
($ts | Invoke-CimMethod -MethodName GetGracePeriodDays).DaysLeft          # Kulanzfrist
(Get-CimInstance Win32_OperatingSystem).Caption                           # Serverversion
```

Auf dem Lizenzserver:

```powershell
Get-CimInstance Win32_TSLicenseKeyPack |
  Select-Object ProductVersion, TypeAndModel, TotalLicenses, AvailableLicenses, IssuedLicenses
```

Grafisch: `lsdiag.msc` (Lizenzierungsdiagnose) und `licmgr.exe` (Lizenzierungs-Manager).
