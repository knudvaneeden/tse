keyboardlanguage 1.0.0.0.11 - 2026-12-28
Windows 11 Pro / TSE Pro 4.50.33. This release requires runtime testing.
INSTALLATION
1. Extract and run build.bat (edit SC if necessary).
2. Copy keyboardlanguage.mac, .ps1, .ini and .csv together into the TSE macro directory.
3. Run ExecMacro("keyboardlanguage default") from your startup macro.
   Install standard US English in Windows language settings first.
4. ExecMacro("keyboardlanguage") opens the native SAL List() dialog.
   Enter/double click selects; Escape/right click cancels.
5. ExecMacro("keyboardlanguage Persian oskshow") selects Persian and opens OSK.
   oskshow, oskhide, osktoggle and default are also supported.

VERSION CHECK
ExecMacro("keyboardlanguage version")
Displays the compiled SAL version and the filename/path reported by TSE.
The menu title must contain 1.0.0.0.11. If the title is still "Select keyboard
language", the macro being executed is not the new build.
The source, helper, CSV, INI and build.bat now contain the release number.
The helper writes a version header in the temporary list; SAL verifies it
before showing the menu. The helper also verifies CSV version and Dutch.
After copying all files and compiling, ensure the macro directory searched
by TSE is the one you compiled. If there are multiple keyboardlanguage.mac
files, remove ambiguity. PurgeMacro("keyboardlanguage") from another macro
can unload the existing macro before re-executing it.

KEYBOARD LIST
All 69 approved language names are displayed alphabetically, even when the
layout is not configured. Prefixes:
   * = currently active
   ! = mapped layout, but not configured in Windows
   ? = no dedicated layout mapping (custom layout or IME may be required)
   blank = configured layout
Select a ! row to see instructions for configuring that keyboard.
Select a ? row to see the mapping warning. Neither changes Windows settings.

DUTCH
ExecMacro("keyboardlanguage Dutch") uses Dutch (Netherlands), KLID 00000413.
Windows may configure US International for Dutch by default (00020409).
These are distinct keyboards. This program does NOT substitute US International.
In Windows Settings > Time & language > Language & region, open Dutch language
options, then Keyboards > Add a keyboard > Dutch. Retry the macro.
EnglishUS (00000409) remains the default. Portuguese is European Portuguese.

LIMITATIONS
Native SAL List(); the macro directory must be writable for the temporary list.
The 69 names do not imply 69 independently installed layouts: some share
physical layouts (e.g. Bosnian/Croatian and Basque/Catalan/Spanish).
Blank mappings still require custom-layout or IME support. The Welsh mapping
uses the UK Extended layout; UK English is not a separate selector entry.
Current marker uses the HKL handle for configured layouts. The existing
activation uses WM_INPUTLANGCHANGEREQUEST; runtime success is not confirmed.
OSK hide requests normal closure; Windows may refuse. Native TSE does not gain
Unicode support by changing the keyboard. No extra compiler or admin rights
intended. Windows/SAL runtime for this version must be tested.

References:
https://learn.microsoft.com/en-us/globalization/windows-keyboard-layouts
https://learn.microsoft.com/en-us/windows-hardware/manufacture/desktop/default-input-locales-for-windows-language-packs


TROUBLESHOOTING
If the list cannot be loaded, look for keyboardlanguage_list.log in the macro
directory. It records the helper version, successful list creation, or the
error. If the file is absent, the helper may not have started; from the
macro directory run:
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File keyboardlanguage.ps1 version
This checks helper startup and prints its version without switching keyboards.

HISTORY
1.0.0.0.11: Fixed PowerShell variable interpolation before a colon; added list diagnostics and file existence check.
1.0.0.0.10: Fixed SAL type mismatch by constructing expected list header before comparison.
1.0.0.0.9: Internal version markers, native version command, helper/list and CSV checks.
1.0.0.0.8: Show all 69 names; distinguish missing and unmapped layouts; Dutch setup guidance.
1.0.0.0.7: Version increment; both prefixed readmes retained; program code unchanged.
1.0.0.0.5: Added Markdown readme; program code unchanged.
1.0.0.0.4: EnglishUS default, native SAL list, current layout marker.
1.0.0.0.3: Standard US English is the default; US International removed.
1.0.0.0.2: Corrected bare return to return() in SAL source.

1.0.0.0.6 - Renamed plain-text readme to keyboardlanguage_readme.txt.
