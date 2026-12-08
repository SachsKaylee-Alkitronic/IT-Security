# emundo-inspect.ps1 - READ-ONLY inspection of the eMundo server (nothing is changed).
# Secrets (passwords in .bat files / task arguments) are redacted in the output.
$ErrorActionPreference = 'Continue'
$ProgressPreference = 'SilentlyContinue'
$since = (Get-Date).AddDays(-14)
function Section($t) { "`n==== $t ====" }
function Redact-Line([string]$l) {
  if ($l -match '(?i)\bnet\s+use\b') {
    $out = foreach ($tok in ($l.Trim() -split '\s+')) {
      if ($tok -match '(?i)^(net|use|delete|/y|\*)$' -or $tok -match '^\\\\' -or $tok -match '^[A-Za-z]:$' -or $tok -match '(?i)^/(user|persistent|savecred)') { $tok } else { '<REDACTED>' }
    }
    return ($out -join ' ')
  }
  $l = $l -replace '(?i)((pass(word|wd)?|pwd|secret|token|key)\s*[=:]\s*)\S+', '$1<REDACTED>'
  $l = $l -replace '(?i)(\s-(p|pw|password)\s+)\S+', '$1<REDACTED>'
  return $l
}
function Try-Run($t, [scriptblock]$b) { Section $t; try { & $b | Out-String -Width 220 } catch { "ERROR: $($_.Exception.Message)" } }
Try-Run 'System' {
  Get-CimInstance Win32_OperatingSystem | Select-Object Caption,Version,BuildNumber,InstallDate,LastBootUpTime | Format-List
  Get-CimInstance Win32_ComputerSystem | Select-Object Name,Domain,PartOfDomain,Manufacturer,Model | Format-List
  "Logged in as: $(whoami)"
  whoami /groups
  whoami /priv
}
Try-Run 'Disk space (works without admin)' { [System.IO.DriveInfo]::GetDrives() | Where-Object IsReady | Select-Object Name,@{n='SizeGB';e={[math]::Round($_.TotalSize/1GB,1)}},@{n='FreeGB';e={[math]::Round($_.AvailableFreeSpace/1GB,1)}} | Format-Table -AutoSize }
Try-Run 'Updates (latest 10 hotfixes)' { Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 10 HotFixID,Description,InstalledOn | Format-Table -AutoSize }
Try-Run 'Update services' { Get-Service wuauserv,UsoSvc -ErrorAction SilentlyContinue | Select-Object Name,Status,StartType | Format-Table -AutoSize }
Try-Run 'Defender' { Get-MpComputerStatus | Select-Object AntivirusEnabled,RealTimeProtectionEnabled,AntivirusSignatureLastUpdated,AMProductVersion | Format-List }
Try-Run 'Firewall profiles' { Get-NetFirewallProfile | Select-Object Name,Enabled | Format-Table -AutoSize }
Try-Run 'Local users' { Get-LocalUser | Select-Object Name,Enabled,LastLogon,PasswordLastSet,PasswordRequired,PasswordExpires | Format-Table -AutoSize }
Try-Run 'Local group Administrators (SID S-1-5-32-544)' { Get-LocalGroupMember -SID 'S-1-5-32-544' | Select-Object Name,ObjectClass,PrincipalSource | Format-Table -AutoSize }
Try-Run 'Local group Remote Management Users / Remote Desktop Users' { foreach ($g in 'S-1-5-32-580','S-1-5-32-555') { "[$g]"; Get-LocalGroupMember -SID $g -ErrorAction SilentlyContinue | Select-Object Name | Format-Table -AutoSize } }
Try-Run 'RDP enabled? (fDenyTSConnections: 1 = RDP off)' { (Get-ItemProperty 'HKLM:\System\CurrentControlSet\Control\Terminal Server').fDenyTSConnections }
Try-Run 'SSH service' { Get-Service sshd,ssh-agent -ErrorAction SilentlyContinue | Select-Object Name,Status,StartType | Format-Table -AutoSize }
Try-Run 'sshd_config (without comments)' { Get-Content "$env:ProgramData\ssh\sshd_config" | Where-Object { $_ -notmatch '^\s*#' -and $_.Trim() -ne '' } }
Try-Run 'authorized_keys (type and comment only, no key bodies)' {
  $files = @("$env:ProgramData\ssh\administrators_authorized_keys") + (Get-ChildItem 'C:\Users\*\.ssh\authorized_keys' -Force -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName })
  foreach ($f in $files) { if (Test-Path $f) { "[$f] modified: $((Get-Item $f).LastWriteTime)"; Get-Content $f | Where-Object { $_.Trim() -ne '' -and $_ -notmatch '^\s*#' } | ForEach-Object { $p = $_ -split '\s+'; "  type=$($p[0]) comment=$($p[-1])" } } else { "[$f] does not exist" } }
}
Try-Run 'Inbound firewall rules for 22/445/3389/5985 (enabled)' {
  Get-NetFirewallRule -Direction Inbound -Enabled True -Action Allow | ForEach-Object { $pf = $_ | Get-NetFirewallPortFilter; $af = $_ | Get-NetFirewallAddressFilter; if ($pf.LocalPort -match '^(22|445|3389|5985)$') { [pscustomobject]@{Name=$_.DisplayName;Port=$pf.LocalPort;Profile=$_.Profile;RemoteAddress=($af.RemoteAddress -join ',')} } } | Format-Table -AutoSize
}
Try-Run 'Listening ports with process' { Get-NetTCPConnection -State Listen | Select-Object LocalAddress,LocalPort,@{n='Process';e={(Get-Process -Id $_.OwningProcess -ErrorAction SilentlyContinue).ProcessName}} | Sort-Object LocalPort | Format-Table -AutoSize }
Try-Run 'Established connections (without loopback)' { Get-NetTCPConnection -State Established | Where-Object { $_.RemoteAddress -notmatch '^(127\.|::1)' } | Select-Object LocalPort,RemoteAddress,RemotePort,@{n='Process';e={(Get-Process -Id $_.OwningProcess -ErrorAction SilentlyContinue).ProcessName}} | Sort-Object RemoteAddress | Format-Table -AutoSize }
Try-Run 'Network drives (net use / SmbMapping)' { net use; Get-SmbMapping | Format-Table -AutoSize }
Try-Run 'Stored credentials (cmdkey: targets and users only)' { cmdkey /list }
Try-Run 'Scheduled tasks outside \Microsoft' {
  Get-ScheduledTask | Where-Object { $_.TaskPath -notlike '\Microsoft\*' } | ForEach-Object {
    $i = Get-ScheduledTaskInfo -TaskName $_.TaskName -TaskPath $_.TaskPath -ErrorAction SilentlyContinue
    $act = ($_.Actions | ForEach-Object { Redact-Line ("$($_.Execute) $($_.Arguments) (in $($_.WorkingDirectory))") }) -join ' | '
    $trg = ($_.Triggers | ForEach-Object { $_.CimClass.CimClassName + ' ' + $_.Repetition.Interval }) -join ' | '
    [pscustomobject]@{Task=$_.TaskName;State=$_.State;RunAs=$_.Principal.UserId;LogonType=$_.Principal.LogonType;RunLevel=$_.Principal.RunLevel;LastRun=$i.LastRunTime;LastResult=$i.LastTaskResult;NextRun=$i.NextRunTime;Triggers=$trg;Action=$act}
  } | Format-List
}
Try-Run 'sync-service.bat (passwords redacted) and its folder' {
  $bats = Get-ChildItem -Path C:\ -Filter sync-service.bat -Recurse -Depth 6 -ErrorAction SilentlyContinue -Force | Select-Object -First 5
  if (-not $bats) { 'sync-service.bat not found on C:\ (depth 6)' }
  foreach ($b in $bats) {
    "--- $($b.FullName) (modified $($b.LastWriteTime))"
    Get-Content $b.FullName | ForEach-Object { Redact-Line $_ }
    '--- folder listing (names, sizes, dates only):'
    Get-ChildItem $b.DirectoryName -Force | Select-Object Name,Length,LastWriteTime | Format-Table -AutoSize
    '--- ACL of the folder:'
    icacls $b.DirectoryName
  }
}
Try-Run 'Java' { cmd /c "java -version 2>&1" }
Try-Run 'OpenSSH log: size and time range' {
  $l = Get-WinEvent -ListLog 'OpenSSH/Operational' -ErrorAction SilentlyContinue
  "Enabled: $($l.IsEnabled)  Records: $($l.RecordCount)  MaxSize(MB): $([math]::Round($l.MaximumSizeInBytes/1MB,1))"
  $old = Get-WinEvent -LogName 'OpenSSH/Operational' -Oldest -MaxEvents 1 -ErrorAction SilentlyContinue
  "Oldest event: $($old.TimeCreated)"
}
$ev = @(Get-WinEvent -FilterHashtable @{LogName='OpenSSH/Operational'; StartTime=$since} -ErrorAction SilentlyContinue)
Try-Run 'OpenSSH: events in the last 14 days' { "Events: $($ev.Count)" }
Try-Run 'OpenSSH: failed logins / invalid users by source IP (top 25)' {
  $ev | Where-Object { $_.Message -match 'Failed|Invalid user' } | ForEach-Object { if ($_.Message -match 'from (\d+\.\d+\.\d+\.\d+)') { $matches[1] } } | Group-Object | Sort-Object Count -Descending | Select-Object -First 25 Count,Name | Format-Table -AutoSize
}
Try-Run 'OpenSSH: user names tried unsuccessfully (top 25)' {
  $ev | Where-Object { $_.Message -match 'Failed|Invalid user' } | ForEach-Object { if ($_.Message -match '(?:invalid user |for )(\S+) from') { $matches[1] } } | Group-Object | Sort-Object Count -Descending | Select-Object -First 25 Count,Name | Format-Table -AutoSize
}
Try-Run 'OpenSSH: successful logins (last 60)' {
  $ev | Where-Object { $_.Message -match 'Accepted' } | Sort-Object TimeCreated -Descending | Select-Object -First 60 | ForEach-Object { "$($_.TimeCreated)  $($_.Message -replace '\s+',' ')" }
}
Try-Run 'OpenSSH: successful logins grouped by user and source IP' {
  $ev | Where-Object { $_.Message -match 'Accepted (\S+) for (\S+) from (\d+\.\d+\.\d+\.\d+)' } | ForEach-Object { [void]($_.Message -match 'Accepted (\S+) for (\S+) from (\d+\.\d+\.\d+\.\d+)'); [pscustomobject]@{Method=$matches[1];User=$matches[2];IP=$matches[3];Time=$_.TimeCreated} } | Group-Object User,IP,Method | Sort-Object Count -Descending | Select-Object -First 40 Count,Name | Format-Table -AutoSize
}
Try-Run 'Security log: failed logons 4625 by source IP (last 14 days, top 25)' {
  Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4625; StartTime=$since} -MaxEvents 50000 -ErrorAction Stop | ForEach-Object { $d=@{}; ([xml]$_.ToXml()).Event.EventData.Data | ForEach-Object { $d[$_.Name]=$_.'#text' }; "$($d.IpAddress) (type $($d.LogonType))" } | Group-Object | Sort-Object Count -Descending | Select-Object -First 25 Count,Name | Format-Table -AutoSize
}
Try-Run 'Security log: successful network/remote logons 4624 type 3/10 (by user, IP, type)' {
  Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4624; StartTime=$since} -MaxEvents 50000 -ErrorAction Stop | ForEach-Object { $d=@{}; ([xml]$_.ToXml()).Event.EventData.Data | ForEach-Object { $d[$_.Name]=$_.'#text' }; if ($d.LogonType -in '3','10' -and $d.IpAddress -and $d.IpAddress -notin '-','127.0.0.1','::1') { "$($d.TargetUserName) from $($d.IpAddress) type $($d.LogonType)" } } | Group-Object | Sort-Object Count -Descending | Select-Object -First 40 Count,Name | Format-Table -AutoSize
}
Try-Run 'Security log: account and group changes, log cleared (4720,4722,4724,4728,4732,4738,1102)' {
  Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4720,4722,4724,4728,4732,4738,1102; StartTime=$since} -ErrorAction Stop | Select-Object TimeCreated,Id,@{n='Msg';e={($_.Message -split "`n")[0]}} | Format-Table -AutoSize
}
Try-Run 'System log: boot, shutdown, crash, service failures, updates (last 30 days)' {
  Get-WinEvent -FilterHashtable @{LogName='System'; Id=41,1001,1074,1076,6005,6006,6008,7031,7034,19,20,43; StartTime=(Get-Date).AddDays(-30)} -ErrorAction Stop | Sort-Object TimeCreated | Select-Object TimeCreated,Id,ProviderName,@{n='Msg';e={(($_.Message -split "`n")[0]).Trim()}} | Format-Table -AutoSize -Wrap
}
Try-Run 'System log: errors and warnings (last 25 days, newest 150)' {
  Get-WinEvent -FilterHashtable @{LogName='System'; Level=1,2,3; StartTime=(Get-Date).AddDays(-25)} -MaxEvents 150 -ErrorAction Stop | Select-Object TimeCreated,Id,ProviderName,LevelDisplayName,@{n='Msg';e={(($_.Message -split "`n")[0]).Trim()}} | Format-Table -AutoSize -Wrap
}
Try-Run 'Application log: errors (last 25 days, newest 100)' {
  Get-WinEvent -FilterHashtable @{LogName='Application'; Level=1,2; StartTime=(Get-Date).AddDays(-25)} -MaxEvents 100 -ErrorAction Stop | Select-Object TimeCreated,Id,ProviderName,@{n='Msg';e={(($_.Message -split "`n")[0]).Trim()}} | Format-Table -AutoSize -Wrap
}
Try-Run 'Product name and build from registry' { Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' | Select-Object ProductName,EditionID,DisplayVersion,CurrentBuild,UBR,InstallationType | Format-List }
Section 'DONE'
