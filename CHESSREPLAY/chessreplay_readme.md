# chessreplay
Version: 1.0.0.0.5
Date: 2026-12-22

## Installation

1. Unzip the package into a working directory.
2. Run `build.bat`, or compile from your usual TSE SAL command line:
   ```bat
   sc32 chessreplay.s
   ```
   If necessary, edit the SC32 variable at the top of build.bat to specify the
   full path of your sc32.exe.
3. Put the resulting chessreplay.mac and chessreplay.ini together in your TSE macro search directory. If an earlier macro is loaded, purge/reload it or restart TSE.
4. Open byrne-fischer-1956.pgn in TSE.
5. Use Macro > Execute Macro, and enter chessreplay.
6. Press Right repeatedly to advance through the game.

The macro reads the entire current buffer (including unsaved text); it does
not edit that buffer or write anything to disk. It restores the source cursor
position before displaying the board. The position history is held in a private
temporary system buffer and abandoned on normal exit.

## Controls

| Key | Action |
|---|---|
| Right, Down, Spacebar, Enter | Next half-move |
| Left, Up, Backspace | Previous half-move |
| Home | Initial position |
| End | Last successfully parsed move |
| PgUp / PgDn | Move backward / forward 10 half-moves |
| F | Flip board (White or Black at bottom) |
| Esc / Q | Close board |

Green highlights the origin of the last move; gold highlights its destination.
These are TSE palette colors and may differ with your own editor color table.
## Display configuration

The default is Unicode chess figurines (U+2654 through U+265F), drawn by
Windows GDI rather than TSE's ordinary ANSI/OEM text display. SAL supplies
the UTF-16 code unit directly to DrawTextW via the Windows system DLLs.
The actual board is displayed as an in-process bitmap overlay over the
usual board area, preserving TSE's original font and keyboard controls.

```ini
[chessreplay]
pieceStyle=unicode
unicodeFont=Segoe UI Symbol
```

| pieceStyle | Display |
|---|---|
| unicode | Unicode figurines rendered by Windows GDI (default) |
| artwork | Version 1.0.0.0.3 filled OEM pixel art |
| outlines | Version 1.0.0.0.2 plain ASCII artwork |
| characters | Version 1.0.0.0.1 letter-based pieces |

Unknown or missing settings default to Unicode. The setting is read when
the macro starts. No recompilation is needed to switch styles. Keep the
INI beside the MAC in the TSE macro search directory.

Unicode display requires Windows GUI TSE (g32.exe), its normal system DLLs
user32.dll and gdi32.dll, and a font containing all twelve chess glyphs.
Segoe UI Symbol is the preferred font; DejaVu Sans is also tried if available.
The INI changes only the board font, not the editor font. No additional
compiled DLL or external process needs to be installed. If initialisation
or drawing fails, the macro shows the existing pixel-art board instead and
displays the reason in the side panel. A 6x2 board uses outline art if
the pixel-art fallback is needed.

In Unicode mode the board uses cream and sage green squares, a pale green
origin highlight and gold destination highlight. The glyphs themselves are
dark: the standard Unicode White forms are outlined while Black forms are
filled. The exact glyph shapes depend on the selected Windows font.

Artwork mode retains the previous OEM half-block renderer, and the original
TSE palette, without using Unicode.

| Window size | Artwork cells | Pixel resolution | Character cells |
|---|---|---|---|
| 78 columns x 24 rows | 6 x 2 | Plain ASCII outline fallback | 6 x 2 |
| 78 columns x 32 rows | 6 x 3 | 6 x 6 | 6 x 3 |
| 94 columns x 40 rows or larger | 8 x 4 | 8 x 8 | 6 x 3 |

- unicode-preview.png is an illustrative preview using DejaVu Sans (not a TSE
  screenshot or the exact Windows font).
- artwork-preview.png and artwork-preview.txt document the pixel mode.

## Input

Open a PGN file or a plain text file containing SAN (Standard Algebraic
Notation) in the editor and execute the macro. For example:

```pgn
1. e4 e5 2. Nf3 Nc6 3. Bb5 a6 *
```

Also works with move numbers joined to moves (e.g. 1.e4) and PGN headers,
brace and semicolon comments, numeric annotation glyphs and parenthesized
variations. The viewer follows the main line only. It stops after the first
game result, or the next game's header.

Supported chess mechanics: standard piece movement, captures, disambiguation
(e.g. Nbd7, R1e2), king safety, kingside and queenside castling, en passant,
and pawn promotion including underpromotion (e.g. b8=N). Check/mate and
annotation suffixes are accepted but their correctness is not verified.
An unresolved or illegal move stops parsing with a warning and allows replay of
the valid prefix. This is a replay viewer, not a chess engine or complete PGN
validator. Custom FEN starting positions, Chess960, Unicode figurine notation,
and variation navigation are not supported. Use an ASCII or UTF-8-without-BOM
PGN with ASCII SAN moves; player names are shown in TSE's current code page.

## Samples

- byrne-fischer-1956.pgn: Donald Byrne vs Robert James (Bobby) Fischer,
  New York, 17 October 1956. The Game of the Century. 41 full moves,
  82 half-moves, result 0-1. The final black move is Rc2#.
  The historical score is public factual game data and was checked against
  https://www.bobbychess.com/en/games/byrne-fischer-1956-game-of-the-century/
  and https://www.chessmet.com/master-games/byrne-fischer-1956 .
- en-passant-and-castle.pgn: 14 half-moves, comments and ignored variations,
  en passant on move 3, White and Black castling.
- promotion-test.san: 10 half-moves, White and Black promotion by capture.

## Tests

The move-resolution and PGN parsing logic were mechanically translated to
Python for behavioral verification: all three examples parsed to the expected
half-move counts, and tests for illegal moves, king safety, illegal castling,
custom FEN rejection and a short checkmate passed. Native compilation and
popup rendering require the Windows TSE SAL compiler/editor, which were not
available in the creation environment. Please compile and test with your
TSE Pro 4.50.33 installation. The Unicode bridge calls Windows system DLLs directly and requires runtime
testing in GUI TSE. No custom Unicode DLL, external engine, Python installation
or internet connection is required. Previous ASCII modes remain available.

SAL API reference consulted:
https://ecarlo.nl/tse/files/TseHelp.html

## HISTORY

- 1.0.0.0.5: explicitly initialise both 16-byte RECT buffers before taking
  their addresses to resolve SAL Compiler Error 2224.
- 1.0.0.0.4: default Unicode chess figurines using Windows GDI, configurable
  Unicode font, cream/green palette and automatic pixel-art fallback. All
  previous display styles and replay behavior preserved.
- 1.0.0.0.3: filled pixel-art silhouettes using OEM half-block rendering; 6x6
  and 8x8 masks, plain ASCII outline fallback and original character mode.
  Chess engine, PGN/SAN parser and game navigation unchanged.
- 1.0.0.0.2: dedicated ASCII silhouettes by default; optional original character
  display via chessreplay.ini; adaptive larger artwork cells. Chess engine and
  PGN/SAN parser unchanged.
- First release: native SAL PGN/SAN replay, colored board and move
  highlights, position history, flip board, special chess moves and examples.
