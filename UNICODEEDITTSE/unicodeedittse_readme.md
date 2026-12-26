# UNICODEEDITTSE 1.0.0.0.92 - Unicode content integration preview

## Version 1.0.0.0.92 - Visible Unicode filename browser

Replace the ANSI path Ask with a native Windows Forms Unicode browser, with a large editable filename/directory/wildcard field above the directory and file list. Unicode typing, IME (Win+Space), clipboard paste, visible history drop-down, double-click navigation, Parent, Refresh, F2, F3, F5 and Cancel. Enter/Open accepts an existing file or navigates a directory/wildcard; a missing literal filename requires confirmation (default No), then CREATE_NEW writes only the UTF-8 BOM. Ctrl N opens the same browser in new-file-only mode; CtrlAlt G returns to the last directory. The Unicode history is stored as UTF-8 JSON beside the macros (unicodeedittse_pathhistory.json, generated at runtime); old ANSI directory INI setting is only a fallback initial value. The PowerShell 5.1 browser exchanges bounded UTF-16 directory and filename buffers via a unique temporary file, with no ANSI filename conversion or clipboard-based handoff. The existing managed-file loader, renderer, save-back, OSK and language support are unchanged. Windows PowerShell 5.1 with Windows Forms is required; no new DLL. The main macro is shorter than version 91. Compile all seven SAL sources, keep the new PS1 beside the macros, and execute only unicodeedittse.mac. SAL compilation, PowerShell runtime and Windows GUI testing remain pending.

## Version 1.0.0.0.91 - SAL macro size correction

SAL error 2332 (Macro too long) in version 90. Move native path prompt, path normalization, F3 history list, Ctrl N prefill, confirmation and CREATE_NEW UTF-8 BOM creation to the separate synchronous unicodeedittse_open.s macro. The main macro retains the browser allocation, list drawing, INI/history persistence, font verification before and after the helper, existing guarded file loading, editing, rendering, save-back and keyboard paths. The helper borrows browser memory only during ExecMacro; it has no hooks or key bindings, and is purged after use if loaded by the main macro. Its path/mask result is accepted only after the font check; on failure the previous browser directory is restored. A successfully created blank file may remain if later font recovery or loading fails. For additional compiled-size headroom, move the existing Shift F12 language list construction and selection into unicodeedittse_language.s; keep the managed-buffer guard and native cursor restoration in the main macro. All version 90 behavior, including Ctrl N (new filename only), no overwrite, confirmation, and automatic Consolas, is retained. Compile all seven SAL sources with sc32 *.s; no DLL changes. Native SAL compilation and Windows runtime validation pending.

## Version 1.0.0.0.90 - New UTF-8 files

A missing literal filename in an existing accessible directory now prompts for explicit Y/Yes confirmation (default N; Escape cancels). The native CREATE_NEW operation creates a BOM-only UTF-8 file (EF BB BF) without ever overwriting an existing file, including a competing creation. No parent directories are created. A failed initialization warns that a partial new file may remain; it is not opened automatically. Successful creation enters the existing exact-filename working-copy, encoding, save-back, and OSK path. Ctrl N while the UnicodeEditTSE session is active prompts specifically for a new Unicode filename, prefilled with the last browsed directory when representable (otherwise the current directory or blank); existing files, directories and wildcard inputs are refused. Native Ctrl N is restored at session cleanup. Existing files, directory/wildcard browsing, Consolas initialization, language support, paste implementation, settings and DLLs are unchanged. Compile all six SAL sources with sc32 *.s; Windows compiler/GUI validation pending.

## Version 1.0.0.0.89 - Direct filename opening

Exact existing filenames entered at the initial Ask, F2 or the F3 history confirmation open immediately through the existing guarded Unicode working-copy loader; no browser selection is required. Directory inputs and wildcard filters retain normal browsing, including directories for navigation. Missing literal paths warn instead of displaying a misleading directory-only list; no new file is created. After a successful direct open, CtrlAlt G browses the containing directory with an unrestricted mask, starting at its first row. The displayed browser version is now 1.0.0.0.89. Language logic, rendering, all DLLs, settings and dependency handling are unchanged. Recompile all six SAL sources. Windows SAL compilation and runtime testing pending.

## Version 1.0.0.0.88 - Compact Urdu font

Urdu-only default returns to 10 points and Tahoma, with negative GDI glyph-height sizing based on the editor height minus internal leading, natural width and existing baseline alignment. Urdu Typesetting remains an optional INI face. Logs include ascent, descent and internal leading (font metrics, not actual glyph ink bounds). Manual size changes and restoration retained. All DLLs and other language paths unchanged. Compile all six SAL sources; Windows rendering and compilation pending.

## Version 1.0.0.0.87 - SAL macro size

Moves original UTF-16 filename language detection into the existing separately compiled language helper to reduce main SAL macro size. Filename priority and content fallback preserved; association pointer is borrowed synchronously and cleared immediately after return. Urdu font handling from version 86 unchanged. All six SAL sources must be compiled again. Native SAL compilation and Windows runtime testing pending.

## Version 1.0.0.0.86 - Urdu editor size

Urdu-only initial editor size (urdufontsize=18, valid 6-72 points), applied on entry to an identified Urdu buffer. Manual sizes remain active until leaving Urdu; previous compatible size restored on exit from Urdu mode, original font restored on session cleanup. Urdu Typesetting now requests positive GDI cell height rather than negative glyph height; measured baseline is clamped when the font fits and centered otherwise. urdufontscale=100 targets the editor cell height; larger values may clip. Other rendering paths, DLLs and keyboard layouts unchanged. Compile all six SAL sources. Windows runtime and SAL compilation pending.

## Version 1.0.0.0.85 - Urdu font correction

Urdu-only RTL font selection using the version 81 measured glyph height and baseline alignment path. Defaults: urdufont=Urdu Typesetting, urdufontwidth=0 (natural width), urdufontscale=100 (50-200 percent). Recomputed from current editor metrics on redraw. Font metrics logged via existing NewFontMetrics diagnostics. Existing RTL row clipping remains; tall Nastaliq glyphs may require a larger editor font or a lower scale. Windows may substitute an unavailable font. Arabic, Hebrew, other language profiles and all DLLs unchanged. Compile all six SAL sources. Windows rendering and SAL compilation not verified.

## Version 1.0.0.0.84

Urdu defaults to the dedicated direct Unicode keyboard (mode 6), including Urdu letters, marks, digits and punctuation. Ctrl F12 or onscreenkeyboardload=true opens the palette. Set urdunativekeyboard=true to retain the native Windows layout. Existing modes 1-5 and RTL rendering unchanged. Physical keyboard remains available; custom keyboard does not change Windows layout. Compile all six SAL sources. Windows testing required.

## Version 1.0.0.0.83 - Urdu

Adds Urdu (اردو), RTL, Arabic-derived script. Total: 44 languages (41 LTR, 3 RTL), 45 language/script combinations, plus Mathematics. Native Windows Urdu keyboard `0420:00000420` (`ur-PK`); existing Urdu India layout `0820` also accepted. Existing automatic OSK, confirmation for missing layouts, code-page conversion and RTL shaping paths reused. F12 provides Urdu letters, marks, punctuation and digits. Filename detection takes precedence; content detection uses at least two Urdu-associated character occurrences on a scanned line, so ambiguous Arabic-script content may require Shift F12 manual selection. The existing Arabic/Hebrew renderer is unchanged; Urdu Nastaliq typography is not guaranteed. Some Urdu letters are not representable in Windows CP1256; native keyboard insertion may be lossy. Use F12 or CtrlAlt F12 for direct Unicode input if needed. No new DLL. Compile all six SAL files with `sc32 *.s`. Test `tests/files/urdu.txt` and `urdu_اردو.txt`, typing, spacing, cursor movement, save/reopen, keyboard restore and Arabic/Hebrew regressions. SAL compilation and Windows runtime testing remain pending.

## Version 1.0.0.0.82

Latin now opens a dedicated non-activating Unicode palette (mode 5) via Ctrl F12 or automatic OSK loading. The first page prioritizes the sixteen macron and ligature characters. Ordinary letters, numbers and punctuation remain available on the physical keyboard; the palette also includes ordinary characters on its pages. F12 Latin-specific characters and the two Latin examples are simplified. General Unicode selection still supports other accents. Existing palette modes 1-4, rendering, macro cleanup, and original IME and Romanian DLLs are unchanged. Compile all six SAL sources with `sc32 *.s`. Native x86 palette DLL rebuilt with Clang/LLD; SAL compilation and Windows runtime testing remain pending.


## Version 1.0.0.0.81

Compile all six SAL sources with `sc32 *.s`. Execute `unicodeedittse.mac`. Adds Afrikaans, Indonesian, Latin, Swahili and Zulu: 43 languages (41 LTR, 2 RTL), 44 language/script combinations, plus Mathematics. Filename detection, vocabulary scoring and F12 character lists use the existing configuration. All five use the standard English Windows keyboard as a deliberate fallback; no new native layout or DLL is required. Use F12 for accents, macrons, breves and ligatures. Latin y with breve uses the combining breve. Ten new UTF-8 BOM test files are included. The existing Vietnamese palette is unchanged.

Thai, Vietnamese and Mathematics font sizing now derives glyph height from the TSE cell metrics, with baseline alignment to avoid clipping tall fonts. Font metrics are logged when changed. This is a proposed rendering fix, not a Windows-verified result. Session-owned palette cleanup uses its WhenPurged hook instead of executing its Main during the main purge. Startup checks actual dependency residency and clears stale ownership when absent; foreign dependencies remain protected. Test purge/reload repeatedly within the same TSE session. No DLL binaries or prior examples have changed. SAL compilation and GUI tests require Windows.


## Version 1.0.0.0.80

Thai, Vietnamese and mathematics rendering now requests negative GDI character height based on the current editor point size and DC DPI, instead of positive cell height. Hindi is unchanged. Custom palette placement uses the editor monitor work area and sizes cells to fit. Session-owned palette macro is closed and purged before the Unicode converter. A limited direct font recovery fallback applies when the palette is active and queued recovery fails. Vietnamese defaults to the direct Unicode palette (including ASCII letters and accented forms); set `vietnamesenativekeyboard=true` to try the native Windows layout. Telex/VNI composition is still not implemented or verified. The Romanian and CJK/Hindi DLLs are unchanged. Recompile all six SAL sources. Windows runtime and SAL compilation remain untested.


## Version 1.0.0.0.79 - Thai, Vietnamese, Esperanto and Mathematics

Baseline: 1.0.0.0.78 with user-confirmed Romanian fix. Existing Romanian and shared CJK/Hindi DLLs are unchanged. Compile all six SAL files with `sc32 *.s` (status.s, unicode.s, uniview.s, unicodeedittse.s, unicodeedittse_language.s, unicodeedittse_math.s); execute only unicodeedittse.mac. Keep DLLs beside the macros. `onscreenkeyboardload=true` remains the default.

| Profile | Direction | Script | Input |
|---|---|---|---|
| Thai | LTR | Thai | Windows Kedmanee (041E:0000041E), CP874; direct fallback palette |
| Vietnamese | LTR | Latin | Windows Vietnamese (042A:0000042A), CP1258; direct fallback palette |
| Esperanto | LTR | Latin | Dedicated clickable Unicode letters (no Windows layout required) |
| Mathematics | LTR | Symbols | Dedicated clickable Unicode keyboard with symbol pages and supplementary mathematical alphabets |

