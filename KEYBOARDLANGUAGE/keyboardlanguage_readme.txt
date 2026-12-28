keyboardlanguage 1.0.0.0.7 - 2026-12-28
Experimental first version; Windows and SAL compilation not tested.
INSTALLATION
1. Extract and run build.bat (edit SC if necessary).
2. Copy keyboardlanguage.mac, .ps1, .ini and .csv together into the TSE macro directory.
3. Run ExecMacro("keyboardlanguage default") from your startup macro.
   Install standard US English in Windows language settings first.
4. ExecMacro("keyboardlanguage") opens the native SAL List() dialog.
   Enter/double click selects; Escape/right click cancels.
5. ExecMacro("keyboardlanguage Persian oskshow") selects Persian and opens OSK.
   oskshow, oskhide, osktoggle and default are also supported.

This prototype uses native SAL List() and a temporary keyboardlanguage.list file. The macro directory must be writable. It filters
known layouts against the Windows user language list. The CSV contains 69
approved names, but blank mappings are unsupported pending IME/custom-layout
implementation. Other mappings need Windows verification. No US International,
UK English or Brazilian Portuguese aliases. Current-layout marking uses the Windows HKL handle; initial List() positioning and right-click behavior require testing. OSK hide requests normal window closure; Windows may refuse.
Layout switching uses WM_INPUTLANGCHANGEREQUEST and is not confirmed by TSE.
No extra compiler installation or administrator rights intended.
Native TSE is not a Unicode editor; selecting a layout does not add Unicode.

HISTORY
1.0.0.0.7: Version increment; both prefixed readmes retained; program code unchanged.
1.0.0.0.5: Added Markdown readme; program code unchanged.
1.0.0.0.4: EnglishUS default, native SAL list, current layout marker.
1.0.0.0.3: Standard US English is the default; US International removed.
1.0.0.0.2: Corrected bare return to return() in SAL source.

1.0.0.0.6 - Renamed plain-text readme to keyboardlanguage_readme.txt.
