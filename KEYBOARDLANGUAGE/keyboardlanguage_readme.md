# keyboardlanguage 1.0.0.0.7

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

## Usage

```sal
ExecMacro("keyboardlanguage")
ExecMacro("keyboardlanguage EnglishUS")
ExecMacro("keyboardlanguage Slovenian")
ExecMacro("keyboardlanguage Persian oskshow")
ExecMacro("keyboardlanguage oskshow")
ExecMacro("keyboardlanguage oskhide")
ExecMacro("keyboardlanguage osktoggle")
```

The native SAL `List()` menu is intended to support Enter/double-click to select and Escape/right-click to cancel. The current layout is marked with an asterisk.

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
- The CSV contains 69 approved names; blank mappings are unsupported pending IME/custom-layout implementation. Other mappings need Windows verification.
- Initial list positioning and right-click behavior require testing.
- Layout switching uses `WM_INPUTLANGCHANGEREQUEST` and is not confirmed by TSE. Windows may refuse OSK closure.
- No extra installed compiler or administrator rights are intended. Selecting a layout does not add Unicode support to native TSE.

## History

- 1.0.0.0.7: Version increment; both prefixed readmes retained; program code unchanged.
- 1.0.0.0.5: Added Markdown readme; program code unchanged.
- 1.0.0.0.4: EnglishUS default, native SAL list, current layout marker.
- 1.0.0.0.3: Standard US English default; US International removed.
- 1.0.0.0.2: Corrected bare return to return() in SAL source.

1.0.0.0.6 - Renamed plain-text readme to keyboardlanguage_readme.txt.