Total: 38 languages (36 LTR, 2 RTL), 39 language/script combinations, plus Mathematics as a non-language category. Esperanto is a constructed language. Thai and Vietnamese keyboard profile identifiers are from Microsoft Windows default input locales. Thai and Vietnamese rendering uses isolated Uniscribe profiles, with Leelawadee UI and Segoe UI. Mathematics uses Cambria Math. The original Hindi rendering branch is retained. The mathematical palette supports direct UTF-16 insertion, not equation typesetting. Esperanto X-system and Vietnamese Telex/VNI composition are not implemented/verified in this release; the direct symbol palettes are alternatives.

Ctrl F12 opens the Windows keyboard or dedicated palette according to the resolved profile. CtrlAltShift F11 opens a direct Unicode palette for Thai/Vietnamese. CtrlShift F12 closes the custom palette and restores the previous Windows layout. F12 opens the existing compact symbol picker. Select the profile manually with Shift F12 if auto detection is inconclusive. The palette never changes the Windows input layout. A pre-existing Windows OSK may remain visible.

New UTF-8 BOM test files in tests/files: thai.txt, vietnamese.txt, esperanto.txt, mathematics.txt and four Unicode filename variants. Test Thai combining marks, Vietnamese NFC/NFD, Esperanto upper/lowercase letters and math supplementary characters, save/reopen, cursor movement and undo. Test palette closure on buffer switch, focus changes, CtrlShift F12 and session exit; verify existing Romanian and CJK/Hindi behavior. SAL compiler and Windows GUI are unavailable in the build environment; new SAL and runtime behavior are untested. See unicodeedittse_math_build.md for build details and limitations.


## Version 1.0.0.0.78 - Romanian input and automatic OSK

Version 77 is the user-tested baseline. Only the Romanian bridge and the requested automatic OSK feature are changed. `onscreenkeyboardload=true` (default) launches OSK after a successful browser file open; false retains manual Ctrl F12. The previous `oskautomatic` parameter is replaced. Existing OSK windows are reused. Existing layout selection, language label and restore logic are retained.

The separate Romanian x86 bridge adds a GUI-thread-only WH_GETMESSAGE hook, translates removed key messages with ToUnicodeEx before normal translation, and captures only U+0218..U+021B in the focused Romanian editor. It suppresses only successfully captured messages, never literal question marks. Direct Unicode character capture remains a fallback. The log reports translated key captures and failures. OSK/physical keyboard behavior, ordering with normal letters, undo, EOL, and detach still require Windows testing; VK_PACKET paths already converted to ANSI may still fail. The original CJK/Hindi DLL and all examples are unchanged.

Compile all five SAL files with `sc32 *.s`. Test Romanian with lower/uppercase comma-below letters and literal question marks, and test automatic OSK true/false.


## Version 1.0.0.0.77 - compiled macro size correction

Error 2332 (Macro too long) in version 76: move the existing character/vocabulary language detector into separately compiled unicodeedittse_language.s. Compile all five SAL sources with sc32 *.s. The main macro loads the helper from its own directory only when needed and purges it after use if it owns the load. Filename priority and explicit selection remain in the main macro. Both DLLs and samples unchanged. SAL compilation and runtime validation pending.

## Version 1.0.0.0.76 - SAL compiler correction

Fix error 2302 at line 1288 in version 75: parenthesize string concatenations in filename prefix comparisons. Both DLLs and all example files are unchanged. SAL compilation and runtime validation pending.

## Version 1.0.0.0.75 - font, language and OSK updates

Version 74 remains the tested IME baseline. Version 75 is a development build; Windows runtime and SAL compilation are pending.

- `fontsize=10` is the initial editor size in points. Manual Consolas size changes are accepted and remembered within the session; original font restored on exit. `browserfontsize=20` retains the separate browser pixel height.
- Hindi rows use a separate natural-width shaping font (`hindifont=Nirmala UI`, `hindifontwidth=0`, `hindifontscale=100`). `hindifont=Mangal` is an alternative. The font is scoped to the Uniscribe measurement/drawing operation; non-Hindi rows keep the original rendering path. Scale is a height percentage; values above 100 may clip within a fixed-height TSE row. Width, spacing, caret, horizontal scrolling and mixed text require Windows tests. Codepoint navigation is not grapheme navigation.
- Explicit Shift F12 selection takes precedence; auto mode first checks the original UTF-16 filename's ASCII language prefix, then uses existing character/vocabulary heuristics. Prefix matching uses a dot, underscore or hyphen boundary. For unknown or ambiguous filenames select the language manually. The existing Belarusian, Croatian and Serbian input IDs are unchanged because the configured IDs were already correct. OSK logs requested language, LANGIDs and observed HKL.
- `oskshowlanguage=true` displays a separate non-activating label beside OSK (not a modification of the protected Windows title). It reports the TSE editor thread's actual input language and HKL, updates while OSK is monitored and closes at session end. HKL does not uniquely identify every TSF/IME profile; label placement, visibility and focus preservation need testing.
- Romanian: separate experimental `unicodeedittse_romanian.dll` captures Unicode WM_CHAR/WM_UNICHAR U+0218..U+021B before ANSI conversion, using the existing UTF-16 queue and EOL insertion logic. It does not infer a character from a literal question mark. This works only if Windows delivers Unicode messages to the subclass. If Windows has already converted to ANSI, use F12 or CtrlAlt F12; further native capture work may be needed. `romanianimeprobe=true`, `romanianimebridge=true` enable the trial. Original four-language IME DLL, source and import library are byte-for-byte unchanged.
- Polish (Programmers) remains unchanged; use AltGr+A/C/E/L/N/O/S/X/Z for the Polish letters, Shift for uppercase.

### Implemented natural languages

35 natural languages, 36 language/script combinations, 34 LTR and 2 RTL combinations. Chinese and Japanese can also be written vertically; this package uses horizontal text. All 36 main examples exist under `tests/files/`. Four extra character categories (common, custom, currency, mathematics) bring the picker to 40 entries.

| No. | Language | Native name | Script | Direction | Windows tag | Sample file |
|---:|---|---|---|---|---|---|
| 1 | Albanian | Shqip | Latin | LTR | `sq-AL` | `albanian.txt` |
| 2 | Arabic | العربية | Arabic | RTL | `ar-SA` | `arabic.txt` |
| 3 | Belarusian | Беларуская | Cyrillic | LTR | `be-BY` | `belarusian.txt` |
| 4 | Bulgarian | Български | Cyrillic | LTR | `bg-BG` | `bulgarian.txt` |
| 5 | Chinese | 中文 | Han | LTR | `zh-CN` | `chinese.txt` |
| 6 | Croatian | Hrvatski | Latin | LTR | `hr-HR` | `croatian.txt` |
| 7 | Czech | Čeština | Latin | LTR | `cs-CZ` | `czech.txt` |
| 8 | Danish | Dansk | Latin | LTR | `da-DK` | `danish.txt` |
| 9 | Dutch | Nederlands | Latin | LTR | `nl-NL` | `dutch.txt` |
| 10 | English | English | Latin | LTR | `en-US` | `english.txt` |
| 11 | Estonian | Eesti | Latin | LTR | `et-EE` | `estonian.txt` |
| 12 | Finnish | Suomi | Latin | LTR | `fi-FI` | `finnish.txt` |
| 13 | French | Français | Latin | LTR | `fr-FR` | `french.txt` |
| 14 | German | Deutsch | Latin | LTR | `de-DE` | `german.txt` |
| 15 | Greek | Ελληνικά | Greek | LTR | `el-GR` | `greek.txt` |
| 16 | Hebrew | עברית | Hebrew | RTL | `he-IL` | `hebrew.txt` |
| 17 | Hindi | हिन्दी | Devanagari | LTR | `hi-IN` | `hindi.txt` |
| 18 | Hungarian | Magyar | Latin | LTR | `hu-HU` | `hungarian.txt` |
| 19 | Italian | Italiano | Latin | LTR | `it-IT` | `italian.txt` |
| 20 | Japanese | 日本語 | Kanji/Kana | LTR | `ja-JP` | `japanese.txt` |
| 21 | Korean | 한국어 | Hangul | LTR | `ko-KR` | `korean.txt` |
| 22 | Latvian | Latviešu | Latin | LTR | `lv-LV` | `latvian.txt` |
| 23 | Lithuanian | Lietuvių | Latin | LTR | `lt-LT` | `lithuanian.txt` |
| 24 | Norwegian | Norsk | Latin | LTR | `nb-NO` | `norwegian.txt` |
| 25 | Polish | Polski | Latin | LTR | `pl-PL` | `polish.txt` |
| 26 | Portuguese | Português | Latin | LTR | `pt-PT` | `portuguese.txt` |
| 27 | Romanian | Română | Latin | LTR | `ro-RO` | `romanian.txt` |
| 28 | Russian | Русский | Cyrillic | LTR | `ru-RU` | `russian.txt` |
| 29 | Serbian (Cyrillic) | Српски | Cyrillic | LTR | `sr-Cyrl-RS` | `serbian-cyrillic.txt` |
| 30 | Serbian (Latin) | Srpski | Latin | LTR | `sr-Latn-RS` | `serbian-latin.txt` |
| 31 | Slovak | Slovenčina | Latin | LTR | `sk-SK` | `slovak.txt` |
| 32 | Slovenian | Slovenščina | Latin | LTR | `sl-SI` | `slovenian.txt` |
| 33 | Spanish | Español | Latin | LTR | `es-ES` | `spanish.txt` |
| 34 | Swedish | Svenska | Latin | LTR | `sv-SE` | `swedish.txt` |
| 35 | Turkish | Türkçe | Latin | LTR | `tr-TR` | `turkish.txt` |
| 36 | Ukrainian | Українська | Cyrillic | LTR | `uk-UA` | `ukrainian.txt` |

Script totals (language/script combinations): Latin: 24, Arabic: 1, Cyrillic: 5, Han: 1, Greek: 1, Hebrew: 1, Devanagari: 1, Kanji/Kana: 1, Hangul: 1.

### Version 75 regression checklist

1. Compile `sc32 *.s` after closing TSE and extracting the complete package. Reopen TSE and run the macro.
2. In Consolas, change 10 to 14 and back to 12; ensure the size persists, Unicode row metrics update and the original font is restored on macro exit.
3. Open hindi.txt and hindi_shaping.txt; compare natural-width rendering against Notepad, test mixed ASCII, spaces, caret and long lines. Compare Mangal if needed.
4. Open belarusian.txt, croatian.txt, serbian-cyrillic.txt and serbian-latin.txt in auto mode. Verify the filename log and label; test explicit Shift F12 selection and Win+Space switching. Confirm actual output characters, not just label.
5. Romanian: test all four comma-below characters from OSK and physical keyboard. Save/reopen and verify U+0218/0219/021A/021B. Check ordinary letters, punctuation and literal question marks are unaffected. If bridge fails, disable romanianimebridge and use the Unicode picker.
6. Retest Japanese, Korean, Chinese and Hindi, repeated commits including EOL spaces. Inspect logging, OSK close, layout restore, undo/redo and cleanup.


## Quick start - how to run

**Step 1.** Extract the ZIP into one directory with an ANSI-accessible path. Keep all files together.

**Step 2.** Open a command prompt in that directory and compile all five SAL sources:

```bat
sc32 *.s
```

**Step 3.** Restart Windows GUI TSE (4.50.33 or 4.50.38). Open the TSE Execute Macro command and execute `unicodeedittse.mac` from the extracted directory (use its full path if necessary). The three existing dependencies are loaded automatically; the language detector is loaded on demand.

From SAL, use:

```sal
ExecMacro( "unicodeedittse\unicodeedittse.mac" )
// Or ExecMacro( "unicodeedittse.mac" ) when directly on the macro search path.
```

Startup opens the browser directly from Main(). CtrlAltShift F12 remains a manual font recovery shortcut. Keep the macro resident during editing. No restart is required between ordinary runs; restart once after installing the new binaries.

