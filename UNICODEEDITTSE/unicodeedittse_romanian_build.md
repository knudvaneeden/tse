# UNICODEEDITTSE 1.0.0.0.78 - Romanian bridge

Separate x86 DLL; BridgeControl ABI unchanged. Uses thread-local WH_GETMESSAGE and ToUnicodeEx, plus the prior direct Unicode subclass. No global keyboard hooks. Captures only U+0218..U+021B with Romanian active in the focused editor. Runtime unverified.

Build from x86 Visual Studio Native Tools prompt:

```bat
cl /nologo /c /O2 /GS- /Zl unicodeedittse_romanian.c
link /nologo /DLL /NOENTRY /NODEFAULTLIB /MACHINE:X86 /OUT:unicodeedittse_romanian.dll /EXPORT:BridgeControl=_BridgeControl@16 unicodeedittse_romanian.obj kernel32.lib user32.lib comctl32.lib
```

Packaged DLL built using Clang/LLD x86 COFF, with import names normalized to Windows API exports. Windows testing pending.
