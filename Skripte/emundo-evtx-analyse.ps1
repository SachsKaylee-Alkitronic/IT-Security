# emundo-evtx-analyse.ps1 - analysiert KOPIERTE .evtx-Dateien des eMundo-Servers lokal (nur lesend).
# Aufruf: .\emundo-evtx-analyse.ps1 -Dir C:\Users\<du>\emundo-evtx > emundo-evtx-out.txt
param([Parameter(Mandatory)][string]$Dir)
$ErrorActionPreference = 'Continue'
function Section($t) { "`n==== $t ====" }
function Ev($file, $ids) {
  $p = Join-Path $Dir $file
  if (-not (Test-Path $p)) { return @() }
  $h = @{ Path = $p }; if ($ids) { $h.Id = $ids }
  @(Get-WinEvent -FilterHashtable $h -ErrorAction SilentlyContinue)
}
function Get-EvData($e) { $d = @{}; ([xml]$e.ToXml()).Event.EventData.Data | ForEach-Object { if ($_.Name) { $d[$_.Name] = $_.'#text' } }; $d }

Section 'Zeitraum je Protokoll'
Get-ChildItem $Dir -Filter *.evtx | ForEach-Object {
  $o = Get-WinEvent -Path $_.FullName -Oldest -MaxEvents 1 -ErrorAction SilentlyContinue
  $n = Get-WinEvent -Path $_.FullName -MaxEvents 1 -ErrorAction SilentlyContinue
  [pscustomobject]@{ Datei = $_.Name; Aeltestes = $o.TimeCreated; Neuestes = $n.TimeCreated }
} | Format-Table -AutoSize

$ssh = Ev 'OpenSSH%4Operational.evtx'
Section "OpenSSH: Ereignisse gesamt: $($ssh.Count)"
Section 'OpenSSH: ERFOLGREICHE Anmeldungen nach Benutzer, IP, Methode (mit erstem/letztem Zeitpunkt)'
$ssh | Where-Object Message -match 'Accepted (\S+) for (\S+) from (\S+)' | ForEach-Object {
  [void]($_.Message -match 'Accepted (\S+) for (\S+) from (\S+)'); [pscustomobject]@{ M = $matches[1]; U = $matches[2]; IP = $matches[3]; T = $_.TimeCreated }
} | Group-Object U, IP, M | ForEach-Object { [pscustomobject]@{ Anzahl = $_.Count; Wer = $_.Name; Erste = ($_.Group.T | Sort-Object)[0]; Letzte = ($_.Group.T | Sort-Object)[-1] } } | Sort-Object Letzte -Descending | Format-Table -AutoSize -Wrap
Section 'OpenSSH: fehlgeschlagene Anmeldungen nach Quell-IP (Top 30)'
$ssh | Where-Object Message -match 'Failed|Invalid user' | ForEach-Object { if ($_.Message -match 'from (\d+\.\d+\.\d+\.\d+)') { $matches[1] } } | Group-Object | Sort-Object Count -Descending | Select-Object -First 30 Count, Name | Format-Table -AutoSize
Section 'OpenSSH: probierte Benutzernamen (Top 40)'
$ssh | Where-Object Message -match 'Failed|Invalid user' | ForEach-Object { if ($_.Message -match '(?:invalid user |for )(\S+) from') { $matches[1] } } | Group-Object | Sort-Object Count -Descending | Select-Object -First 40 Count, Name | Format-Table -AutoSize
Section 'OpenSSH: Fehlversuche pro Tag'
$ssh | Where-Object Message -match 'Failed|Invalid user' | Group-Object { $_.TimeCreated.ToString('yyyy-MM-dd') } | Sort-Object Name | Select-Object Name, Count | Format-Table -AutoSize

$sec = Ev 'Security.evtx'
Section "Security: Ereignisse gesamt: $($sec.Count)"
Section 'Security 4624: ALLE Anmeldungen nach Typ, Konto, Prozess, IP (ohne SYSTEM/DWM/UMFD/ANONYMOUS)'
$sec | Where-Object Id -eq 4624 | ForEach-Object { $d = Get-EvData $_; if ($d.TargetUserName -notmatch '^(SYSTEM|LOKALER DIENST|NETZWERKDIENST|LOCAL SERVICE|NETWORK SERVICE|ANONYMOUS LOGON|ANONYMOUS-ANMELDUNG|DWM-\d+|UMFD-\d+|.*\$)$') { [pscustomobject]@{ K = "Typ $($d.LogonType) | $($d.TargetDomainName)\$($d.TargetUserName) | $(Split-Path -Leaf $d.ProcessName) | IP $($d.IpAddress) | $($d.AuthenticationPackageName)"; T = $_.TimeCreated } } } |
  Group-Object K | ForEach-Object { [pscustomobject]@{ Anzahl = $_.Count; Was = $_.Name; Erste = ($_.Group.T | Sort-Object)[0]; Letzte = ($_.Group.T | Sort-Object)[-1] } } | Sort-Object Letzte -Descending | Format-Table -AutoSize -Wrap
