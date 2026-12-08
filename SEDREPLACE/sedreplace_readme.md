# SEDREPLACE

Version: 1.0.0.0.3 | 2026-12-08

## Installation

1. Extract the ZIP to a directory of your choice.
2. Verify `G:\CYGWIN\bin\sed.exe` exists, or edit `SedExecutable` in `[ReplacementDefaults]` in `sedreplace.ini`.
3. Run `build.bat` or `sc32 sedreplace.s` with the TSE SAL compiler on PATH.
4. Keep the MAC, INI and both PowerShell scripts together. Execute `sedreplace.mac` from TSE, or use `ExecMacro("sedreplace.mac")` if installed on the macro search path.
5. Recommended: install and autoload HistRepair v1.1 separately to maintain dedicated TSE history slots. The macro falls back to `_EDIT_HISTORY_` if allocation fails.

## Replacement

Choose `replace` (default). Native TSE Ask() prompts request search string, replacement string, options, semicolon-separated directories/files/masks, archive inclusion and hidden-file inclusion. Enter `<DELETE>` to replace with nothing. Cancel before the engine runs to leave files untouched.

Options can be combined:

| Option | Meaning |
|---|---|
| i | Ignore case (GNU sed I flag) |
| x | GNU sed extended regular expression and native replacement syntax |
| n | No confirmation, apply all changes |
| no x | Literal search and literal replacement |

All occurrences on a line are replaced (sed g flag). In regex mode use `&` for the whole match and `\1` through `\9` for captured groups, not .NET `$1`. Example: pattern `(foo)(bar)`, replacement `\2\1`, options `x`. The engine chooses an unused delimiter automatically. It rejects newlines in operands and unmatched trailing backslashes. It accepts substitution operands, not arbitrary sed programs.

By default, the engine shows the first differing line of each changed file or archive member and requests Y (accept all substitutions in this member), N (skip member), O (accept member then stop), R (accept remaining members without prompting), or Q (stop without accepting this member). Accepted changes before O/Q are still committed. This is file/member-level confirmation, not match-level confirmation.

## Implementation and safety

Based on GREPZIPREPLACE 1.0.0.0.7. PowerShell 5.1 orchestrates recursion, archive staging, previews, logging and commits. All replacement transformations use the configured Cygwin GNU sed, with `--sandbox -b -E -i -f replace.sed -- input.txt` on an isolated temporary file. The original is never directly passed to sed. The sed executable must support these options. There is no fallback to another sed or the .NET regex replacement engine.

Input is decoded as strict UTF-8 or BOM-marked UTF-8/16/32, converted to UTF-8 for sed, and converted back to its original encoding and BOM. Non-UTF text and likely binary files are skipped. Version 3 restores binary mode and launches sed through explicit cmd.exe file redirection for stdin, stdout and stderr. This avoids inherited console handles and PowerShell pipes. CRLF preservation must be verified on Windows Cygwin; end-of-line expressions may depend on how sed handles CR. GNU sed is line-oriented, and multiline .NET/TSE expressions are not interchangeable with sed. SAL prompt strings are limited to 255 bytes and use the Windows ANSI code page in the request file.

The inherited staged commit verifies original hashes, makes a unique `.sedreplace.bak` backup, and verifies the updated file and backup. Backups are always enabled in this version. Close or save open TSE buffers before replacing disk files, and reload them afterwards. Do not run overlapping instances on the same files.

Archive replacement is off by default. When enabled, inherited support covers ZIP/JAR/TAR/TGZ/7Z/RAR (including nested archives); TAR/7Z/RAR need the configured external archive tools, and RAR needs WinRAR. Unsupported, unsafe or failed archives are skipped. Limits: 64 MiB per file/expanded archive budget and depth 16 for replacement. Archive metadata may change when repacked.

## Search operation

The inherited `search` operation uses native TSE search syntax and the archive helper, not sed. It provides clickable search results, highlighting, Enter/left click, right click to exit, and CtrlAlt G to return. Its TSE regex syntax can differ from sed extended regex syntax.

## Logging

`CreateLog=true` by default. Logs beside the macro or configured directory use `YYYY-MM-DD HH:MM:SS filename:line:column INFO|WARN|ERROR message`. Logs include operands and paths, so review before sharing. The replacement log records the selected sed executable, script and commit results. Counts are changed physical files, not individual substitutions.

## Files

- `sedreplace.s`: native SAL interface and inherited search functionality.
- `sedreplace.ini`: configuration and example defaults.
- `sedreplace_engine.ps1`: sed replacement and archive/commit engine.
- `sedreplace_helper.ps1`: inherited archive search helper.
- `build.bat`: compilation.
- `test_sedreplace.md`: manual test plan.
- `sample_archives/`: original GREPZIPREPLACE fixtures plus ordinary CRLF text fixture.

## HISTORY

1.0.0.0.1 (2026-12-08): initial SEDREPLACE adaptation, external Cygwin GNU sed, literal and extended regex substitution, per-member confirmation, retained recursion, backup and logging.

Validation status: GNU sed command syntax and sample transformations tested on Linux GNU sed 4.9. Windows PowerShell, Cygwin integration, SAL compilation and archive update paths require testing on the target Windows installation.

1.0.0.0.2 (2026-12-08): omit -b, redirect and close STDIN, use the same process launch for validation and replacement, log exit codes and count scan failures.

1.0.0.0.3 (2026-12-08): explicit CMD disk-file redirection for all three streams, restore -b for CRLF preservation, log exit and stdout size, use nonempty validation input. Windows execution not yet verified.
