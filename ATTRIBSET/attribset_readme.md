# attribset

Version: 1.0.0.0.1  
Date: 2026-12-21  
Platform: Microsoft Windows 11 Professional, TSE Pro 4.50.x / SAL

## Installation

1. Extract the four files into a directory.
2. Run `build.bat` from CMD (or `cmd /c build.bat` from JPSoft TCC).
   Edit the SC32 variable at the top if sc32.exe is not on PATH.
3. Place the resulting attribset.mac and attribset.ini together in a TSE
   macro-search directory. Keep attribset.s as the source.
4. In TSE, press Alt+F12 (Execute Macro, if using the default binding) or
   use the Execute Macro command, and enter `attribset`.

## Interactive operation

Enter a filename or wildcard pattern, then an attribute operation.

Example:

    Filename or wildcard: f:\bbc\taal\tsehistbackup\ddd*.bat
    Attribute: +r

Confirm the operation. Matching files become read-only. Files of other names
and subdirectories are not modified.

Run again with `-r` to remove read-only. This leaves other existing
attributes alone, but is not an undo of individually different prior states.

Each Ask() uses its own named TSE history:
- ATTRIBSET:filename
- ATTRIBSET:attribute

GetFreeHistory() obtains the dedicated history number and GetHistoryStr()
retrieves the previous entry when available. Thus the last interactive input
is prefilled; otherwise the INI supplies the initial default. TSE's normal
PersistentHistory setting controls persistence across editor sessions. The
macro does not allocate new arbitrary history names or clear any history.

Esc cancels either prompt before any files are changed.

## Supported attributes

| Operation | Meaning |
|---|---|
| +r / -r | Set / clear read-only |
| +h / -h | Set / clear hidden |
| +s / -s | Set / clear system |
| +a / -a | Set / clear archive |

Operations are case-insensitive. One operation per invocation.
The native SAL SetFileAttr() function changes the requested bit while
retaining the other attribute bits returned by FFAttribute().
No external ATTRIB.EXE, PowerShell script or DLL is needed.

Both a single filename and the standard * and ? wildcard patterns are
supported. Wildcards are accepted only in the final filename component.
Absolute paths are recommended; relative paths refer to TSE's current
directory. Paths containing spaces are supported, with optional surrounding
double quotes. The macro does not change the current directory or file ring.

Hidden, system and read-only files are included in the search. Directory
entries and volume labels are skipped. The search is non-recursive and
uses TSE/Windows wildcard semantics. Standard SAL string/path limits apply;
the macro uses 255-character buffers. This is not a Unicode long-path tool.

## INI settings

The INI must be beside the loaded attribset.mac file, not in the current
working directory.

    [attribset]
    filename=f:\bbc\taal\tsehistbackup\ddd*.bat
    attribute=+r
    prompt=1
    confirm=1
    showSuccess=1

For fully unattended operation use:

    prompt=0
    confirm=0
    showSuccess=0

The configured filename and attribute are then used without questions or
success messages. Errors are still reported. Inspect the configured
filename before enabling unattended operation.

## From another TSE macro or Execute Macro

    ExecMacro("attribset +r f:\bbc\taal\tsehistbackup\ddd*.bat")
    ExecMacro("attribset -r f:\bbc\taal\tsehistbackup\ddd*.bat")

An explicit command line overrides the INI filename and attribute and bypasses
both input dialogs. Confirmation and success-message settings still apply.
MacroCmdLine is limited by the editor; for longer paths use the prompt or INI.

## Output

Example with two files changed and one already read-only:

    attribset 1.0.0.0.1: +r: matched: 3, changed: 2, unchanged: 1, failed: 0

A file already in the desired state counts as unchanged. Errors are
reported with the filename where possible, and processing continues with the
remaining matches. There is no automatic rollback if a later file fails.
No matches or an inaccessible path produces a warning.

## Suggested acceptance test (CMD)

Use a fresh disposable directory, not your actual project files.

    md "%TEMP%\attribset-test"
    cd /d "%TEMP%\attribset-test"
    echo @echo off>ddd1.bat
    echo @echo off>ddd2.bat
    echo @echo off>other.bat
    attrib +a ddd1.bat
    attrib -r ddd*.bat

In TSE, execute attribset with the actual expanded TEMP path ending in
attribset-test\ddd*.bat and +r. Then in CMD:

    attrib *.bat

Verify both ddd files have R, the A flag on ddd1.bat is preserved, and
other.bat is unaffected. Re-run +r: both should be unchanged. Repeat with
-r and verify R is removed. Also test a missing filename pattern,
cancellation, a path containing spaces, and a directory matching the
wildcard (it must be skipped). Check the two dedicated histories on a
second invocation.

The documented SAL interfaces were checked against the TSE help manual.
The actual Windows sc32.exe compiler and TSE runtime were not available
during package creation; compile and run these acceptance tests locally.

## HISTORY

### 1.0.0.0.1 - 2026-12-21

- Initial version.
- Set or clear the four standard DOS/Windows file attributes.
- Single filename or wildcard input.
- Native SAL implementation, dedicated histories, configurable prompts,
  confirmation and success display, and optional macro command line.