**Step 4.** Enter the directory to browse (for example the full path to `tests\files`) and press Enter. Select a file and press Enter again. Wait until it is loaded.

**Step 5.** Edit the file. Press F12 to insert Unicode characters or Ctrl F12 for the Windows on-screen keyboard. Press Ctrl S to save back to the original file.

**Step 6.** Press CtrlAlt G to browse another file. Save and close managed buffers before purging `unicodeedittse` using TSE's Purge Macro command, or exit TSE normally. The original editor font and two 3D settings are restored at final cleanup. Cancel the browser after closing all managed files to end the session without purging the main macro; execute it again to restart. Do not purge while unsaved managed files remain open.

### Keyboard shortcuts (editor)

| Key | Action |
| --- | --- |
| F12 | Language-specific Unicode character picker |
| Shift F12 | Select language or automatic detection |
| Ctrl F12 | Open Windows on-screen keyboard |
| CtrlAlt F12 | Experimental Unicode input dialog; Copy and close, then Ctrl V |
| CtrlShift F12 | Restore previous keyboard layout |
| CtrlAlt U | Full Unicode character database |
| CtrlAlt G | Return to Unicode file browser |
| CtrlAltShift F12 | Retry Consolas recovery |
| Ctrl A | Select all lines |
| Alt A | Mark character block |
| Ctrl C | Copy |
| Ctrl X | Cut |
| Ctrl V | Paste |
| Ctrl Z | Undo |
| Ctrl Y | Redo |
| Ctrl S | Save current file |
| Ctrl N | Create a named UTF-8 file (during active UnicodeEditTSE session) |
| Left / Right (including grey keys) | Move by complete Unicode codepoint (logical order) |
| Delete | Delete next codepoint |
| Backspace | Delete previous codepoint |

### Keyboard shortcuts (file browser)

| Key | Action |
| --- | --- |
| Up / Down (including grey keys) | Select previous / next entry |
| Home / End (including grey keys) | First / last entry |
| Enter / grey Enter | Open selected directory or file |
| F2 | Enter another directory or filter |
| F3 | Explicit directory history picker (then plain Ask) |
| Type text | Incremental prefix search |
| Tab | Next matching entry |
| Backspace | Remove search character; parent directory if search empty |
| F5 | Clear search and refresh |
| Escape / right mouse button | Leave browser |
| Left mouse button | Select entry; click selected entry again to open |

In language and character pickers, type to filter with eList, navigate with arrow keys, Enter to accept, Escape to cancel. In the Unicode input dialog, Ctrl A selects all text; use Copy and close to transfer it to the clipboard. Native Chinese/Japanese/Korean IME integration is not yet implemented. Use test copies first. `log=true`, `backup=false`, `rtlshaping=true` remain unchanged.


Target for current testing: clean Windows GUI TSE 4.50.38. This is a first integration build, not a fully native Unicode editor. The existing browser and guarded Unicode filename save-back are retained. Carlo Hogeveen's Unicode 2.8.3 and Uniview 1.1 are bundled; Unicode has a small local save-authorization patch. Their original versions and credits remain intact. The patch confirms the conversion procedure was invoked and returned, not that every character was successfully written. Runtime tests are required before using important files.

## Installation (required)

1. Extract all files into one ANSI-accessible directory. Keep source, includes, INI and Unicode data together.
2. Compile the five sources, for example `sc32 *.s` from that directory. Execute only `unicodeedittse.mac` from within TSE.
3. The program automatically loads status.mac, unicode.mac and uniview.mac in that order, requiring the bundled binaries beside the main macro to avoid loading stale copies from the macro search path. It enables Unicode conversion in memory via a private ExecMacro command. No manual AutoLoad List changes or Unicode menu configuration are needed. It does not write the conversion preference to the profile.
4. Use the bundled patched Unicode source, not a pre-existing unpatched binary. On startup, existing Unicode or Uniview is left untouched and initialization is refused. Save and close existing Unicode editing buffers and manually purge those extensions before retrying. An already resident Status is reused and not purged. Subsequent browser calls do not purge the extensions. Keep the main macro loaded while editing. Before loading dependencies, the program checks the current editor font. If incompatible, it requires Consolas (version 58), using the documented three-argument SetFont() with only _FONT_BOLD_ or 0 and preserving bold and ordinary point size where possible (12 points for raster or unusual sizes). It verifies the actual selected font and aborts initialization if Consolas cannot be verified; the original font is restored during final cleanup (including after a failed initialization). Consolas is retained if already verified; other fonts are switched to Consolas. This is a session-wide editor font change; the macro does not call SaveSettings. Browser font settings are independent. If CursorLine or 3D configuration causes upstream display warnings, resolve those separately. Status can still request a valid colour if no default works.
5. Version 1.0.0.0.4 checks the font again immediately before loading Unicode. Missing binaries are reported with their full path. A binary that fails to remain loaded is reported with the LoadMacro return value and actual font name, size and flags.
6. The SAL compiler is required for the initial build; automatic dependency loading does not compile source files. No external helper is needed at runtime.

## Editing

Browse and press Enter; wait for Unicode conversion. Edit in the ordinary TSE buffer. Uniview overlays non-ANSI characters in eligible lines, including the current line by default. Set showunicodevaluesoncurrentline=true in the INI and rerun the browser to restore the original DEL-delimited hexadecimal display on the current line. The default false is experimental display only: the native cursor, mouse hit testing, selection and editing still use encoded buffer columns. Switch to true before editing Unicode text or saving edits; test on disposable copies only. Use Execute Macro: Unicode InsertCharacter, Unicode Copy, Unicode Cut, Unicode Paste, or Unicode for encoding options. These actions are from the upstream macro. Unicode clipboard operations differ from ordinary TSE clipboard operations. Ordinary search operates on the encoded editor representation, not a native Unicode string. Ctrl S uses the existing working-copy save hook; the new guard requires the patched Unicode macro's per-save authorization. If refused, original is unchanged by UNICODEEDITTSE, but the working copy may have changed; recover from the working copy and snapshot. CtrlAlt G returns to the browser. Backup remains false by default. Ask uses one dedicated named path history. On exhaustion, plain Ask omits the native filename history argument; accepted paths are recorded in _EDIT_HISTORY_ and are available through the browser F3 history picker. Existing upstream menu history behavior is unchanged.

## Tests

Use disposable copies only. tests/contents contains ten equivalent Unicode documents (five encodings, with and without BOM), plus expected-utf8.txt. For each, confirm the encoding status, display, edit EDIT-ME to EDITED, Ctrl S, and reopen using the same browser. Compare decoded contents, BOM, line endings and supplementary characters against expected-utf8.txt with the one intended edit. Test no-edit save separately; do not assume byte identity. Test Unicode insertion, clipboard, repeated saves, backup true/false, external changes, and removal of Unicode before saving (must refuse original replacement). BOM-less encoding detection is heuristic. The source Unicode macro may normalize line endings and has display and conversion limitations; test those explicitly. The SAL compiler and Windows GUI were unavailable here. No claim of successful compilation or runtime validation is made.

## Not yet implemented

Native Unicode current-line editing, grapheme-aware cursor movement, fully Unicode-aware search/replace, Unicode Save As, and robust full round-trip validation before original replacement. This build retains the existing replacement race and recovery limitations; the authorization flag is not an end-to-end integrity proof. The user must verify this preview against the test files before production use.

---

# UNICODEEDITTSE 1.0.0.0.4

Windows GUI TSE 4.50.33 (32-bit). Unicode filename browser, loader and save-back editor; no Explorer, shell, external helper or custom DLL. Inherited from UNIFILETSE 1.0.0.0.8 and integration preview 1.0.0.0.10. UNICODEEDITTSE is now an independent project. Do not run both browser macros simultaneously because they share keyboard shortcuts and inherited working-copy conventions.

## Inherited filename-management behavior

- Enter on a file (or click the selected file again) copies it with CopyFileW into an ASCII-accessible temporary filename and opens the copy using EditThisFile. A simple ASCII extension is retained where possible.
- The full original UTF-16LE path, including terminating NUL, is stored in a separate `.uforig` identity file beside the working copy. A buffer string records the sidecar path. Neither filename conversion to ANSI nor a Windows short name is required for the source.
- CtrlAlt G returns to the last successfully opened directory/filter, with selection and scroll position restored by index where possible. The list is refreshed. Run the macro normally for a fresh path prompt.
- Ctrl S saves the working copy and the AFTER_FILE_SAVE hook then stages and replaces the original Unicode file. A private `.ufbase` snapshot is required for byte comparison; if the original changed externally, saving is refused. A small race remains between the final comparison and replacement. Save As to a new Unicode filename is not implemented.
- Working copies and identity files are intentionally retained on disk, including after closing TSE, to avoid discarding edits. Do not remove them until you have recovered any needed edits. Reopening the exact same original path selects its existing loaded working buffer where possible. After closing that buffer, reopening makes a new copy. Live associations are lost if the macro is purged or TSE exits; sidecars are recovery information, not automatic save authorization.
- The temporary directory must be ASCII-accessible and writable. Copy failures are reported without opening a wrong filename. The copy may remain if identity registration or opening fails. Windows long-path support is subject to OS/API configuration.
- CtrlAlt G is installed while the macro is loaded and may conflict with other macros using that key. Purging UNICODEEDITTSE disables its key definition. Keep the macro loaded to use the return shortcut.
- The TSE native title bar shows the temporary filename, not the original Unicode name. Unicode rendering is provided in the browser. In the original filename-only project, file content encoding remained subject to ordinary TSE behavior.

## Installation

Extract the archive into an ANSI-accessible directory and keep all source includes and the INI beside the macro. Compile `sc32 unicodeedittse.s` and execute `unicodeedittse.mac` from within TSE. Dependencies are loaded automatically as described above; retain the loaded macro for the return shortcut.

## Startup and navigation

An Ask dialog opens at startup. Enter a directory, a filename, or a filename wildcard, for example `C:\test\unicode`, `C:\test\unicode\*.txt`, or `C:\test\unicode\english_plain.txt`. Blank uses the current Windows working directory. Relative input is relative to that working directory, not the currently browsed directory. A filename or wildcard filters the listing, not opens a file. Directories remain visible even with a filter. F2 reopens the input. The initial text is configured by `directory` in the INI. Paths entered via Ask are limited to SAL ANSI; names found by enumeration and directory navigation remain UTF-16.

- Up/Down, Home/End: select entries.
- Enter: enter selected directory or load selected file into a working copy.
- Backspace: parent directory when search is empty; otherwise delete one search character.
- Type a prefix: case-insensitive incremental search in the loaded rows, without re-enumerating the directory. Tab cycles to the next matching entry, wrapping around. F5 clears search and refreshes. If no match exists, selection stays unchanged.
- Left mouse click: select a row; click selected directory or file again to open it. Right mouse click: exit. Escape: exit.

Mouse polling uses native Windows cursor coordinates and button state; actual behavior with TSE mouse events needs runtime testing. Wheel scrolling is not implemented. Direct graphical drawing is subject to TSE repaint behavior.

## Configuration

`fontsize=20` sets the GDI font height in pixels (10–72). `fontname=Segoe UI` selects the font. `showhiddenfiles=false` excludes hidden entries. All configuration is located relative to the compiled macro. The list stores up to 100,000 entries (about 53 MB of reserved/committed memory), retaining native enumeration order. The original 16 Unicode test files remain unchanged.

## Backup and recovery

`backup=false` is the default. Set `backup=true` to keep a separate copy of the pre-save original alongside it. Backup failure blocks replacement. The private comparison snapshot is required even with backups disabled; it is not a permanent user backup. Working copies and sidecars are retained for recovery. TSE native backup settings for working copies are independent. Keep the macro loaded while editing; native Save As to another filename does not save to the original.

