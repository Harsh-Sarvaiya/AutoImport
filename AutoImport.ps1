$destination = Join-Path $env:USERPROFILE 'Videos\OneYoungAdult\RAW'
$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory -Force -Path $destination | Out-Null
$log = Join-Path $destination 'AutoImport.log'
function Log($message) { Add-Content -LiteralPath $log -Value "$(Get-Date -Format s) $message" }
function Get-RecordingDate($file) {
    $xmlPath = Join-Path $file.DirectoryName ($file.BaseName + 'M01.XML')
    if (Test-Path -LiteralPath $xmlPath) {
        try {
            [xml]$xml = Get-Content -LiteralPath $xmlPath -Raw
            $node = $xml.SelectSingleNode("//*[local-name()='CreationDate']")
            if ($node -and $node.GetAttribute('value')) { return ([datetimeoffset]::Parse($node.GetAttribute('value'))).ToString('yyyy-MM-dd') }
        } catch { Log "Metadata error: $($file.Name)" }
    }
    return $file.LastWriteTime.ToString('yyyy-MM-dd')
}
function Import-Card($root) {
    $clips = Join-Path $root 'PRIVATE\M4ROOT\CLIP'
    if (!(Test-Path -LiteralPath $clips)) { return }
    foreach ($file in Get-ChildItem -LiteralPath $clips -File -Filter '*.MP4') {
        try {
            $day = Get-RecordingDate $file
            $folder = Join-Path (Join-Path $destination 'Sony') $day
            New-Item -ItemType Directory -Force -Path $folder | Out-Null
            $hash = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash
            $target = Join-Path $folder $file.Name
            if (Test-Path -LiteralPath $target) {
                if ((Get-FileHash -LiteralPath $target).Hash -eq $hash) { continue }
                $target = Join-Path $folder ($file.BaseName + '_' + $hash.Substring(0,16) + $file.Extension)
                if (Test-Path -LiteralPath $target) {
                    if ((Get-FileHash -LiteralPath $target).Hash -eq $hash) { continue }
                    throw 'Destination collision'
                }
            }
            $temp = $target + '.partial'
            Copy-Item -LiteralPath $file.FullName -Destination $temp -Force
            if ((Get-FileHash -LiteralPath $temp).Hash -ne $hash) { Remove-Item -LiteralPath $temp; throw 'Copy verification failed' }
            Move-Item -LiteralPath $temp -Destination $target
            Log "Imported $target"
        } catch { Log "ERROR $($file.Name): $_" }
    }
}

