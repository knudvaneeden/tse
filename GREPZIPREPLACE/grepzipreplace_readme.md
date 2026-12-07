# GREPZIPREPLACE

**Version:** 1.0.0.0.7  
**Date:** 2026-12-07  
**Authoring model:** OpenAI ChatGPT GPT-6.2

GREPZIPREPLACE is a portable TSE Pro SAL macro for recursively searching file contents with a **TSE SAL regular expression**. It accepts one or more directories, files, or file specifications and also searches files stored in ZIP, JAR, TAR, TGZ, 7Z and RAR archives. Supported archives stored inside other supported archives are expanded and searched recursively.

## New in version 1.0.0.0.7

- Added ordinary ZIP and nested ZIP-in-ZIP comparison fixtures. Each contains one occurrence of the common test string. Version 6 user test reported six successful commits and zero failures; version 7 preserves its program logic.

## Version 6 changes

- Fix final commit on Windows PowerShell 5.1: pass an actual backup filename to File.Replace instead of null. Preserve existing backups by allocating a unique backup filename. If File.Replace fails without changing either input or creating a backup, attempt same-directory renames with rollback on failure. Verify both resulting file hashes. Rename fallback is not atomic and may change file metadata; use disposable copies first.
- Log commit paths, method, rollback and final counts; display final counts in the console. Logging remains enabled by default.
- Version 5 user log: six accepted, zero updated, six failed at File.Replace. Archive staging completed without reported errors.

## Version 5 changes

- Archive and hidden settings accept yes/no, y/n, true/false, 1/0 and on/off, ignoring case and surrounding whitespace. Invalid settings identify the offending field and value.
- Logging defaults to on for search and replacement, controlled by the single INI `[Logging] CreateLog=true`. Replacement logs include raw and normalized request values, file inspection, archive tools, accepted changes, committed files, failures and summary. Log entries use `YYYY-MM-DD HH:MM:SS filename:line:column INFO|WARN|ERROR message`. Logs may contain search and replacement text and file paths; review before sharing.
- The extra DOS return prompt is disabled; the PowerShell Enter prompt remains.
- The exact input that caused the version 4 warning is not known. The new log will show it if the problem persists.

## Version 4 replacement behavior

Replacement is the default operation in the first SAL Ask() dialog. Choose search for the original search-only viewer. For replacement the SAL prompts are search string, replacement string, options, directories, archives and hidden files. Use `<DELETE>` to explicitly request an empty replacement. PowerShell displays per-match choices Y/N/O/R/Q (yes/no/only once/rest/stop). Only once replaces this match and stops; stop retains earlier accepted changes. Option n automatically accepts all matches, without a final commit question. Accepted changes are staged and then written with backups. The final Enter prompt only closes the console.

Options: i = ignore case, x = .NET regex, n = no ask. Without x, literal text and literal replacement are used. With x, capture references use .NET syntax ($1, ${name}); native TSE search regex syntax may differ. The original clickable search viewer remains available in search mode; replacement confirmations and results are console-based. No Python required.

| Format | Search | Replace |
|---|---|---|
| Ordinary files | Yes | UTF-8 or BOM-marked UTF-8/16/32 |
| ZIP/JAR | Yes | Yes, except encrypted/signed archives and ZIP symlinks |
| TAR/TGZ/TAR.GZ | Yes | Yes, requires 7-Zip |
| 7Z | Yes | Yes, requires 7-Zip |
| RAR | Yes | Yes, requires 7-Zip and WinRAR rar.exe |

Replacement supports mixed nested ZIP/JAR/TAR/TGZ/TAR.GZ/7Z/RAR archives, limits nesting to 16 and individual input/output and expanded archive data to 64 MiB. Missing archive tools, encrypted archives or failed verification prevent rewriting the outer archive. 7Z/RAR updates use a staged archive copy and verify changed members before committing. These external-tool replacement paths are experimental and have not been tested with the actual utilities in this environment. Configure their paths in grepzipreplace.ini. Archive metadata and compression may change on rewrite; archives are not guaranteed byte-identical except when left unchanged. Legacy ANSI and binary files are skipped. UTF-8 files without BOM are accepted if decodable and free of disallowed control characters; no detector can perfectly identify binary content. Windows hidden attributes and dot-prefixed names are considered for replacement; archive hidden detection depends on format metadata. Windows hidden files/directories are optional in search; ZIP dot-prefixed entries are also filtered. Search archive extraction retains the original helper's behavior and should only be used on trusted archives. Avoid running on system directories and close files in other programs first. Test on copies before production use.