## Verification

Compile and try startup input, F2, typing `pair`, Tab, Backspace, mouse selection, entering `nested-中文`, and right-click exit. Try `*.txt` and a directory with more than 10,000 entries. Also open `english_pair-a.txt`, `romanian_pair-ă.txt`, `greek_pair-α.txt`, `中文.txt`, `empty-中文.txt`, and `nested-中文/inside-ă.txt`; verify the expected file number or empty contents. Edit a working copy, press Ctrl S, and verify that the exact original Unicode file has changed and similarly named files remain untouched. Repeat the save. Modify the original externally, then verify save-back is refused and the working copy retained. Test backup=false (no original-directory backup) and backup=true (original filename plus unique .uf-PID-tick.bak suffix). Press CtrlAlt G and open another file; verify that both buffers remain accessible. The SAL compiler and Windows GUI are unavailable in the development environment, so this release has not been compiled or run here.

## Credits

Native Unicode API and drawing techniques informed by Carlo Hogeveen's Unibrowse, Uniview and UniExplorer (eCarlo.nl/tse), plus the supplied UniExplorer compatibility version 19. Test data from compatibility version 19. New browser implementation: OpenAI ChatGPT GPT-6.2, 2026-11-30.

## Inherited filename-management behavior

The startup and F2 path prompts share the dedicated named TSE history `UNICODEEDITTSE:Path`. It is requested once per macro residency. TSE persists named histories normally. If all 127 slots are exhausted, the accepted path is stored in `_EDIT_HISTORY_` and available through F3; the plain Ask itself omits this history argument to avoid filename controls. HistRepair is loaded silently if its compiled macro is found beside this package or in the TSE load directory mac folder. HistRepair is a separate optional installation; it can reclaim slots on normal exit when this is the only TSE session and a check is due. It cannot repair exhaustion immediately. Restart TSE after maintenance.

The path prompts deliberately use Ask(), not AskFilename(). Native Tab filename completion is not used in the path prompts, so Unicode navigation remains under the control of the Unicode browser. Tab inside the browser still selects the next incremental-search match.

1.0.0.0.5: Added language-specific UTF-8 text to tests/files; preserved original test identifiers and the empty-file test. No functional SAL changes.

1.0.0.0.6: Corrected SetFont to three arguments, cleared OEM flag, rechecked editor font after dependencies and browser exit, removed transparency reset, requested full redraw and deferred Uniview rendering. Uniview has a local redraw command; original upstream version retained. Existing loaded Uniview must be replaced by restarting TSE. Full font fallback for unsupported glyphs may still require both 3D options off at TSE startup.

1.0.0.0.7: Request Uniview redraw through a shared flag consumed by its idle hook, not ExecMacro. Verify bundled Uniview integration marker to reject older resident builds. Recompile all four macros and restart TSE. Move cursor to an ASCII header line to test Greek rendering; current editing line still displays codepoints.

1.0.0.0.8: Preserve and restore the GDI device context for every Uniview redraw; acquire and release the DC per pass; reapply the verified editor font after leaving the browser. Recompile all macros and restart TSE. Runtime verification required.

1.0.0.0.9: Automatically purge resident Uniview and Unicode once at startup, after checking bundled binaries exist. Reset integration markers and reload in dependency order. Do not purge on browser return. Status is reused if resident.

1.0.0.0.11: Diagnostic rollback to version 9 source, excluding version 10 pointer changes. renderunicode=false by default; Uniview is purged at startup and not loaded in this mode. Unicode conversion stays enabled. Expect encoded codepoints rather than rendered Unicode. Test on copies only. Restart TSE before changing diagnostic modes. Runtime validation pending.

1.0.0.0.12: Fix startup crash: ufIni uses a dedicated checked 256-byte allocation independent of browser memory; read renderunicode once. Default false. Runtime validation pending.

1.0.0.0.13: Fix missing renderB argument in ufOpenFile dependency check; reuse the current browser session rendering setting. Default renderunicode=false. Compilation and runtime validation pending.

1.0.0.0.14: Fix stale browser title. Diagnostic font trace in macro directory (unicodeedittse-PID-tick.log), with elapsed system ticks, font name/size/flags, cell dimensions, and dependency state at startup, file load, browser exit and idle. Default renderunicode=false. No new rendering algorithm. Compile and runtime test required.

1.0.0.0.15: Diagnostic log=true by default; log=false disables trace and idle logging. Each entry uses local time YYYY-MM-DD HH:MM:SS INFO|ERROR|WARN message. Existing PID/tick log filename retained. renderunicode=false remains the default.

1.0.0.0.16: Bound Uniview redisplay to actual buffer lines, including empty buffers, so the final Unicode line cannot be drawn over the EOF marker or blank rows. Rendering enabled by default after successful Greek display on clean TSE 4.50.38; log=true and backup=false retained. Runtime validation of the EOF fix pending.

1.0.0.0.17: Add showunicodevaluesoncurrentline=false (default), extending the existing Uniview overlay to the active line. True restores original editing display. Native cursor mapping is unchanged. Integration marker 17. EOF correction retained. Runtime validation pending.

## 1.0.0.0.18 - Save verification

Compare the staged file against the encoded working copy before replacement and compare the replaced original against the working copy afterwards. Log successful verification and errors. A failed post-replacement check does not imply the original is unchanged; retain recovery files. This is byte-copy verification, not a Unicode semantic round trip or an atomic external-change guarantee. See tests/readme.md and tests/expected-edited for the ten encoding reference outputs. For editing, set showunicodevaluesoncurrentline=true; default false is retained for viewing. Use Unicode InsertCharacter, Unicode Copy, Unicode Cut and Unicode Paste via Execute Macro. Existing upstream conversion and rendering code unchanged. Compile and runtime test required.

## 1.0.0.0.19 - Explicit save key

Ctrl S is now explicitly bound to ufSaveCurrent. Managed buffers use native SaveFile and the existing Unicode conversion and verified save-back hooks. Logs distinguish key receipt, hook entry, native result and verified original save. Unconfirmed saves keep the buffer marked modified. For other buffers Ctrl S invokes native SaveFile while this macro is resident. The keyboard binding is removed on purge. Compile and runtime test on disposable copies; no SAL compiler is available here.


## 1.0.0.0.20 - Experimental codepoint editing

Left, Right, Del and Backspace use complete byte-127-delimited Unicode tokens in managed UTF buffers. codepointediting=true enables this behavior; false uses native commands. These keys are globally bound while the macro is resident, with native fallback outside managed UTF buffers. Custom keyboard bindings are not preserved until the macro is purged. Marked-block deletion is refused in managed UTF buffers. This is codepoint-level, not grapheme-level editing. Native visual caret placement, mouse position, overwrite typing, selection and other editing keys are not protected by this change. For accurate testing set showunicodevaluesoncurrentline=true; the default rendering option is unchanged.

Test on copies: navigate across Greek letters, delete one with Del, remove one with Backspace, undo, save with Ctrl S and reopen. Check the full text independently against expected UTF-8 bytes. Test ASCII, supplementary codepoints and line boundaries. Compilation and Windows runtime validation pending.

## 1.0.0.0.21 - Visual editing diagnostics

visualcaret=true (default) adds a black insertion-boundary marker on short, unscrolled Unicode lines in managed files. The native caret remains unchanged. This is a fixed-cell estimate, not mouse mapping or full grapheme support; tabs, unsupported widths and combining characters can make the marker unavailable or inaccurate. The four editing keys request a full display refresh and log before/after raw positions and deletion lengths. Test with actual Unicode visible. Use a disposable file and test single key presses; version 19 remains the safe fallback. No changes to the verified save path.

## 1.0.0.0.22 - Blinking Unicode insertion marker

blinkcaret=true (default) toggles the supplementary marker every 9 TSE clock ticks (approximately 500 ms) during idle. blinkcaret=false retains a steady marker. Commands restart the visible phase. The native TSE cursor is unchanged. Blinking is limited to the existing eligible short, unscrolled Unicode lines; the display refresh may cause flicker. No changes to editing or save logic. Compile all macros and restart TSE before testing.


1.0.0.0.23: hidenativecursor=true suppresses native insert/overwrite cursor sizes only when the visual Unicode marker is eligible, including its invisible blink phase. Original sizes restored after commands, on ineligible redraw, browser entry, macro purge and normal editor exit via Uniview. Set false to retain native cursor. Do not save editor settings while cursor suppression is active. Abrupt termination cannot guarantee restoration. Compile all four macros and restart TSE. Runtime validation pending.

1.0.0.0.24: Dedicated native Ask path history, single named allocation per residency, shared built-in fallback on exhaustion, optional silent loading of installed HistRepair. Cursor, renderer and save code unchanged.

## 1.0.0.0.25 - Continuous Unicode display

Keep the native cursor suppressed while an eligible Unicode insertion marker is active, across commands and both blink phases. Restore it when an ineligible display is detected, when entering the browser, on purge or normal exit. Blinking repaints the Unicode overlay without a full native screen refresh. Left/right no longer force a full native refresh; deletion still clears stale text. Explicit codepoint edits request an immediate after-command repaint and a subsequent idle repaint. BrowserActive prevents overlay rendering during the browser and its Ask prompts. All existing INI defaults, dedicated Ask history, encoding conversion and verified save-back are retained. The hexadecimal current-line display remains an opt-in diagnostic (showunicodevaluesoncurrentline=true). Because TSE owns the underlying encoded buffer and can repaint independently, brief native text exposure may still be possible; this is not native Unicode rendering. Test on a clean TSE 4.50.38 installation, on disposable files: wait several blink cycles, move left/right repeatedly, delete/backspace, move to ASCII lines, return to browser, and purge the macro. Compile all four macros and restart TSE. Runtime verification pending.

## 1.0.0.0.26 - Native horizontal scroll isolation

For managed short lines (up to 255 encoded bytes, no tabs or block), a nonzero native CurrXoffset no longer disables the visual caret or shifts the decoded line origin. Rows are redrawn from the beginning with uniform normal/current-line attributes when the native view scrolls. This is not yet true logical horizontal scrolling: lines wider than the visible decoded viewport and longer encoded lines still need further development. Codepoint key logging includes raw xoffset and windowcols. Test crossing raw column 89 in both directions and at different window widths. No changes to saving.

## 1.0.0.0.27 - Caret-only blink and post-restore rendering

The 26 log confirms horizontal scrolling starts when raw position exceeds the 89-column window. Blink uses a reversible two-pixel GDI inversion rather than navigating or repainting the entire buffer. Anchored short rows are collected before restoring the native location and painted afterward. Common printable ASCII and Greek codepoints bypass combining-character buffer lookup; managed drawing flushes GDI rather than calling KeyPressed. This is experimental and may still expose native text on independent TSE repaints. Test narrow and wide windows, stationary blinking and movement beyond raw column 89, using disposable files. Save and editing algorithms unchanged. SAL compilation and runtime validation pending.

## 1.0.0.0.28 - Native post-update rendering

For managed, horizontally scrolled Unicode buffers, repaint through the documented _POST_UPDATE_ALL_WINDOWS_ event. Avoid the immediate after-command repaint in this state. Existing idle and caret-only blink paths remain as fallbacks. This is experimental; native painting outside the event can still expose encoded text. Test crossing the window-width threshold on both Greek lines.


1.0.0.0.30: Experimental rollback to version 28 (not 29). Remove immediate after-command Unicode repaint for unscrolled edits; use pending redraw in the post-update hook and retain idle fallback and version 28 scrolled repaint. No selective refresh flags. Native deletion refresh retained for safety. No double buffering yet. Compile and runtime verification required.

