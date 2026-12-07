# UNICODEEDITTSE 1.0.0.0.84 - mathematical Unicode keyboard

## Version 1.0.0.0.84

Urdu defaults to the dedicated direct Unicode keyboard (mode 6), including Urdu letters, marks, digits and punctuation. Ctrl F12 or onscreenkeyboardload=true opens the palette. Set urdunativekeyboard=true to retain the native Windows layout. Existing modes 1-5 and RTL rendering unchanged. Physical keyboard remains available; custom keyboard does not change Windows layout. Compile all six SAL sources. Windows testing required.

## Version 1.0.0.0.82

Latin now opens a dedicated non-activating Unicode palette (mode 5) via Ctrl F12 or automatic OSK loading. The first page prioritizes the sixteen macron and ligature characters. Ordinary letters, numbers and punctuation remain available on the physical keyboard; the palette also includes ordinary characters on its pages. F12 Latin-specific characters and the two Latin examples are simplified. General Unicode selection still supports other accents. Existing palette modes 1-4, rendering, macro cleanup, and original IME and Romanian DLLs are unchanged. Compile all six SAL sources with `sc32 *.s`. Native x86 palette DLL rebuilt with Clang/LLD; SAL compilation and Windows runtime testing remain pending.


## Version 1.0.0.0.80

Thai, Vietnamese and mathematics rendering now requests negative GDI character height based on the current editor point size and DC DPI, instead of positive cell height. Hindi is unchanged. Custom palette placement uses the editor monitor work area and sizes cells to fit. Session-owned palette macro is closed and purged before the Unicode converter. A limited direct font recovery fallback applies when the palette is active and queued recovery fails. Vietnamese defaults to the direct Unicode palette (including ASCII letters and accented forms); set `vietnamesenativekeyboard=true` to try the native Windows layout. Telex/VNI composition is still not implemented or verified. The Romanian and CJK/Hindi DLLs are unchanged. Recompile all six SAL sources. Windows runtime and SAL compilation remain untested.


Native x86 C DLL, no C runtime, non-activating owned palette. Uses PaletteControl (WNDPROC ABI) and an acknowledged one-scalar UTF-16 queue. The SAL helper polls on idle and uses the existing direct Unicode insertion macro. No global keyboard hooks or simulated ANSI keys. Mouse clicks require TSE to be the foreground editor. Page buttons change symbol pages; Space inserts a space. Close with the window X or CtrlShift F12 in TSE. No clipboard changes.

Compile SAL: sc32 *.s (six files). The included DLL was cross-compiled using Clang and LLD for i686-pc-windows-msvc. Native Microsoft x86 build alternative (not tested):

```bat
cl /nologo /c /O2 /GS- /Zl unicodeedittse_math.c
link /nologo /DLL /NOENTRY /NODEFAULTLIB /MACHINE:X86 /OUT:unicodeedittse_math.dll /EXPORT:PaletteControl=_PaletteControl@16 unicodeedittse_math.obj kernel32.lib user32.lib gdi32.lib
```

Windows runtime testing is required. The palette uses fixed-size cells and a single pending character; very rapid clicks before the editor polls may be ignored. Text is inserted, not an equation layout or a replacement for the native editor keyboard. Mathematical supplementary glyph coverage depends on installed fonts and Uniscribe. Backspace and Enter remain TSE commands. Esperanto has clickable letters, not automatic X-system conversion in this version. Vietnamese native standard keyboard is configured; Telex/VNI composition is not verified. CtrlAltShift F11 opens a direct Unicode fallback palette for Thai/Vietnamese.