### Verification

This version has been inspected statically only. Windows PowerShell, external archive utilities and the SAL compiler are unavailable in the build environment. Run the tests in `test_grepzipreplace.md` on disposable copies before using production files.

## Package contents

- `grepzipreplace.s` - TSE SAL source.
- `grepzipreplace_engine.ps1` - Windows PowerShell replacement engine.
- `grepzipreplace_helper.ps1` - portable Windows file and archive enumerator.
- `grepzipreplace.ini` - the only configuration file; archive tools, search, replacement and logging.
- `build.bat` - SAL build command.
- `grepzipreplace_readme.md` - this documentation.
- `sample_archives/` - separate directory containing all comparison fixtures:
  `grepzip_sample_archive.txt` plus equivalent `.zip`, `.jar`, `.7z`, `.rar`, `.tar`,
  and `.tgz` archives containing that common comparison file, plus a nested ZIP fixture.

No Borland C++ DLL is required. ZIP and JAR support uses Windows PowerShell and the built-in .NET ZIP classes. TAR and TGZ support prefers Windows `tar.exe` and falls back to configured `7z.exe`. RAR support uses configured `rar.exe`, with `7z.exe` as a fallback. 7Z support uses `7z.exe`. Search matching uses TSE; replacement matching uses .NET.

## Requirements

- TSE Pro 4.50 for Windows.
- The `sc32` SAL compiler.
- Windows PowerShell 5.1 or another Windows PowerShell version providing `System.IO.Compression`.
- Windows `tar.exe` or 7-Zip for TAR, TGZ and TAR.GZ archives. `tar.exe` is included with current Windows 10 and Windows 11 installations.
- 7-Zip command-line program `7z.exe` for 7Z archives and as a fallback for RAR archives.
- Optionally, WinRAR command-line program `rar.exe` for RAR archives.

## Build

1. Extract the complete package into one directory.
2. Open a command prompt in that directory.
3. Ensure `sc32.exe` is available through `PATH`, or edit `build.bat` to specify its full path.
4. Run `build.bat`.
5. Confirm that `GREPZIPREPLACE.MAC` was created.

## Install

Keep these four files together in a directory from which TSE loads macros:

- `GREPZIPREPLACE.MAC`
- `grepzipreplace.s`
- `grepzipreplace_helper.ps1`
- `grepzipreplace.ini`

The macro obtains its own location with `CurrMacroFilename()`, so it does not depend on TSE's current working directory and does not use `LoadDir()`.

## Configuration

Edit `grepzipreplace.ini` and enter the complete executable paths:

```ini
[ArchiveTools]
SevenZipExecutable=C:\Program Files\7-Zip\7z.exe
RarExecutable=C:\Program Files\WinRAR\Rar.exe

[SearchDefaults]
searchstring=foobar
searchoptions=ix
topdirectories=c:\temp\
showfilenames=true
searcharchives=yes
searchhidden=no

[ReplacementDefaults]
topdirectories=sample_archives
searchstring=foobar
replacestring=barfoo
searchoptions=ix
searcharchives=no
searchhidden=no

[Logging]
; true: create a timestamped log (optional, disabled by default).
CreateLog=true
; Empty: create the log beside the running grepzipreplace.mac file.
; Absolute paths are accepted. Relative paths resolve under the macro directory.
; If unwritable, falls back to macro directory, then CurrDir().
LogDirectory=
```

Paths may contain spaces and may optionally be enclosed in double quotes. Environment variables such as `%ProgramFiles%` are expanded. A configured path is used when it exists. If it is blank or invalid, GREPZIPREPLACE searches `PATH` and the standard 7-Zip or WinRAR installation directories. If `rar.exe` cannot be found, GREPZIPREPLACE tries `7z.exe` for RAR archives.

