# SideStore (free Apple ID sideloading)

Shared setup and troubleshooting for the sideloaded apps that use this repo ([ios_3d_loop_segments](https://github.com/dsouzaankit/ios_3d_loop_segments), web_auto_parking). Each app's own docs keep only its install steps (where its IPA comes from, app-specific hangs) and link here.

[SideStore](https://sidestore.io) signs and refreshes on the phone (no AltServer). Official setup: [Prerequisites](https://docs.sidestore.io/docs/installation/prerequisites) → [Install](https://docs.sidestore.io/docs/installation/install). The iloader installer is kept on the PC in this folder (`iloader-windows-x64.msi`, gitignored).

**Confirmed here:** SideStore **stable** showed the same **incorrect data format** as AltStore when installing/refreshing; **nightly** succeeded. Prefer **nightly** until stable catches up (but see [Pairing file not found](#reinstall-or-update-sidestore-with-iloader), where stable was the fix).

| Need | Notes |
|------|--------|
| **iloader** (PC, once) | USB install SideStore; later: pairing repair ([pairing file](https://docs.sidestore.io/docs/advanced/pairing-file)) |
| **LocalDevVPN** (App Store) | **Connected** for every install / refresh / update in SideStore |
| **Wi‑Fi** | Required (not cellular-only) while using SideStore |
| **Apple ID** | Free ID limits: **3** apps, **~7-day** provisioning profiles |
| **Developer Mode** | Settings → Privacy & Security → on (after Trust) |

**Free 3-app slots:** SideStore counts as **1**. Example that blocks a 4th install: AltStore + Web Auto Parking + Loop Segments. **Delete AltStore** if you switch to SideStore (do not keep both on a free ID). Keep apps that need background / LAN / Keep Alive as normal sideloaded apps, not LiveContainer guests.

**Install an app:** fully local IPA on the phone (wait out iCloud stubs) → LocalDevVPN **Connect** → **SideStore → My Apps → +** → pick the IPA (or Files → Share → SideStore) → Trust the developer if prompted.

**Refresh:** LocalDevVPN on → tap the **7 DAYS** counter / **Refresh All**. No PC needed, also after expiry. PC only if the pairing file dies (iloader). Optional: [Shortcuts auto-refresh](#sidestore-shortcuts-auto-refresh-optional).

**Refresh vs PC signing:** only a SideStore (or iloader) sign-in gets Apple to issue a new 7-day profile. A PC-side re-sign (e.g. zsign with SideStore's exported certificate) reuses the newest profile already on the phone, so it cannot extend an app's expiry. An app whose profile lapses just stops opening (data kept); the next successful refresh brings it back.

## Troubleshooting

**incorrect data format** (“The data couldn’t be read because it isn’t in the correct format”, on Install or Refresh): (1) partial iCloud IPA, (2) bad anisette (the store expected JSON from Apple and got an HTML error page; not usually a broken IPA). Fix IPA locality first: wait until Files shows the full size (no cloud badge / “waiting…”), then **retry Install several times** (confirmed to clear once sync finishes; a partial cloud copy looks like a corrupt IPA). Store codes **2013** / **3023** / anisette invalid → another anisette server / re-pair; **1007** / **2007** → re-download the IPA, wait for full sync, retry, or try **nightly**. Do not mix Sideloadly and SideStore for the same app. Then: then SideStore Settings → change **Anisette** server / sign out+in / re-place pairing with iloader. If stable still fails, use **nightly**. On Apple ID login: **User Customizations** → turn off **On-Device Anisette** (or switch anisette server).

**Refresh fails: “Device Reachability (Ping): Unreachable”** (Settings → **Health Check**; LocalDevVPN shows Connected). LocalDevVPN **1.3.0** (Sep 2026) changed its tunnel addresses to `10.7.1.x`; SideStore builds older than about Sep 3, 2026 can't reach the device on them ([SideStore #1464](https://github.com/SideStore/SideStore/issues/1464)).

1. **Fix:** [reinstall SideStore with iloader](#reinstall-or-update-sidestore-with-iloader) — nightly has the LocalDevVPN 1.3.0 fix; if nightly then shows **Pairing file not found**, install **stable** instead (what worked here, Sep 2026).
2. **Stopgap** (can't reinstall yet, or ping still fails on stable): LocalDevVPN settings → **Tunnel IP** `10.7.0.2/30`, **Device IP** `10.7.0.1/32` → disconnect/reconnect. Restore the defaults once SideStore works with them.
3. Still red: pairing not verified → re-place pairing with iloader; other VPN (Surfshark / Clash) connected on the phone → disconnect it; Wi‑Fi on.

**SideStore 0.7.0 refresh errors** (seen here Oct 2026, iOS 26):

| Error | Fix |
|-------|-----|
| **`DeviceEndpointNotInitialized`** (“unable to reach the device endpoint”; Connection Config shows Tunnel/Device IP **N/A**) | **Restart the iPhone**, reconnect LocalDevVPN, refresh — fixed it here ([SideStore #1621](https://github.com/SideStore/SideStore/issues/1621)). Otherwise: On-Device Anisette off, re-place pairing with iloader, reinstall LocalDevVPN, or downgrade SideStore to 0.6.4. |
| **`NSURLErrorDomain` code `-1001`** (request timed out on install / +) | **Restart the iPhone**, reconnect LocalDevVPN (Wi‑Fi), wait until the IPA is fully local (no iCloud badge), then **My Apps → +** again — fixed it here. |
| **`VerifyCertificateOperation`** → **`targetAppBundle is missing in context`** | Not a certificate problem: SideStore lost its stored copy of the app. LocalDevVPN on → **My Apps → +** → pick that app’s fully local IPA (each app repo's `copy-to-icloud.ps1`) → Refresh All. Same Apple ID ⇒ app data kept. Do this for every app the error names ([SideStore #1575](https://github.com/SideStore/SideStore/issues/1575)). |
| Refresh: **Your team has no devices from which to generate a provisioning profile** (Apple error 8220) | The Apple ID's team lost the iPhone's registration. That list lives on Apple's servers: iOS has no setting for it, and free accounts can't see it on developer.apple.com either, only through SideStore / iloader / AltServer / Xcode. Here the iPhone vanished between a working refresh on Nov 26 and Dec 2 with no change on the phone; iloader and atvloadly users report the same. LocalDevVPN on → **Settings → Developer Portal Services → Registered Devices** → register this iPhone → **Refresh All** (**worked here Dec 2, 2026**). Keep the anisette settings from the [503 workaround](#apple-id-sign-in-fails-with-http-503-since-2026-11-20) as they are. Fallback: iloader over USB re-registers the device ([SideStore #1642](https://github.com/SideStore/SideStore/issues/1642)). |

### Apple ID sign-in fails with HTTP 503 (since 2026-11-20)

**Symptom:** SideStore sign-in → **503 Service Temporarily Unavailable** on **every** anisette server (seen here Nov 26, 2026). Switching servers does not help: the 503 comes from Apple, not anisette.

**Cause:** Since 2026-11-20 Apple's sign-in server (`gsa.apple.com/grandslam/GsService2`) answers 503 to any request whose `X-MMe-Client-Info` header says `macOS;`, before it checks the password. SideStore 0.7.0 / nightly still sends `macOS;`. With `Mac OS X;` instead, the old `10.12.6` identity is then refused (`-22410` / `-23782`, "macOS 10.13 or later required"), so the version must change too ([SideStore #1745](https://github.com/SideStore/SideStore/issues/1745)).

**Workaround** (confirmed by several users in #1745; **worked here Nov 26, 2026**: signed in, Refresh gave a new 7-day profile, same certificate kept):

1. **Settings → User Customizations →** **On-Device Anisette** off (on gives `-45063`) → force-quit and reopen SideStore.
2. **Settings → Anisette Servers →** **jkcoxson** (`https://mac-ani.jkcoxson.com`, a Mac-based server) → **Auto Rotation** off.
3. **User Customizations → Anisette Client Configuration:** enter **User Agent** and **Client Info** from [`anisette-config.json`](anisette-config.json). Don't tap **Fetch** on jkcoxson: on Dec 20, 2026 it returned `macOS;27.0`, the form that gives 503 (in November, Fetch was how these values were first obtained).
4. Check that **Client Info** reads `<MacBookPro13,3> <Mac OS X;26.6;25F84> <com.apple.AuthKit/1 (com.apple.akd/1.0)>` → **Save Overrides**.
5. **Reset adi.pb** with **keep headers** ticked → force-quit → LocalDevVPN on → sign in.

[`anisette-config.json`](anisette-config.json) in this folder keeps the working pair of values from steps 3–4 (`userAgent`, `clientInfo`), to copy into SideStore. In the JSON, `\/` is just `/`: type a plain `/` in SideStore. If Apple starts refusing these values too, update the file along with step 4.

| Watch out for | Why |
|---|---|
| **Reset to Defaults** in Anisette Client Configuration | Puts `macOS;` back → 503 again. Never tap it. |
| **Fetch → Save as Overrides** on any server | Saves whatever that server sends. If Client Info then says `macOS;`, change that part to `Mac OS X;` → **Save Overrides**. |
| Retrying again and again | Each failure is another Apple request; it can add a rate limit on top. |
| SideStore offers to **revoke** the certificate (after closing a failed login page) | Choose **Continue without revoking**. A certificate exported from SideStore for PC signing ([`../zsign/signing.p12`](../zsign/README.md)) is that same certificate. |
| `-45061` / `-22410` after the change | **Reset adi.pb** again (keep headers) → reopen → sign in. |
| `HTTP status -1: not provisioned for this server (-45061); reprovision required: adi_pb is not modern-profile state` (seen here Dec 20, 2026) | The server no longer accepts the `adi.pb` saved on the phone; not an outage. Check steps 1–4, then do step 5 → **Refresh All**. Reset and sign-in fixed it for a user in [SideStore #1833](https://github.com/SideStore/SideStore/issues/1833), on `https://anisette.lillq.me` (third-party, not vetted; the next server to try if jkcoxson still fails); not yet confirmed here. |
| Refresh: **Could not locate signing certificate** | Long-press the app in **My Apps** → reset its certificate → **Refresh All**. |

### Reinstall or update SideStore with iloader

Use **iloader** over USB — it works even when on-device refresh is broken and places a fresh pairing file. Check the installed version afterward: SideStore **Settings** tab → bottom of the page (or iOS **Settings → General → iPhone Storage → SideStore**).

1. [iloader](https://github.com/nab138/iloader/releases) **2.1.0+** on the PC.
2. USB + keep the phone **unlocked** (passcode must be set) → **Trust** on the phone; select the device in iloader (trust again if asked).
3. Sign in with the **same Apple ID** SideStore uses.
4. **Installers** → **SideStore (Nightly)** or **SideStore (Stable)** (LiveContainer users: the matching **LiveContainer + SideStore** entry).
5. Phone: LocalDevVPN → Connect → SideStore → **Health Check**.

**iloader Apple ID sign-in / signing keeps failing** (auth, provisioning, “incorrect format”): try another anisette server in iloader, then iloader Settings → **Reset Anisette State**. That deletes iloader’s saved Apple device identity (stored in the Windows credential store) so the next sign-in sets it up fresh — expect a **2FA code** again. It does not touch the phone, SideStore, apps, pairing files, or SideStore’s own anisette settings (those are in SideStore Settings: anisette server / reset adi.pb / On-Device Anisette). iloader 2.4.2 `-23782` is the [503 incident](#apple-id-sign-in-fails-with-http-503-since-2026-11-20)'s old-identity refusal: Reset Anisette State, then quit and reopen iloader.

**Pairing file not found** (seen here after iloader **nightly**): iloader → **Delete Stored Pairing** → select device → Trust → **Manage Pairing File** → **Place** next to SideStore (expect green “placed successfully”). Restart phone + PC and retry if needed. **Resolved here by installing SideStore (Stable) via iloader** instead of nightly.

**My Apps is empty after the reinstall** (only SideStore listed): SideStore’s installed-app list was reset; the apps are still on the phone with their data. Re-add each one through SideStore — **do not delete the apps first**:

1. Put a **fully local** IPA on the phone (each app repo's `copy-to-icloud.ps1` → iCloud Downloads; wait for full size in Files).
2. LocalDevVPN on → **SideStore → My Apps → +** → pick the IPA.
3. Same Apple ID ⇒ installs over the existing app (data kept) and the **7 DAYS** counter returns. A **second** icon means a different Apple ID/team signed it — delete the new copy, not the original.

Also make sure only **one** SideStore icon remains (each copy uses one of the 3 free slots).

**No PC:** apply the LocalDevVPN stopgap above first, then download the [nightly SideStore.ipa](https://github.com/SideStore/SideStore/releases/download/nightly/SideStore.ipa) in Safari (wait until fully saved) → **SideStore → My Apps → +** → pick it. If the self-update seems to hang near the end, go to the Home screen to let it finish ([SideStore troubleshooting](https://docs.sidestore.io/docs/troubleshooting)).

### SideStore Shortcuts auto-refresh (optional)

SideStore registers a Shortcuts action (**Refresh All Apps**). Community setup (also discussed on SideStore GitHub):

1. **Shortcuts** → new shortcut → **Apps → SideStore → Refresh All Apps** (optional: connect **LocalDevVPN** / WireGuard first, **Wait** 10–20s, then refresh; some people run refresh twice or disconnect VPN in a second automation a few minutes later).
2. Run the shortcut once manually; grant **Always Allow** on every permission prompt.
3. **Automation** → **Personal Automation** → e.g. **Time of Day** (daily or 2×/week) or **Is Charging** → **Run Shortcut** → pick that shortcut → **Run Immediately** (Ask Before Running **off**).

#### Refresh on the first Wi‑Fi join of the day

iOS has no "once a day" option for automations, so the shortcut checks a date file itself: it refreshes on the first Wi‑Fi join of the day and exits right away on the later ones. It writes the date only **after** a successful refresh, so if a refresh fails (phone locked, VPN not up yet) the next Wi‑Fi join tries again.

**Shortcut** `SideStore Daily Refresh` (Shortcuts → **+**):

1. **Format Date**: *Current Date*, Date Format **Custom** `yyyy-MM-dd`, Time Format **None** → **Set Variable** *Today*.
2. **Get File** from the **Shortcuts** folder, path `sidestore_last_refresh.txt`, **Error If Not Found** off → **Get Text from Input** (an If can only compare text, not a file).
3. **If** *Text* **is** *Today*: **Stop This Shortcut**. **End If**.
4. **Get Network Details** → Wi‑Fi → **Network Name**. **If** it **does not have any value**: **Stop This Shortcut** (a Wi‑Fi join that dropped right away, or a run on cellular). **End If**.
5. **Wait for internet, up to ~3–4 min.** A home router that has just powered up gives Wi‑Fi minutes before it has internet, so the Wi‑Fi join alone doesn't mean SideStore can reach Apple:
   - **Text** `no` → **Set Variable** *Online*.
   - **Repeat** `12` times:
     - **If** *Online* **is not** `yes` (Shortcuts' Repeat has no break, so later rounds skip once online):
       - **Wait** `6` s (added Dec 26, 2026; every check, the first included, comes 6 s later).
       - **Get Current IP Address**, Type **External** (asks a server on the internet, so it only succeeds once the router is online).
       - **If** *Current IP Address* **has any value**: **Text** `yes` → **Set Variable** *Online*. **Otherwise**: **Wait** `10` s. **End If**.
     - **End If**.
   - **End Repeat**. **If** *Online* **is not** `yes`: **Stop This Shortcut** (no date written, so the next trigger retries). **End If**.
6. **LocalDevVPN → Control LocalDevVPN** (the app's own action; operation **enable**). Or **Set VPN** → **Connect** → *LocalDevVPN*. Then **Wait** 10–15 s so the tunnel is up before the refresh.
7. **SideStore → Refresh All Apps** (or **Run Shortcut** → an existing refresh shortcut; leave its output named *Shortcut Result*).
8. **Text** containing only the *Today* variable (no spaces or new line) → **Save File** with that *Text* as input (newer iOS offers only file-type inputs, so a bare variable isn't selectable; text is saved as a `.txt` file) → **Ask Where to Save** off, **Subpath** `sidestore_last_refresh.txt`, **Overwrite If File Exists** on.
9. Optional: **Set VPN → Disconnect** *LocalDevVPN*.

**Test step 5 once with no internet** (e.g. unplug the router's internet/WAN cable, Wi‑Fi still up): the run should take ~3–4 min and stop without refreshing. Not confirmed here: whether **Get Current IP Address** returns nothing offline (the loop works) or ends the run with an error. If it errors, no date is written either, but there is no retry: replace the loop with one **Wait** `120` s.

Run it once by hand and choose **Always Allow** on every prompt (file access, VPN, SideStore). Check that Files → iCloud Drive → Shortcuts → `sidestore_last_refresh.txt` holds today's date, then run it again: it should stop at once. To force a refresh on the same day, delete that file.

**If it refreshes on every run** (first two seen here, Dec 2026; general [debugging tips](../ios_shortcuts/README.md)):

| Mistake | Fix |
|---------|-----|
| **Get File** reads another folder (e.g. **Downloads**) | **Save File** with Ask Where to Save off always writes to iCloud Drive → **Shortcuts**, so point **Get File** at **Shortcuts** too. |
| **Save File** input is an action's output renamed *Today* (e.g. the Run Shortcut result) instead of the *Today* variable | The file gets that output (usually empty), never the date. Use the **Text** action from step 7, and rename the other output back. |
| An older automation runs the plain refresh shortcut | It has no date check: delete it or point it at this shortcut. |

**Exported copies** in [`shortcuts/`](shortcuts/): `Once-a-day.shortcut` (this shortcut as built here: date file `last_refresh.txt`, calls *SideStore Refresh* instead of steps 6–7; exported Dec 18, 2026, with step 5's internet wait but not yet its 6 s **Wait**; the iCloud link below has it) and `SideStore Refresh.shortcut` (LocalDevVPN **Control LocalDevVPN** → SideStore **Refresh All Apps** → Control LocalDevVPN **disable**). Same shortcuts as iCloud links (Dec 5, 2026; work only while sharing stays on): [SideStore Refresh](https://www.icloud.com/shortcuts/32b4582313e64d76a958f71a94aec724), [Once-a-day](https://www.icloud.com/shortcuts/87329bb14e5a41ffbcc4b363d09b34e5) (Dec 26, 2026, with the step 5 internet wait and its 6 s **Wait**). On a phone: put both files in iCloud Drive → tap each in Files → **Add Shortcut** (or open the links) — import *SideStore Refresh* first, so the Run Shortcut step finds it by name → open each and re-pick anything shown blank (SideStore's action is tied to the SideStore build's team ID, `com.SideStore.SideStore.<team>`, so on another Apple ID re-add **Refresh All Apps**) → run once by hand for the **Always Allow** prompts.

To update the copies: Shortcuts → long-press the shortcut → **Share** → **Options** → **Anyone** (signed, imports on any iPhone) → **Save to Files** → iCloud Drive; on the PC copy from `%USERPROFILE%\iCloudDrive` into `shortcuts/` (if a file is missing or stale there, run [`..\icloud\Sync-iCloudDrive.ps1`](../icloud/README.md)). iCloud links (**Copy iCloud Link**) work too, but only while sharing stays on.

**Automations can't be exported** and don't sync through iCloud; only a full iPhone backup restores them. Re-create them from the steps below.

**Automation** (Shortcuts → Automation → **+**):

- **Wi‑Fi** → **Network: Any Network** (or just your home network) → **Run Immediately**, **Notify When Run** off → **Run Shortcut** → *SideStore Daily Refresh*.
- Optional fallback with the same shortcut: **Time of Day** (e.g. 22:00 daily) or **Charger: Is Connected**. The date check keeps it to one refresh a day, whichever trigger comes first.

| Caveat | Detail |
|--------|--------|
| Refresh **fails** → no date written | SideStore's **Refresh All Apps** throws an error when any app fails (`RefreshAllAppsIntent.swift`, SideStore `develop`, read Dec 2026), and an error inside a **Run Shortcut** stops the calling shortcut too, so **Save File** never runs and the next trigger retries. LocalDevVPN is then left connected (the disable step is skipped). |
| Refresh runs **> 27 s** → date written early | The action then asks to **continue in SideStore** (needs the phone unlocked; locked → error, no date) and reports success at once; the refresh finishes in the app and a failure shows only as a SideStore notification. The date is already saved, so the next try is tomorrow. |
| Fires on **join** only | Staying on the same Wi‑Fi all day does not trigger it; the fallback triggers cover that. |
| Phone is often **locked** at a Wi‑Fi join | Refresh tends to fail when locked; no date is written, so the next join or fallback retries. |
| Daily is more than needed | Profiles last 7 days; daily refreshes reuse the same app IDs. Since the [503 incident](#apple-id-sign-in-fails-with-http-503-since-2026-11-20) each refresh is an Apple sign-in, so if errors start, let the shortcut skip a few days (e.g. write the date even on failure, or check `>= 2 days`) instead of retrying on every join. |

Official SideStore docs still say: Wi‑Fi + LocalDevVPN on, then tap **7 DAYS** / refresh in My Apps ([install](https://docs.sidestore.io/docs/installation/install), [FAQ](https://docs.sidestore.io/docs/faq) — background refresh is mentioned; Shortcuts scheduling is not the primary guide).

| Caveat | Detail |
|--------|--------|
| **Wi‑Fi + LocalDevVPN** | Required for refresh. Cellular-only fails. VPN on-demand helps if WireGuard/LocalDevVPN drops. |
| **Not 100% reliable** | Timeouts, “file doesn’t exist” (bad/missing pairing — fix with [iloader pairing](https://docs.sidestore.io/docs/advanced/pairing-file)), VPN detection races in Shortcuts. |
| **Locked phone** | Often fails on newer iOS when the screen is locked / no UI context; unlocked is more reliable. |
| **Trust still manual** | Automation does **not** tap Trust / Allow & Restart — Apple blocks that. |
| **First-run permissions** | Without **Always Allow**, Automation stops for prompts. |
| **Still check weekly** | If the shortcut fails for a few days, certs expire — open SideStore and refresh manually. |
