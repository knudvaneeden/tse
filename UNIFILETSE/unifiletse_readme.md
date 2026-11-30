# UNIFILETSE 1.0.0.0.8

Windows GUI TSE 4.50.33 (32-bit). Unicode filename browser, loader and save-back editor; no Explorer, shell, external helper or custom DLL. Version 3 was reported displaying Unicode filenames successfully.

## Version 1.0.0.0.8

- Enter on a file (or click the selected file again) copies it with CopyFileW into an ASCII-accessible temporary filename and opens the copy using EditThisFile. A simple ASCII extension is retained where possible.
- The full original UTF-16LE path, including terminating NUL, is stored in a separate `.uforig` identity file beside the working copy. A buffer string records the sidecar path. Neither filename conversion to ANSI nor a Windows short name is required for the source.
- CtrlAlt G returns to the last successfully opened directory/filter, with selection and scroll position restored by index where possible. The list is refreshed. Run the macro normally for a fresh path prompt.
- Ctrl S saves the working copy and the AFTER_FILE_SAVE hook then stages and replaces the original Unicode file. A private `.ufbase` snapshot is required for byte comparison; if the original changed externally, saving is refused. A small race remains between the final comparison and replacement. Save As to a new Unicode filename is not implemented.
- Working copies and identity files are intentionally retained on disk, including after closing TSE, to avoid discarding edits. Do not remove them until you have recovered any needed edits. Reopening the exact same original path selects its existing loaded working buffer where possible. After closing that buffer, reopening makes a new copy. Live associations are lost if the macro is purged or TSE exits; sidecars are recovery information, not automatic save authorization.
- The temporary directory must be ASCII-accessible and writable. Copy failures are reported without opening a wrong filename. The copy may remain if identity registration or opening fails. Windows long-path support is subject to OS/API configuration.
- CtrlAlt G is installed while the macro is loaded and may conflict with other macros using that key. Purging UNIFILETSE disables its key definition. Keep the macro loaded to use the return shortcut.
- The TSE native title bar shows the temporary filename, not the original Unicode name. Unicode rendering is provided in the browser. File content encoding remains subject to ordinary TSE behavior.

## Installation

Extract the archive into an ANSI-accessible directory and keep all source includes and the INI beside the macro. Compile `sc32 unifiletse.s` and execute `unifiletse.mac` from within TSE. No autoload is needed; retain the loaded macro for the return shortcut.

## Startup and navigation

An Ask dialog opens at startup. Enter a directory, a filename, or a filename wildcard, for example `C:\test\unicode`, `C:\test\unicode\*.txt`, or `C:\test\unicode\plain.txt`. Blank uses the current Windows working directory. Relative input is relative to that working directory, not the currently browsed directory. A filename or wildcard filters the listing, not opens a file. Directories remain visible even with a filter. F2 reopens the input. The initial text is configured by `directory` in the INI. Paths entered via Ask are limited to SAL ANSI; names found by enumeration and directory navigation remain UTF-16.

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

Compile and try startup input, F2, typing `pair`, Tab, Backspace, mouse selection, entering `nested-中文`, and right-click exit. Try `*.txt` and a directory with more than 10,000 entries. Also open `pair-a.txt`, `pair-ă.txt`, `pair-α.txt`, `中文.txt`, `empty-中文.txt`, and `nested-中文/inside-ă.txt`; verify the expected file number or empty contents. Edit a working copy, press Ctrl S, and verify that the exact original Unicode file has changed and similarly named files remain untouched. Repeat the save. Modify the original externally, then verify save-back is refused and the working copy retained. Test backup=false (no original-directory backup) and backup=true (original filename plus unique .uf-PID-tick.bak suffix). Press CtrlAlt G and open another file; verify that both buffers remain accessible. The SAL compiler and Windows GUI are unavailable in the development environment, so this release has not been compiled or run here.

## Credits

Native Unicode API and drawing techniques informed by Carlo Hogeveen's Unibrowse, Uniview and UniExplorer (eCarlo.nl/tse), plus the supplied UniExplorer compatibility version 19. Test data from compatibility version 19. New browser implementation: OpenAI ChatGPT GPT-6.2, 2026-11-30.

## Version 1.0.0.0.8

The startup and F2 path prompts use the existing TSE `_EDIT_HISTORY_` history list. No new named history is allocated. History is shared with the native Edit prompt.

The path prompts deliberately use Ask(), not AskFilename(). Native Tab filename completion is not used in the path prompts, so Unicode navigation remains under the control of the Unicode browser. Tab inside the browser still selects the next incremental-search match.