The prompt values under `[SearchDefaults]` provide the initial text displayed by the corresponding TSE `Ask()` prompts:

- `searchstring` initializes the search-string prompt.
- `searchoptions` initializes the options prompt, for example `i` or `ix`.
- `topdirectories` initializes the directories or file-specifications prompt. It may contain a semicolon-separated list.
- `showfilenames` controls whether each tested filename is displayed on TSE's message bar.
- `searcharchives` initializes the archive-search prompt; use `yes` or `no`.
- `searchhidden` initializes the hidden-files prompt; use `yes` or `no`.

`[ReplacementDefaults]` independently sets `topdirectories`, `searchstring`, `replacestring`, `searchoptions`, `searcharchives`, and `searchhidden`. SAL and PowerShell read this section. Both hidden defaults are `no`. Keep all program files together; sample archives remain in their test subdirectory.

`CreateLog=true` is the default. Set it to `false`, `no`, `0`, or `off` to disable logging. Search creates `grepzipreplace_YYYYMMDDHHMMSS.log`; replacement creates `grepzipreplace_replace_YYYYMMDDHHMMSSfff_PID.log`. With an empty
`LogDirectory`, the log is created beside `grepzipreplace.mac`. An absolute directory
is used directly; a relative directory is resolved below the macro directory.
If the requested location is unwritable, GREPZIPREPLACE falls back to the macro
directory and then `CurrDir()`.
The log records the accepted search settings, matching result lines, helper
errors and the final counters. Invalid and duplicate `CreateLog` settings are
reported by the same INI validator as the other settings.

The user can edit each prompt value before starting the search. Each `Ask()` prompt requests its own named TSE history: `GREPZIPREPLACE:searchstring`, `GREPZIPREPLACE:searchoptions`, `GREPZIPREPLACE:searchspecifications`, and `GREPZIPREPLACE:searcharchives`. Whenever a dedicated history is available, its most recent input is presented initially, except the archive and hidden settings which use the INI defaults. TSE has a finite global pool of custom history numbers shared by all loaded macros. If that pool is full, GREPZIPREPLACE now continues without the unavailable dedicated history and presents the configured INI/default value instead of stopping with an allocation warning.

`showfilenames=true` is the default. It shows each filename only on TSE's message bar and refreshes the display during the TSE search stage. The main editing window remains on the file that was active when GREPZIPREPLACE started until the final results buffer is displayed. Use `false`, `no`, `0`, or `off` to disable filename progress.

Before PowerShell begins enumerating files and expanding archives, GREPZIPREPLACE displays `GREPZIPREPLACE: Enumerating files and expanding archives...` on the message bar. That message remains visible during the synchronous enumeration stage. When enumeration finishes, changing filenames replace it during TSE's text-search stage.

GREPZIPREPLACE validates active lines in `grepzipreplace.ini`. It reports unknown sections, unknown or empty parameter names, missing equals signs, duplicate parameters, parameters in the wrong section, and invalid `showfilenames`, `searcharchives`, or `CreateLog` values in one consolidated warning. The obsolete or mistyped names `topdirectory` and `opdirectory` are specifically reported with a suggestion to use `topdirectories`. Comments beginning with `;` are ignored. Valid settings remain available after the warning is dismissed.

## Run

Run `GREPZIPREPLACE` as a macro, or press **Ctrl+Alt+Shift+F**. Press **Ctrl+Alt+Shift+R** to open TSE's built-in **Regular Expression Operators** help topic.

1. Enter the search string.
2. Enter TSE search options, for example `i` or `ix`.
3. Enter one or more directories, files, or file specifications. Separate multiple entries with semicolons (`;`).
4. Enter `yes` or `no` when asked whether archived files should be searched.
5. Wait while GREPZIPREPLACE enumerates files, optionally expands supported archives, and asks TSE to search each file. If `showfilenames` is enabled, the currently searched virtual filename is refreshed on TSE's message bar.
6. Review the results buffer.

Examples of source specifications:

```text
C:\SOURCE
C:\SOURCE\*.S
C:\SOURCE\README.MD
C:\ARCHIVES\*.ZIP
C:\ARCHIVES\*.TAR
C:\ARCHIVES\*.7Z
C:\ARCHIVES\*.RAR
C:\SOURCE;D:\SOURCE;F:\ARCHIVES\*.ZIP
```

Each entry is processed independently, then all selected files are combined into one search and one results buffer. A file specification is applied recursively below its parent directory. A directory searches all files below it. A literal filename searches only that file. Whitespace surrounding each entry and empty entries are ignored.

An invalid or unavailable entry is skipped without stopping the remaining entries. GREPZIPREPLACE also tolerates an accidental equals sign immediately before an absolute drive specification, for example `=F:\SOURCE`.

For example:

```text
C:\SOURCE;D:\PROJECTS\*.S;F:\ARCHIVES
```

searches every file below `C:\SOURCE`, matching `.S` files below `D:\PROJECTS`, and every file and supported archive below `F:\ARCHIVES`.

## Regular expressions

The search string is passed directly to TSE's `lFind()`. The separate options prompt controls matching. GREPZIPREPLACE searches each temporary file buffer separately and does not add TSE's global-buffer option.

- `i` - ignore case.
- `x` - interpret the search string as a TSE regular expression.
- `ix` - ignore case and use TSE regular expressions.
- Leave `x` out for a literal text search, such as `Dos`.

Use TSE regular-expression syntax when `x` is present, not PowerShell or Perl syntax. GREPZIPREPLACE does not translate the expression.

### TSE regular-expression operators

The following operators are accepted directly by TSE when option `x` is used:

- `\\` - TSE regular-expression escape character. Use it before an operator when that character must be matched literally.
- `.` - any single character.
- `^` - anchor the following sub-pattern to the beginning of the line.
- `$` - anchor the preceding sub-pattern to the end of the line.
- `|` - OR; match the preceding or following sub-pattern.
- `?` - zero or one occurrence of the preceding sub-pattern.
- `[abc]` - match one character from the class.
- `[A-Za-z]` - match one character from the indicated ASCII ranges.
- `[~abc]` - match one character not present in the class; `~` must immediately follow `[`. 
- `*` - minimum-closure zero or more occurrences of the preceding sub-pattern.
- `+` - minimum-closure one or more occurrences of the preceding sub-pattern.
- `@` - maximum-closure (greedy) zero or more occurrences of the preceding sub-pattern.
- `#` - maximum-closure (greedy) one or more occurrences of the preceding sub-pattern.
- `{pattern}` - tag/group a sub-pattern; tags may be nested.

Examples:

```text
Do.*
Dos?Command
Dos+Command
file\\.zip
Do@
Do#
[A-Za-z]#
[~0-9]@
{Begin}|{End}File
^Dos$
```

In `file\\.zip`, the backslash escapes the dot, so the dot is matched literally.

Character classes remain case-sensitive even when option `i` is selected. Include both cases explicitly, for example `[A-Za-z]`. OR alternatives are tried from left to right, put a longer alternative before a shorter one when one contains the other.

Examples:

```text
TODO
proc[ \t]+Main
Version[ \t]*:[ \t]*1\.0
```

Whether matching is case-sensitive follows the active TSE search behavior and expression/options supported by the installed TSE version.

## Results

The results buffer supports direct navigation:

- Left-click a matching result line or place the cursor on it and press `Enter` to open the file at the reported line and column.
- Right-click or press `Ctrl+Alt+G` in an opened source file to return to the current GREPZIPREPLACE results buffer. The Shift
  modifier was removed because native TSE for Linux does not recognize it in
  this key combination.
- Press `Escape` in the results or an opened source to end the scoped results viewer and restore the user's normal keys.
- Header, instruction, blank, and summary lines are not navigation targets.

The top of the results buffer follows GREPZIPREPLACETSE: version and `found results`, search string, elapsed search time, options, archived-files choice, source specifications, and navigation keys. The completion dialog also reports elapsed time.

The exact text returned by TSE's `GetFoundText()` is displayed in brackets and highlighted with TSE's highlight attribute. The same occurrence is also highlighted in the source preview on the right, using the recorded result column and found-text length. The query remains in the header only; the highlighted result is the text actually found.

