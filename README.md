# AutoImport

**Plug in your camera or phone. Get your footage organized automatically.**

![Windows](https://img.shields.io/badge/platform-Windows-blue) ![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-blue) ![Status](https://img.shields.io/badge/status-experimental-orange)

AutoImport is a lightweight, offline Windows utility for creators who want to spend less time managing footage. It copies videos from Sony SD cards and compatible Android phones into separate folders organized by recording date. No paid software or cloud account is needed.

## What it does

- Detects connected devices in the background.
- Organizes footage by device and recording date.
- Copies original videos without re-encoding or reducing quality.
- Avoids saving identical files twice in the same date folder.
- Handles filename collisions without overwriting existing videos.
- Leaves the original footage on your device untouched.
- Starts automatically when you sign in to Windows.

## Folder structure

```text
Videos/
  OneYoungAdult/
    RAW/
      Sony/
        2026-12-08/
          20261208_SONY0109.MP4
      Android/
        2026-12-08/
          VID_20261208_143000.mp4
      AutoImport.log
```

The default destination is `%USERPROFILE%\Videos\OneYoungAdult\RAW`. It automatically uses your Windows username.

## Supported devices

| Device | Connection | Status |
| --- | --- | --- |
| Sony ZV-E10 II | SD card reader | Implemented, hardware testing pending |
| Other Sony cameras | SD card with `PRIVATE/M4ROOT/CLIP` | Potentially compatible |
| Android | USB File Transfer (MTP), `DCIM/Camera` | Experimental |
| iPhone, DJI, other cameras | | Not currently supported |

## Quick start

### 1. Download

On the GitHub repository page, click **Code > Download ZIP**. Extract the ZIP to a folder on your computer.

Alternatively, if Git is installed, open PowerShell and run:

```powershell
git clone https://github.com/Harsh-Sarvaiya/AutoImport.git
cd AutoImport
```

### 2. Install

Open the extracted folder in File Explorer, right-click an empty area and select **Open in Terminal** (or open PowerShell and navigate to that folder). Run:

```powershell
powershell -ExecutionPolicy Bypass -File .\Install-AutoImport.ps1
```

Review the scripts before running them. This command bypasses the execution policy for that PowerShell process, not permanently for your entire system. The installer copies the script into your local application data folder and registers a Windows scheduled task named `Sony AutoImport`.

### 3. Connect a device

**Sony:** Insert the SD card into your computer's card reader. Set the correct date, time and time zone on your camera before recording. Date-based filenames are optional.

**Android:** Connect using a data-capable USB cable, unlock the phone and select **File Transfer** in the USB notification. Keep the phone accessible during transfer. Only videos in `DCIM/Camera` are scanned.

### 4. Check your footage

Press `Win + R`, enter `%USERPROFILE%\Videos\OneYoungAdult\RAW`, and press Enter. Allow time for large videos to copy. Check the log and play the imported videos before removing or formatting the source card.

## Change the destination

Before installing, open `AutoImport.ps1` in Notepad and edit the first line. For example:

```powershell
$destination = 'D:\Footage\RAW'
```

Save the file and run the installer again. Sony and Android subfolders will be created inside your chosen destination. Existing imports are not moved automatically.

## How dates and duplicates work

Sony recording dates are read from matching XML metadata when available, otherwise the file's last modified date is used. Android uses a recognizable date in the filename, then media date, then modification date. Incorrect device clocks can result in incorrect folders.

Sony copies are verified using SHA-256 hashes against the original. Android MTP does not expose source hashes: the transfer is checked against the reported size, then the local copy is hash-verified. Duplicate detection compares content within the destination date folder. Android may temporarily transfer previously imported videos again after the program restarts.

## Troubleshooting

| Problem | What to check |
| --- | --- |
| Nothing happens | Check the scheduled task and `AutoImport.log`. |
| Sony card not detected | Confirm it contains `PRIVATE/M4ROOT/CLIP` and MP4 files. |
| Android not detected | Unlock the phone, select File Transfer and check that File Explorer can see `DCIM/Camera`. |
| Wrong recording date | Check the camera or phone clock. Existing recordings may retain incorrect dates. |
| Import failed | Check available disk space and the log. Reinsert the Sony card to retry. |

Check whether the background task is running:

```powershell
Get-ScheduledTask -TaskName 'Sony AutoImport'
```

View recent log entries (default destination):

```powershell
Get-Content "$HOME\Videos\OneYoungAdult\RAW\AutoImport.log" -Tail 30
```

## Updating

If you cloned the repository, run the following from its folder:

```powershell
git pull
powershell -ExecutionPolicy Bypass -File .\Install-AutoImport.ps1
```

If you downloaded a ZIP, download and extract the latest version, then rerun the installer. Reapply any custom destination setting before installing.

## Uninstalling

```powershell
Stop-ScheduledTask -TaskName 'Sony AutoImport'
Unregister-ScheduledTask -TaskName 'Sony AutoImport' -Confirm:$false
Remove-Item "$env:LOCALAPPDATA\AutoImport" -Recurse -Force
```

This removes the background task and installed scripts, not your imported footage.

## Project status and limitations

AutoImport is an early-stage project. Physical Windows, Sony and Android hardware testing is pending. Android compatibility varies by device. The program does not import photos, Sony metadata sidecars, or videos outside the supported folders. Completion notifications and wireless transfer are not implemented. Keep originals until you have verified your imports and backed them up.

## Feedback

Found a bug or want support for another camera? Open a GitHub issue with your device model, Windows version, and relevant log entries. Remove personal paths or other private information before posting.

Built for the OneYoungAdult creator workflow.