$out = ".\entra-diag.txt"
$seit = (Get-Date).AddHours(-2)
& {
  "===== dsregcmd /status ====="
  dsregcmd /status

  "===== Ereignisse (Fehler/Warnungen, letzte 2 Std.) ====="
  'Microsoft-Windows-AAD/Operational',
  'Microsoft-Windows-User Device Registration/Admin',
  'Microsoft-Windows-DeviceManagement-Enterprise-Diagnostics-Provider/Admin' | ForEach-Object {
    Get-WinEvent -FilterHashtable @{LogName=$_; StartTime=$seit; Level=1,2,3} -ErrorAction SilentlyContinue |
      Select-Object TimeCreated, LogName, Id, Message | Format-List
  }

  "===== Alte Geräteverwaltungs-Einträge ====="
  Get-ChildItem HKLM:\SOFTWARE\Microsoft\Enrollments -ErrorAction SilentlyContinue |
    ForEach-Object { Get-ItemProperty $_.PSPath } | Where-Object UPN |
    Format-List PSChildName, UPN, ProviderID, DiscoveryServiceFullURL, EnrollmentState, EnrollmentType

  "===== Richtlinien Workplace Join / MDM ====="
  Get-ItemProperty HKLM:\SOFTWARE\Policies\Microsoft\Windows\WorkplaceJoin -ErrorAction SilentlyContinue
  Get-ItemProperty HKLM:\SOFTWARE\Policies\Microsoft\Windows\CurrentVersion\MDM -ErrorAction SilentlyContinue
} *>&1 | Out-File $out -Encoding utf8
"Fertig: $out"