For ordinary files, navigation opens the original file. For archive members, GREPZIPREPLACE opens the physical temporary extraction file associated with the displayed virtual archive path. The extraction tree is retained after the search so those links remain usable. Starting the next GREPZIPREPLACE search removes the previous extraction tree and creates a new one; an older archive-result link may therefore no longer be available after another search.

Each match is shown as:

```text
filename(line,column): [found text] matching line
```

Archive members use `::` to show archive nesting, for example:

```text
C:\DATA\outer.zip::docs/inner.zip::source/test.s(42,7): [Main] proc Main()
C:\DATA\outer.tgz::source.tar::source/test.s(42,7): [Main] proc Main()
```

## Archive behavior

- ZIP, JAR, TAR, TGZ, TAR.GZ, 7Z and RAR archives are searched.
- Any supported archive may be nested inside any other supported archive.
- Nested archives are searched to a maximum depth of 32.
- Archive directory entries are ignored.
- Encrypted, damaged, or unsupported archives are skipped.
- With a wildcard source specification, the mask selects ordinary files both outside and inside archives; supported archive files are still opened so matching members can be found.
- Extracted temporary members use unique names below `%TEMP%`.
- The manifest contains system paths only temporarily; search output retains the archive/member path.
- The extraction tree and manifest remain available after searching so archive-result navigation works.
- Starting the next GREPZIPREPLACE search removes the previous extraction tree and manifest.

## Current limits

- TSE SAL strings and displayed result lines are limited to 255 characters; the complete semicolon-separated source list must fit in one 255-character SAL string, and very long paths or lines can be truncated.
- TSE SAL integers are signed 32-bit.
- Binary files may not be meaningful to TSE's text search.
- Password-protected archives are not searched.
- TAR/TGZ searching prefers `tar.exe` and falls back to `7z.exe`; those
  formats are skipped only when neither tool is available.
- 7Z searching requires `7z.exe`.
- RAR searching requires either `rar.exe` or `7z.exe`.
- Missing archive programs do not prevent GREPZIPREPLACE from running; only their corresponding formats are skipped.

## Version history

### 1.0.0.0.7 - 2026-12-07

- Normalize archive and hidden options; add default-on diagnostic logging and remove duplicate return prompt.

### 1.0.0.0.4 - 2026-12-07

- One portable configuration file, `grepzipreplace.ini`, for both engines.
- Independent archive and hidden-file defaults for search and replacement.
- Search initializes archive and hidden prompts from INI on every invocation.
- No Python runtime dependency.

### 1.0.0.0.2 - 2026-12-07

- Continues normally when TSE's shared pool of custom history numbers is full,
  instead of reporting an allocation warning and cancelling GREPZIPREPLACE.
- Retains each dedicated GREPZIPREPLACE history whenever its named slot is available.
- Highlights the corresponding found occurrence in the source preview on the
  right as well as the bracketed found text.
- Uses the recorded result column and actual found-text length, preserving
  correct highlighting for regular-expression results.

### 1.0.0.0.45 - 2026-11-15

- Adds `_START_HIDDEN_` to both `Dos()` calls: deletion of the previous
  manifest and execution of the PowerShell archive helper.
- Prevents the TCC/Windows Terminal helper window from appearing during a
  GREPZIPREPLACE search.
- Retains the persistent named Ask histories introduced in version 34.

### 1.0.0.0.44 - 2026-11-14

- Makes all four dedicated Ask histories reliably persistent across GREPZIPREPLACE
  runs by explicitly promoting each accepted value with `AddHistoryStr()`.
- Seeds an empty named history from its INI default, while an existing history
  continues to present its newest entry first.
- Preserves older entries so they remain selectable through TSE's Ask history.
- Saves each accepted prompt immediately, so canceling a later prompt does not
  discard values already accepted earlier in the same run.

### 1.0.0.0.43 - 2026-11-13

- Prevents Cygwin `/usr/bin/tar` from receiving Windows drive-letter paths
  such as `F:\...`, which it misinterprets as a remote host specification.
- Uses `%SystemRoot%\System32\tar.exe` explicitly for native Windows TAR/TGZ
  extraction and falls back to configured 7-Zip when native tar is absent.

