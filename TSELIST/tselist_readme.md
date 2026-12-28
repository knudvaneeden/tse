# TSELIST 1.0.0.0.4

2026-12-28 - experimental source release, inspired by Vernon D. Buerg's LIST.
Target: TSE Pro 4.50.33, Windows 11 Professional.

## Installation

1. Extract the ZIP into a separate directory.
2. Run `build.bat F:\WORDPROC\tse32_v45033\sc32.exe` (or edit the default compiler path).
3. If compilation succeeds, copy tselist.mac and tselist.ini into the editor's mac directory.
4. Execute `tselist` using TSE's Macro Execute command. The directory browser opens immediately; select [P] to enter a wildcard or filename.

## Operation

The native SAL List dialog displays directories and files. Select an entry with Enter. Escape leaves the list. In the viewer, Enter opens a command prompt: X toggles hex/text, F searches forward, B searches backward, E explicitly opens the original for editing, Q returns. The viewer reads through a read-only file handle into a temporary buffer; it does not intentionally save the original. Search in hex mode searches rendered rows, not raw bytes.

Examples in Macro Execute: `tselist *.s`, `tselist test.exe`, `tselist /hex test.exe`. The BAT launcher currently starts TSE only; it does not pass macro arguments. The INI is read from the TSE mac directory. maxhexrows caps generated hex rows (16 bytes each); default 65536, or 1 MiB. hexdefault=1 starts in hex mode.

## Limitations and test status

This is an uncompiled prototype, not a verified Windows release. SAL compiler compatibility, temporary-buffer cleanup, search behavior, path handling and mouse behavior need testing. Text is loaded into memory, not streamed; use small disposable test files first. No Unicode rendering or Unicode filename bridge, 64-bit offsets, archive viewing, recursive search, raw hex search, split-screen, bookmarks, clipboard export, ruler, wrapping, sorting, dedicated right-click handling, or persistent directory settings yet. Native List behavior supplies ordinary navigation; exact DOS LIST shortcuts are not implemented. Directory navigation returns directly to the browser. No compiled MAC is supplied. The original LIST source is not included.

## Smoke tests

Compile first. Test a small ASCII file, an empty file, a binary file containing NUL bytes, wildcard listing, parent navigation, search, Escape, and explicit Edit. Check that the original file bytes and current directory remain unchanged. Report compiler diagnostics before using important files.

## HISTORY

Initial native SAL prototype and package.

Version 1.0.0.0.2: Supply required buffer names to both CreateBuffer calls. SC32 compilation not verified.

Version 1.0.0.0.3: Explicitly initialize bytesS before fRead to address SC32 diagnostics 1101 and 2224. Compilation not verified.

Version 1.0.0.0.4: Exclude wildcard specifications from literal file opening, open directory browser immediately, and add a change-path entry. SC32 and runtime tests pending.
