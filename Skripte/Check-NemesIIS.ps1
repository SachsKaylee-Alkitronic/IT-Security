<#
  Check-NemesIIS.ps1  -  NUR LESEND, aendert nichts am System.
  Prueft einen IIS-Server auf NemesIIS (CVE-2026-142748) und iis2bleed (CVE-2026-145705).
  Ausfuehren: PowerShell "Als Administrator", dann:
      powershell -ExecutionPolicy Bypass -File .\Check-NemesIIS.ps1
  Ergebnis: Konsole + Datei NemesIIS-<Servername>-<Datum>.txt im aktuellen Ordner.
#>

$Since   = Get-Date '2026-11-25'      # Zeitraum fuer Log-/Datei-Suche
$OutFile = Join-Path (Get-Location) ("NemesIIS-{0}-{1:yyyyMMdd-HHmm}.txt" -f $env:COMPUTERNAME, (Get-Date))
Start-Transcript -Path $OutFile | Out-Null

function Section($t) { Write-Host ""; Write-Host ("=" * 70); Write-Host "  $t"; Write-Host ("=" * 70) }

# ---------------------------------------------------------------- 1. System
Section "1. Betriebssystem"
$cv = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
"{0} | Build {1}.{2} | DisplayVersion {3}" -f $cv.ProductName, $cv.CurrentBuild, $cv.UBR, $cv.DisplayVersion
"Letzter Neustart: {0}" -f (Get-CimInstance Win32_OperatingSystem).LastBootUpTime

# ---------------------------------------------------------------- 2. .NET Framework
Section "2. .NET Framework 4.x (NemesIIS betrifft 3.5 und 4.6.2 bis 4.8.1)"
$ndp = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full' -ErrorAction SilentlyContinue
if ($ndp) { "Version {0} | Release {1}" -f $ndp.Version, $ndp.Release } else { ".NET Framework 4.x nicht gefunden" }
$n35 = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\NET Framework Setup\NDP\v3.5' -ErrorAction SilentlyContinue
".NET 3.5 installiert: {0}" -f [bool]($n35.Install)

# ---------------------------------------------------------------- 3. ASP.NET in IIS
Section "3. IIS-Features (ohne ASP.NET kein NemesIIS)"
if (Get-Command Get-WindowsFeature -ErrorAction SilentlyContinue) {
  Get-WindowsFeature Web-Server, Web-Asp-Net, Web-Asp-Net45, Web-Net-Ext, Web-Net-Ext45, Web-ASP, NET-Framework-45-ASPNET |
    Format-Table Name, DisplayName, InstallState -AutoSize | Out-String -Width 200
} else { "Get-WindowsFeature nicht verfuegbar (kein Server-OS?)" }

Section "4. Websites und App-Pools (managedRuntimeVersion v4.0/v2.0 = ASP.NET Framework)"
try {
  Import-Module WebAdministration -ErrorAction Stop
  Get-Website | ForEach-Object {
    "{0} | Status {1} | Pfad {2} | Bindings: {3}" -f $_.Name, $_.State, $_.PhysicalPath,
      (($_.Bindings.Collection | ForEach-Object { "$($_.protocol) $($_.bindingInformation)" }) -join ', ')
  }
  ""
  Get-ChildItem IIS:\AppPools | Select-Object Name, State, managedRuntimeVersion, managedPipelineMode |
    Format-Table -AutoSize | Out-String -Width 200
  ""
  "Anwendungen unterhalb der Sites:"
  Get-WebApplication | Select-Object @{n='Site';e={$_.GetParentElement().Attributes['name'].Value}}, Path, applicationPool, PhysicalPath |
    Format-Table -AutoSize | Out-String -Width 250
} catch { "WebAdministration-Modul nicht ladbar: $_" }

