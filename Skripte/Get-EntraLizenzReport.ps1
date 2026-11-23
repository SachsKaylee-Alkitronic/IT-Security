<#
.SYNOPSIS
    Exportiert alle Entra-ID-Benutzer mit zugewiesenen Lizenzen und letzter Aktivität
    als Grundlage für die Lizenzbereinigung.

.DESCRIPTION
    Rein lesend – es wird nichts verändert.

    Erzeugt zwei CSV-Dateien (Semikolon-getrennt, UTF-8 mit BOM -> öffnet sauber in deutschem Excel):
      1. Entra_Lizenzen_Benutzer_<Datum>.csv  – ein Eintrag pro Benutzer
      2. Entra_Lizenzen_Uebersicht_<Datum>.csv – pro Lizenz: gekauft / zugewiesen / frei / davon an Inaktive

    Voraussetzungen:
      - Microsoft Graph PowerShell SDK:  Install-Module Microsoft.Graph -Scope CurrentUser
      - Rolle mind. "Globaler Leser" oder "Berichtsleser" + Admin-Consent für die Scopes (einmalig)
      - signInActivity (letzte Anmeldung) erfordert Entra ID P1/P2 (z. B. in M365 Business Premium enthalten)

.PARAMETER InactiveDays
    Ab wie vielen Tagen ohne erfolgreiche Anmeldung ein Benutzer als inaktiv gilt. Standard: 90.

.PARAMETER OutputFolder
    Zielordner für die CSV-Dateien. Standard: aktuelles Verzeichnis.

.PARAMETER IncludeM365Activity
    Ergänzt die letzte Nutzung von Exchange, OneDrive, SharePoint und Teams (M365-Nutzungsbericht, 180 Tage).
    Benötigt zusätzlich Reports.Read.All. Hinweis: Ist im M365 Admin Center "Benutzernamen in Berichten
    verschleiern" aktiv, sind die UPNs gehasht und können nicht zugeordnet werden.

.PARAMETER LicensedOnly
    Nur Benutzer mit mindestens einer Lizenz exportieren.

.EXAMPLE
    .\Get-EntraLizenzReport.ps1

.EXAMPLE
    .\Get-EntraLizenzReport.ps1 -InactiveDays 60 -IncludeM365Activity -LicensedOnly -OutputFolder C:\Temp
#>
[CmdletBinding()]
param(
    [int]$InactiveDays = 90,
    [string]$OutputFolder = (Get-Location).Path,
    [switch]$IncludeM365Activity,
    [switch]$LicensedOnly
)

$ErrorActionPreference = 'Stop'

#region Module & Verbindung
$modules = @('Microsoft.Graph.Authentication', 'Microsoft.Graph.Users', 'Microsoft.Graph.Identity.DirectoryManagement')
if ($IncludeM365Activity) { $modules += 'Microsoft.Graph.Reports' }
foreach ($m in $modules) {
    if (-not (Get-Module -ListAvailable -Name $m)) {
        throw "Modul '$m' fehlt. Installation: Install-Module Microsoft.Graph -Scope CurrentUser"
    }
    Import-Module $m
}

$scopes = @('User.Read.All', 'AuditLog.Read.All', 'Organization.Read.All')
if ($IncludeM365Activity) { $scopes += 'Reports.Read.All' }

Connect-MgGraph -Scopes $scopes -NoWelcome
Write-Host "Verbunden mit Tenant $((Get-MgContext).TenantId)" -ForegroundColor Cyan
#endregion

#region Lizenz-Namen auflösen
Write-Host 'Lade Lizenzen (SKUs) des Tenants ...'
$skus   = Get-MgSubscribedSku -All
$skuMap = @{}
foreach ($s in $skus) { $skuMap["$($s.SkuId)"] = $s.SkuPartNumber }

# Optional: sprechende Produktnamen aus der offiziellen Microsoft-Liste
$friendly = @{}
try {
    $url = 'https://download.microsoft.com/download/e/3/e/e3e9faf2-f28b-490a-9ada-c6089a1fc5b0/Product%20names%20and%20service%20plan%20identifiers%20for%20licensing.csv'
    $tmp = Join-Path $env:TEMP 'ms_license_names.csv'
    Invoke-WebRequest -Uri $url -OutFile $tmp -UseBasicParsing
    foreach ($r in (Import-Csv -Path $tmp -Encoding UTF8)) {
        if ($r.GUID -and -not $friendly.ContainsKey($r.GUID)) { $friendly[$r.GUID] = $r.Product_Display_Name }
    }
} catch {
    Write-Warning 'Produktnamen-Liste von Microsoft nicht abrufbar – es werden die technischen SKU-Namen verwendet.'
}

