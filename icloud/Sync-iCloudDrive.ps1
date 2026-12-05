<#
.SYNOPSIS
  Force iCloud for Windows to re-sync iCloud Drive (it has no "Sync now" button).

.DESCRIPTION
  1. Restarts iCloudDrive.exe, which re-checks the server when it starts.
  2. Optionally pins (downloads) the given files/folders: attrib +P -U, same as
     Explorer's "Always keep on this device".
  3. Optionally waits until the named files exist locally, then lists the folder.

.PARAMETER Folder
  Folder to list/wait in. Default: the Shortcuts app's iCloud folder
  (%USERPROFILE%\iCloudDrive\iCloud~is~workflow~my~workflows).

.PARAMETER WaitFor
  File names (relative to -Folder) to wait for, e.g. 'SideStore Refresh.shortcut'.

.PARAMETER Pin
  Also pin -Folder (recursively) so its files are downloaded, not just listed.

.PARAMETER TimeoutSec
  How long to wait for -WaitFor files. Default 120.

.EXAMPLE
  .\Sync-iCloudDrive.ps1
.EXAMPLE
  .\Sync-iCloudDrive.ps1 -WaitFor 'Once-a-day.shortcut','SideStore Refresh.shortcut' -Pin
.EXAMPLE
  .\Sync-iCloudDrive.ps1 -Folder "$env:USERPROFILE\iCloudDrive\Downloads"
#>
[CmdletBinding()]
param(
    [string]$Folder = (Join-Path $env:USERPROFILE 'iCloudDrive\iCloud~is~workflow~my~workflows'),
    [string[]]$WaitFor = @(),
    [switch]$Pin,
    [int]$TimeoutSec = 120
)

$ErrorActionPreference = 'Stop'

# Locate iCloudDrive.exe: running process first, then the desktop-installer path.
$proc = Get-Process -Name iCloudDrive -ErrorAction SilentlyContinue | Select-Object -First 1
$exe = if ($proc -and $proc.Path) { $proc.Path } else {
    'C:\Program Files (x86)\Common Files\Apple\Internet Services\iCloudDrive.exe'
}
if (-not (Test-Path -LiteralPath $exe)) {
    throw "iCloudDrive.exe not found at '$exe'. Is iCloud for Windows (desktop installer) installed? The Microsoft Store version: quit and reopen iCloud from the tray instead."
}

Write-Host "Restarting iCloud Drive sync: $exe"
if ($proc) {
    Stop-Process -Name iCloudDrive -Force
    Start-Sleep -Seconds 2
}
Start-Process -FilePath $exe

if (-not (Test-Path -LiteralPath $Folder)) {
    Write-Warning "Folder not found yet: $Folder (it appears after the first sync)."
    return
}

if ($Pin) {
    Write-Host "Pinning (download, keep on this device): $Folder"
    & attrib.exe +P -U "$Folder\*" /S /D | Out-Null
}

if ($WaitFor.Count -gt 0) {
    $deadline = (Get-Date).AddSeconds($TimeoutSec)
    do {
        $missing = @($WaitFor | Where-Object { -not (Test-Path -LiteralPath (Join-Path $Folder $_)) })
        if ($missing.Count -eq 0) { break }
        Start-Sleep -Seconds 3
    } while ((Get-Date) -lt $deadline)

    if ($missing.Count -gt 0) {
        Write-Warning ("Still missing after {0}s: {1}. On the phone: Files -> the folder -> pull to refresh; wait until the upload icon is gone, then run this again." -f $TimeoutSec, ($missing -join ', '))
    } else {
        Write-Host "All present: $($WaitFor -join ', ')"
    }
}

Get-ChildItem -LiteralPath $Folder |
    Sort-Object LastWriteTime -Descending |
    Format-Table Name, Length, LastWriteTime -AutoSize
