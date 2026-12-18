# COMPILEDATBACKUP

**Version:** 1.0.0.0.1  
**Date:** 2026-12-19  
**Platform:** TSE Pro for Windows (SAL), intended for TSE 4.50.x.

## Installation

1. Extract all four files into a directory of your choice.
2. Run `build.bat` from CMD or TCC. If `sc32.exe` is not on PATH, edit the
   SALCOMPILER setting at the top of the batch file to specify its full path.
3. Put the generated `compiledatbackup.mac` and `compiledatbackup.ini` together
   in a directory searched by TSE for compiled macros.
4. In TSE press Alt M (Execute Macro), enter `compiledatbackup` and press Enter.
   Alternatively, execute the macro with its full path.

## Purpose

This macro makes a binary disk-to-disk backup of the existing
`compile.dat` from the active editor's load directory (Query(LoadDir)).

It does not load, parse, repair, rewrite or delete the original compiler
settings file. It does not modify compiler settings, change the working
directory or open files in the TSE ring.

A successful copy is reported by default using Message(), without requiring
a keypress. Errors are always displayed using Warn().

## Backup filename

The local system date and time are used independently of TSE's date and
time display settings. The timestamp format is YYYYMMDDHHMMSS:

    compiledatbackup_20261217184709.dat

If that name already exists, a three-digit suffix is appended:

    compiledatbackup_20261217184709_001.dat
    compiledatbackup_20261217184709_002.dat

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
[COMPILEDATBACKUP]
BackupDirectory=D:\
ShowSuccess=1
```

| Setting | Meaning |
| --- | --- |
| BackupDirectory | Default: D:\. A missing or blank value also uses D:\. Specify an existing absolute Windows directory (drive or UNC path) outside the TSE installation to change the destination. Create the directory first. |
| ShowSuccess | 1: display a non-blocking successful backup message; 0: silent success. Errors are still reported. |

For example, to keep backups on a different drive:

```ini
[COMPILEDATBACKUP]
BackupDirectory=F:\BACKUP\TSE
ShowSuccess=1
```

## Important

- The backup contains the current **on-disk** file, not unsaved compiler
  configuration changes.
- Run the backup when no other instance of TSE is writing compile.dat.
  The macro does not lock the source or test it for logical corruption.
- If the source is missing, or the copy fails, an error is displayed.
  No original or prior backup is deleted.
- Compiler settings may contain local paths or command lines. Keep
  backups in an appropriate location.
- For manual restoration, close all TSE instances, preserve the current
  compile.dat separately, then copy the chosen backup to compile.dat in
  the correct TSE load directory before restarting the editor.

## Testing

Compile and run the macro in TSE. Check that the generated backup is
byte-identical to the source using CMD, for example:

    fc /b "compile.dat" "D:\compiledatbackup_20261217184709.dat"

Run the macro twice and verify that both files are kept. If both runs
occur within the same second, the second backup should have suffix _001. Test an invalid backup directory and verify an error appears.

The SAL source preserves the interfaces and structure of the original
TSEHISTBACKUP version 1.0.0.0.6.
The Windows SAL compiler was not available in the creation environment;
compilation and execution require verification on the target TSE system.

Reference: [Generated TSE Manual](https://ecarlo.nl/tse/files/TseHelp.html),
especially CopyFile(), CurrMacroFilename(), LoadDir, GetProfileStr(),
GetProfileInt(), GetDate(), GetTime() and Format().

## HISTORY

- 1.0.0.0.1: Initial version, adapted from TSEHISTBACKUP 1.0.0.0.6
  to back up compile.dat. Retains INI settings, second-resolution
  timestamps, collision suffixes, non-blocking success messages and
  the Windows build batch.
