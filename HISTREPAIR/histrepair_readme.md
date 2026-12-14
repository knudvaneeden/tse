# HistRepair

**README version:** 1.0.0.0.19  
**HistRepair source version:** 1.1 (12 September 2026)  
**Last updated:** 15 December 2026, 00:11 CET  
**Session:** Create HISTREPAIR MarkDown Readme

## Description

HistRepair is a TSE SAL macro by Carlo Hogeveen that checks, repairs, and optimizes The SemWare Editor's history lists. TSE stores these lists between sessions in `tsehist.dat` in the TSE load directory.

The macro can also display history lists and their values. Press Del on a macro-created history name row to remove it from the live history immediately.

HistRepair performs its automatic repair work only when all of the following conditions are true:

- HistRepair is loaded.
- TSE is closing.
- The closing TSE session is the only TSE session still running.
- A scheduled or one-time check is due.

Therefore, running the macro and opening its menu does not immediately repair `tsehist.dat`. The repair check normally takes place when TSE closes.

## Compatibility

- Windows TSE v4.50 RC19 (9 March 2024) or later.
- Linux TSE v4.50 RC15 (14 December 2023) or later.
- The supplied source is HistRepair v1.1, dated 12 September 2026.

HistRepair v1.1 replaces its former use of the Windows `wmic` command with direct Windows functions. This is required because the September 2026 Windows 11 update removed `wmic`.

## What HistRepair can repair

HistRepair can detect and correct several invalid history conditions, including:

- Empty file lines in the history data.
- Illegal history list number 0.
- Macro-created history lists using numbers above 127.
- Names incorrectly assigned to TSE's built-in history lists.
- Mixed-up lists containing multiple names.
- Macro-created lists having an empty or missing name.
- Severe corruption where history names also occur among their own values.

In the severe corruption case, HistRepair may need to delete all macro-created history lists.

## What HistRepair can optimize

The macro can:

- Delete unused, empty macro-created history lists.
- Sort history-name records into the order expected by TSE.
- Renumber macro-created history lists as low as possible while preserving their order.
- Free high history numbers for later calls to `GetFreeHistory()`.

TSE provides only 127 numbers, 1 through 127, for macro-created history lists. The HistRepair menu shows the highest number in use, the total free numbers, and the free high numbers.

## Safety and backup files

Put `histrepair.ini` beside the loaded macro. Settings are read when the macro loads. `Backup=false` (default) skips permanent manual Del backups. Set `Backup=true` to retain manual snapshots and the disk backup. Automatic shutdown repair no longer creates permanent snapshots; it removes its temporary reload file after use. Existing snapshots are left alone.

With `Log=true`, HistRepair writes to one log only. With `Log=false` (default), it writes no new entries and leaves existing logs intact:

```text
tsehist_HistRepair.log
```

The log is stored beside the loaded `HistRepair.mac`. Compile `HistRepair.s` in that same directory to keep the log beside the source as well. The log directory must be writable. Backups and `tsehist.dat` remain in the TSE load directory.

New log entries use `YYYY-MM-DD HH:MM:SS - filename (linenumber, columnnumber) INFO|WARN|ERROR <message>`. When the file is absent or the event does not refer to a specific file position, the coordinates are shown as `(n/a, n/a)`. The filename still identifies the file the event concerns. Existing log entries are not rewritten.

For additional safety:

- Close all other TSE sessions before requesting a one-time check.
- Do not remove the backup or log files until the repaired history has been verified.
- Make your own copy of `tsehist.dat` before the first run if you want an additional independent backup.

## Installation

1. Extract `HistRepair.s` from `histrepair.zip`.
2. Copy `HistRepair.s` to TSE's `mac` directory.
3. Open `HistRepair.s` in TSE.
4. Select **Macro -> Compile**.
5. Confirm that TSE creates `HistRepair.mac` without compiler errors.

The source itself recommends compiling the macro in TSE's `mac` directory.

## How to run HistRepair once

1. Close every other running TSE session.
2. Execute the `HistRepair` macro in the remaining TSE session.
3. In the HistRepair menu, change **Check for errors once** from **Off** to **On**.
4. Close the menu.
5. Close TSE normally.
6. HistRepair checks, repairs, and optimizes the histories while TSE is closing.
7. Start TSE again.
8. Inspect `tsehist_HistRepair.log` beside `HistRepair.mac`.

