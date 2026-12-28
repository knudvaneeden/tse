# keyboardlanguage 1.0.0.0.11

28 December 2026

TSE SAL keyboard language selector for Windows 11 Professional.

## Installation

1. Extract the ZIP and run `build.bat` (edit `SC` if necessary).
2. Copy `keyboardlanguage.mac`, `.ps1`, `.ini` and `.csv` together into the TSE macro directory.
3. Install standard US English in Windows language settings.
4. Add the following to your startup macro:

```sal
ExecMacro("keyboardlanguage default")
```

## Version check

```sal
ExecMacro("keyboardlanguage version")
```

This reports the compiled SAL version and macro filename/path as reported by TSE.
The menu title must contain **1.0.0.0.11**. The old title, "Select keyboard language",
indicates that an older macro is being executed. Check for duplicate
`keyboardlanguage.mac` files and compile in the same directory TSE loads from.
From another SAL macro, `PurgeMacro("keyboardlanguage")` can unload the old
macro before running it again.

The source, PowerShell helper, CSV, INI and build script contain the release
number. The helper adds a version header to the generated menu list; SAL
rejects mismatched lists before opening the menu. The helper also checks the
CSV version and the Dutch mapping.

## Usage

```sal
ExecMacro("keyboardlanguage")
ExecMacro("keyboardlanguage EnglishUS")
ExecMacro("keyboardlanguage Dutch")
ExecMacro("keyboardlanguage Slovenian")
ExecMacro("keyboardlanguage Persian oskshow")
ExecMacro("keyboardlanguage oskshow")
ExecMacro("keyboardlanguage oskhide")
ExecMacro("keyboardlanguage osktoggle")
```

The native SAL `List()` menu is intended to support Enter/double-click to select and Escape/right-click to cancel. The full list of 69 approved language names is always displayed alphabetically.

| Prefix | Meaning |
|---|---|
| `*` | Currently active layout |
| (blank) | Configured layout |
| `!` | Mapped layout, not configured in Windows |
| `?` | No dedicated layout mapped; a custom layout or IME may be required |

Selecting an unavailable entry explains why it cannot be activated. The macro does not silently install layouts or modify language settings.

## Dutch (Netherlands)

`Dutch` uses the national Dutch keyboard, KLID `00000413`. Windows may configure US International (`00020409`) by default for the Dutch language; the program does not substitute it.

If Dutch has a `!` prefix:

1. Open Windows Settings > Time & language > Language & region.
2. Open the Dutch language options.
3. Under Keyboards, choose Add a keyboard and select Dutch.
4. Retry `ExecMacro("keyboardlanguage Dutch")`.

References: [Microsoft keyboard layouts](https://learn.microsoft.com/en-us/globalization/windows-keyboard-layouts) and [default Windows input profiles](https://learn.microsoft.com/en-us/windows-hardware/manufacture/desktop/default-input-locales-for-windows-language-packs).

## Configuration

```ini
[keyboardlanguage]
defaultlanguage=EnglishUS
showsuccess=false
showerror=true
onscreenkeyboard=false
```

EnglishUS selects the standard US layout, not US International. UK English and Brazilian Portuguese are excluded. Portuguese refers to Portugal.

## Limitations

- Windows execution and SAL compilation have not been verified for this release.
- The macro directory must be writable for the temporary `keyboardlanguage.list` file.
- The CSV contains 69 approved names; blank mappings are unsupported pending IME/custom-layout implementation. Some names share physical layouts (Bosnian/Croatian and Basque/Catalan/Spanish). Welsh uses UK Extended; UK English is not a separate selector entry. Activation still requires the mapped layout to be configured.
- Initial list positioning and right-click behavior require testing.
- Layout switching uses `WM_INPUTLANGCHANGEREQUEST` and is not confirmed by TSE. Windows may refuse OSK closure.
- No extra installed compiler or administrator rights are intended. Selecting a layout does not add Unicode support to native TSE.


## Troubleshooting

If the list cannot be loaded, inspect `keyboardlanguage_list.log` in the
macro directory. This records the helper version and list creation or the
actual failure. If the log is absent, check whether the helper starts:

```bat
powershell.exe -NoProfile -ExecutionPolicy Bypass -File keyboardlanguage.ps1 version
```

Run this in the macro directory. It prints the helper version and does not
switch keyboards.

## History

- 1.0.0.0.11: Fixed PowerShell variable interpolation before a colon; added list diagnostics and file existence check.

- 1.0.0.0.10: Fixed SAL type mismatch by constructing expected list header before comparison.

- 1.0.0.0.9: Internal version markers, native version command, helper/list and CSV checks.

- 1.0.0.0.8: Display all 69 names with configuration markers and Dutch setup guidance.

- 1.0.0.0.7: Version increment; both prefixed readmes retained; program code unchanged.
- 1.0.0.0.5: Added Markdown readme; program code unchanged.
- 1.0.0.0.4: EnglishUS default, native SAL list, current layout marker.
- 1.0.0.0.3: Standard US English default; US International removed.
- 1.0.0.0.2: Corrected bare return to return() in SAL source.

1.0.0.0.6 - Renamed plain-text readme to keyboardlanguage_readme.txt.