### 1.0.0.0.42 - 2026-11-13

- Moves all archive comparison examples and their common source text into the
  separate package directory `sample_archives`.
- Leaves the GREPZIPREPLACE program, configuration, build file and documentation at
  the package root.

### 1.0.0.0.41 - 2026-11-12

- Aligns the GREPZIPREPLACE result viewer with GREPZIPREPLACETSE and MULTIREGEX.
- Makes every `Ask()` prompt present its newest dedicated-history value.
- Adds the version, `found results`, elapsed timer and full search information
  at the top of the results buffer.
- Displays and highlights the actual `GetFoundText()` result rather than
  presenting the query as if it were the result.
- Adds scoped Enter, left-click, right-click, `Ctrl+Alt+G`, and Escape result
  navigation without changing the user's normal keys outside the viewer.
- Retains per-file message-bar refresh only when `showfilenames=true`, and
  refreshes the display after final results and navigation changes.

### 1.0.0.0.40 - 2026-11-12

- Fixes SAL compiler error 2338 by avoiding assignments to constant string
  parameters in both log-directory helper functions.

### 1.0.0.0.29 - 2026-11-12

- Renames the `[SearchDefaults]` key from `topdirectory` to
  `topdirectories`.
- Adds `[Logging] LogDirectory` with absolute and macro-relative path support.
- Falls back to the macro directory and then `CurrDir()` when the requested
  log directory is unwritable.

### 1.0.0.0.28 - 2026-11-11

- Confirms recursive TAR, TGZ and TAR.GZ searching and adds a 7-Zip fallback
  when Windows `tar.exe` is unavailable.
- Changes the return-to-results key from `Ctrl+Alt+Shift+G` to `Ctrl+Alt+G`
  for compatibility with native TSE for Linux keyboard handling.
- Adds validated `[Logging] CreateLog=true|false` configuration with
  `CreateLog=false` as the supplied and built-in default.
- Adds equivalent JAR, 7Z, RAR, TAR and TGZ comparison archives containing
  `grepzip_sample_archive.txt` and the common search text `foobar`.
- Retains recursive mixed nesting across ZIP, JAR, TAR, TGZ, TAR.GZ, 7Z and
  RAR archives.

### 1.0.0.0.27 - 2026-11-08

- Fixes `Illegal characters in path` when a source directory ends in a backslash.
- Normalizes slash characters using their ASCII character codes, avoiding ambiguous SAL string literals.
- Places the directory or file specification last on the PowerShell command line so a final backslash cannot consume the following archive option.

### 1.0.0.0.26 - 2026-11-08

- Restores the `Search archived files (yes/no)` prompt.
- Gives the archive-search prompt its own dedicated TSE input history.
- Adds the validated `searcharchives=yes|no` setting to `[SearchDefaults]` in `grepzipreplace.ini`.
- Passes the selected archive behavior explicitly to the PowerShell helper.
- With `no`, archive files are skipped while ordinary files are still searched recursively.

### 1.0.0.0.25 - 2026-11-08

- Verifies that `GREPZIPREPLACE_HELPER.PS1` exists beside the running macro before starting a search.
- Deletes the previous manifest before launching PowerShell and stops if it cannot be removed.
- Requires PowerShell to create a new manifest containing the current `#STATS` marker.
- Prevents a failed or mismatched helper from silently reusing stale file entries from an earlier search.

### 1.0.0.0.24 - 2026-11-08

- Adds separate result counters for files enumerated by PowerShell, searchable manifest entries written by PowerShell, and manifest entries processed by TSE.
- Reports the PowerShell helper error count and first error message when an error occurs.
- Makes it possible to locate enumeration loss precisely between filesystem traversal, manifest creation, and TSE manifest processing.

### 1.0.0.0.23 - 2026-11-08

- Replaces PowerShell's single `Get-ChildItem -Recurse` enumeration with an explicit directory-stack walker.
- Ensures every accessible subdirectory is visited even when another directory is inaccessible or problematic.
- Applies the same robust traversal to extracted TAR, TGZ, 7Z and RAR directory trees.
- Skips directory reparse points to prevent junction or symbolic-link recursion loops.

