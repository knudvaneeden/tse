# TASKBARORDER

Version: 1.0.0.0.4
Date: 2026-12-21

TSE Pro SAL macro and Windows 11 taskbar-order helper.

## 1. Installation

1. Unzip all files into a writable directory, for example your own TSE macro
   directory. Keep the files together; no absolute paths are hardcoded.
2. Run `build.bat` from that directory. If running from JPSoft TCC and the
   batch interpreter behaves differently, use `cmd.exe /c build.bat`.
   It builds `taskbarorder.exe` using the Windows .NET Framework 4.x C#
   compiler and UI Automation assemblies. No PowerShell or external download
   is needed. It also compiles the SAL macro if sc32.exe is available.
3. If sc32.exe is not on PATH, compile `taskbarorder.s` using your normal TSE
   SAL compiler procedure (or edit SALCOMPILER in build.bat). Verify that
   taskbarorder.mac was created.
4. Keep taskbarorder.mac, taskbarorder.exe and taskbarorder.ini in the same
   directory. Put that directory on the TSE macro search path if necessary.
   The macro detects its actual loaded directory, not the current file's
   directory. It does not change the TSE working directory.
5. The included files are source code; the compiled .exe and .mac are
   generated on your Windows computer, not supplied in this ZIP.

## 2. First test (recommended)

For an upgrade, overwrite the previous five source/configuration files
and rerun build.bat. Purge/reload the macro (or restart TSE) if the earlier
compiled macro was still loaded. If restoring still fails, enable logging=1 and rerun, then send the new
taskbarorder.log. The expected rank sequence in the supplied test case
after the TCC alias correction is 1,3,2,4,4 before and 1,2,3,4,4 after.


Open the four applications below in any order. Keep the primary Windows
taskbar visible; disable auto-hide for this initial test. Close any taskbar
overflow, thumbnail or jump-list popup.

Within TSE, press <Alt F12> (or use your Execute Macro command) and enter:

    taskbarorder list

No icon is moved. A dialog gives the visible application buttons and
matched ranks. If logging=1 is configured, a detailed report is saved beside the macro
in taskbarorder.log. Logging is disabled by default; enable it before
running a diagnostic list if needed. To open an existing log from TSE, run:

    taskbarorder report

The four required apps should have ranks 1, 2, 3 and 4 respectively. If
any does not, send the relevant log excerpt or adjust its aliases in the INI
file. Unlisted or unrecognized items are shown as [-].

Next, test the proposed order without moving any icons:

    taskbarorder preview

Finally, move the icons:

    taskbarorder restore

or just:

    taskbarorder

Confirmation and success dialogs are disabled by default. Restore starts
immediately; release all keyboard and mouse buttons and do not touch the
mouse until the operation completes. To enable confirmation again, set
confirmRestore=1 in the INI file. Errors remain visible. File logging is also disabled by default; set
logging=1 before troubleshooting if a diagnostic report is needed. Escape held down
during the operation stops further work; a drag already in progress may
have changed an icon's position.

Verify visually. If logging is enabled, inspect the log, particularly the "Final visible order"
and "Order verified" entries. Reopen or reload taskbarorder.log if it was
already open in TSE when a new report was written.

Repeat with a different startup order, and with one of the four programs
closed, to verify that the remaining ones are correctly ordered.

## 3. Default left-to-right order

1. JPSoft Take Command
2. PaperPort
3. Google Chrome browser
4. The SemWare TSE Editor

Missing apps are skipped. The other currently visible application buttons
are placed to their right, preserving the relative order of equal-ranked
and unlisted buttons in the intended sort. Windows controls the actual
drag behavior and can refuse moves, for example due to pinned items or
multiple windows of one application.

## 4. Operations

| TSE Execute Macro command | Description |
| --- | --- |
| taskbarorder | Restore the configured order. |
| taskbarorder restore | Same as above. |
| taskbarorder list | Read current order and record UIA diagnostics. |
| taskbarorder preview | Read only; display proposed order. |
| taskbarorder report | Open the latest diagnostic report in TSE. |
| taskbarorder config | Open the INI in TSE for editing. |
| taskbarorder selftest | Test internal matching and inversion logic; no drag. |

From CMD or JPSoft TCC, after building, use the same executable directly:

    taskbarorder.exe list
    taskbarorder.exe preview
    taskbarorder.exe restore
    taskbarorder.exe selftest

The helper is a GUI-subsystem executable. If logging is enabled, it writes
a diagnostic log rather than standard console output. Successful restores are silent by default;
errors and explicit listing/preview operations still show dialogs. It does not open a console
window which would itself create another icon.

## 5. Configuration

Edit taskbarorder.ini (or execute `taskbarorder config`). No recompilation
is needed for settings changes.

[Order]: Positive integer keys are sorted ascending. Values are alternative
case-insensitive substring matches separated by a vertical bar (|).
AutomationId is tried first; the accessible button name is tried only if
the ID gave no match. Conflicting matches are marked ambiguous, rather
than guessing. Use the actual ID/name seen in the list report to refine
the aliases. Name-based matches can be influenced by window titles, so
review the preview.

[Processes]: Same keys as [Order]; process base names used as a fallback
to establish that an app has a main window. The actual process of a UI
Automation element is generally Explorer, not necessarily the program that
the taskbar button represents.

[Settings]:

- requireRunning=1: only assign a configured rank if the accessible name /
  help text indicates a running window or one of its configured processes
  has a nonzero MainWindowHandle. This is a conservative heuristic, not a
  guaranteed Windows running/pinned distinction. A background app or
  hidden/minimized window may be misidentified.
