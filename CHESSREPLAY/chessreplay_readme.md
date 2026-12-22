Chess Replay 1.0.0.0.17 - detailed pieces, move panel and Save PGN

Computer-play pieces retain their contrasting white/black bodies with thin
borders, now with subtle shading, base rings, curved pawn/knight outlines,
and small rook, crown and bishop details. Board colors remain unchanged.

The playing board has a right-side move panel, with numbered White/Black
SAN moves, automatic scrolling and a result indicator. It works against
Stockfish and the basic locally installed opponent. The basic-opponent
startup choices now explicitly say "Play basic locally installed opponent".

Click Save PGN or press Ctrl+S to choose a .pgn filename. The default folder
is SAVEDGAMES beside the program; change savedGamesDirectory in the INI to
use another relative or absolute directory. Saves use a timestamp filename
and ask before overwriting an existing file. Saving captures the completed
moves at the time Save PGN is invoked, even if an engine reply arrives while
the file picker is open. Games can be saved before or after completion.

PGN includes Event, Site, Date, Round, White, Black and Result headers,
numbered SAN moves, captures, disambiguation, castling, promotion, check and
mate. Unfinished games use *. Finished results follow the board's existing
mate/stalemate and simplified draw adjudication. Engine failures leave *.
Save manually before New Game or closing; saving is not automatic.
Saved games can be reopened through Chess Replay's external-file choice.

Build-time self-tests now include SAN opening moves, disambiguation,
castling, en passant, promotion/check, checkmate and PGN headers/movetext.
These Windows C# tests, compilation and visual checking remain pending in
this workspace. Static package checks were run here.

Version 1.0.0.0.17 configures the supplied Stockfish location:
G:\GAME\CHESS\stockfish\stockfish-windows-x86-64-universal.exe
Edit stockfishPath if installing elsewhere. Engine is not bundled.

STOCKFISH OPPONENT - Chess Replay 1.0.0.0.17

1. Download Stockfish for Windows from https://stockfishchess.org/download/
   and unzip it. Keep the downloaded engine files together. Stockfish itself
   is not included in this package; no additional compiler is needed for it.
2. Edit stockfishPath in chessreplay.ini to the actual executable filename:
   stockfishPath=G:\LANGUAGE\COMPUTER\STOCKFISH\stockfish-windows-x86-64.exe
   This is an example: use the filename you actually downloaded.
   Alternatively put the engine beside chessplay.exe as stockfish.exe,
   or use a relative path such as STOCKFISH\stockfish.exe. No PATH change.
3. Run build.bat with your SAL compiler as usual.
4. Start Chess Replay, choose S: Play Stockfish: I am White or
   T: Play Stockfish: I am Black. Drag pieces or click source/destination.
   The existing W/B choices retain the basic built-in opponent.

INI options (section [chessreplay]):
stockfishPath=G:\GAME\CHESS\stockfish\stockfish-windows-x86-64-universal.exe
stockfishMoveTimeMs=1000
stockfishSkillLevel=10
stockfishThreads=1
stockfishHashMB=32

Time is clamped to 100..60000 ms, Skill Level to 0..20 (20 strongest),
Threads to 1..16 and Hash to 1..512 MB. Restart the board after changing
settings. The board heading identifies the selected opponent.

The local engine speaks UCI over redirected pipes, with no console window.
Each turn starts an isolated process, sends the complete move history and
waits for bestmove. This sacrifices engine hash reuse between turns but
simplifies isolation and cancellation. Handshake timeout: 10 seconds;
search timeout: move time plus 10 seconds. Engine stderr is drained.
Replies, including castling and promotion, must pass local legality checks.
The UI stays responsive during search; N cancels and starts a new game,
Escape closes and cancels. A stale search cannot alter a restarted game.
Failures are reported explicitly; no silent switch to the basic opponent.
N retries with a new game, or close and correct the INI path/settings.
Existing simplified draw adjudication still applies to computer play.

Validation: build.bat runs chess rules and UCI move parsing/formatting tests.
For a live engine smoke test after building, run from CMD:
  start "" /wait chessplay.exe --stockfish-selftest "G:\path\stockfish.exe"
This checks eight engine plies against local move legality and reports the
result. Test both human colors, New Game during search and Escape on Windows.
No Windows compiler or Stockfish executable is available in this workspace;
Windows build, live protocol smoke test and GUI testing remain pending.

UCI reference: https://github.com/official-stockfish/Stockfish/blob/master/src/uci.cpp

All Unicode computer-play pieces now use solid white or black silhouettes
with thin contrasting borders. Rooks, knights, bishops, queens and kings
match the pawn contrast; only small identification marks use the opposite
color. Applies when stationary, dragging, flipped or promoted. PGN replay
and character mode retain their existing renderers. Board colors unchanged.