function Get-SkuName([string]$SkuId) {
    $part = $skuMap[$SkuId]
    if ($friendly[$SkuId]) { return "$($friendly[$SkuId]) [$part]" }
    if ($part)             { return $part }
    return $SkuId
}
#endregion

#region Benutzer laden
Write-Host 'Lade Benutzer aus Entra ID ...'
$baseProps = @('Id', 'DisplayName', 'UserPrincipalName', 'Mail', 'AccountEnabled', 'UserType', 'CreatedDateTime',
               'Department', 'JobTitle', 'OnPremisesSyncEnabled', 'AssignedLicenses', 'LicenseAssignmentStates')
$hasSignIn = $true
try {
    # Mit signInActivity sind max. 120 Objekte pro Seite erlaubt – das SDK blättert automatisch
    $users = Get-MgUser -All -PageSize 120 -Property ($baseProps + 'SignInActivity')
} catch {
    Write-Warning "signInActivity nicht abrufbar (fehlt Entra ID P1 oder AuditLog.Read.All?): $($_.Exception.Message)"
    Write-Warning 'Export läuft ohne Anmeldedaten weiter.'
    $hasSignIn = $false
    $users = Get-MgUser -All -PageSize 999 -Property $baseProps
}
Write-Host "$($users.Count) Benutzer gefunden."
#endregion

#region Optional: M365-Nutzungsbericht
$m365 = @{}
if ($IncludeM365Activity) {
    Write-Host 'Lade M365-Nutzungsbericht (180 Tage) ...'
    try {
        $repFile = Join-Path $env:TEMP 'm365_active_user_detail.csv'
        Get-MgReportOffice365ActiveUserDetail -Period D180 -OutFile $repFile
        $rows = Import-Csv -Path $repFile -Encoding UTF8
        foreach ($r in $rows) { $m365[$r.'User Principal Name'] = $r }
        if ($rows.Count -gt 0 -and -not ($rows | Where-Object { $_.'User Principal Name' -like '*@*' })) {
            Write-Warning 'Die UPNs im Nutzungsbericht sind verschleiert. Deaktivieren unter: M365 Admin Center > Einstellungen > Organisationseinstellungen > Berichte.'
        }
    } catch {
        Write-Warning "M365-Nutzungsbericht nicht abrufbar: $($_.Exception.Message)"
    }
}
#endregion

#region Auswertung
function Format-Date($d) {
    if ($d) { return ([datetime]$d).ToLocalTime().ToString('yyyy-MM-dd HH:mm') }
    return ''
}

$now           = Get-Date
$inactiveBySku = @{}
$result        = New-Object System.Collections.Generic.List[object]

