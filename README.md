# AutoImport

Automatically copy Sony ZV-E10 II MP4 footage into date-based folders on Windows. No additional software required.

## Installation

Open PowerShell in the repository folder and run:

```powershell
powershell -ExecutionPolicy Bypass -File .\Install-AutoImport.ps1
```

Insert your SD card. The scheduled task runs at login and checks for cards every five seconds.

## Destination

`%USERPROFILE%\Videos\OneYoungAdult\RAW\YYYY-MM-DD\`

The importer reads Sony XML recording dates when available, otherwise uses the last modified date. It verifies copies using SHA-256, skips matching files in the destination date folder, and preserves source files. Activity is logged in `AutoImport.log`.

## Uninstall

```powershell
Stop-ScheduledTask -TaskName 'Sony AutoImport'
Unregister-ScheduledTask -TaskName 'Sony AutoImport' -Confirm:$false
```

## Limitations

Supports Sony `PRIVATE/M4ROOT/CLIP` MP4 files. Reinsert the card to retry failed imports. No completion notifications yet. Not tested on physical Windows hardware or a Sony card; test with a few clips first.