If another TSE session is running when this session closes, HistRepair deliberately does no repair work.

## Recommended AutoLoad setup

Using HistRepair as an AutoLoaded macro lets it perform periodic optimization and guard against future history errors.

1. Add `HistRepair` to TSE's **Macro AutoLoad List**.
2. Execute `HistRepair` to open its configuration menu.
3. Choose how often TSE histories should be checked:
   - time - at most once per TSE session;
   - hour;
   - day;
   - month;
   - year.
4. Optionally change **Check for errors if N <=**, where `N` is the number of free high history numbers.
5. Close TSE normally while it is the only running TSE session.

An actual check can add approximately one second to TSE's closing time. Selecting a lower check frequency avoids this delay during most sessions.

## HistRepair menu

### View history lists

Displays history lists and their values. Highlight a macro-created name row and press Del. HistRepair saves snapshots, verifies the live history count, and writes the edited history to tsehist.dat immediately. A 0 or -1 name row is removed individually. For a unique valid ID, its values are removed as well. Shared positive IDs and built-in histories are protected. Use one editor per history file to prevent a second editor from overwriting the updated file later.

### Check for errors every

Sets the recurring check period to time, hour, day, month, or year.

### Check for errors once

Toggles a one-time check. When set to **On**, the check is attempted when the current TSE session closes and only if it is the sole remaining TSE session.

### History statistics

- **Highest history number** shows the highest macro-created number currently used.
- **Free numbers** shows how many of the 127 macro-created history slots are unused.
- **Free high numbers (N)** shows how many numbers remain above the highest number currently used.
- **Check for errors if N <=** sets the threshold that can trigger a check even when the normal period has not elapsed. The accepted range is 1 through 127.

### Help

Displays the documentation embedded in `HistRepair.s`.

## Interaction with HistMerge

HistRepair checks its macro load order relative to `HistMerge`. If both macros are used, follow any load-order warning displayed by HistRepair and adjust TSE's Macro AutoLoad List accordingly.

## Troubleshooting

### The menu opened, but nothing was repaired

This is normally expected. HistRepair performs its check when TSE closes, not immediately when its menu opens. Enable **Check for errors once**, ensure this is the only TSE session, and then close TSE normally.

### No log entry appeared

Confirm that:

- **Check for errors once** was set to **On**, or a scheduled/threshold check was due;
- no other TSE session was running;
- TSE was closed normally;
- `tsehist.dat` exists in the TSE load directory.

Turning on the one-time check writes a request entry immediately. Del in the viewer is separate and logs a successful live removal.

### Unknown history signature

HistRepair refuses to alter `tsehist.dat` when its signature is unknown. Note the complete error message and keep the original file and backups for investigation.

### HistRepair repeatedly deletes the same empty lists

Update TSE and the responsible macro where possible. Some macros may repeatedly create empty history lists. The source specifically exempts known debugger and Function List histories to avoid unnecessary repeated reports.

### TSE closes slowly

A history check can add about one second to the closing time. Change the recurring frequency from **time** to hour, day, month, or year if checking every session is unnecessary.

## Files

| File | Purpose |
| --- | --- |
| `HistRepair.s` | TSE SAL source code. |
| `HistRepair.mac` | Compiled macro created by TSE. |
| `tsehist.dat` | TSE's persistent history data in the load directory. |
| `tsehist_HistRepair.log` | Repair reports and one-time check diagnostics beside the loaded macro. |
| HistRepair backup files | Safety copies created before applicable changes. |

## Version history

### Package and README 1.0.0.0.19 - 15 December 2026

- Removed legacy shutdown repair snapshots. Automatic repair uses a temporary reload file, and optional logging still uses only the existing HistRepair log.

### Package and README 1.0.0.0.18 - 15 December 2026

- Renamed `<no synonym>` to `<unrecognized built-in ID>` in the viewer and its text export. These rows remain visible; history values are unchanged.

### Package and README 1.0.0.0.17 - 14 December 2026

- Ctrl+S opens an editable filename prompt prefilled with HistoryListFile. Escape cancels. Changing the prompt does not change the INI setting.
- A row labeled <no synonym> is a built-in history ID with stored values but no matching name in HistRepair's lookup table.

### Package and README 1.0.0.0.16 - 14 December 2026

