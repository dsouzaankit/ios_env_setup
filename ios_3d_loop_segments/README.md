# Loop Segments iPhone Shortcuts

iPhone Shortcuts for [ios_3d_loop_segments](https://github.com/dsouzaankit/ios_3d_loop_segments): its Windows scripts run `Hotspot Screen On` over USB (`shortcuts://run-shortcut?name=...`), and the iPhone's unplug automation runs `Hotspot Off Unless Held`. What they are for, the scripts involved, and how to build them by hand: that repo's `windows/README.md` → **iPhone Personal Hotspot**.

| File | iCloud link | Actions |
|------|-------------|---------|
| `Hotspot Screen On.shortcut` | [Hotspot Screen On](https://www.icloud.com/shortcuts/764f6ae3d0854012a02a9a23917e6df2) | **Set Personal Hotspot** On → **Open URLs** `prefs:root=INTERNET_TETHERING` (the Personal Hotspot screen, so the hotspot's Wi‑Fi name is advertised) |
| `Hotspot Off Unless Held.shortcut` | [Hotspot Off Unless Held](https://www.icloud.com/shortcuts/b25951f8e5534d7ba763d9f6fc6d21a7) | **Set Personal Hotspot** Off, unless `hotspot_hold.txt` (iCloud Drive → Shortcuts) has a time ahead. Run only by the unplug automation; steps: [windows_tools](https://github.com/dsouzaankit/windows_tools) README, *Set-HotspotHold.ps1* |

`Hotspot Off Unless Held` replaces the older plain `Hotspot Off`. No PC script turns Hotspot off any more.

## Import on an iPhone

1. Put the `.shortcut` file in iCloud Drive → tap it in Files → **Add Shortcut**, or open the iCloud link (works only while sharing stays on).
2. **Keep the name exactly** of `Hotspot Screen On` (spaces included): the scripts run it by name. Another name needs `-ShortcutName`. For `Hotspot Off Unless Held`, pick it in the unplug automation.
3. Run it once by hand and allow everything iOS asks, so USB runs don't stop on a prompt.

Something goes wrong: [debugging tips](../ios_shortcuts/README.md).

## Update the export

Shortcuts → long-press the shortcut → **Share** → **Options** → **Anyone** (signed, imports on any iPhone) → **Save to Files** → iCloud Drive. On the PC copy it from `%USERPROFILE%\iCloudDrive\iCloud~is~workflow~my~workflows` into this folder; if it doesn't show up, run [`..\icloud\Sync-iCloudDrive.ps1`](../icloud/README.md).
