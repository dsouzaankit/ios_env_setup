# Force iCloud Drive to sync on the PC

iCloud for Windows (desktop install here, `C:\Program Files (x86)\Common Files\Apple\Internet Services\`) has no **Sync now** button. Used when a file saved on the iPhone (shortcut exports, `last_refresh.txt`) or copied from the PC (IPAs / zips to iCloud Downloads) doesn't show up on the other side.

| Folder | PC path | Phone (Files → iCloud Drive) |
|--------|---------|------------------------------|
| Shortcuts app | `%USERPROFILE%\iCloudDrive\iCloud~is~workflow~my~workflows` | **Shortcuts** |
| Downloads | `%USERPROFILE%\iCloudDrive\Downloads` | **Downloads** |

## Script

[`Sync-iCloudDrive.ps1`](Sync-iCloudDrive.ps1) restarts iCloud Drive's sync process (step 3 below), pins the folder with `-Pin` (step 2), can wait for files to arrive, then lists the folder (default: the Shortcuts folder):

```powershell
.\Sync-iCloudDrive.ps1 -WaitFor 'Once-a-day.shortcut','SideStore Refresh.shortcut' -Pin
```

`-Folder "$env:USERPROFILE\iCloudDrive\Downloads"` for another folder, `-TimeoutSec` to wait longer (default 120 s).

## By hand

1. **Phone first:** Files → iCloud Drive → the folder → pull down to refresh; wait until the file shows no upload (cloud-with-arrow) icon. Low Power Mode or cellular-only can hold uploads back.
2. **Download a file the PC only lists** (cloud icon in Explorer, size shown but not local): right-click → **Always keep on this device**, or:

   ```powershell
   attrib +P -U "$env:USERPROFILE\iCloudDrive\iCloud~is~workflow~my~workflows\last_refresh.txt"
   ```

3. **Still old or missing:** restart iCloud Drive's sync process (it re-checks the server on start):

   ```powershell
   Stop-Process -Name iCloudDrive -Force; Start-Process "C:\Program Files (x86)\Common Files\Apple\Internet Services\iCloudDrive.exe"
   ```

   If that doesn't help: tray icon → quit iCloud and reopen it from the Start menu, or sign out and back in (last resort: re-downloads everything).

A file's **LastWriteTime** on the PC can be the time it synced, not the time the phone wrote it.
