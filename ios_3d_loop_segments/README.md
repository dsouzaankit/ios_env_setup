# Loop Segments iPhone Shortcuts

iPhone Shortcuts for [ios_3d_loop_segments](https://github.com/dsouzaankit/ios_3d_loop_segments): its Windows scripts run `Hotspot Screen On` over USB (`shortcuts://run-shortcut?name=...`), and the iPhone's unplug automation runs `Hotspot Off Unless Held`. When the PC switches its Bluetooth off and on, the iPhone runs `Save Hotspot Hold` and `Toggle Wifi, Flash`. What they are for, the scripts involved, and how to build them by hand: that repo's `windows/README.md` → **iPhone Personal Hotspot**.

| File | iCloud link | Actions |
|------|-------------|---------|
| `Hotspot Screen On.shortcut` | [Hotspot Screen On](https://www.icloud.com/shortcuts/764f6ae3d0854012a02a9a23917e6df2) | **Set Personal Hotspot** On → **Open URLs** `prefs:root=INTERNET_TETHERING` (the Personal Hotspot screen, so the hotspot's Wi‑Fi name is advertised) |
| `Hotspot Off Unless Held.shortcut` | [Hotspot Off Unless Held](https://www.icloud.com/shortcuts/b25951f8e5534d7ba763d9f6fc6d21a7) | **Set Personal Hotspot** Off, unless `hotspot_hold.txt` (iCloud Drive → Shortcuts) has a time ahead. Run only by the unplug automation; steps: [windows_tools](https://github.com/dsouzaankit/windows_tools) README, *Set-HotspotHold.ps1* |
| `Save Hotspot Hold.shortcut` | [Save Hotspot Hold](https://www.icloud.com/shortcuts/71c83cb2453b44ed9643796a9228316d) | Fetches the hold from the PC and saves it as `hotspot_hold.txt`. Run by the automation **Bluetooth** > the PC > **Is Disconnected**; steps: same README |
| `Reset Wifi.shortcut` | [Reset WiFi](https://www.icloud.com/shortcuts/7abf0e232e834ff39deed374e92e232a) | Export and link from before the rename to `Toggle Wifi, Flash` (and without its torch part). Turns Wi‑Fi off and on when the PC asks for it. Run by the same kind of automation; steps: [windows/quest/README.md](https://github.com/dsouzaankit/ios_3d_loop_segments/blob/main/windows/quest/README.md), *Automatic phone Wi-Fi reset* |

`Hotspot Off Unless Held` replaces the older plain `Hotspot Off`. No PC script turns Hotspot off any more.

## Import on an iPhone

1. Put the `.shortcut` file in iCloud Drive → tap it in Files → **Add Shortcut**, or open the iCloud link (works only while sharing stays on).
2. **Keep the name exactly** of `Hotspot Screen On` (spaces included): the scripts run it by name. Another name needs `-ShortcutName`. The others can have any name: pick `Hotspot Off Unless Held` in the unplug automation, `Save Hotspot Hold` and `Toggle Wifi, Flash` in the Bluetooth one.
3. Run it once by hand and allow everything iOS asks, so USB runs don't stop on a prompt.

Something goes wrong: [debugging tips](../ios_shortcuts/README.md).

## Update the export

Shortcuts → long-press the shortcut → **Share** → **Options** → **Anyone** (signed, imports on any iPhone) → **Save to Files** → iCloud Drive. On the PC copy it from `%USERPROFILE%\iCloudDrive\iCloud~is~workflow~my~workflows` into this folder; if it doesn't show up, run [`..\icloud\Sync-iCloudDrive.ps1`](../icloud/README.md).