Pawn contrast update: Unicode computer-play pawns are now drawn as solid
white or black silhouettes with thin contrasting borders, rather than font
glyphs with internal cutouts. Stationary and dragged pawns use the same
renderer. Other pieces and board colors are unchanged.

Computer-play piece contrast: white pieces now have a solid white fill and
a dark outline. Black pieces have a thin pale outline. This applies to both
stationary and dragged pieces, including character mode. Square colors and
INI overrides remain unchanged. Windows visual testing remains pending.

Chess Replay 1.0.0.0.17 - board square colors

Edit lightSquareColor and darkSquareColor in [chessreplay]. The default
setting uses ivory #EEEED2 and green #769656 on both the Unicode replay
and mouse-operated computer-play boards, matching the earlier replay board.
Explicit overrides apply to both boards. Shared names and RGB hex
examples are documented in the INI. Invalid colors retain safe defaults.
Restart the replay or playing board to apply changes. Last-move/selection
highlights still override the square colors while highlighted.

The TSE character/artwork fallback has a limited palette. Configure its
lightSquareTse and darkSquareTse values separately (0..15); it cannot show
arbitrary RGB pastels. No engine, install path or external dependency changes.
Windows compilation and visual testing remain pending.

PLAY AGAINST THE COMPUTER

Choose I am White or I am Black at startup. The independent chessplay.exe
board supports mouse dragging and source/destination clicks, legal-move
checking, castling, en passant, and a promotion chooser. F flips the board,
N starts a new game, Escape closes. Unicode uses the existing INI font and
pieceStyle setting. The basic opponent uses a shallow material/safety/centre
evaluation; it is intended for casual practice, not engine-strength chess.
The basic opponent needs no Stockfish, network or engine install.
Stockfish is optional through the separate S/T choices described above. Build once with the
Windows .NET Framework C# compiler using build.bat. Replay remains SAL.
The board detects mate/stalemate, kings-only draws, and simple automatic
50-move/threefold draws; it does not implement full FIDE draw-claim rules.
C# self-tests cover starting move counts, mate, castling and promotion.
Those tests and GUI execution require Windows and have not run here.

Chess Replay 1.0.0.0.17 - large collection and player selection

At startup choose Collection: choose by player. Enter part of a name such
as Carlsen, Fischer or Kasparov (blank lists everyone), select a player from
the alphabetical list, then select a game showing White, Black, date and
event. Both White and Black appearances are included. Escape cancels. The
player filter has its own persistent GetFreeHistory history. The small sample
picker and external-file/current-buffer options remain available.

EXAMPLES/COLLECTION contains all 5,802 imported records as separate PGN files.
5,750 standard-chess records plus the eight previous examples are indexed.
51 Fischer Random/Chess960-labelled records lack a starting FEN, and one
record contains no moves; these 52 are retained but omitted from replay.
The original collection is preserved byte-for-byte in
EXAMPLES/SOURCE/gamechessall.original.pgn. Decorative headings are removed
from split games, result tokens are appended from each Result tag, one
nonstandard result and one draw-offer marker are normalized. Duplicate
movetext records are retained. The complete import report is in EXAMPLES.
Common Bobby/Robert Fischer and Kasparov name variants are grouped together;
Carlsen, Henrik and Fischer, Gert remain separate players. Catalogs are
ASCII text, with every row at most 255 characters for TSE SAL compatibility.
Each selected game is loaded only when chosen; all 5,802 are not opened in
the TSE ring. See games_catalog.txt and players_catalog.txt.

Validation is structural/token/index checking, not complete chess move
legality checking. Windows compilation and interactive replay remain pending.

Version 1.0.0.0.17: startup input chooser

Choose Example games, an external PGN/SAN filename, or explicitly replay
the current buffer. Eight samples are included under EXAMPLES. Add further
.pgn/.san files there to extend the picker. Selected disk games are read into
a temporary buffer; your original buffer and cursor position are preserved.
Escape cancels. The filename prompt has its own named GetFreeHistory history.
PGN, not PNG, is the chess game text format. One game is read per input.

Windows SAL compilation and runtime verification remain pending.

Standalone update: 1.0.0.0.17

This directory is an independent game package. Copy all its files together.
Run build.bat from CMD, optionally passing the full sc32.exe path. The SAL
launcher uses resources beside itself. No other game or PROJ0200 installation
is required. C# helpers use Windows .NET Framework csc.exe, checked at build
time; no Borland, C/C++, Python or separately installed SDK is required.
Unicode remains the INI default. Native Windows build/runtime verification
of this update remains pending. Earlier installation advice below is
superseded by this standalone build procedure.

# chessreplay
Version: 1.0.0.0.17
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

- 1.0.0.0.17: explicitly initialise both 16-byte RECT buffers before taking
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