### 1.0.0.0.22 - 2026-11-08

- Replaces shared `_EDIT_HISTORY_` use with three dedicated named histories for the search-string, search-options, and source-specifications prompts.
- Uses the newest value from the corresponding history when that prompt's INI or built-in initial value is blank.
- Stops with a clear warning if TSE cannot allocate all three dedicated history numbers.

### 1.0.0.0.21 - 2026-10-17

- Extends the final search-summary dialog with navigation instructions.
- Explains that clicking a matching result line, or pressing `Enter`, opens the file at the recorded line and column.
- Explains that `Ctrl+Alt+Shift+G` returns to the GREPZIPREPLACE search results.

### 1.0.0.0.20 - 2026-10-16

- Makes matching result lines navigable with a left click or `Enter`.
- Opens each selected result at its recorded line and column.
- Adds `Ctrl+Alt+Shift+G` to return to the current results buffer.
- Stores a hidden physical-file mapping for every visible match.
- Supports navigation into nested archive members by retaining their extracted temporary files.
- Cleans the preceding search's extraction tree when the next GREPZIPREPLACE search starts.

### 1.0.0.0.29 - 2026-10-16

- Preserves the buffer that was active when GREPZIPREPLACE started.
- Restores that buffer before every filename progress refresh.
- Restricts changing filename progress to TSE's message bar.
- Prevents the hidden manifest filename list from being painted in the main editing window.

### 1.0.0.0.28 - 2026-10-16

- Displays an enumeration and archive-expansion status message before PowerShell starts.
- Keeps that message visible throughout the otherwise silent enumeration stage.
- Changes the supplied and built-in `showfilenames` default to `true`.
- Shows changing filenames automatically when TSE begins searching the completed manifest.

### 1.0.0.0.27 - 2026-10-16

- Validates parameter and section names while reading `grepzipreplace.ini`.
- Detects missing equals signs, empty names, duplicates, misplaced parameters, and invalid `showfilenames` values.
- Suggests `topdirectories` when the misspelling `opdirectory` is encountered.
- Combines all detected configuration problems into one warning.
- Continues with recognized settings and safe defaults after the warning.

### 1.0.0.0.26 - 2026-10-16

- Prevents one malformed or unavailable source entry from stopping all later entries.
- Accepts an accidental leading equals sign before an absolute drive specification, such as `=F:\SOURCE`.
- Corrects the zero-files result caused when the first entry of a multi-directory search was malformed.

### 1.0.0.0.25 - 2026-10-16

- Accepts one or more top directories, literal files, or file specifications.
- Uses semicolons to separate source entries in the TSE `Ask()` prompt.
- Applies the same semicolon-separated syntax to `topdirectories` in `grepzipreplace.ini`.
- Combines all selected sources into one manifest, search, and results buffer.
- Ignores empty entries and whitespace surrounding each source entry.

### 1.0.0.0.24 - 2026-09-18

- Adds `showfilenames=false` to `grepzipreplace.ini`.
- Hides the per-file message-bar filename display by default.
- Accepts `true`, `yes`, `1`, or `on` to enable filename display and per-file screen refreshes.
- Avoids the display-refresh overhead when filename display is disabled.

### 1.0.0.0.23 - 2026-09-18

- Adds `searchstring`, `searchoptions`, and `topdirectories` to `grepzipreplace.ini`.
- Initializes the three existing TSE input prompts from the non-empty INI values.
- Keeps every prompt editable, so the INI entries are initial values rather than forced search parameters.
- Falls back to the built-in GREPZIPREPLACE defaults when an INI value is empty.

### 1.0.0.0.22 - 2026-09-15

- Adds `grepzipreplace.ini` beside the macro and PowerShell helper.
- Stores separate full paths for `7z.exe` and `rar.exe` under `[ArchiveTools]`.
- Prefers configured executable paths and retains automatic discovery as a fallback.
- Uses `rar.exe` for RAR archives when available and otherwise tries `7z.exe`.
- Keeps all other searches operational if either optional executable is missing.

### 1.0.0.0.21 - 2026-09-15

