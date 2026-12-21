# CHANBLCI

- Package version: 1.0.0.0.2
- SAL macro version: 1.0.0.0.32
- Date: 2026-12-21
- Authors: Knud van Eeden; OpenAI ChatGPT

## Installation

1. Unzip the package into a directory of your choice.
2. Ensure sc32.exe is available on PATH, or set SC32_EXE to its full
   path (or edit build.bat).
3. Run build.bat from CMD or TCC, or compile chanblci.s in TSE.
4. Place the resulting chanblci.mac and chanblci.ini together in a TSE
   macro search directory, or execute the macro by its full path.
5. Open chanblci_sample.txt. Mark a column block, starting at column
   1, wide enough to cover every number (including the most indented
   ones), over all the relevant lines.
6. Execute chanblci using the Execute Macro command. F12 is also
   bound to Main() when this macro is loaded and its key definition
   is active. If F12 is already assigned, use Execute Macro instead.

## Purpose

Renumber positive decimal integers followed by a period at the
beginning of lines, allowing indentation before the number.
The existing line order, text and indentation are preserved.
No sorting is performed.

- The outermost sequence starts at startnumber (default 1).
- Each more deeply indented list starts at 1 under its parent.
- Returning to a preceding level resumes its existing count.
- A new parent starts its own subordinate sequence.
- Blank lines and unnumbered explanatory text remain unchanged.
- Zero padding is detected per group. The widest zero-padded
  number determines the minimum width of that group.
- Only existing number prefixes completely inside the marked columns
  are eligible. Select enough columns for all indentation levels and
  for any numbering that grows in width.
- Spaces and hard tabs are recognized; indentation columns depend on
  TSE's current tab display settings.
- Non-positive numbers (e.g. 0. or 00.) are ignored, as previously.
- The macro changes the marked file in memory; it does not save it.

## Configuration: chanblci.ini

The configuration is read from beside the executing .mac file each
time Main() runs. The defaults apply if the file or a key is absent.

```ini
[chanblci]
startnumber=1
showsuccess=1
```

| Key | Default | Description |
| --- | --- | --- |
| startnumber | 1 | Positive initial number for the outermost sequence. Each child sequence always starts at 1. |
| showsuccess | 1 | 1 displays the original TRUE success result; 0 suppresses it. Errors are still reported. |

## Example and verification

Open chanblci_sample.txt, mark a column block and execute the macro
with default settings. Compare against chanblci_expected.txt.
The test includes blank lines, explanatory text, separate subordinate
groups, and a third indentation level.

## Files

- chanblci.s: SAL source code, version 1.0.0.0.32.
- chanblci.ini: user configuration.
- chanblci_readme.md: this documentation.
- build.bat: compile using sc32.exe.
- chanblci_sample.txt: test input.
- chanblci_expected.txt: expected result.
- DDD/dddchanblcigit.bat: original personal Git helper, preserved
  unchanged. It contains machine-specific paths and is not required
  for building or executing the macro. Do not execute it unless you
  intend its repository operations.

A compiled .mac is not included: the original .mac predates the INI
integration. Run build.bat to create the matching new compiled macro.

## HISTORY

- 2026-12-21: Added INI configuration, build script, Markdown readme,
  sample input and expected output. Retained the original numbering
  routines from source version 1.0.0.0.31.
- Earlier: Added leading zeros, independent indented numbering
  sequences and recursive nested levels.

## Testing status

The ZIP structure and expected numbering example were checked.
Compilation and execution with TSE Pro on Windows remain to be tested.
