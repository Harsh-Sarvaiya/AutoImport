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
            $folder = Join-Path $destination $day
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