# ---------------------------------------------------------------- 5. Updates
Section "5. Installierte Updates seit 2026-11-01 (gesucht: .NET- und Windows-Update vom 08.12.2026)"
try {
  $ses  = New-Object -ComObject Microsoft.Update.Session
  $srch = $ses.CreateUpdateSearcher()
  $cnt  = $srch.GetTotalHistoryCount()
  if ($cnt -gt 0) {
    $srch.QueryHistory(0, $cnt) | Where-Object { $_.Date -gt (Get-Date '2026-11-01') } |
      Sort-Object Date -Descending |
      Select-Object Date, @{n='Ergebnis';e={ switch ($_.ResultCode) {2{'OK'} 3{'OK mit Fehlern'} 4{'FEHLER'} 5{'Abgebrochen'} default{$_} } }}, Title |
      Format-Table -AutoSize -Wrap | Out-String -Width 250
  } else { "Keine Windows-Update-Historie gefunden (evtl. WSUS/RMM-Tool)" }
} catch { "Update-Historie nicht lesbar: $_" }
"Get-HotFix (letzte 10):"
Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 10 HotFixID, Description, InstalledOn |
  Format-Table -AutoSize | Out-String
"Ausstehender Neustart: {0}" -f (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired')

# ---------------------------------------------------------------- 6. HTTP/2 (iis2bleed)
Section "6. HTTP/2 in http.sys (fehlender Wert = Standard, d.h. HTTP/2 AN)"
$hp = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Services\HTTP\Parameters' -ErrorAction SilentlyContinue
"EnableHttp2Tls       = {0}" -f $(if ($null -ne $hp.EnableHttp2Tls) { $hp.EnableHttp2Tls } else { '(nicht gesetzt)' })
"EnableHttp2Cleartext = {0}" -f $(if ($null -ne $hp.EnableHttp2Cleartext) { $hp.EnableHttp2Cleartext } else { '(nicht gesetzt)' })

# ---------------------------------------------------------------- 7. machineKey
Section "7. Explizite machineKey-Eintraege in web.config (iis2bleed kann machineKey leaken)"
$paths = @()
try { $paths += Get-Website | ForEach-Object { [Environment]::ExpandEnvironmentVariables($_.PhysicalPath) } } catch {}
try { $paths += Get-WebApplication | ForEach-Object { [Environment]::ExpandEnvironmentVariables($_.PhysicalPath) } } catch {}
$paths += "$env:windir\Microsoft.NET\Framework64\v4.0.30319\Config", "$env:windir\Microsoft.NET\Framework\v4.0.30319\Config"
$paths = $paths | Where-Object { $_ -and (Test-Path $_) } | Sort-Object -Unique
$hits = foreach ($p in $paths) {
  Get-ChildItem $p -Filter web.config -Recurse -ErrorAction SilentlyContinue |
    Select-String -Pattern '<machineKey' -SimpleMatch -ErrorAction SilentlyContinue
}
if ($hits) { $hits | ForEach-Object { "{0}:{1}  (Schluesselwerte hier bewusst NICHT ausgegeben)" -f $_.Path, $_.LineNumber } }
else { "Kein expliziter machineKey gefunden (dann AutoGenerate)" }

# ---------------------------------------------------------------- 8. Logs
Section "8. IIS-Logs seit $($Since.ToString('yyyy-MM-dd')): verdaechtige Anfragen von EXTERNEN IPs"
$logRoots = @()
try { $logRoots += Get-Website | ForEach-Object { [Environment]::ExpandEnvironmentVariables($_.logFile.directory) } } catch {}
$logRoots += 'C:\inetpub\logs\LogFiles'
$logRoots = $logRoots | Where-Object { Test-Path $_ } | Sort-Object -Unique
"Log-Ordner: $($logRoots -join '; ')"
$logs = foreach ($r in $logRoots) { Get-ChildItem $r -Recurse -Filter *.log -ErrorAction SilentlyContinue | Where-Object LastWriteTime -gt $Since }
"Logdateien im Zeitraum: $(@($logs).Count)"

# Traversal und Unicode-Anfuehrungszeichen (roh und URL-kodiert)
$pattern = '\.\./|\.\.\\|%2e%2e|%252e|%c0%ae|%e2%80%9[89cd]|' + [char]0x2018 + '|' + [char]0x2019 + '|' + [char]0x201C + '|' + [char]0x201D
$internal = '^(10\.|192\.168\.|172\.(1[6-9]|2\d|3[01])\.|127\.|::1|fe80)'
$sus = foreach ($l in $logs) {
  Get-Content $l.FullName -ErrorAction SilentlyContinue | Where-Object { $_ -notmatch '^#' -and $_ -match $pattern } |
    ForEach-Object {
      $f = $_ -split ' '
      # W3C-Standardfelder: date time s-ip cs-method cs-uri-stem cs-uri-query s-port cs-username c-ip ...
      if ($f.Count -gt 8 -and $f[8] -notmatch $internal) { "$($l.Name): $_" }
    }
}
"Treffer verdaechtiger Muster (extern): $(@($sus).Count)"
$sus | Select-Object -First 40

""
"Externe Anfragen mit Status 500 pro Tag (Haeufung kann auf Angriffsversuche deuten):"
$e500 = foreach ($l in $logs) {
  Get-Content $l.FullName -ErrorAction SilentlyContinue | Where-Object { $_ -notmatch '^#' } | ForEach-Object {
    $f = $_ -split ' '
    if ($f.Count -gt 11 -and $f[8] -notmatch $internal -and $f[11] -eq '500') { $f[0] }
  }
}
$e500 | Group-Object | Sort-Object Name | Format-Table Name, Count -AutoSize | Out-String

""
"Externe Client-IPs gesamt im Zeitraum (Top 15):"
$ext = foreach ($l in $logs) {
  Get-Content $l.FullName -ErrorAction SilentlyContinue | Where-Object { $_ -notmatch '^#' } | ForEach-Object {
    $f = $_ -split ' '; if ($f.Count -gt 8 -and $f[8] -notmatch $internal) { $f[8] }
  }
}
$ext | Group-Object | Sort-Object Count -Descending | Select-Object -First 15 Count, Name | Format-Table -AutoSize | Out-String

# ---------------------------------------------------------------- 9. Dateien
Section "9. Neue/geaenderte ausfuehrbare Web-Dateien seit $($Since.ToString('yyyy-MM-dd')) (Webshells)"
$webRoots = $paths | Where-Object { $_ -notmatch 'Microsoft.NET' }
$changed = foreach ($w in $webRoots) {
  Get-ChildItem $w -Recurse -File -Include *.aspx, *.ashx, *.asmx, *.asp, *.config, *.dll, *.cshtml, *.svc, *.php -ErrorAction SilentlyContinue |
    Where-Object { $_.LastWriteTime -gt $Since -or $_.CreationTime -gt $Since }
}
"Treffer: $(@($changed).Count)"
$changed | Sort-Object LastWriteTime -Descending | Select-Object -First 50 LastWriteTime, CreationTime, Length, FullName |
  Format-Table -AutoSize | Out-String -Width 300

# ---------------------------------------------------------------- 10. Events
Section "10. App-Pool-Abstuerze und w3wp-Kindprozesse seit $($Since.ToString('yyyy-MM-dd'))"
"WAS-Ereignisse (5002/5009/5010/5011/5013 = App-Pool-Probleme):"
Get-WinEvent -FilterHashtable @{LogName='System'; ProviderName='Microsoft-Windows-WAS'; StartTime=$Since} -ErrorAction SilentlyContinue |
  Where-Object Id -in 5002,5009,5010,5011,5013 | Group-Object Id | Format-Table Name, Count -AutoSize | Out-String
"Anwendungsabstuerze von w3wp.exe (Event 1000):"
Get-WinEvent -FilterHashtable @{LogName='Application'; Id=1000; StartTime=$Since} -ErrorAction SilentlyContinue |
  Where-Object Message -match 'w3wp' | Select-Object -First 10 TimeCreated, @{n='Msg';e={($_.Message -split "`n")[0]}} |
  Format-Table -AutoSize -Wrap | Out-String -Width 250
"Prozessstarts mit Eltern w3wp.exe (Event 4688, nur wenn Prozessueberwachung aktiv ist):"
$p = Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4688; StartTime=$Since} -ErrorAction SilentlyContinue |
  Where-Object { $_.Message -match 'w3wp\.exe' }
if ($p) { $p | Select-Object -First 30 TimeCreated, @{n='Msg';e={ ($_.Message -split "`n" | Select-String 'Neuer Prozessname|New Process Name|Erstellerprozessname|Creator Process Name') -join ' | ' }} |
  Format-Table -AutoSize -Wrap | Out-String -Width 300 }
else { "Keine Treffer (oder Ueberwachung der Prozesserstellung ist nicht aktiv)" }

Stop-Transcript | Out-Null
Write-Host ""
Write-Host "Fertig. Ergebnis: $OutFile"