function Import-Android {
    $shell = New-Object -ComObject Shell.Application
    $computer = $shell.NameSpace(17)
    foreach ($device in $computer.Items()) {
        if (!$device.IsFolder -or $device.IsFileSystem) { continue }
        foreach ($storage in $device.GetFolder.Items()) {
            if (!$storage.IsFolder) { continue }
            $dcim = $storage.GetFolder.ParseName('DCIM')
            if (!$dcim -or !$dcim.IsFolder) { continue }
            $camera = $dcim.GetFolder.ParseName('Camera')
            if (!$camera -or !$camera.IsFolder) { continue }
            foreach ($item in $camera.GetFolder.Items()) {
                if ($item.IsFolder -or $item.Name -notmatch '\.(mp4|mov|3gp|mkv|webm)
while ($true) {
    try {
        $present = @{}
        foreach ($drive in Get-CimInstance Win32_LogicalDisk | Where-Object { $_.DriveType -in 2,3 }) {
            $root = $drive.DeviceID + '\'
            if (!(Test-Path -LiteralPath (Join-Path $root 'PRIVATE\M4ROOT\CLIP'))) { continue }
            $key = $root + $drive.VolumeSerialNumber
            $present[$key] = $true
            if (!$seen.ContainsKey($key)) { Import-Card $root }
        }
        $seen = $present
    } catch { Log "Scan error: $_" }
    try { Import-Android } catch { Log "Android scan error: $_" }
    Start-Sleep -Seconds 5
}
) { continue }
                $stage = Join-Path $env:TEMP ('AutoImport-' + [guid]::NewGuid())
                try {
                    $size = [long]$item.ExtendedProperty('System.Size')
                    if ($size -le 0) { throw 'Phone did not report file size' }
                    $day = $null
                    if ($item.Name -match '(20\d{2})[-_]?(\d{2})[-_]?(\d{2})') {
                        try { $day = ([datetime]::new([int]$Matches[1],[int]$Matches[2],[int]$Matches[3])).ToString('yyyy-MM-dd') } catch {}
                    }
                    if (!$day) {
                        $date = $item.ExtendedProperty('System.Media.DateEncoded')
                        if (!$date) { $date = $item.ModifyDate }
                        if (!$date) { throw 'No recording date available' }
                        $day = ([datetime]$date).ToString('yyyy-MM-dd')
                    }
                    $folder = Join-Path (Join-Path $destination 'Android') $day
                    New-Item -ItemType Directory -Force -Path $folder | Out-Null
                    $key = "$($device.Name)|$($storage.Name)|$($item.Name)|$size|$($item.ModifyDate)"
                    if ($androidSeen.ContainsKey($key) -and (Test-Path -LiteralPath $androidSeen[$key])) { continue }
                    New-Item -ItemType Directory -Path $stage | Out-Null
                    $shell.NameSpace($stage).CopyHere($item, 1044)
                    $local = Join-Path $stage $item.Name
                    $deadline = (Get-Date).AddMinutes(30)
                    do {
                        Start-Sleep -Seconds 2
                        if (Test-Path -LiteralPath $local) {
                            $info = Get-Item -LiteralPath $local
                            if ($info.Length -eq $size) {
                                try {
                                    $stream = [IO.File]::Open($local,'Open','Read','None')
                                    $stream.Dispose()
                                    break
                                } catch {}
                            }
                        }
                    } while ((Get-Date) -lt $deadline)
                    if (!(Test-Path -LiteralPath $local) -or (Get-Item -LiteralPath $local).Length -ne $size) { throw 'Phone copy incomplete' }
                    $hash = (Get-FileHash -LiteralPath $local).Hash
                    $target = Join-Path $folder $item.Name
                    if ((Test-Path -LiteralPath $target) -and (Get-FileHash -LiteralPath $target).Hash -ne $hash) {
                        $target = Join-Path $folder ([IO.Path]::GetFileNameWithoutExtension($item.Name) + '_' + $hash.Substring(0,16) + [IO.Path]::GetExtension($item.Name))
                    }
                    if (!(Test-Path -LiteralPath $target)) {
                        $partial = $target + '.partial'
                        Copy-Item -LiteralPath $local -Destination $partial -Force
                        if ((Get-FileHash -LiteralPath $partial).Hash -ne $hash) { throw 'Local copy verification failed' }
                        Move-Item -LiteralPath $partial -Destination $target
                        Log "Imported Android $target"
                    }
                    if ((Get-FileHash -LiteralPath $target).Hash -ne $hash) { throw 'Destination collision' }
                    $androidSeen[$key] = $target
                } catch { Log "Android ERROR $($item.Name): $_" }
                finally { if (Test-Path -LiteralPath $stage) { Remove-Item -LiteralPath $stage -Recurse -Force -ErrorAction SilentlyContinue } }
            }
        }
    }
}
$androidSeen = @{}

$seen = @{}
while ($true) {
    try {
        $present = @{}
        foreach ($drive in Get-CimInstance Win32_LogicalDisk | Where-Object { $_.DriveType -in 2,3 }) {
            $root = $drive.DeviceID + '\'
            if (!(Test-Path -LiteralPath (Join-Path $root 'PRIVATE\M4ROOT\CLIP'))) { continue }
            $key = $root + $drive.VolumeSerialNumber
            $present[$key] = $true
            if (!$seen.ContainsKey($key)) { Import-Card $root }
        }
        $seen = $present
    } catch { Log "Scan error: $_" }
    Start-Sleep -Seconds 5
}
