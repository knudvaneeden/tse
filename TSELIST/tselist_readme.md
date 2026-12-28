# TSELIST 1.0.0.0.14

2026-12-28 - experimental source release, inspired by Vernon D. Buerg's LIST.
Target: TSE Pro 4.50.33, Windows 11 Professional.

## Acknowledgement

Dedicated to the memory of Vernon D. Buerg, creator of LIST.COM, and his contribution to the personal computing community.

## Installation

1. Extract the ZIP into a separate directory.
2. Run `build.bat F:\WORDPROC\tse32_v45033\sc32.exe` (or edit the default compiler path).
3. If compilation succeeds, copy tselist.mac and tselist.ini into the editor's mac directory.
4. Execute `tselist` using TSE's Macro Execute command. The directory browser opens immediately; press Alt P to enter a wildcard or filename.

## Operation

The native SAL List dialog displays directories and files. Select an entry with Enter. Escape leaves the list. In the viewer, Enter or F1 opens the interactive keyboard assignments list. Directory keys: Alt P changes path, Alt CursorUp or Alt B goes to parent; ordinary letters and Backspace are reserved for native speed search. Directory/file markers follow names. Direct viewer keys: X toggle, T text, H hex, B binary, A decimal ASCII, F find, Shift F backward, Ctrl L repeat, Alt H toggle highlighting, G displayed line, E edit, F5 refresh, Alt X exit, Esc/right mouse return. The viewer reads through a read-only file handle into a temporary buffer; it does not intentionally save the original. Search in hex mode searches rendered rows, not raw bytes.

Examples in Macro Execute: `tselist *.s`, `tselist test.exe`, `tselist /hex test.exe`. The BAT launcher currently starts TSE only; it does not pass macro arguments. The INI is read from the TSE mac directory. maxhexrows caps generated hex rows (16 bytes each); default 65536, or 1 MiB. hexdefault=1 starts in hex mode.

## Search highlighting

F / Shift F search displayed text; Ctrl L repeats. Alt H toggles highlighting. The viewer uses a temporary before-getkey hook to recolor visible case-insensitive matches using GetStrXY and PutAttrXY. No file or buffer text is changed. INI [Search]: highlight=1, highlightforeground=12, highlightbackground=14. Only fully visible matches on a single screen row are colored; binary modes search rendered text, not raw bytes. Popup coordinates and repaint timing require Windows testing.

## Limitations and test status

This is an uncompiled prototype, not a verified Windows release. SAL compiler compatibility, temporary-buffer cleanup, search behavior, path handling and mouse behavior need testing. Text is loaded into memory, not streamed; use small disposable test files first. No Unicode rendering or Unicode filename bridge, 64-bit offsets, archive viewing, recursive search, raw hex search, split-screen, bookmarks, clipboard export, ruler, wrapping, sorting, or persistent directory settings yet. Native List behavior supplies ordinary navigation; exact DOS LIST shortcuts are not implemented; direct keys use temporary list keydefs. Directory navigation returns directly to the browser. No compiled MAC is supplied. The original LIST source is not included.

## Smoke tests

Compile first. Test a small ASCII file, an empty file, a binary file containing NUL bytes, wildcard listing, parent navigation, search, Escape, and explicit Edit. Check that the original file bytes and current directory remain unchanged. Report compiler diagnostics before using important files.

## HISTORY

Initial native SAL prototype and package.

Version 1.0.0.0.2: Supply required buffer names to both CreateBuffer calls. SC32 compilation not verified.

Version 1.0.0.0.3: Explicitly initialize bytesS before fRead to address SC32 diagnostics 1101 and 2224. Compilation not verified.

Version 1.0.0.0.4: Exclude wildcard specifications from literal file opening, open directory browser immediately, and add a change-path entry. SC32 and runtime tests pending.

Version 1.0.0.0.5: Direct viewer keys, interactive F1 menu, binary and decimal ASCII modes, footer and configurable colors (foreground=15, background=1). Color and key hook behavior require Windows testing. Text-to-byte position mapping is not implemented: switching to/from text retains displayed line number only. Binary/hex/ASCII switches approximate the same byte row. Unicode, wrap, ruler, next/previous file and other advanced commands are deferred.

Version 1.0.0.0.6: Expanded context-specific native ListFooter reminders, configurable yellow help/footer text, contrasting selection, direct P and Backspace directory commands and corresponding F1 actions. Native ListFooter is a single line; wrapping and width adaptation are not implemented. Compile and verify footer visibility, colors and keys on Windows.

Version 1.0.0.0.7: Capture the selected directory/file on Enter before closing List(); remove pseudo path/help rows. Only the P command opens the path prompt (also available from F1). Windows runtime verification pending.

Version 1.0.0.0.8: Restore native List Enter selection; shortcut handlers queue Enter rather than calling the editing CReturn command. Right mouse queues Escape. Compile and runtime verification pending.

Version 1.0.0.0.11: Restore parent navigation using Alt CursorUp; retain Alt B as an alternative. Compilation pending.

Version 1.0.0.0.10: Replace unsupported Alt Up binding with Alt B for parent directory. Compilation pending.

Version 1.0.0.0.9: Reserve ordinary letters and Backspace for native directory speed search; use Alt P and Alt Up for path and parent. Move type markers to end of names. Windows testing pending.

Version 1.0.0.0.12: Maximum contrast defaults: bright white (15) on black (0), yellow footer (14), inverse selection. Set background=1 in tselist.ini to restore dark blue. SAL fallback and invalid background handling now use black. Windows compilation and visual testing pending.

Version 1.0.0.0.13: Default black text (0) on bright white (15), black footer (0), black selection text (0) on bright cyan (11). All five colors configurable in [Colors] via foreground, background, footerforeground, selectedforeground and selectedbackground. Background validation now permits 0 through 15. Replace the old INI to activate new defaults. Windows compilation and visual testing pending; native List footer rendering and bright backgrounds depend on TSE.

Version 1.0.0.0.14: Add experimental visible search highlighting and Alt H toggle; retain version 13 directory behavior and colors.
