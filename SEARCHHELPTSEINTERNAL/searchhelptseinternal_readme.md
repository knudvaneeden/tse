# SEARCHHELPTSEINTERNAL

Version: 1.0.0.0.2  
Date: 2026-11-28

## Purpose

Invoke the internal help search of The SemWare Editor (TSE) using SAL.

## Files

| File | Description |
| --- | --- |
| searchhelptseinternal.s | SAL macro source |
| searchhelptseinternal.ini | Package version and reserved configuration file |
| searchhelptseinternal_readme.md | Documentation |

## Installation and usage

1. Extract the ZIP into a directory of your choice.
2. Compile `sc32 searchhelptseinternal.s` using the TSE SAL compiler.
3. Run `searchhelptseinternal.mac` from TSE (for example, using Execute Macro).
4. The source also defines `<Ctrl F12>` to invoke `Main()` when the macro key binding is active.

## Implementation

`FNTextSearchHelpTseB()` queues the A key using `PushKey( <A> )`, calls the native `SearchHelp()` function, and returns TRUE when execution reaches the return statement. `Main()` displays that return value with `Message()`.

The return value does not establish whether a search found any matches.

## Configuration

Keep `searchhelptseinternal.ini` beside the macro. The original program has no configurable settings and does not read an INI file. The supplied INI therefore records the package version only and provides a location for future settings.

## Version history

### 1.0.0.0.2 (2026-11-28)

- Added an explicit source-file version header matching the existing library procedure version.
- Added the README and INI files.
- Preserved the original SAL implementation and keyboard binding.

### 1.0.0.0.1

- Original uploaded ZIP containing the SAL source (whose library procedure was already marked 1.0.0.0.2).

## Verification

The package contents and version consistency were checked. Compilation and execution in Windows TSE were not tested in the packaging environment.