foreach ($u in $users) {
    $skuIds = @($u.AssignedLicenses | ForEach-Object { "$($_.SkuId)" })
    if ($LicensedOnly -and $skuIds.Count -eq 0) { continue }

    # Lizenzen inkl. Zuweisungsart (direkt / über Gruppe)
    $licTexts = foreach ($id in $skuIds) {
        $states = @($u.LicenseAssignmentStates | Where-Object { "$($_.SkuId)" -eq $id })
        $direct = @($states | Where-Object { -not $_.AssignedByGroup }).Count -gt 0
        $group  = @($states | Where-Object { $_.AssignedByGroup }).Count -gt 0
        $how    = if ($direct -and $group) { 'Direkt+Gruppe' } elseif ($group) { 'Gruppe' } else { 'Direkt' }
        "$(Get-SkuName $id) ($how)"
    }

    # Letzte Aktivität: bevorzugt letzte ERFOLGREICHE Anmeldung (interaktiv oder nicht-interaktiv)
    $si           = $u.SignInActivity
    $lastSuccess  = $si.LastSuccessfulSignInDateTime
    $lastInter    = $si.LastSignInDateTime
    $lastNonInter = $si.LastNonInteractiveSignInDateTime
    $lastActivity = if ($lastSuccess) { $lastSuccess } else {
        @($lastInter, $lastNonInter) | Where-Object { $_ } | Sort-Object -Descending | Select-Object -First 1
    }
    $daysInactive = if ($lastActivity) { [int][math]::Floor(($now - ([datetime]$lastActivity).ToLocalTime()).TotalDays) } else { $null }

    # Kategorie für die Bereinigung
    $kategorie =
        if (-not $hasSignIn)                                   { 'Unbekannt (keine Anmeldedaten)' }
        elseif ($skuIds.Count -eq 0)                           { 'Ohne Lizenz' }
        elseif (-not $u.AccountEnabled)                        { 'Deaktiviert, aber lizenziert' }
        elseif (-not $lastActivity)                            { 'Lizenziert, nie angemeldet' }
        elseif ($daysInactive -gt $InactiveDays)               { "Lizenziert, inaktiv > $InactiveDays Tage" }
        else                                                   { 'Aktiv' }

    if ($kategorie -notin @('Aktiv', 'Ohne Lizenz', 'Unbekannt (keine Anmeldedaten)')) {
        foreach ($id in $skuIds) { $inactiveBySku[$id] = 1 + [int]$inactiveBySku[$id] }
    }

    $row = [ordered]@{
        Kategorie                = $kategorie
        Anzeigename              = $u.DisplayName
        UPN                      = $u.UserPrincipalName
        Mail                     = $u.Mail
        Aktiviert                = $u.AccountEnabled
        Benutzertyp              = $u.UserType
        AusADSynchronisiert      = [bool]$u.OnPremisesSyncEnabled
        Abteilung                = $u.Department
        Position                 = $u.JobTitle
        Erstellt                 = Format-Date $u.CreatedDateTime
        AnzahlLizenzen           = $skuIds.Count
        Lizenzen                 = ($licTexts -join ' | ')
        LetzteAktivitaet         = Format-Date $lastActivity
        TageInaktiv              = $daysInactive
        LetzteErfolgreicheAnm    = Format-Date $lastSuccess
        LetzteInteraktiveAnm     = Format-Date $lastInter
        LetzteNichtInteraktivAnm = Format-Date $lastNonInter
    }

    if ($IncludeM365Activity) {
        $r = $m365[$u.UserPrincipalName]
        $row['Exchange_LetzteNutzung']   = $r.'Exchange Last Activity Date'
        $row['OneDrive_LetzteNutzung']   = $r.'OneDrive Last Activity Date'
        $row['SharePoint_LetzteNutzung'] = $r.'SharePoint Last Activity Date'
        $row['Teams_LetzteNutzung']      = $r.'Teams Last Activity Date'
    }

    $result.Add([pscustomobject]$row)
}

# Lizenzübersicht pro SKU
$skuSummary = foreach ($s in $skus) {
    $id = "$($s.SkuId)"
    [pscustomobject][ordered]@{
        Lizenz                 = Get-SkuName $id
        Status                 = $s.CapabilityStatus
        Gekauft                = $s.PrepaidUnits.Enabled
        Zugewiesen             = $s.ConsumedUnits
        Frei                   = $s.PrepaidUnits.Enabled - $s.ConsumedUnits
        ZugewiesenAnInaktive   = [int]$inactiveBySku[$id]
        Warnung                = $s.PrepaidUnits.Warning
        Gesperrt               = $s.PrepaidUnits.Suspended
    }
}
#endregion

#region Export
if (-not (Test-Path $OutputFolder)) { New-Item -ItemType Directory -Path $OutputFolder | Out-Null }
$enc   = if ($PSVersionTable.PSVersion.Major -ge 6) { 'utf8BOM' } else { 'UTF8' }
$stamp = Get-Date -Format 'yyyy-MM-dd_HHmm'

$userFile = Join-Path $OutputFolder "Entra_Lizenzen_Benutzer_$stamp.csv"
$skuFile  = Join-Path $OutputFolder "Entra_Lizenzen_Uebersicht_$stamp.csv"

$result     | Sort-Object Kategorie, Anzeigename | Export-Csv -Path $userFile -NoTypeInformation -Delimiter ';' -Encoding $enc
$skuSummary | Sort-Object Lizenz                 | Export-Csv -Path $skuFile  -NoTypeInformation -Delimiter ';' -Encoding $enc

Write-Host "`n=== Benutzer nach Kategorie ===" -ForegroundColor Cyan
$result | Group-Object Kategorie | Sort-Object Name | Format-Table @{n='Kategorie';e={$_.Name}}, Count -AutoSize

Write-Host '=== Lizenzübersicht ===' -ForegroundColor Cyan
$skuSummary | Sort-Object Lizenz | Format-Table Lizenz, Gekauft, Zugewiesen, Frei, ZugewiesenAnInaktive -AutoSize

Write-Host "Exportiert:`n  $userFile`n  $skuFile" -ForegroundColor Green
#endregion

Disconnect-MgGraph | Out-Null
