# AutoImport

Automatically copy Sony ZV-E10 II and Android camera footage into date-based folders on Windows. No additional software required.

## Installation

Open PowerShell in the repository folder and run:

```powershell
powershell -ExecutionPolicy Bypass -File .\Install-AutoImport.ps1
```

Insert your SD card. The scheduled task runs at login and checks for cards every five seconds.

## Destination

`%USERPROFILE%\Videos\OneYoungAdult\RAW\Sony\YYYY-MM-DD\`

`%USERPROFILE%\Videos\OneYoungAdult\RAW\Android\YYYY-MM-DD\`

Existing imports are not moved automatically. For Android, unlock the phone and select USB File Transfer. Only DCIM/Camera is scanned. Dates come from recognizable filenames, media date, or modification date. MTP transfers are checked against reported size and local copies are hash-verified; source hashes are unavailable. After restarting the importer, Android files may be copied temporarily again for duplicate checking.

To update an existing installation, run `git pull` and rerun the installer.

The importer reads Sony XML recording dates when available, otherwise uses the last modified date. It verifies copies using SHA-256, skips matching files in the destination date folder, and preserves source files. Activity is logged in `AutoImport.log`.

## Uninstall

```powershell
Stop-ScheduledTask -TaskName 'Sony AutoImport'
Unregister-ScheduledTask -TaskName 'Sony AutoImport' -Confirm:$false
```

## Limitations

Supports Sony `PRIVATE/M4ROOT/CLIP` MP4 files and Android MTP devices exposing DCIM/Camera. Android support is experimental and has not been tested on physical devices. Reinsert the card to retry failed imports. No completion notifications yet. Not tested on physical Windows hardware or a Sony card; test with a few clips first.