Section 'Security 4624/4625/4648/4672: alle Ereignisse 2026-11-22 06:20 bis 06:55 (Anmeldung lokaler Administrator 06:38)'
$sec | Where-Object { $_.Id -in 4624,4625,4648,4672,4634,4647 -and $_.TimeCreated -ge [datetime]'2026-11-22 06:20' -and $_.TimeCreated -le [datetime]'2026-11-22 06:55' } | Sort-Object TimeCreated | ForEach-Object { $d = Get-EvData $_; "$($_.TimeCreated.ToString('HH:mm:ss'))  $($_.Id)  Typ $($d.LogonType)  $($d.TargetDomainName)\$($d.TargetUserName)  Subjekt $($d.SubjectUserName)  Prozess $($d.ProcessName)  IP $($d.IpAddress)  Status $($d.Status)/$($d.SubStatus)" }
Section 'Security 4624 Typ 8 (Klartext-Netzwerkanmeldung, so meldet sich sshd mit Passwort an): jede einzelne'
$sec | Where-Object Id -eq 4624 | ForEach-Object { $d = Get-EvData $_; if ($d.LogonType -eq '8') { "$($_.TimeCreated)  $($d.TargetDomainName)\$($d.TargetUserName)  Prozess $($d.ProcessName)  IP $($d.IpAddress)" } }
Section 'Security 4625 pro Tag (Fehlanmeldungen)'
$sec | Where-Object Id -eq 4625 | Group-Object { $_.TimeCreated.ToString('yyyy-MM-dd') } | Sort-Object Name | Select-Object Name, Count | Format-Table -AutoSize
Section 'Security 4625: Fehlanmeldungen auf existierende Konten (Status 0xC000006A = falsches Kennwort)'
$sec | Where-Object Id -eq 4625 | ForEach-Object { $d = Get-EvData $_; if ($d.SubStatus -eq '0xc000006a') { "$($d.TargetDomainName)\$($d.TargetUserName) Typ $($d.LogonType)" } } | Group-Object | Sort-Object Count -Descending | Select-Object Count, Name | Format-Table -AutoSize -Wrap
Section 'Security 4625: Fehlanmeldungen nach IP und Benutzer (Top 30)'
$sec | Where-Object Id -eq 4625 | ForEach-Object { $d = Get-EvData $_; "$($d.TargetUserName) von $($d.IpAddress) Typ $($d.LogonType)" } | Group-Object | Sort-Object Count -Descending | Select-Object -First 30 Count, Name | Format-Table -AutoSize -Wrap
Section 'Security: Konten, Gruppen, Aufgaben, Dienste, Log geleert (4720 4722 4724 4728 4732 4738 4698 4697 1102)'
$sec | Where-Object Id -in 4720,4722,4724,4728,4732,4738,4698,4697,1102 | Sort-Object TimeCreated | Select-Object TimeCreated, Id, @{n='Text';e={($_.Message -split "`n")[0..12] -join ' | '}} | Format-List
Section 'Security 4688: gestartete Prozesse (falls Prozessueberwachung aktiv), Top 40 nach Programm'
$sec | Where-Object Id -eq 4688 | ForEach-Object { (Get-EvData $_).NewProcessName } | Group-Object | Sort-Object Count -Descending | Select-Object -First 40 Count, Name | Format-Table -AutoSize

$sys = Ev 'System.evtx'
Section "System: Ereignisse gesamt: $($sys.Count)"
Section 'System 7045: neu installierte Dienste'
$sys | Where-Object Id -eq 7045 | Sort-Object TimeCreated | ForEach-Object { $d = Get-EvData $_; "$($_.TimeCreated)  $($d.ServiceName)  |  $($d.ImagePath)  |  $($d.AccountName)" }
Section 'System: Start, Herunterfahren, Absturz, Updates, Dienstausfaelle (41 1001 1074 1076 6005 6006 6008 7031 7034 19 20 43 104)'
$sys | Where-Object Id -in 41,1001,1074,1076,6005,6006,6008,7031,7034,19,20,43,104 | Sort-Object TimeCreated | Select-Object TimeCreated, Id, ProviderName, @{n='Text';e={(($_.Message -split "`n")[0]).Trim()}} | Format-Table -AutoSize -Wrap
Section 'System: Fehler und Warnungen 2026-11-15 bis 2026-11-24'
$sys | Where-Object { $_.Level -in 1,2,3 -and $_.TimeCreated -ge [datetime]'2026-11-15' -and $_.TimeCreated -lt [datetime]'2026-11-24' } | Sort-Object TimeCreated | Select-Object TimeCreated, Id, ProviderName, @{n='Text';e={(($_.Message -split "`n")[0]).Trim()}} | Format-Table -AutoSize -Wrap
Section 'System: Ereignisse vom aktuellen Start (2026-12-08), inkl. EventLog-Dienst'
$sys | Where-Object { $_.TimeCreated -ge [datetime]'2026-12-08' } | Sort-Object TimeCreated | Select-Object TimeCreated, Id, ProviderName, LevelDisplayName, @{n='Text';e={(($_.Message -split "`n")[0]).Trim()}} | Format-Table -AutoSize -Wrap

$adm = Ev 'OpenSSH%4Admin.evtx'
Section "OpenSSH Admin: letzte 30 Ereignisse (von $($adm.Count))"
$adm | Select-Object -First 30 TimeCreated, Id, @{n='Text';e={(($_.Message -split "`n")[0]).Trim()}} | Format-Table -AutoSize -Wrap
Section 'FERTIG'