- runningMarkers: customize the running-window marker strings.
- confirmRestore=0: restore without confirmation. Set to 1 to confirm each restore.
- showSuccess=0: no message after successful restore (including already
  sorted). Set to 1 for a success message. Errors are still shown.
- logging=0: do not create or update taskbarorder.log. Set to 1 for diagnostics.
  An existing log is left unchanged when logging is disabled.
- dragSpeedPercent=200: speed of the simulated mouse drag. Range 25 to 300.
  100 reproduces the original drag delays, 200 doubles the nominal speed,
  300 is three times the nominal speed, and 50 is half the nominal speed.
  The hover, button-down hold, steps, drop hold and release hold all scale.
- settleMilliseconds=750: independent delay after every drag (500 to 5000
  milliseconds); increase if Windows needs more time to rearrange icons.

Recommended timing profiles (edit the two keys in [Settings]):

| Profile | dragSpeedPercent | settleMilliseconds |
| --- | ---: | ---: |
| Original tested timings | 100 | 1500 |
| Fast (default) | 200 | 750 |
| Very fast (experimental) | 300 | 500 |

No recompilation is needed when changing timing in the INI. If restore
stops because Windows did not improve the order, lower the speed or
increase the settling delay. The safety checks are unchanged.
- maxMoves=20: maximum drag operations per restore.

There is no automatic background sorting in this initial version. This is
intentional so that it cannot unexpectedly take control of the mouse.
Saving arbitrary button order is also not implemented; change the INI
directly to change the default order.

## 6. Implementation and limits

SAL invokes the helper with StartPgm(), selecting operations through
MacroCmdLine. The C# helper reads visible native Windows 11 primary
taskbar UI Automation app-button elements and sorts them by configurable
priority. It simulates leftward drags and reads the taskbar again after
each one. It aborts if the order fails to improve or changes unexpectedly,
if the taskbar is covered, or if it encounters an incompatible layout.
It restores the previous mouse position after a drag.

The program does not pin or unpin apps, modify registry settings, inject
DLLs into Explorer or restart Explorer. It does not close, launch or move
application windows intentionally. Mouse simulation requires an unlocked,
interactive Windows desktop and can still be interrupted by user input,
Windows updates, animation, or other desktop software.

Only visible buttons on the normal horizontal primary taskbar are
supported. Secondary monitors, overflow-hidden apps, vertical or multirow
taskbars, alternate shells and taskbar grouping across multiple windows
are not supported in this initial version. Windows can prevent dragging a
running app across pinned apps. Closed pinned icons are not ranked by
default unless the running-state heuristic misidentifies them; other
pinned icons can be shifted indirectly by a drag. If pinned icons must
never move, do not restore until this behavior has been checked.

When logging=1, the log is overwritten at each invocation of the helper; it can contain
window titles, accessible identifiers and screen coordinates. It remains
local. Review it before sharing.

## 7. Files

- taskbarorder.s - TSE SAL source.
- taskbarorder.cs - Windows UI Automation helper source.
- taskbarorder.ini - default configuration.
- taskbarorder_readme.md - instructions.
- build.bat - build helper and optionally the SAL macro.

## 8. Testing status

The ZIP structure, new defaults and integer delay scaling have been checked.
The user confirmed that version 1.0.0.0.2 works on Windows 11.
Version 1.0.0.0.4 preserves the path and validation but scales the timing.
The faster timings remain to be tested on Windows. The list operation is
deliberately non-destructive.

References (implementation background):
- https://ecarlo.nl/tse/files/TseHelp.html (CurrMacroFilename, SplitPath,
  MacroCmdLine, StartPgm)
- https://learn.microsoft.com/en-us/dotnet/api/system.windows.automation.automationelement
- https://ramensoftware.com/uwpspy (taskbar accessibility name example)

## HISTORY

Version 1.0.0.0.4 (2026-12-21):

- Add configurable dragSpeedPercent (25-300 percent).
- Default to 200 percent and settleMilliseconds=750 for faster operation.
- Keep confirmation, success notification and logging OFF by default.
- Keep the SendInput drag path and validation unchanged.
- Document original, fast and experimental timing profiles.

Version 1.0.0.0.3 (2026-12-21):

- Disable confirmation and success dialogs by default via the INI settings.
- Disable file logging by default (logging=0); enable with logging=1.
- Keep error dialogs and the tested v2 drag behavior unchanged.
- User confirmed that version 1.0.0.0.2 works on Windows 11.

Version 1.0.0.0.2 (2026-12-21):

- Recognize the actual Take Command accessible name "TC 36.52 - TCC".
- Replace SetCursorPos-based drag movement and mouse_event with SendInput
  absolute virtual-desktop movement, button-down and button-up events.
- Slower drag, 600 ms drop hold, 500 ms release delay before returning the
  pointer, 1500 ms post-drag settling.
- Log the source and destination, native INPUT size, desktop bounds,
  injected button events and observed pointer position.
- Extend selftest with the TCC name regression and native layout checks.
- Version 1.0.0.0.1 detected the taskbar buttons successfully on the user's
  Windows 11 system, but the attempted drag did not change their order.
  Version 1.0.0.0.2 was subsequently confirmed working by the user.
 
Version 1.0.0.0.1:

- Initial implementation: editable four-application priority order, current
  taskbar listing, preview, restore, diagnostic log, confirmation and bounded
  drag loop.