- Adds recursive 7Z and RAR searching through `7z.exe`.
- Locates `7z.exe` through `PATH` or the standard 32-bit and 64-bit 7-Zip installation directories.
- Allows 7Z and RAR archives to participate in mixed nested-archive chains with ZIP, JAR, TAR and TGZ.

### 1.0.0.0.20 - 2026-09-15

- Continues from the stable PowerShell-based version 1.0.0.0.7.
- Adds recursive JAR, TAR, TGZ and TAR.GZ searching.
- Allows supported archive types to be nested in any combination.
- Applies wildcard file specifications to ordinary files inside archives while still following nested archives.
- Refreshes TSE's display after every filename message to prevent the message-bar filename from appearing frozen.
- Changes the direct search key to Ctrl+Alt+Shift+F.
- Versions 1.0.0.0.8 and 1.0.0.0.9 were experimental DLL-enumeration versions and are not the basis of this release.

### 1.0.0.0.7 - 2026-09-08

- Adds the complete pasted TSE search-operator set to the search prompt and documentation.
- Documents `[]` character classes and ranges such as `[A-Za-z]`.
- Documents complement classes such as `[~0-9]`.
- Documents `{}` tags/groups and nested tags.
- Documents the `|` OR operator and its left-to-right precedence.
- Documents `^` and `$` line anchors.
- Distinguishes minimum closure (`*`, `+`) from maximum/greedy closure (`@`, `#`).
- Adds Ctrl+Alt+Shift+R to open TSE's built-in Regular Expression Operators help.

### 1.0.0.0.7 - 2026-09-08

- Traverses the manifest by stored line number instead of relying on the current buffer after a source file is abandoned.
- Explicitly restores the manifest buffer before reading every entry.
- Displays the number of files examined in the results and final warning.
- Adds TSE `@` greedy zero-or-more and `#` greedy one-or-more operators to the prompt and documentation.

### 1.0.0.0.7 - 2026-09-08

- Stops adding the `g` global-buffer option to each TSE search.
- Loads the manifest and source files with TSE `EditBuffer()`.
- Uses `lFind()` for the first match and `lRepeatFind()` for subsequent matches.
- Searches each source in its own current temporary buffer.
- Documents TSE's `\\` escape character and `.`, `*`, `+`, and `?` operators.
- Corrects literal and regular-expression searches such as `Dos` with options `ix`.

### 1.0.0.0.4 - 2026-09-08

- Removes every double-quote character from the entered source specification.
- Handles specifications containing only a leading quote or only a trailing quote.
- Converts forward slashes in the source specification to Windows backslashes.
- Fixes zero-file enumeration when the results header showed a leading quote.

### 1.0.0.0.4 - 2026-09-08

- Prevents PowerShell from prompting for a missing `Manifest` parameter.
- Uses `%TEMP%\\grepzipreplace_manifest.txt` as the default manifest name.
- Shortens the command to stay within TSE's 255-character string limit.
- Starts PowerShell non-interactively with a hidden window.
- Uses the same hidden, non-interactive invocation during cleanup.

### 1.0.0.0.2 - 2026-09-08

- Changed the prompt order to search string, search options, then source specification.
- Added a separate TSE search-options prompt with default `ix`.
- Passes the selected `i` and `x` options to TSE `lFind()`.
- Removes surrounding quotes from a source path.
- Removes a non-root trailing slash so a quoted PowerShell argument remains valid.
- Corrected the empty-result problem demonstrated by searching for `Dos`.

### 1.0.0.0.2 - 2026-09-08

- Renamed the program and package from RGZIP to GREPZIPREPLACE.
- Corrected `SplitPath()` to use the numeric `_DRIVE_|_PATH_` flag expression required by TSE SAL.
- Fixed compiler error 2336 at the former line 75.

### 1.0.0.0.0 - 2026-09-08

- Initial release.
- Recursive directory and file-specification enumeration.
- TSE SAL regular-expression content matching.
- ZIP and nested-ZIP searching.
- Results include line and column numbers plus virtual nested archive paths.
- Direct key binding in that release: Ctrl+Alt+Shift+G.
- Automatic cleanup of extracted ZIP members after the TSE search.
