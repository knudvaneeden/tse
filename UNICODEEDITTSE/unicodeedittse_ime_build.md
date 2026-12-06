# UNICODEEDITTSE 1.0.0.0.77 - native Japanese/Korean/Chinese IME bridge build

The supplied DLL is x86 (32-bit), matching g32.exe. Source is
`unicodeedittse_ime.c`. No separate runtime or external process is used.
The supplied DLL was cross-compiled with Clang and LLD; the PE import names
were normalized to the undecorated Windows API exports and inspected with
objdump. Version 68 adds operation 7 to cache the rendered Chinese caret position for new compositions. Japanese and Korean use the previous native caret path. Runtime testing is still required.

To rebuild on Windows from an x86 Native Tools Command Prompt for Visual Studio
with the Windows SDK installed, run the following in the package directory:

```bat
cl /nologo /c /O2 /GS- /Zl unicodeedittse_ime.c /Fo:unicodeedittse_ime.obj
link /nologo /DLL /NOENTRY /NODEFAULTLIB /MACHINE:X86 /OUT:unicodeedittse_ime.dll /EXPORT:BridgeControl=_BridgeControl@16 unicodeedittse_ime.obj kernel32.lib user32.lib imm32.lib comctl32.lib
```

This Windows build command is provided for reproducibility, not tested here.
The included DLL is loaded by absolute package path with restricted DLL search
flags. The SAL macro invokes the exported WNDPROC-compatible control routine
with private messages; it never calls SAL from within the native subclass.
The DLL does not access the clipboard or write files. Only committed UTF-16
results for the focused Japanese, Korean or Chinese editor window are buffered. The SAL layer
checks the managed buffer identity before insertion. This is an experimental
IMM compatibility path, not a full TSF text store or integrated preedit UI.

Version 69 reuses the unchanged version 68 native DLL and C source.

Version 71 adds Hindi (0439) to the same IMM bridge and visual caret path.
Windows Hindi Phonetic may use TSF instead of compatible IMM messages;
runtime tests are required. No extra DLL or export was added.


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
