# SEARCHHELPTSE

Version: 1.0.0.0.8  
Date and time: 2026-11-28 Europe/Amsterdam  
Author: GPT-6 (OpenAI)

SEARCHHELPTSE searches one or more text files on disk for a TSE search expression and shows matching lines in a results buffer. The package includes `tsehelp.si`, a text copy of TSE Professional's internal help screens. Press Enter or left click on a result to open its source file at the matching line and column. Right click or Escape exits the results viewer. After opening a hit, press **Ctrl+Alt+Shift+H** to reopen the last results list without searching again. Keep the compiled macro loaded in TSE so its key assignment remains active. You can also execute `searchhelptse` again to reopen the results; execute `searchhelptse new` to begin another search. The public procedure `PROCShowResults` can be called from a custom TSE key assignment.

## Install and run

1. Extract all files to one directory. Keep `searchhelptse.s`, `searchhelptse.ini`, and `tsehelp.si` together.
2. From that directory, compile `searchhelptse.s` with your TSE SAL compiler, for example `sc32 searchhelptse.s`.
3. Run the compiled macro in TSE (or run the source through TSE's macro compilation facility).
4. Enter a search string, search options, and one or more disk filenames separated by semicolons. A configured full or relative path is checked as entered. For each relative entry (including a bare filename such as `tsehelp.si`), the macro also checks the directory of `CurrMacroFilename()` and TSE's current directory. A missing file produces an error message and stops the search.
5. Browse the results using normal TSE navigation. Press Enter or left click to open a hit; right click or Escape exits. From an opened source, right click or Ctrl+Alt+Shift+H returns to the same result row.

## Configuration

Edit `searchhelptse.ini` to supply initial values for the three Ask prompts. Each prompt can still be changed when the macro runs:

```ini
[searchhelptse]
searchstring=
searchoptions=ix
searchlocations=tsehelp.si
silent=false
```

`i` ignores case and `x` enables TSE regular expressions. You can also use `w` for whole words, `^` for line starts, or `$` for line ends. Options that change the search scope or direction (`a`, `b`, `g`, `l`, `v`, `c`, `+`) are rejected because the macro controls the file traversal and its own picklist. `silent=false` shows the introductory Warn box; `silent=true` hides it. Errors may still show a Warn box.

Example file list: `tsehelp.si;C:\\docs\\other-help.txt`. Unreadable files are counted in a warning after the list closes. A result displays the source filename, line, column, the exact found text in square brackets (up to 80 characters), and a source preview. Both the bracketed found text and the corresponding occurrence in the source preview are colored with TSE HiLiteAttr while viewing results. The full source file is opened when selected.

Running the macro again reopens the previous results. Running it with `new` starts a new search and replaces the previous results. The macro does not modify the searched files.

The earlier Ctrl+Alt+H assignment conflicted with a clipboard command in TSE and has been removed.

The viewer uses scoped mouse assignments while active, leaving the normal editor mouse assignments in place after it exits. Use `PROCMacroRunKeep("searchhelptse.mac")` in a launcher so the compiled macro and its retained results remain available; purging the macro discards them.