## Version 1.0.0.0.31 - editing integrity (experimental)

Based on version 30; no renderer or refresh changes. Shared token scanner, before/after command boundary normalization, native typing insert-first guard, and character-picker insert/overwrite support. The typing hook assumes TSE dispatches the before-command and self-insert events in that order; verify in the log. If insertion cannot be confirmed, no overwrite deletion is attempted. This is not a complete guard for arbitrary macros, clipboard, marked blocks, mouse hit testing, or Save As. The pre-save hook validates every DEL-delimited token in managed UTF buffers and cancels malformed saves; syntactically valid but unintended edits cannot be detected. Use disposable files only.

Test: navigate with arrows and click near Greek text; type A in insert mode and overwrite mode; use Unicode InsertCharacter in both modes; delete and backspace; Ctrl S and reopen. Check line contents and log for boundary correction, editing mode, typed overwrite and save validation. Deliberately malformed test buffers must be refused before saving. Do not use important originals until tested.

## Version 1.0.0.0.32 - experimental clipboard

Ctrl C/X/V use CF_UNICODETEXT for managed UTF buffers. Copy and Cut expand raw single-line character selections to whole encoded tokens. Copy does not modify the source. Cut deletes only after the clipboard accepts the text. Paste inserts (even in overwrite mode), with no active block, up to 255 encoded bytes; multiline text and invalid UTF-16 are refused before editing. Rectangular and multiline selections are not supported. Native mouse selection is still byte-oriented. Undo counts are logged before/after each shortcut; undo grouping and actual SAL compilation require testing. Other block commands are not protected. Use disposable files only.

## Version 1.0.0.0.33 - Ctrl Z

Ctrl Z invokes native TSE Undo for managed and ordinary files while the macro is loaded. Managed files log UndoMode, result, UndoCount before and after, and RedoCount; successful Undo requests the existing Unicode redraw. No custom undo history or grouping changes. Test after Insert, Overwrite, Cut and Paste, and verify Copy leaves Undo available. Runtime testing pending.

## Version 1.0.0.0.34 - character marking

Alt A invokes native MarkChar at a normalized cursor boundary in managed files. Uniview now renders native character blocks in managed short lines (up to 255 raw bytes, without tabs) using whole-token overlap and native block colors. Clipboard copy/cut still expand endpoints independently. Marking does not intentionally edit the buffer or clear undo. Native selection endpoints can still be partial with mouse/other commands; full mouse mapping, long lines, multiline clipboard and arbitrary native block edits are not covered. Test on disposable files.

## Version 1.0.0.0.35 - paste with a marked block

Ctrl V no longer refuses a marked block. Paste still inserts at the normalized cursor position, without explicitly deleting or unmarking the selection. Native TSE block-coordinate tracking is retained and requires runtime verification, especially when pasting within the marked range. Browse mode and existing clipboard size, encoding and single-line restrictions remain unchanged. Test Copy, move to another line, Paste without unmarking, then Ctrl Z. Renderer unchanged.

## Version 1.0.0.0.36 - Unicode caret during character marking

Allow the visual caret during managed native character blocks. Keep native cursor suppression tied to successful visual caret positioning. Deferred anchored row rendering now also draws the caret on ASCII-only current lines while a character block remains marked. Existing unsupported long lines, tabs, combining/supplementary glyph positioning and other block types retain their prior limitations. Clipboard and refresh strategy unchanged.


## Version 1.0.0.0.38 - Unicode character picker

In a managed UTF buffer press F12 or CtrlAlt U. This opens the bundled Unicode macro's existing shrink-as-you-type character list, built from unicodedata.txt and nameslist.txt. Search for ALPHA or 03B1 (hexadecimal without U+), select a character, and press Enter. The existing Windows glyph preview displays the currently selected character; it is not a glyph column for every result. Escape cancels. The initial list build may take time. In Insert mode the selected character is inserted; in Overwrite mode the complete existing token is replaced, using the existing insertion routine. Ctrl Z invokes native Undo; test the number of undo steps for overwrite. Use a disposable Greek test file. Test ALPHA, EURO SIGN, and INFINITY. The picker refuses marked blocks, malformed token positions, virtual columns, and C0 controls. The INI characterpickershortcut defaults to true; false disables the action (both keys remain reserved while this macro is loaded). The existing list search is reused; separate persistent picker history, recent-character lists, decimal input, per-row glyphs and configurable key assignment are not implemented in this build. Mouse and cancellation behaviour depend on the existing list implementation and require testing. Diagnostic log reports selected codepoint and Undo counts. Existing renderer and clipboard routines are unchanged. Compile all four SAL sources and restart TSE.

## Version 1.0.0.0.38 - one-handed picker shortcut
F12 opens the same character picker as CtrlAlt U. Both are controlled by characterpickershortcut and are reserved while the macro is loaded. Existing F12 assignments may be overridden. No insertion or rendering logic changed.


## Version 1.0.0.0.39 - compact language picker

F12 opens the ordered language-specific list; CtrlAlt U retains the complete Unicode database. Shift F12 asks for a language name (or auto), saved in the INI. The separate unicodeedittse_characters.ini contains ordered hexadecimal lists in numbered chunks, each at most 255 bytes. Edit these without recompiling. elist=true (default) dynamically filters by codepoint or character name; false uses ordinary lList. Both show the existing selected-character graphical preview, not a grid of glyphs. Automatic detection is heuristic: current line, five surrounding lines on either side, then first 20 lines, at most 255 internal bytes per line; script ranges and ASCII whole-word indicators, fallback to lastlanguage or common. Shared scripts and short text can be ambiguous. No network or external helper. Existing insertion restrictions and rendering remain. Compile all four sources and restart TSE. Windows SAL compilation/runtime testing pending.


## Version 1.0.0.0.40 - experimental multiline clipboard

Ctrl C/X accept character and line blocks; Ctrl V stages UTF-16 text in a temporary TSE buffer and uses one native Paste. CRLF, LF and CR become editor line breaks. Clipboard allocation is limited to 16 MiB, and editor line limits still apply. Rectangular blocks and virtual columns are refused. Native Paste may change the marked block; no manual unmark is required. Undo grouping, newline boundaries, trailing empty lines and runtime behavior require testing. Use disposable files. OSK integration is deferred to version 41.

Short single-line paste retains InsertText. Larger or multiline paste uses a private native clipboard and internally unmarks the old selection before Paste; original marked text is not deleted. C0 controls other than tab and newline are rejected. The selection may disappear. Test a newline-only clipboard and trailing blank lines as well as long lines. The renderer is unchanged and may still expose raw values for lines beyond its existing display limits.


## Version 1.0.0.0.41 - experimental Windows On-Screen Keyboard

Ctrl F12 resolves the same language as F12 (automatic or manual), selects an already installed Windows input locale, verifies the active layout on the calling thread, and launches the native OSK using Sysnative or System32. CtrlShift F12 restores the previous layout if still active and restoration is enabled. Purging the main macro also attempts restoration. No automatic language pack installation or registry changes. Settings are in the main INI [Settings]; Historically oskautomatic=false; from version 78, onscreenkeyboardload=true by default opens the OSK after a successful browser file open. oskfollowselectedlanguage=false uses osklanguage. The keyboard mappings in unicodeedittse_characters.ini specify preferred LANGIDs, not unique keyboard variants or IME profiles. All 22 natural languages have mappings. English and Korean compact lists and Hangul detection added. Select installed input methods through Windows Settings > Time & language > Language & region if missing. Native OSK typing into TSE and CJK IME composition are NOT verified or implemented as a Unicode message bridge; test on disposable files. If input is lost or converted to question marks, use F12 or type in a Unicode-aware app and Ctrl V. No changes to clipboard algorithms or Uniview. Windows SAL compilation and runtime tests pending.

## Version 1.0.0.0.42

French detection includes the words in the supplied cafe test. Auto mode no longer falls back to a previously detected language when evidence is inconclusive; it uses Common instead. Shift F12 can explicitly choose a language. Ctrl F12 checks the installed layout; if missing and oskinstallmissing=true, it asks for y/yes (default n), then launches the bundled PowerShell installer asynchronously. The current user's language list is extended, not replaced. No elevation, display-language override or bulk installation is requested. Windows may independently download language components. The installer verifies registration and TSE checks whether the layout is available before activating and opening OSK. If not available immediately, use Win+Space or sign out/in and retry. Chinese, Japanese and Korean IME capability installation and direct Unicode keyboard input are not guaranteed. PowerShell execution and SAL compilation require Windows runtime tests. The installer uses a process-local ExecutionPolicy Bypass and a temporary result INI. Do not remove the script or move it away from the macro. Long paths may exceed the SAL 255-byte command limit.

## Version 1.0.0.0.43

Explicit input profiles for all 22 default language tags. Russian uses 0419:00000419. The installer preserves existing entries and adds the requested profile even when the language is already registered. Verification retries up to 15 times at two-second intervals. A persistent unicodeedittse-osk-*.log in TEMP records before/requested/verified profiles and errors; its path is also logged by SAL. Registration does not guarantee immediate HKL availability or IME support. Existing activation and OSK launch checks are retained. Windows PowerShell and SAL runtime testing pending.

## Version 1.0.0.0.44

- Direct Win32 CreateProcessA for OSK, with ShellExecute fallback and per-path diagnostics.
- One daily unicodeedittse-YYYYMMDD.log in the macro directory, with PID on each entry; installer shares it. Temporary installer result INI remains private to each request.
- Diagnostic token scan after loading managed UTF files when log=true; logs long internal lines, malformed tokens and raw control bytes without modifying data.
- Long-line rendering remains unchanged pending runtime diagnosis.
- Windows compilation and runtime testing required.


Version 1.0.0.0.45: Native cmd.exe /d /c start launches OSK via Sysnative; an idle check logs whether OSKMainClass appears. A successful command launch is not a verified OSK launch. Long managed lines are rendered using complete bounded token reads and grouped UTF-16 output, rather than raw screen text. Load validation already scanned all bytes; added token counts and scanned positions. Long-row rendering currently anchors at the start of the row; tabs, combining/wide glyphs and scrolling past the decoded viewport remain experimental. No Windows SAL compilation or runtime test performed. Daily logging retained.


Version 1.0.0.0.46: Experimental conversion of high native single-byte input using the active HKL locale ANSI codepage (1250-1258 except 1252), followed by complete internal Unicode token insertion. keyboardlegacyconversion=true; false restores prior input behavior. Not a general Unicode or IME input hook; input bytes that were already converted/lost cannot be recovered reliably. Undo grouping requires runtime testing. OSK idle monitoring continues after its window appears and restores the previous layout after two missing samples, on launch timeout, or editor abandonment/purge, if oskrestorepreviouslayout=true and the layout has not been manually changed. CtrlShift F12 remains available. No Windows SAL compilation or runtime test performed.

Version 1.0.0.0.47: OSK closure restores the captured editor-thread keyboard layout using KLF_SETFORPROCESS and a WM_INPUTLANGCHANGEREQUEST to the editor focus window. Idle verification waits for editor focus and checks both caller and editor thread for eight consecutive samples (250 ms polling, 30 second timeout); a different manually selected layout stops retries. Manual restore remains available while the saved state is retained. Editor abandonment and purge attempt immediate restoration without scheduling idle hooks. Existing character conversion, OSK launch, clipboard and renderer unchanged. Windows SAL compilation and runtime testing pending.


## Version 1.0.0.0.48

