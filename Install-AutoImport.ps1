$ErrorActionPreference = 'Stop'
Stop-ScheduledTask -TaskName 'Sony AutoImport' -ErrorAction SilentlyContinue
$folder = Join-Path $env:LOCALAPPDATA 'AutoImport'
New-Item -ItemType Directory -Force -Path $folder | Out-Null
$script = Join-Path $folder 'AutoImport.ps1'
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'AutoImport.ps1') -Destination $script -Force
$action = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument ('-NoProfile -STA -WindowStyle Hidden -ExecutionPolicy Bypass -File "' + $script + '"')
$user = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name
$trigger = New-ScheduledTaskTrigger -AtLogOn -User $user
$settings = New-ScheduledTaskSettingsSet -ExecutionTimeLimit ([timespan]::Zero) -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -MultipleInstances IgnoreNew
Register-ScheduledTask -TaskName 'Sony AutoImport' -Action $action -Trigger $trigger -Settings $settings -User $user -Force | Out-Null
Start-ScheduledTask -TaskName 'Sony AutoImport'
Write-Host 'AutoImport installed. Insert your Sony SD card or connect your unlocked Android phone in File Transfer mode.'
