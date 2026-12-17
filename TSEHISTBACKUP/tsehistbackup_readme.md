# TSEHISTBACKUP

**Version:** 1.0.0.0.6  
**Date:** 2026-12-17  
**Platform:** TSE Pro for Windows (SAL), intended for TSE 4.50.x.

## Installation

1. Extract all four files into a directory of your choice.
2. Run `build.bat` from CMD or TCC. If `sc32.exe` is not on PATH, edit the
   SALCOMPILER setting at the top of the batch file to specify its full path.
3. Put the generated `tsehistbackup.mac` and `tsehistbackup.ini` together
   in a directory searched by TSE for compiled macros.
4. In TSE press Alt M (Execute Macro), enter `tsehistbackup` and press Enter.
   Alternatively, execute the macro with its full path.

## Purpose

This macro makes a binary disk-to-disk backup of the existing
`tsehist.dat` from the active editor's load directory (the same location
TSE normally uses for its persistent history file).

It does not load, parse, repair, rewrite or delete the original history
file. It does not call SaveHistory(), modify the live history buffer,
change the working directory or open files in the TSE ring.

A successful copy is reported by default using Message(), without requiring
a keypress. Errors are always displayed using Warn().

## Backup filename

The local system date and time are used independently of TSE's date and
time display settings. The timestamp format is YYYYMMDDHHMMSS:

    tsehist_20261217184709.dat

If that name already exists, a three-digit suffix is appended:

    tsehist_20261217184709_001.dat
    tsehist_20261217184709_002.dat

Existing backup files are never intentionally overwritten or removed.
If all names up to _999 already exist for the same second, the macro
reports an error.

## Configuration

The INI file is read from the same directory as the running .mac file.
If the file is absent, default settings are used. Backups default to the
root of drive D: rather than the TSE installation directory. If D: is not
available, the macro reports an error instead of falling back to the TSE
directory.

```ini
[TSEHISTBACKUP]
BackupDirectory=D:\
ShowSuccess=1
```

| Setting | Meaning |
| --- | --- |
| BackupDirectory | Default: D:\. A missing or blank value also uses D:\. Specify an existing absolute Windows directory (drive or UNC path) outside the TSE installation to change the destination. Create the directory first. |
| ShowSuccess | 1: display a non-blocking successful backup message; 0: silent success. Errors are still reported. |

For example, to keep backups on a different drive:

```ini
[TSEHISTBACKUP]
BackupDirectory=F:\BACKUP\TSE
ShowSuccess=1
```

## Important

- The backup contains the current **on-disk** file, not history entries
  present only in memory. TSE normally writes persistent history at exit.
- Run the backup when no other instance of TSE is writing tsehist.dat.
  The macro does not lock the source or test it for logical corruption.
- If the source is missing, or the copy fails, an error is displayed.
  No original or prior backup is deleted.
- History may contain private search strings or filenames. Keep backups
  in an appropriate location.
- For manual restoration, close all TSE instances, preserve the current
  tsehist.dat separately, then copy the chosen backup to tsehist.dat in
  the correct TSE load directory before restarting the editor.

## Testing

Compile and run the macro in TSE. Check that the generated backup is
byte-identical to the source using CMD, for example:

    fc /b "tsehist.dat" "D:\tsehist_20261217184709.dat"

Run the macro twice and verify that both files are kept. If both runs
occur within the same second, the second backup should have suffix _001. Test an invalid backup directory and verify an error appears.

The SAL source was checked against the documented SAL interfaces.
The Windows SAL compiler was not available in the creation environment;
compilation and execution require verification on the target TSE system.

Reference: [Generated TSE Manual](https://ecarlo.nl/tse/files/TseHelp.html),
especially CopyFile(), CurrMacroFilename(), LoadDir, GetProfileStr(),
GetProfileInt(), GetDate(), GetTime() and Format().

## HISTORY

- 1.0.0.0.6: Include seconds in backup timestamps (YYYYMMDDHHMMSS).
- 1.0.0.0.5: Fix compiler error 2336 (numeric expression expected) by removing
  the string-valued #DEFINE. Use a string literal in Message() instead.
  Retain the message wording from 1.0.0.0.3.
- 1.0.0.0.3: Use Message() instead of Warn() for successful backups.
- 1.0.0.0.2: Default backup directory changed to D:\; no fallback to the
  TSE installation directory.
- 1.0.0.0.1: Initial version: binary copy, minute-resolution timestamps, unique
  suffixes, INI configuration and Windows build batch.