The initial directory Ask retains priority; accepted input is saved in the main INI after directory validation. Plain directory paths are normalized to full ANSI-representable paths with a trailing separator; filename/wildcard inputs retain their explicit spelling. Cancel and invalid paths do not change the setting. Native Ask still cannot represent every Unicode path. CtrlAlt G retains the existing browser resume behavior. Shift F12 now presents the language list with automatic detection first and natural languages alphabetically ordered, followed by extra character sets. elist=true (default) uses the bundled eList; false uses ordinary lList. The character picker uses the same setting. Automatic detection combines script recognition, bounded multi-line vocabulary scores and distinctive Latin codepoints; ambiguous input can still require manual selection. PowerShell verification uses the exact input method identifier even when Windows normalizes the language tag; keyboard availability and activation still require runtime verification. Added detailed native typing mismatch diagnostics; French dead-key behavior not yet corrected. Added 22 UTF-8 CRLF language samples in tests/languages; original filename samples have language prefixes (mixed_ for mixed text), with their contents and test numbers unchanged. Existing encoding tests remain unchanged. IME composition remains experimental/unsupported. No Windows SAL compilation or Windows PowerShell runtime test performed.


## Version 1.0.0.0.49

All 22 language example files moved from tests/languages/ into tests/files/. Existing filename and encoding tests are preserved byte-for-byte. No functional code changes; only package version identifiers and documentation updated. When upgrading an existing installation, the obsolete tests/languages/ directory may be removed after checking for personal changes.

### Version 49 keyboard correction revision

Installation confirmation now defaults to Yes, with Escape cancel and N decline. Activation requests the editor focus window and verifies its HKL, with three bounded attempts. Failed activation attempts restore the saved layout when enabled. Restoration uses the editor HKL and distinguishes an observed restoration without stable focus from a failed restoration. Romanian native byte 63 is logged but preserved: the original character cannot be recovered from a question mark. Use F12 or Unicode clipboard paste for comma-below characters. Chinese/Japanese/Korean IME composition is not implemented by this revision. Windows compilation and runtime validation remain necessary.


## Version 1.0.0.0.50 - keyboard follow-up

- Preserves the version 49 keyboard confirmation default (Yes), exact registered input-profile verification, original-layout restoration after activation failure, and all 22 examples in tests/files/.
- After registration, the editor polls for an available HKL every 500 ms for up to 30 seconds when the editor is active. Registration and HKL availability do not prove that the Windows IME is ready. Activation retries are separated by 200 ms; each focus-window request has a 500 ms timeout.
- If Chinese or Japanese reports that the IME is not ready, check Settings > Time & language > Language & region > the language's Language options > Basic typing. Let Windows finish installation, then select the IME with Win+Space and retry Ctrl F12. The installer does not elevate or automatically install system capabilities.
- CtrlAlt F12 opens an optional Windows Forms Unicode input dialog, launched from TSE, selecting the detected or manually selected language when available. It requests Hangul mode for Korean and IME On for Chinese/Japanese. These are requests, not guaranteed active profiles. Use Win+Space and the taskbar A / native-script indicator if needed. Type and commit the text, click Copy and close, then return to the desired TSE buffer and press Ctrl V. The explicit copy replaces the Windows clipboard; cancellation does not. No automatic paste, no external editor file, and no clipboard text logged by the helper. unicodeinputdialog=true by default; false disables the shortcut. Windows PowerShell 5.1 and Windows Forms are required.
- Native TSE typing is not a Unicode message bridge. Romanian comma-below characters and CJK composition can still be lost on the native ANSI path. Byte 63 is preserved, not guessed or replaced. F12 and the Unicode input dialog plus Ctrl V are alternatives. Existing language detection, renderer, clipboard, and save algorithms are unchanged.
- The installer and the new dialog do not require administrative privileges. Windows runtime testing and SAL compilation are pending; this is a test build, not a verified native IME fix.


## Version 1.0.0.0.51

- Ctrl A selects all complete lines in the managed TSE document using MarkLine; the existing line-block clipboard convention includes a final CRLF. The Unicode input dialog also explicitly supports Ctrl A.
- On the first Ctrl F12 for Chinese, Japanese or Korean in each macro session, the installer asks for confirmation (default Yes) to check/install Basic typing even if the input profile already exists. The existing oskinstallmissing setting controls this operation. UAC approval is required if not already elevated. The asynchronous installer checks the exact Language.Basic capability, installs it only if missing, and verifies Installed. Restart-required, denied elevation and failure stop automatic OSK activation. The current-user language list is managed separately, without elevation.
- Capability results are logged in the daily log; installed capability is not proof of dictionary initialization or native IME composition. The check is cached only for this macro session. Reopen TSE to repeat it. TSE remains accessible during servicing.
- CtrlAlt F12 Unicode input dialog and Ctrl V remain the alternative for Romanian and CJK text. No native IME bridge added. Windows SAL compilation and PowerShell runtime testing pending.

## Version 1.0.0.0.52

Removed the explicit SetFont(oldNameS, oldSizeI, oldFlagsI) rollback in ufEnsureEditorFont(). Consolas remains preferred, with Courier New as fallback. If both attempts fail, the macro warns and aborts initialization without explicitly restoring the previous font. Other behavior is unchanged from version 51. Compile and runtime verification required.

## Version 1.0.0.0.53

- Save the original two 3D bits at macro load and clear them using the SpecialEffects mask before dependency loading. Keep them off while the main macro stays resident, including browser cancellation and normal editing. Restore just those original bits at final macro purge or editor abandonment, after main cleanup; unrelated SpecialEffects changes are preserved. No SaveSettings call. The upstream Uniview documentation warns that some font fallback/combining behavior is determined at TSE startup; test with both options off before restarting if necessary.
- Managed Unicode lines without tabs (and existing long-line path) use the token-safe buffer reader, with raw position bounded by MAXLINELEN rather than native screen bytes. Clear and clip the complete visible row with GDI before drawing. Decode as far as required to fill the viewport, not every offscreen token on every repaint. This is not a full bidi or grapheme layout implementation; RTL insertion, accurate visual caret and horizontal scrolling still require separate testing. Short lines containing tabs retain their previous path. Managed Unicode rows use base/current/selection colors rather than native per-byte syntax colors.
- Preserve elevated Windows capability installation HRESULT in the failure message and daily log when the exception supplies it. Installation remains asynchronous and only Installed is success. A Staged capability can be retried after Windows servicing is corrected.
- Test Arabic/Hebrew line ends, short and long lines, selection, and switching between ordinary and Unicode buffers; test original 3D settings on/off/mixed before and after purging the main macro. Preserve the version 52 font behavior. Compile all four sources and restart TSE before testing. Windows SAL compilation and runtime validation remain pending.

## Version 1.0.0.0.54 - logical Unicode viewport and typing diagnostics

- Retain the version 53 3D settings lifecycle and font behavior. Introduce a separate logical pixel viewport for managed rows, shared across the visible rows; the native TSE raw-byte horizontal offset no longer controls the managed token-safe path. The viewport follows the estimated logical caret when it reaches the edge and resets when switching buffers.
- Read complete encoded tokens up to MAXLINELEN. Estimate character advances using GDI glyph extents, ASCII cell width, common zero-width marks, and a two-cell minimum for common East Asian wide characters. Clear the full row, draw only visible text (no artificial trailing padding), and clip to the editor window. Draw runs at logical pixel origins rather than raw-byte positions. Character-block overlap uses complete tokens. Ordinary managed rows without tabs use the same viewport, including empty lines. Short tab rows retain their legacy path; long tabs remain approximate.
- This is an experimental logical LTR viewport, not a full Unicode Bidirectional Algorithm or shaping-aware pixel/caret map. Arabic and Hebrew caret placement, fallback glyph widths, mixed-direction text, combining clusters, mouse hit testing, and selection boundaries still require runtime testing. GDI may measure fallback glyphs differently from the final shaped run. Native TSE status columns and horizontal scrollbar still report raw positions. No rewrite of native insertion/overwrite or clipboard behavior.
- With log=true, each successful typed insertion/overwrite records the original byte (32/hex 20 for ASCII Space), mode, insertion location, before/after line lengths, resulting raw cursor and boundary, and malformed token position (0 means none). A second entry includes the native offset and the last computed logical viewport before repaint. Validation is read-only and scans only the edited line. No document text is dumped. Long-line typing performance must be checked.
- Test using tests/files/arabic.txt, hebrew.txt, japanese.txt and chinese.txt: insert several spaces in the middle of a line, compare with Ctrl S saved copy in Notepad, verify byte=32 and bad token=0 in the log; then navigate to far-right positions and back, and test marked character blocks and ordinary ASCII rows. Test on TSE 4.50.33 and 4.50.38. Compile all four .s files and restart TSE. Windows SAL compilation and runtime validation are pending.


## Version 1.0.0.0.55 - tracked Unicode input helper and experimental RTL layout

- CtrlAlt F12 launches the Windows PowerShell STA Unicode input helper using CreateProcessA with CREATE_NO_WINDOW, retaining the actual process handle. The console is hidden, not the Windows Forms dialog. Native Sysnative is tried before System32. TSE stays accessible. The status handshake distinguishes starting, shown, copied, cancelled and error; the process exit code is checked. An active helper prevents duplicate launch requests. After 30 seconds without a shown status the helper is reported as pending, not failed. The helper is not forcibly terminated if the macro is purged.
- The dialog is initially topmost, requests foreground focus and the matching input language, then drops topmost. Select Microsoft Pinyin via Win+Space if automatic activation fails. Commit IME composition, choose Copy and close, then Ctrl V in TSE. No automatic paste or native IME interception. The helper appends startup, visibility, input language, clipboard and error diagnostics to the existing daily log when log=true; document text is never logged. A unique transient TEMP status INI is deleted after normal process completion while the macro remains loaded. A script parse error may only appear as a process exit code.
- If the dialog fails, from the extracted package directory run `powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File .\unicodeedittse_unicodeinput.ps1 zh-CN` in a visible console for diagnostic output.
- rtlshaping=true (default) enables the experimental Uniscribe path for Arabic/Hebrew-leading lines. Decode complete tokens into a native UTF-16 buffer, analyse the full line using ScriptStringAnalyse with SSA_RTL, SSA_GLYPHS and SSA_FALLBACK, draw with ScriptStringOut and derive the caret from the same layout with ScriptStringCPtoX. Right-align rows, including long rows with their own signed viewport. Short or long RTL lines should keep their right edge anchored while the caret moves left after a space. Existing logical text storage and insert/overwrite code remain unchanged.
- RTL path falls back to version 54 rendering for character-block selection, tab-containing lines, virtual columns beyond end of line, or API failures. RTL-leading detection is heuristic. Mixed-direction caret affinity, mouse hit testing, visual arrow-key movement, and selection are not fully implemented. Native cursor positions still count encoded bytes. Set rtlshaping=false to restore the previous rendering path if required. New typing diagnostics report the last computed RTL layout state and width.
- Test Chinese input dialog, copy/paste, cancel, repeated shortcut, Arabic/Hebrew spaces near the beginning and on long lines, and LTR regressions on TSE 4.50.33 and 4.50.38. Compile all four .s files and restart TSE. Windows SAL compilation and runtime tests (including PowerShell and Uniscribe) are pending.

## Version 1.0.0.0.56 - restore original editor font

- Capture the original font name, size and flags once at macro load, after disabling the two 3D bits and before loading dependencies. Restore the exact captured font during final cleanup on purge or normal editor abandonment, after disabling Unicode rendering and before restoring the original 3D bits as the last operation. Log the actual font and verify name, size and flags. No SaveSettings call. Abrupt termination cannot guarantee restoration.
- Quick start and shortcut reference added above. Earlier release notes below the quick start are historical; later version notes supersede older behavior. All editing, RTL, keyboard and IME behavior from version 55 retained. Test Terminal and Consolas startup fonts, browser return, purge and normal exit on both target TSE versions. Windows compilation and runtime validation pending.