- Press Ctrl+S in the history list to save the complete displayed summary (headings, IDs, names and counts) as plain text, then return to the list. This does not export the individual stored values or change TSE history.
- Set HistoryListFile in the [HistRepair] section of histrepair.ini. The bundled Windows default is c:\temp\historylist.txt; on Linux, set it to /tmp/historylist.txt. The destination directory must already exist. Reload the macro after changing the INI.
- Logging remains off by default.

### Package and README 1.0.0.0.15 - 14 December 2026

- Logging defaults to off in both the bundled INI and the macro's fallback. History repair and backup settings are unchanged.

### Package and README 1.0.0.0.14 - 14 December 2026

- Looks up built-in history names by literal numeric ID instead of regular expressions. Custom IDs bypass this lookup. Logging stays enabled for testing.

### Package and README 1.0.0.0.13 - 14 December 2026

- Builds one summary row per built-in or nameless custom ID from value counts. Opening the viewer does not delete history values. Logging stays enabled for testing.

### Package and README 1.0.0.0.12 - 14 December 2026, 23:32 CET

- Labels value-only IDs 1 through 127 as nameless custom histories. Del removes their values only after confirming the ID has no name record. Logging stays on for this test.

### Package and README 1.0.0.0.11 - 14 December 2026, 23:27 CET

- Removed unused process-name collection and skipped the manual backup filename check when backups are off. Kept the automatic repair session guard and manual write verification.
- Test defaults: `Backup=false`, `Log=true`.

### Package and README 1.0.0.0.10

- Added optional manual deletion backups and logging in `histrepair.ini`, and enabled overwriting the existing history file on a successful manual removal.

### Package and README 1.0.0.0.9 - 14 December 2026, 23:18 CET

- Removed the process-count gate from manual deletion. HistRepair backs up the existing on-disk history, reloads the edited history, then writes it to tsehist.dat immediately if the live count is correct. The automatic shutdown check is unchanged. Use only one editor per history file to avoid another editor overwriting it later.

### Package and README 1.0.0.0.8 - 14 December 2026, 23:17 CET

- Logs the process count and matched Windows executable names when Del checks whether it is safe to remove a history entry. The warning distinguishes zero matches from multiple matches. The safety check and deletion behavior are unchanged.

### Package and README 1.0.0.0.7 - 14 December 2026, 23:08 CET

- Replaced the numeric placeholder with `(n/a, n/a)` in new log entries. Immediate history removal is unchanged.

### Package and README 1.0.0.0.6 - 14 December 2026, 23:06 CET

- Del now removes the selected macro-created history name from a backed-up copy and reloads the live history immediately, without using the native deletion call.

### Package and README 1.0.0.0.5 - 14 December 2026, 23:00 CET

- Logs shutdown-hook registration and identifies HistRepair's own unload paths. An unload without a self-unload reason does not identify which external action unloaded the macro.
- Keeps the repair logic unchanged.

### Package and README 1.0.0.0.4 - 14 December 2026, 22:54 CET

- Removed the native deletion call. Invalid rows are handled by HistRepair's existing backup-and-repair path.
- Added diagnostics for shutdown-hook entry, the pending flag at shutdown, and unloading with a repair pending.

### Package and README 1.0.0.0.3 - 14 December 2026, 22:46 CET

- Applied the standard timestamp, filename, position, and severity format to new log entries.

### Package and README 1.0.0.0.2 - 14 December 2026, 22:36 CET

- Moved the log beside the installed macro. Added diagnostics for one-time requests, skipped shutdown checks, and repair outcomes.

### Package and README 1.0.0.0.1 - 14 December 2026, 22:24 CET

- Pressing Del on a malformed -1 or 0 row in the history viewer schedules the normal backed-up repair, rather than passing an invalid ID to DelHistory.
- Leave HistRepair loaded, close every other TSE session, then close the current one normally. Restart TSE and check the log and list again.
- Blank name records no longer take part in the severe-corruption test. Invalid IDs derived from value records no longer appear in the built-in list.

### README 1.0.0.0.0 - 12 September 2026, 15:30:42 CEST

- Created the initial Markdown description and help file.
- Documented HistRepair v1.1 compatibility and purpose.
- Added installation, one-time use, AutoLoad setup, menu help, safety information, and troubleshooting.
- Clarified that repairs occur while the only TSE session is closing.

Future README revisions should continue as `1.0.0.0.12` and so on.

## Credits

HistRepair was written by Carlo Hogeveen. The source lists the project website as `eCarlo.nl/tse`.
