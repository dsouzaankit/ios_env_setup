# Loop Segments iPhone Shortcuts

iPhone Shortcuts that [ios_3d_loop_segments](https://github.com/dsouzaankit/ios_3d_loop_segments)' Windows scripts run over USB (`shortcuts://run-shortcut?name=...`). What they are for, the scripts that call them, and how to build them by hand: that repo's `windows/README.md` → **iPhone Personal Hotspot**.

| File | iCloud link | Actions |
|------|-------------|---------|
| `Hotspot Screen On.shortcut` | [Hotspot Screen On](https://www.icloud.com/shortcuts/764f6ae3d0854012a02a9a23917e6df2) | **Set Personal Hotspot** On → **Open URLs** `prefs:root=INTERNET_TETHERING` (the Personal Hotspot screen, so the hotspot's Wi‑Fi name is advertised) |

`Hotspot Off` (Set Personal Hotspot Off → Go to Home Screen) has no export here yet: build it by hand from that README.

## Import on an iPhone

1. Put the `.shortcut` file in iCloud Drive → tap it in Files → **Add Shortcut**, or open the iCloud link (works only while sharing stays on).
2. **Keep the name exactly** (`Hotspot Screen On`, spaces included): the scripts run it by name. Other names need `-ShortcutName` / `-OffShortcutName`.
3. Run it once by hand and allow everything iOS asks, so USB runs don't stop on a prompt.

## Update the export

Shortcuts → long-press the shortcut → **Share** → **Options** → **Anyone** (signed, imports on any iPhone) → **Save to Files** → iCloud Drive. On the PC copy it from `%USERPROFILE%\iCloudDrive\iCloud~is~workflow~my~workflows` into this folder; if it doesn't show up, run [`..\icloud\Sync-iCloudDrive.ps1`](../icloud/README.md).