## Version 1.0.0.0.57 - session font protection

- Keep the verified Unicode-compatible font separate from the original font. Idle checks run independently of logging, recover unexpected changes with a 500 ms retry limit, and refresh only on a recovery attempt. No changes to RTL shaping or file encoding.
- Log editor-abandon versus macro-purge cleanup. Restore the original font name, size and flags before restoring the original 3D bits. Explicit purge ends the session; returning from ExecMacro does not intentionally end it.
- Test repeated ExecMacro calls, editing after the browser closes, and explicit purge with Terminal or another original font. The actual source of the unexpected font change is not yet confirmed. Windows compilation and runtime tests pending.

## Version 1.0.0.0.58 - deferred startup and verified Consolas

The supplied runmefop.s restores its captured font after running the menu and then executes setfodkn.s, which explicitly selects Terminal 9 OEM. Neither external macro needs modification for this test. Main schedules the browser instead of opening it inside the caller; an idle detector queues CtrlAltShift F12 for normal editor command dispatch. The same key manually retries a failed dispatch or font recovery. No SetFont is called from the idle detector. Three automatic failed recovery attempts stop further retries; the overlay is suppressed when live font or 3D checks fail. A queued key is an experimental SAL mechanism and needs Windows runtime validation, especially in custom menus. The original captured font is restored on purge/normal shutdown and the two 3D bits restored last. Verify repeated execution from the original menu, native Execute Macro and standalone wrapper; test with both TSE 4.50.33 and 4.50.38. Plain Ask never receives _EDIT_HISTORY_ as its history argument; F3 opens a separate history list. The fallback retains the last accepted INI path and records accepted paths in _EDIT_HISTORY_. Existing native editing and IME behavior is otherwise unchanged.


## Version 1.0.0.0.59 - Ctrl Y Redo

Ctrl Y invokes native TSE Redo() for managed and ordinary files, matching Ctrl Z Undo. Successful managed Redo requests the existing Unicode redraw. Logs UndoMode, result, RedoCount before and after, and UndoCount. No custom history or grouping changes. Version 58 was reported working on TSE 4.50.33; version 59 compilation and runtime testing pending.


## Version 1.0.0.0.60 - Dependency lifecycle

- Track successful loads of Status, Unicode and Uniview. On session end purge owned dependencies in reverse order, before restoring the original font and finally the two original 3D bits. HistRepair is intentionally not purged.
- Do not replace existing Unicode or Uniview: refuse startup instead, to avoid changing their conversion state. Reuse an existing Status without purging it; its pre-existing status settings remain outside our control.
- Cancel the initial browser or directory prompt, or cancel after all managed buffers have been closed, to end the session. If any managed buffer is open, cancellation keeps its save-back hooks alive. A failed initialization without open managed buffers also ends the session. Execute the main macro again to start a fresh session.
- Save and close all managed files before explicitly purging the main macro. Do not purge while managed buffers remain open. Normal editor abandonment also invokes cleanup.
- Regression test: start with no dependencies resident, execute UNICODEEDITTSE, cancel, inspect Purge Macro list; repeat after editing/saving/closing Greek text. Test preloaded Status and separately preloaded Unicode/Uniview; verify these are not purged. Test repeated execution, startup from custom menu, and Ctrl Z/Ctrl Y. Check the log for ownership and purge results. Windows compilation and runtime validation pending.


## Version 1.0.0.0.61 - Startup regression correction

Restore the version 59 WhenLoaded hook registration for the first session; retain version 60 ownership cleanup and Main reinitialization after cleanup. If automatic deferred dispatch fails, press CtrlAltShift F12 after the calling menu closes. Test first launch, cancellation, repeated launch and dependency purge on TSE 4.50.33. Runtime verification pending.

## Version 1.0.0.0.62 - Japanese IME diagnostic experiment

Based on tested 61. Japanese only: temporarily expose the native TSE caret
while the Japanese OSK is active, and log the focused window, ANSI/Unicode
window type, caret rectangle, IME context and IME open state. No input text
is logged. The existing Unicode visual caret remains active for comparison.
The original caret policy resumes on OSK close, layout change, or purge.
This is a diagnostic experiment, not yet a committed-text IME bridge.
No new external helper or separate input dialog is launched by this change.
Chinese and Korean paths are unchanged.

Settings: japaneseimeprobe=true; japanesenativecaret=true. Set the latter
to false for a comparison run with the previous caret behavior.

Test: restart TSE, compile *.s, open tests/files/japanese.txt, select Japanese
via Shift F12 if necessary, press Ctrl F12, select Hiragana mode (taskbar),
type nihon, Space, Enter. Note where composition appears and whether committed
text enters TSE. Close OSK, then purge UNICODEEDITTSE and verify cleanup.
Send the daily log and report whether the native caret or composition location
changed. Do not use valuable documents for the experimental test.

## Version 1.0.0.0.63 - Japanese activation and direct startup

Main opens the browser synchronously instead of queuing the startup shortcut. The existing font guard is retained; custom menu font changes after return may still need recovery. Japanese skips the elevated installer when a matching HKL is already available; a missing HKL still follows the prior installation path. With japaneseimeactivate=true, the diagnostic probe requests IME open and native full-shape Hiragana once when TSE has focus and SAL runs on the editor GUI thread. Conversion status is best effort. No composition result interception or ANSI-to-Unicode IME bridge is implemented. Do not hide the Windows composition window: doing so could lose input. CtrlAlt F12 remains the separate Unicode input fallback. Other languages unchanged.

Test: compile all four .s files, restart TSE, execute from the normal menu, confirm automatic browser opening and correct font, open japanese.txt, press Ctrl F12, check for unnecessary install dialog and A/IME mode, type nihon and convert with Space/Enter. Check activation log and whether text reaches TSE. Close OSK, verify prior layout, save/close files and purge macro; verify dependencies are gone. Windows compilation and runtime not verified here.

## Version 1.0.0.0.64 - Japanese IME result bridge (experimental)

Japanese only: retain version 63 startup, keyboard detection and activation.
Load the supplied 32-bit unicodeedittse_japaneseime.dll from the macro directory
only during a Japanese OSK session in a managed UTF buffer. It subclasses the
focused TSE window on its owning GUI thread and reads committed GCS_RESULTSTR
using ImmGetCompositionStringW. The result is delivered to the same staged
UTF-16 decoder used by Unicode clipboard paste, without accessing or changing
the Windows clipboard. Successfully captured results are not passed to the
ANSI default handler. Capture failure passes through the original handler.
Composition position is requested near the native caret via
ImmSetCompositionWindow. Windows/TSF can ignore the request; this release does
not implement full inline preedit rendering or suppress the default candidate UI.
A separate box may still appear. The bridge disarms on non-typing commands,
focus/buffer changes, OSK close, layout changes and session cleanup. Pending
text at a context change is discarded and logged instead of inserting into the
wrong file. If detach fails, the DLL is retained until editor exit rather than
unloading a live callback. No typed text is written to the log. The DLL is
32-bit x86 and built without a CRT; source and build instructions included.

INI: japaneseimebridge=true (default). Set false to use the previous behavior.
Keep japaneseimeprobe=true and japanesenativecaret=true for this experiment.
The bridge inserts committed text as a paste (insert semantics, even in overwrite
mode). Chinese and Korean activation code is unchanged. Normal clipboard import
still uses the same decoder and clipboard acquisition path; regression test it.

Install: close TSE, extract the complete ZIP into the macro directory including
the DLL, compile the four .s files with sc32 *.s, restart TSE. No extra editor,
installer or PowerShell is needed for the native bridge. Test only a disposable
Japanese file. Activate using Ctrl F12, type nihon, Space, Enter. Expect Japanese
text, not question marks. Check the log for bridge attached, caret placements,
capture failures, UTF16 units and insert result. Repeat with multiple commits,
Ctrl Z/Ctrl Y, Notepad clipboard paste, saving and reloading. Close OSK, save and
close managed files, purge UNICODEEDITTSE, and check dependency cleanup. Test
switching to an ordinary file and cancelling composition. If TSE behaves
unexpectedly, restart it and set japaneseimebridge=false or restore version 63.
Native DLL cross-compiled and PE import/export inspection passed; SAL compiler
and Windows runtime not available here. No claim of successful IME capture or
elimination of the separate composition box until tested on Windows.

## Version 1.0.0.0.65 - Korean IME experiment

Shared unicodeedittse_japaneseime.dll supports Japanese (0411) and Korean (0412). Korean uses native Hangul mode rather than Japanese full-shape mode. Existing HKL skips repeated installation. Chinese unchanged. Close TSE, extract the package, compile sc32 *.s, open tests/files/korean.txt, press Ctrl F12, select Hangul and type gksrmf (expected Hangul text: U+D55C U+AE00). Verify commit, save/reopen, Undo/Redo, and repeat Japanese tests. Check logs for korean IME bridge attached and committed. Korean IME may commit differently; runtime testing required.

The version 64 DLL filename is retained for version 65; the bridge now also supports Korean.

## Version 1.0.0.0.66 - Chinese IME experiment

Shared existing DLL filename retained. Chinese (Microsoft Pinyin, zh-CN) now uses the same committed UTF-16 bridge, native caret positioning and installed-layout detection as Japanese and Korean. Chinese requests native conversion mode without Japanese full-shape flags. Close TSE, extract the full package, compile sc32 *.s, open tests/files/chinese.txt, press Ctrl F12, select Chinese mode, type nihao and commit the candidate (U+4F60 U+597D). Check chinese IME bridge attached/committed logs, save/reload, Undo/Redo, and repeat Japanese/Korean regression tests. Chinese settings default true. Chinese runtime and SAL compilation not verified here.

## Version 1.0.0.0.67 - generic IME bridge filename

The shared Japanese/Korean/Chinese bridge is now unicodeedittse_ime.dll, with source unicodeedittse_ime.c and instructions unicodeedittse_ime_build.md. Historical filenames above apply only to earlier releases. Per-language INI options and BridgeControl export are unchanged. The native executable code is unchanged; only the embedded PE export module name was updated. Close TSE, extract into a clean directory, compile sc32 *.s, and retest all three languages. Physical-keyboard interruption remains unresolved; use the on-screen keyboard for the comparison test.

## Version 1.0.0.0.68 - Chinese repeated IME commits

Chinese short commits use direct token insertion without temporary buffers. Failed commits are not acknowledged; retries are throttled and blocked on location changes. Explicit context changes may still discard pending input; the log reports this. Temporary focus changes and common composition keys no longer intentionally detach the Chinese bridge. The DLL caches the rendered caret position for new Chinese compositions. Test repeated nihao candidate commits, physical/OSK switching, Backspace, Undo/Redo, save/reload and Japanese/Korean regression. Runtime and SAL compilation not verified here.

## Version 1.0.0.0.69 - IME diagnostics

Based on version 68. No native DLL changes; the supplied DLL and import library
are byte-for-byte identical to version 68. `imetrace=true` (default) together
with `log=true` enables state-transition, capture-count, insertion attempt,
acknowledgement, detachment-context and rendered-caret diagnostics. No new
logging of document text or committed characters. Set `imetrace=false` to
suppress the added detailed trace; existing diagnostics remain.

Insertion stages: 0 = macro did not set a stage; 10 = command entered but
validation not yet passed; 11 = validation passed / normal paste path.
Short Chinese path: 21 = browse mode; 22 = invalid position; 23 = empty or
line too long; 24 = InsertText attempted; 25 = multiline fallback;
26 = truncated surrogate; 27 = invalid low surrogate; 28 = isolated low
surrogate; 29 = unsupported control; 30 = token length fallback;
31 = missing terminator. A fallback stage remains visible if the normal
paste routine is then called. The insertion result is logged separately.

