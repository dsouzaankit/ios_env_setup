# Debugging iOS Shortcuts

General tips, from problems seen with the shortcuts in this repo. The shortcuts themselves are in [`../sidestore/shortcuts/`](../sidestore/README.md#sidestore-shortcuts-auto-refresh-optional) and [`../ios_3d_loop_segments/`](../ios_3d_loop_segments/README.md).

## Find the step that goes wrong

1. **Run it by hand first**, not from its automation: permission prompts and errors show up on screen.
2. **Show the values.** Add **Show Alert** just above the step you suspect (usually an **If**), with every variable it uses, each with a label: `File: [Text] | Hold: [Hold Until] | Now: [Now]`. An empty or odd value points to the action that made it.
3. **Work back from that value**: check that action's input, then the one before it.
4. **Test every branch**, not just the one that failed.
5. **Remove the alert** when done, or it interrupts the automation.
6. **Then test the automation itself** (join the Wi‑Fi, unplug the cable): it may run an older copy of the shortcut. An alert waits for a tap, so use a notification here (next section).

## See what an automation read: Show Notification

For a shortcut that works by hand but not from its automation. A notification does not wait for a tap, and it stays in Notification Center with its time.

1. In the **Shortcuts** app, long-press the shortcut > **Edit**.
2. Search for **Show Notification**, add it, and drag it just above the **If** (not inside it, or it only shows for one branch).
3. Replace its text with a label and a variable for each value: `Hold: [Hold Until] | Now: [Now]`. For each variable, tap **Select Variable** above the keyboard, then the result under the right action.
4. Run it once by hand and allow notifications if asked. Check that Settings > Notifications > **Shortcuts** allows them, also on the Lock Screen, and that no Focus hides them.
5. Set up the real case, then trigger the automation (unplug the cable), with the phone locked or unlocked as it was when it failed. If a file from iCloud is involved, **don't open it in Files first**: that can download the new copy and hide the problem.
6. Read the notification, and compare its values with what the PC had written **at that time**, not with the file afterwards: it may have changed since.
7. Remove the action when done.

| Notification | Meaning |
|---|---|
| An old value | The phone used an old copy of the file |
| An empty value | The file could not be read, or the action that makes the value has an empty input |
| The right values, but the wrong result | The **If** (condition, variables), or something other than this shortcut |
| None | The automation did not run, runs another shortcut, stopped before this action, or notifications are off |

## Common causes

| What you see | Check |
|---|---|
| A date or time variable is empty | **Format Date** has an empty date slot. Set it to *Current Date*; it is not the default |
| An **If** takes the wrong branch | The condition: picking its variables again can reset it (seen: **is greater than** became **is**). Then which action each variable comes from |
| A variable has the right name but the wrong value | Renaming only changes the label; the variable still belongs to the action it came from. Clear it, then **Select Variable** and tap the result under the right action |
| A file from the PC has old content | iCloud has not brought the new one yet. Open it in Files > iCloud Drive > Shortcuts. PC side: [`../icloud/`](../icloud/README.md) |
| A file is not found, or is never the one just saved | **Get File** and **Save File** use different folders. Use iCloud Drive > **Shortcuts** for both |
| A text file can't be compared in an **If** | Put **Get Text from Input** (and **Get Numbers from Input** for numbers) between the file and the **If** |
| It works by hand but not from the automation | **Run Immediately** off, a prompt never answered with **Always Allow**, a locked phone, or the automation runs another copy |
| A script on the PC can't start it | The name must match exactly, spaces included |

## Check a shared link on the PC

`https://www.icloud.com/shortcuts/<id>` can be read without an iPhone. This lists every action with its settings:

```powershell
$id = '<id>'
$r = Invoke-RestMethod "https://www.icloud.com/shortcuts/api/records/$id"
Invoke-WebRequest $r.fields.shortcut.value.downloadURL.Replace('${f}', 'x') -OutFile "$env:TEMP\shortcut.plist"
python -c "import plistlib,sys; [print(a['WFWorkflowActionIdentifier'], a['WFWorkflowActionParameters']) for a in plistlib.load(open(sys.argv[1],'rb'))['WFWorkflowActions']]" "$env:TEMP\shortcut.plist"
```

- **Format Date** without `WFDate`: its date slot is empty.
- **If**: `WFCondition` `2` = is greater than, `4` = is. `WFControlFlowMode` `0` = If, `1` = Otherwise, `2` = End If.
- Variables: `OutputUUID` is the `UUID` of the action the value comes from. `OutputName` is only the label.

**A link is a snapshot.** Later edits on the iPhone are not in it: after a fix, use **Copy iCloud Link** again (the address changes), then update the link and the exported `.shortcut` file in this repo. Automations are in neither.

## Example: Hotspot Off Unless Held (Dec 19, 2026)

`hotspot_hold.txt` said `0`, but Hotspot stayed on. The PC's log showed that `0` had been written, so the PC side was fine. An alert above the **If** showed `Now` empty, and the shared link showed **Format Date** without `WFDate`. Setting the date to *Current Date* fixed it.