Test at least ten successive Pinyin commits and alternate physical and
on-screen keyboards. Check caret position, save/reopen, Undo/Redo, and
Japanese/Korean regression. Send the daily log if a commit fails.
SAL compilation and Windows runtime validation remain outstanding.

## Version 1.0.0.0.70 - IME virtual end-of-line insertion

Based on version 69. CurrChar() distinguishes _AT_EOL_ and _BEYOND_EOL_.
Short IME commits at virtual EOL are inserted from the stored EOL with the
missing ASCII spaces and encoded Unicode tokens in one InsertText call.
Japanese and Korean use this short path only at virtual EOL; ordinary
commits retain their previous path. Larger IME results use the staged
paste path with the space prefix added before the staged first line text.
A virtual multiline result with an empty first line is refused rather than
risk losing whitespace. Normal Windows clipboard paste is unchanged.
CR/LF handling and global whitespace settings are unchanged.
Trace records CurrChar and EOL gap; stage 32 is staged padding failure.
Deterministic stages 22, 23 and 32 block automatic Chinese retries.
The native DLL, import library and C source are unchanged.

Test on disposable Chinese text: use only the OSK, type nihao and click
candidate 1; click Space once, then type nihao and click candidate 1.
Repeat with two and five spaces, no spaces, and in the middle of a line.
Verify cursor, save/reopen, Undo/Redo, Japanese and Korean virtual EOL.
SAL compilation and Windows runtime verification remain necessary.

## Version 1.0.0.0.71 - Hindi Phonetic experiment

Based on working version 70. Adds Hindi (hi-IN, LANGID 0439),
Devanagari detection and F12 character lists, and the Microsoft Hindi
Phonetic input profile to the installer. Hindi is LTR. The shared x86
IME bridge is extended to Hindi and reuses the Chinese short commit,
retry and visual caret path, including virtual EOL spaces. No separate DLL.
Hindi leaves conversion flags under Windows control. If a traditional
Hindi layout is already installed, select Hindi Phonetic using Win+Space
before Ctrl F12; HKL alone cannot distinguish all profiles. If missing,
add Hindi Phonetic in Windows language options. Basic typing may need
a dictionary download. Test in Notepad first.
Experimental Uniscribe LTR shaping for Devanagari rows uses the existing
full-line analysis with RTL flag disabled. Selection, tabs and virtual
EOL may still use the ordinary renderer; editing remains codepoint-based,
not grapheme-cluster-aware. Complex shaping and IME compatibility need
Windows verification.

Test tests/files/hindi.txt, hindi_shaping.txt and the Hindi-named file.
Use Shift F12 to choose Hindi if auto detection is inconclusive, Ctrl F12
to start OSK, type namaste and select the intended Hindi candidate.
Repeat with spaces at EOL; test bharat, hindi, pani, save/reopen, Ctrl V,
Undo/Redo, cursor and combining marks. Retest Japanese, Korean, Chinese,
Arabic and Hebrew. Keep log=true and imetrace=true. Disable hindiimebridge
if necessary; version 70 is the fallback. Native DLL rebuilt, SAL and
Windows runtime tests pending.
Microsoft references:
https://learn.microsoft.com/en-us/globalization/input/hindi-ime
https://learn.microsoft.com/en-us/windows-hardware/manufacture/desktop/windows-language-pack-default-values

## Version 1.0.0.0.72 - Hindi installation diagnostics

Version 71 log confirms the Hindi Phonetic TIP was registered, but no final
Basic typing result was received. Registration is not dictionary readiness.
For Hindi only, the installer publishes a separate registration marker,
uses a visible elevated PowerShell servicing console with explicit query,
install and final state messages, and logs child PID and a 30-second heartbeat.
The parent holds a per-user/session mutex against concurrent version 72 Hindi
helpers; an older installer (including version 71) does not honor this lock.
Do not restart setup while an earlier servicing operation is active. The
editor remains asynchronous and does not kill a slow Windows servicing task.
The final status still requires successful capability verification. HKL alone
cannot distinguish Hindi Traditional from Hindi Phonetic. Select Hindi
Phonetic explicitly with Win+Space if necessary. No change to other languages,
DLL, C source, IME insertion or experimental shaping in this release.

Windows Settings > Time & language > Language & region > Hindi > Language
options: verify Hindi Phonetic is installed and Basic typing is Installed.
Microsoft says the Phonetic dictionary downloads through Windows Update.
Check from an elevated CMD/TCC session if needed:
DISM /Online /Get-CapabilityInfo /CapabilityName:Language.Basic~~~hi-IN~0.0.1.0
If Not Present and no servicing operation is active:
DISM /Online /Add-Capability /CapabilityName:Language.Basic~~~hi-IN~0.0.1.0
First test namaste in Notepad, selecting the Hindi candidate. Then open the
existing Hindi sample in TSE, select Hindi Phonetic and press Ctrl F12.
Inspect the daily log for registration, child PID, heartbeat, final result,
IME bridge attachment and committed UTF-16 units. Rendering width and cluster
navigation are separate issues still requiring testing. Version 70 is the
stable pre-Hindi fallback. SAL and Windows PowerShell runtime not verified.
Official reference:
https://support.microsoft.com/en-us/windows/hardware/input-devices/set-up-and-use-indic-phonetic-keyboards


## Version 1.0.0.0.73 - European language expansion

Adds Polish, Czech, Slovak, Serbian (Cyrillic and Latin), Croatian,
Lithuanian, Latvian, Estonian, Belarusian, Albanian, Bulgarian and Turkish.
The existing Shift F12 List/eList selector reads one language per numbered
INI key (language1 through language256, contiguous). No combined SAL string
is required. Old custom INIs using languages= remain readable; merge custom
entries into the new numbered list when upgrading. Default list is alphabetical.
Each new entry has F12 character chunks, Windows language tag and keyboard
LANGID; the installer uses Microsoft's documented default input profiles.
The existing Ctrl F12 confirmation and activation path remains unchanged.
Automatic language detection is heuristic: shared Latin or Cyrillic letters
can be ambiguous. Select the language manually if needed, especially for
Serbian Latin/Croatian and short Bulgarian/Belarusian samples.
New UTF-8 CRLF samples in tests/files cover both Serbian scripts, upper/lower
case alphabets and long lines. Hindi code and DLL remain unchanged; Hindi
servicing troubleshooting is frozen. No additional elevated capability
installation is introduced for the new European languages.
Compile sc32 *.s; Windows SAL and keyboard input testing are pending.
Test Shift F12, F12, Ctrl F12, both keyboard types, save/reopen and Undo/Redo.
Check native ANSI keyboard conversion for characters outside CP1252.
Reference: https://learn.microsoft.com/en-us/windows-hardware/manufacture/desktop/default-input-locales-for-windows-language-packs


## Version 1.0.0.0.74 - IME DLL import correction

Version 71 through 73 shipped a DLL with 13 decorated Win32 import names.
Normalize these PE import names to the undecorated exports used in version 70.
Native executable code, BridgeControl ABI and Hindi eligibility are unchanged.
SAL now logs LoadLibraryExA, GetProcAddress and attachment separately.
Close all TSE instances before replacing the DLL; compile sc32 *.s and restart.
Test Hindi namaste, candidate selection, repeated commits and EOL spaces;
retest Japanese, Korean and Chinese. Hindi may require TSF beyond IMM;
candidate positioning and complex shaping remain unverified. No installer changes.
PE inspection and ZIP integrity checked; Windows runtime and SAL compile pending.

1.0.0.0.88: Urdu-only default returns to 10 points and Tahoma, with negative GDI glyph-height sizing based on the editor height minus internal leading, natural width and existing baseline alignment. Urdu Typesetting remains an optional INI face. Logs include ascent, descent and internal leading (font metrics, not actual glyph ink bounds). Manual size changes and restoration retained. All DLLs and other language paths unchanged. Compile all six SAL sources; Windows rendering and compilation pending.


1.0.0.0.89: Exact existing filenames entered at the initial Ask, F2 or the F3 history confirmation open immediately through the existing guarded Unicode working-copy loader; no browser selection is required. Directory inputs and wildcard filters retain normal browsing, including directories for navigation. Missing literal paths warn instead of displaying a misleading directory-only list; no new file is created. After a successful direct open, CtrlAlt G browses the containing directory with an unrestricted mask, starting at its first row. The displayed browser version is now 1.0.0.0.89. Language logic, rendering, all DLLs, settings and dependency handling are unchanged. Recompile all six SAL sources. Windows SAL compilation and runtime testing pending.


1.0.0.0.90: A missing literal filename in an existing accessible directory now prompts for explicit Y/Yes confirmation (default N; Escape cancels). The native CREATE_NEW operation creates a BOM-only UTF-8 file (EF BB BF) without ever overwriting an existing file, including a competing creation. No parent directories are created. A failed initialization warns that a partial new file may remain; it is not opened automatically. Successful creation enters the existing exact-filename working-copy, encoding, save-back, and OSK path. Ctrl N while the UnicodeEditTSE session is active prompts specifically for a new Unicode filename, prefilled with the last browsed directory when representable (otherwise the current directory or blank); existing files, directories and wildcard inputs are refused. Native Ctrl N is restored at session cleanup. Existing files, directory/wildcard browsing, Consolas initialization, language support, paste implementation, settings and DLLs are unchanged. Compile all six SAL sources with sc32 *.s; Windows compiler/GUI validation pending.


1.0.0.0.91: SAL error 2332 (Macro too long) in version 90. Move native path prompt, path normalization, F3 history list, Ctrl N prefill, confirmation and CREATE_NEW UTF-8 BOM creation to the separate synchronous unicodeedittse_open.s macro. The main macro retains the browser allocation, list drawing, INI/history persistence, font verification before and after the helper, existing guarded file loading, editing, rendering, save-back and keyboard paths. The helper borrows browser memory only during ExecMacro; it has no hooks or key bindings, and is purged after use if loaded by the main macro. Its path/mask result is accepted only after the font check; on failure the previous browser directory is restored. A successfully created blank file may remain if later font recovery or loading fails. For additional compiled-size headroom, move the existing Shift F12 language list construction and selection into unicodeedittse_language.s; keep the managed-buffer guard and native cursor restoration in the main macro. All version 90 behavior, including Ctrl N (new filename only), no overwrite, confirmation, and automatic Consolas, is retained. Compile all seven SAL sources with sc32 *.s; no DLL changes. Native SAL compilation and Windows runtime validation pending.


1.0.0.0.92: Replace the ANSI path Ask with a native Windows Forms Unicode browser, with a large editable filename/directory/wildcard field above the directory and file list. Unicode typing, IME (Win+Space), clipboard paste, visible history drop-down, double-click navigation, Parent, Refresh, F2, F3, F5 and Cancel. Enter/Open accepts an existing file or navigates a directory/wildcard; a missing literal filename requires confirmation (default No), then CREATE_NEW writes only the UTF-8 BOM. Ctrl N opens the same browser in new-file-only mode; CtrlAlt G returns to the last directory. The Unicode history is stored as UTF-8 JSON beside the macros (unicodeedittse_pathhistory.json, generated at runtime); old ANSI directory INI setting is only a fallback initial value. The PowerShell 5.1 browser exchanges bounded UTF-16 directory and filename buffers via a unique temporary file, with no ANSI filename conversion or clipboard-based handoff. The existing managed-file loader, renderer, save-back, OSK and language support are unchanged. Windows PowerShell 5.1 with Windows Forms is required; no new DLL. The main macro is shorter than version 91. Compile all seven SAL sources, keep the new PS1 beside the macros, and execute only unicodeedittse.mac. SAL compilation, PowerShell runtime and Windows GUI testing remain pending.
