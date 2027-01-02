PROJ0200 - SHORT OVERVIEW

Download PROJ0200:
https://cutt.ly/synyNcYT

To install:
1] Download the main PROJ0200 ZIP and all three matching spelling-data ZIPs
   (ending in _spellcheck1.zip, _spellcheck2.zip and _spellcheck3.zip).
2] Leave all four ZIPs together in your Windows Downloads directory.
   Extract only the main ZIP into one installation subdirectory, retaining
   its directory tree. Leave all three spelling-data ZIPs compressed in Downloads.
   build.bat finds Downloads automatically, including redirected folders,
   then verifies and extracts the spelling data into the installation folder.
   ZIPs beside build.bat or in its parent directory are also supported.
3] Run 'build.bat' with the path to your sc32.exe as a parameter, for example:
   build.bat "F:\WORDPROC\tse32_v45033\sc32.exe"
   Otherwise make sure sc32.exe is in your Microsoft Windows PATH and run:
   build.bat
   Already-installed matching dictionaries are verified and reused, so
   later builds do not need to extract the spelling ZIPs again.
   Each download is smaller than 50 MB. No C compiler or gh.exe is needed.
   Use the SAL compiler matching your TSE installation. C# game and learning helpers use
   the Windows .NET Framework csc.exe; the build checks that it is available.

Create project accepts a name or full filename; .pj is added automatically.
For example, C:\TEMP\DDDPJ saves C:\TEMP\DDDPJ.pj even if DDDPJ is an
existing directory. The containing directory must exist. This creates a
project file; source directories are assigned separately and are not copied.

Rattle (.rt) uses the tested 1.0.0.0.8 runner, compiler rule,
Hello World and multiple-error examples, native syntax highlighting and
simple Ctags function-declaration support. See DOCS/rattle_readme.md.

Blood (.blood) includes a compiler runner, compiler settings with error
jumping, Hello World and multiple-error examples, syntax highlighting and
Ctags declaration support. Install Blood, LLVM and the required Visual
Studio toolchain locally, then configure COMBLOOD.BAT. See DOCS/blood_readme.md.

Remove projects > provides project removal, saved-buffer cleanup and Folding tools.

View projects > TSELIST... opens a LIST-inspired directory browser and
text, hex, binary or decimal ASCII viewer. Browse with native speed search,
enter paths with Alt+P, find text with highlighting, or explicitly open the
original for editing. F1 shows the keys; colors are configurable in its INI.
See TSELIST/tselist_readme.txt.

Select projects > KEYBOARDLANGUAGE... opens a keyboard-layout selector
showing 69 language names alphabetically in a native TSE list. Markers show
the active layout (*), unconfigured mapped layouts (!), and names without
a dedicated mapping (?). Available configured layouts can be selected.
It uses Windows PowerShell; missing layouts require Windows configuration.
See KEYBOARDLANGUAGE/keyboardlanguage_readme.txt.
Backup projects is available under Save projects > Backup projects >.

Check projects > SPELLLEX... provides automatic language detection,
live highlighting of spelling errors and F12 actions on the current word.
Live mode also supports interactive File, Rest of File, Block and Word
checks. Colors, word key, buffered display and suggestions are configurable.
Multilingual suggestions support up to 20; English retains its original ten.
The compiled DLL and EXE are supplied; central build compiles SAL only.

SPELLLEX LANGUAGES (15 supported; 14 converted dictionaries included)
Danish, Dutch, English, Esperanto, Finnish, French, German, Hungarian,
Icelandic, Italian, Norwegian (Bokmal), Portuguese, Slovenian, Spanish,
and Swedish. English requires your authorized local semware.lex copied
into SPELLLEX; an existing copy is kept. The other dictionaries are installed
from the three spelling-data ZIPs. No C compiler or Hunspell installation
is needed. Notation helpers cover letters outside TSE's normal code page;
this is byte-oriented spelling, not arbitrary UTF-8 spell checking.

Keep personal dictionaries in SPELLLEX/USERLEXFILES. Close TSE when upgrading;
extract over the installation without deleting this directory or private
settings. The build copies older root-level word lists without overwriting
existing copies or deleting originals. Review any differing-file warnings.
See SPELLLEX/README.txt for usage and dictionary license notices.

TSECommander: Run projects > TSECommander... opens a native two-panel file
manager with keyboard/mouse navigation, filename typing, Space selection,
and copy, move, rename, delete and new-directory commands. Escape/F10 closes it.

===
LANGUAGE LEARNING - 62 LANGUAGES

PROJ0200 includes every language in Duolingo's English-speaker catalog,
including Klingon and High Valyrian, plus additional languages.
These are independent practice collections, not Duolingo courses or content.
Catalog comparison: https://en.duolingo.com/courses (27 December 2026).

Learn projects > (hotkey @) gives every language its own alphabetical menu slot.
The 62 courses contain 61,399 distinct cards in total: 61 courses with
1000 cards each, and a 399-card High Valyrian vocabulary starter course.
English is the only translation/explanation language. Dutch remains a
target-language course, with English explanations like every other course.
Slovenian offers vocabulary and phrases. Fifty-four courses provide sourced
reading examples; Latin provides sentence examples; Navajo provides dictionary
vocabulary; Hawaiian, Montenegrin and Persian include labelled pattern drills.
Reading sets can be intermediate/advanced. Sources, licenses and per-card
references are included. These are practice collections, not complete grammar
courses. Irish and Scottish Gaelic have their own separate courses.

Klingon preserves letter case in typed answers and has 1000 vocabulary
cards. High Valyrian has 399 community vocabulary cards, supplied for
personal, educational and non-commercial use with source/license details.
Both support personal Quizlet imports; speech defaults to off for these two.

QUIZLET LIST IMPORT

The paste/edit box shows line numbers on the left. Import errors select
and reveal the reported line, helping you correct a malformed row.

Import your own Quizlet word lists through each course's Flashcards tab,
using Paste clipboard... or Import files... (Unicode text is supported).
For the step-by-step Slovenian example, see "Quizlet word lists: start with
Slovenian" in proj0200_readme.md, README.txt or proj0200_readme.html.

PERSONAL FLASHCARD LISTS (ALL 62 LANGUAGES)
Open the Flashcards tab. Use Import files to select multiple TXT, TSV or CSV
files; one collection is created per filename. Paste clipboard accepts
Quizlet export (tab between term and definition, new line between cards).
Choose target first or English first, format, and optional header removal.
Preview before saving. Existing names are skipped; duplicate pairs within
a list are ignored. Invalid files are reported without blocking valid files.
Unicode: UTF-8 with/without BOM, UTF-16/UTF-32 with BOM. UTF-8 BOM quoted TSV is
the export/storage format. CSV (comma/semicolon), plain tab, pipe,
space-dash-space and tab with semicolon rows are available; Excel quoted TSV
and Anki plain text can use quoted TSV. Images, audio and Anki HTML/deck
files are not imported. Extra columns are ignored in quoted CSV/TSV modes.
Choose a My list: topic or All personal lists on Practice, or Built-in cards
for the original material only. Up to 100000 available questions per session.
Imported entries support flashcards, translation, typing, multiple choice,
dictation with a matching voice, word order for suitable phrases, dictionary
and progress. Built-in cloze exercises are separate.
Lists are stored under LEARN/<LANGUAGE>/FLASHCARDS/*.tsv. Back up these files,
the BACKUP folder and course progress before upgrading; do not rename a list
file if retaining its progress IDs is important. Removing or editing a list
creates a backup; a list with the same name and unchanged pair retains its ID.
No Internet or admin rights required. No personal lists are shipped.
Persian (Farsi, fa-IR) adds 1000 cards, 12 recall exercises, notes, dialogues
and right-to-left input. The original Persian material uses constructed
substitution drills and has not been native-speaker reviewed.

OPTIONAL WINDOWS VOICE INSTALLATION
Choose @ Learn projects > Install speech engine and voices... and then:
  1 - Install Windows voices for selected languages
  2 - Install all available Windows voices for the learning courses
  3 - View installed Windows voices (OneCore and SAPI 5)
The Windows installer requests UAC elevation only for installation. It
lists actual Language.TextToSpeech capabilities reported by Windows,
prefers the course locale (or an available same-language regional variant),
skips installed/unavailable capabilities, de-duplicates the plan and asks
for one explicit confirmation before downloading anything. Each result is
logged to SPEECH\windowsvoiceinstall_YYYYMMDDHHMMSSfff.log. Failures are
reported and the installer continues with the next capability. If Windows
requests a reboot, it stops cleanly without rebooting; restart manually and
rerun to continue. Windows voice capability data is installed into Windows,
not bundled in PROJ0200. It may require Internet/Windows Update and disk
space. No display-language packs or unrelated capabilities are requested.
Opening a course never installs any voices. Standard build runs no voice
installer. The optional Piper choices remain available (4-10); selected
Piper voice downloads still require acceptance of each model license.
Restart the course window after installation. No voice is guaranteed for
every language; unavailable languages retain text practice.

1] Afrikaans
2] Albanian
3] Arabic
4] Armenian
5] Azerbaijani
6] Belarusian
7] Bosnian
8] Bulgarian
9] Chinese
10] Croatian
11] Czech
12] Danish
13] Dutch
14] English
15] Esperanto
16] Estonian
17] Finnish
18] French
19] Georgian
20] German
21] Greek
22] Haitian Creole
23] Hawaiian
24] Hebrew
25] High Valyrian
26] Hindi
27] Hungarian
28] Icelandic
29] Indonesian
30] Irish
31] Italian
32] Japanese
33] Klingon
34] Korean
35] Latin
36] Latvian
37] Lithuanian
38] Malay
39] Maltese
40] Montenegrin
41] Navajo
42] Norwegian
43] Persian
44] Polish
45] Portuguese
46] Romanian
47] Russian
48] Scottish Gaelic
49] Serbian
50] Slovak
51] Slovenian
52] Spanish
53] Swahili
54] Swedish
55] Thai
56] Turkish
57] Ukrainian
58] Urdu
59] Vietnamese
60] Welsh
61] Yiddish
62] Zulu

Each language has its own SAL launcher, Windows Unicode helper, settings,
UTF-8 course files, progress and independent build command under LEARN.
The courses offer flashcards, typing, multiple choice, recall, due reviews,
mistake reviews, English translations, dictionary and progress tracking.
Word-order practice needs suitable multiword entries; some scripts have few suitable items.
Native scripts are used, including right-to-left input for Arabic, Hebrew and
Yiddish. Windows keyboards/IMEs provide full-script input. Audio needs a
matching Windows voice or optional Piper voice. No voices are installed
automatically. Text exercises work without audio. No AutoLoad is introduced.

Speech is optional. Choose Learn projects > Install speech engine and voices
(first row), or run SPEECH\installvoices.bat. No network request is made by
a normal build, by opening the manager, or by opening a learning program.
Select one or more languages, choose a model (documented female voices
are preferred), read the license, and explicitly confirm each download.
Piper is shared under SPEECH\PIPER; individual voices are in SPEECH\VOICES.
Models are checked against the catalog and tested with the legacy Windows
x64 engine before use. Some new models may not work with this runtime.
Windows OneCore (WinRT) voices are detected, in addition to classic
SAPI 5 and optional Piper. In auto mode, a documented female voice is
preferred across engines, then OneCore, Piper, SAPI 5. The status shows
the selected voice; if synthesis fails, the next available engine is tried.
Windows selection uses the course locale or another locale of the same
language if the exact locale is unavailable. Restart a course after installing
voices. Microsoft Lado (sl-SI, male) is detected through OneCore. The
per-course speechEngine accepts auto (default), onecore, piper, sapi,
windows (OneCore and SAPI 5), or none. No speech engine/model binaries
are bundled; using installed voices/Piper needs no SDK, administrator rights
or registry changes. Optional Windows capability installation requires elevation.
The existing Windows PowerShell 5.1 process accesses WinRT locally and
runs hidden; text exercises continue if voices or speech are unavailable.
The constructed drills have not been native-speaker reviewed.

Build all using build.bat or build_learn.bat with the full sc32.exe path.
Each language can also be installed and built independently. Windows .NET
Framework csc.exe compiles its helper. Detailed readmes are in each folder.

===
Content:
1] 62 language learning entries, listed above, with separate courses,
   settings and progress. This count is separate from computer languages.
2] 102 computer languages/products with 105 compiler/configuration rules,
   syntax highlight files, compiler wrappers and Ctags support where applicable.
   Install the external products locally and edit their BAT paths as needed.
3] 35 independent games, including Chess Replay and optional Stockfish play.
4] Project Language (PJL), project commands and file/session management.
5] Data structures, browser diagrams, Dijkstra and sorting animations.
6] 313 Project Euler solutions with descriptions and source/run selection.
7] Searching/replacing in files, projects and archives; Unicode editing,
   parsing, calculations, backups, comparison, version control and utilities.

===
CURRENT PACKAGE OVERVIEW

PROJ0200 extends The SemWare Editor (TSE) with project management, compiler
integration, searching and replacement, Unicode editing, scripting, data
structures and browser visualizations.

PROJECT AND FILE MANAGEMENT

Create, open, change, rename, copy, delete and close projects. Maintain project
file membership, descriptions and to-do lists. Import and export project records.
Save files and projects, and save or restore editor session snapshots. Add files
from another snapshot or save the current context before switching projects.
Project membership files (.pj) and editor session files (.prj) serve separate roles.

Load all files belonging to a project, open a project file by name, or load all
non-binary files from a directory into the TSE ring (without subdirectories).
Load filenames listed in a text file into a project or into the ring. Reload
projects and load language-specific examples: Hello World, compiler batch files,
compiler rules, error files, syntax highlighting files and Ctags files.

View current and other projects, open and recent files, and project time logs.
Navigate between files and the previously active file. Sort the open-file list
by name, path, extension or buffer, with options for modified files. Preview files
with pauses. Obtain lists of project names and filenames for different scopes.

COMPILING, RUNNING AND COMPUTER LANGUAGES

Run a selected block, the current file, all files in the current project, all
files in all projects, or all files in the TSE ring, with or without pauses.
Compiler commands, paths, options, error handling and related files are
configurable. The PROJ0200HELLOWORLD directory contains the working examples.
Compiler selection matters when several languages share a file extension.

There are 102 named language/product integrations and 105 compiler/configuration
rule entries. These include programming languages, dialects, databases, build
tools and document/data formats. BBC BASIC Console, Fortran and HTML each
have two rule entries. These are configured package integrations; external
compiler installation on the computer is separate.
The complete inventory of names covered by these rules is:

ABAP
Ada
Apache Ant
APL (GNU APL)
Arduino
ASP
Assembly (NASM, Windows x64)
AutoHotkey v2
Awk
BBC BASIC Console (two rule entries)
Bison, with Borland C++
Blood
BrainF
C (Borland C)
C# (.NET)
C++ (Borland C++)
Clojure
CMD / Windows batch
COBOL (GnuCOBOL)
Common Lisp (CLISP)
Crystal
D
Dart
Delphi
DTD
Eiffel
Elixir
Emacs Lisp
Erlang
F#
FLEX, with Borland C++
Forth (Gforth)
Fortran (two extension entries)
Go
Goose
GraphQL
Graphviz DOT
Groovy
Haskell
HTML (two extension entries)
InterBase
Io
Java
JavaScript (including Node.js)
JSON
Julia
Kotlin
LaTeX (MiKTeX)
Lean
Logo (Berkeley Logo)
Lua
Make (Borland Make)
Maple (Maple V Student / Mint)
Markdown (Markdeep)
Mathematica
MATLAB
Mermaid
Microsoft Access
MongoDB (mongosh)
MySQL
Nim
Node.js (separate configuration)
OCaml
Octave
Oracle SQL / PL/SQL
Perl (Strawberry Perl)
PHP
PostgreSQL
PowerShell
Prolog (GNU Prolog)
Python
R
Racket
Rattle
React JSX
Rocq
Ruby
Rust
Scala 3
Scheme (Chez Scheme)
Scratch 3
Slick-C
Solidity
SQL Server Transact-SQL (sqlcmd)
SQLite
Swift
TCC (JPSoft)
Tcl
TSE SAL
TypeScript
VBScript
Vera (Alasdair Allan)
Verilog
VHDL
Vimscript
Visual Basic .NET
WebAssembly
XML
XSD
XSLT 1.0
YAML
Zig

PROJ0200 also provides its own Project Language (PJL), described below.
Language recognition, syntax highlighting and compiler rules are distinct
facilities; a configured rule does not install its external compiler.

SYMBOL NAVIGATION

Ctags integration generates symbol indexes and supports symbol lookup and
navigation, with language-specific configuration and examples. Options include
case handling and index maintenance. BSC symbol tools are also integrated.

SEARCHING

The Search projects menu provides these named options:

ALIAS: Search in JPSoft tcc.exe alias file
COMPILER: Search in compiler options file
DATABASE: DATABASERECORDHEADERBODYSEARCH
FILENAME: FILEFIN2
FILENAME: FILEFIN2TSE
HELP: SEARCHHELPTSE
HELP: SEARCHHELPTSEINTERNAL
KEYASSIGNMENT: Search for keyboard assignments
MULTI-LINE: MULTIREGEX
MULTI-LINE: REGEXENGINE
RING: Current file
RING: Open files
STRING: GREPZIP
STRING: GREPZIPC
STRING: GREPZIPTSE
TEMPLATE: Search in template file

Search scopes vary by engine and include the current file, open files, current
project, all projects, combinations with the TSE ring, and disk directories.
Facilities include regular expressions, multiline searching, filename searches,
database record/header/body searches, highlighted results and result navigation.
Archive-aware tools support searching inside archives, subject to the selected
engine and installed archive helpers. GREPZIPC provides an optional native backend.

Edit search inclusions and exclusions, search templates and other configuration
files. Bookmark and search-position navigation helps return to earlier results.

REPLACEMENT

Replace projects provides GREPZIPREPLACE and SEDREPLACE, separated in the menu.
These offer configurable search-and-replace workflows, including regular
expressions, file selection, backups and logs. Archive processing depends on
the selected tool and helpers. SEDREPLACE uses GNU sed; GREPZIPREPLACE uses its
PowerShell replacement backend.

UNICODE EDITING

UnicodeEditTSE provides Unicode editing facilities, language selection,
character lists, clipboard support, undo/redo and language-dependent input aids.
A visible Windows Forms browser supplies a large editable Unicode filename,
directory or wildcard field, file list, paste/IME input and history dropdown.
Ctrl+N opens its new-file mode with confirmation and no overwrite.
Keep unicodeedittse_browser.ps1 beside the macros. It uses Windows
PowerShell 5.1 and Windows Forms; no new DLL or extra compiler is needed.
Input aids include character palettes and Windows keyboard/IME integration.
Unicode character coverage depends on the selected character list, fonts and
Windows input components; language choices are not interface translations.

The configured language/script choices are:

Afrikaans
Albanian
Arabic
Belarusian
Bulgarian
Chinese
Croatian
Czech
Danish
Dutch
English
Esperanto
Estonian
Finnish
French
German
Greek
Hebrew
Hindi
Hungarian
Indonesian
Italian
Japanese
Korean
Latin
Latvian
Lithuanian
Norwegian
Polish
Portuguese
Romanian
Russian
Serbian - Cyrillic
Serbian - Latin
Slovak
Slovenian
Spanish
Swahili
Swedish
Thai
Turkish
Ukrainian
Urdu
Vietnamese
Zulu

Four additional character categories are Common, Currency, Custom and Mathematics.
Together these form 49 configured language/script/character categories.

UnicodeEditTSE Ctrl+N opens the visible Unicode browser in new-file mode.
Creation of an empty UTF-8 file requires confirmation and never overwrites
an existing file. Run the macro to browse or enter Unicode filenames.

UnicodeEditTSE keys include Shift+F12 for language selection, F12 for the
character list, and Ctrl+F12 for the keyboard/palette input facility.

DATA STRUCTURES AND ALGORITHMS

The Data structure projects menu includes:

1. Binary search tree: insertion, finding, deletion, traversals and tree display.
2. B-tree: a multi-key tree implementation with structure display.
3. Dijkstra shortest path: weighted graph, distances and shortest route.
4. Double linked list: nodes with previous and next links.
5. Graph: adjacency, traversal and unweighted shortest-path operations.
6. Hashing: key/value hash table, insertion, lookup, deletion and statistics.
7. Huffman tree: frequency-based tree and binary codes.
8. Integer array: editing, searching, sorting and aggregate operations.
9. Linked list: nodes and their next links.
10. Trie: character-prefix tree, word/prefix lookup, insertion and deletion.

These components provide TSE text results and browser diagrams. Browser output
shows the relevant nodes, array cells, links or tree branches. Nodes can be
dragged and the layout reset. Dijkstra's diagram shows the full weighted graph
and highlights the shortest route. Browser diagrams are generated snapshots of
the structure at the time of output.

SORTING ANIMATIONS

Seven TSE SAL sorting implementations are available from Data structure projects:

Quick sort
Merge sort
Heap sort
Insertion sort
Radix sort
Bubble sort
Selection sort

Each produces a text trace for TSE and a browser bar animation from recorded
algorithm steps. Browser controls include play/pause, stepping, restart, speed
and position selection. Input supports duplicates and negative integers, within
the configured limits of 1 to 32 values in the range -999 to 999.

BACKUP, COMPARISON AND MERGING

Back up the current file, current project, all projects, the TSE ring, or all
projects plus the ring. Compare a file with its backup.

Merge timestamped files and logs from project/ring scopes. Configure exclusions,
log-type overrides and timestamp formats. Dedicated options cover PROJ0200 logs
and test logs.

DIAGRAMS AND DRAWING

AI-assisted Mermaid workflows cover the current file or project, with diagram
types including sequence, flowchart, class, state, Gantt and entity-relationship.
Save returned Mermaid content from the Windows clipboard. External Visustin
integration can draw flowcharts from the current file or selected block.
These drawing workflows are separate from the built-in data-structure diagrams.

VERSION CONTROL

Menu integration supports Git and Subversion workflows, with file/project/ring
scopes and upload options, including notes and automatic operation where offered.
External version-control tools and repositories must be configured.

PROJECT LANGUAGE (PJL)

Create and run .pjl scripts to automate project operations. PJL provides
case-insensitive commands, keyword insertion, templates, validation and logging.
Commands cover project and file operations, search, backup, merging, execution
and version-control workflows. Scripts allow repeated tasks to run in batches.

OTHER UTILITIES

Floating-point calculator.
Project to-do lists and time logs.
TSE clipboard loading, saving and viewing.
Windows clipboard viewing and named-clipboard integration.
Syntax-highlight conversion between .txt and .syn files and mapping settings.
Directory AutoLoad configuration tools, available when explicitly chosen.
AI integration through the configured Run AI workflow.

CONFIGURATION, LOGGING AND HELP

Configure project settings, language mappings, compiler commands, syntax files,
search filters, templates, external tools and key assignments. Activity, command
and diagnostic logs support troubleshooting. Error navigation helps return to
source locations.

Read package help in TSE or a browser, use contextual menu help, and search both
external and internal TSE help. The package includes 719 contextual menu-help
topics. F1 opens main help; Ctrl+Alt+Shift+F1 invokes contextual menu help.

PLAY PROJECTS - 35 GAMES

Each game has its own folder and build command. C# helpers use Windows .NET
Framework; no extra C/C++ compiler or Python is required. Games require further
runtime testing. The alphabetical list is:

1] 2048
2] Aliens
3] Backgammon
4] Battleship
5] BlackJack
6] Breakout
7] Bridge
8] Checkers
9] Chess Replay
10] City Trade (Monopoly-style)
11] Connect Four
12] FreeCell
13] Frenzy
14] Go
15] Hangman
16] Invaders
17] Lunar Lander
18] Mahjong Solitaire
19] Mastermind
20] Minesweeper
21] Pacman
22] Pong
23] Reversi
24] Roulette
25] Rubik's Cube
26] Scrabble
27] Sokoban
28] Solitaire
29] Star Trek
30] Stratego
31] Sudoku
32] Tetris
33] Texas Holdem poker
34] Tic Tac Toe
35] Tower of Hanoi

CHESS PLAY AND REPLAY

Replay bundled PGN games, choose a player alphabetically or by name filter,
or open your own PGN/SAN file. The collection contains 5802 imported records;
5750 standard-game records and eight original examples are indexed. Unsupported
Chess960-labelled records without starting FEN and an empty record are retained
outside the picker. Play as White or Black against the basic locally installed
opponent or a separately installed Stockfish. Drag pieces or click squares.
A right-side panel shows SAN moves. Save PGN or Ctrl+S writes the completed
moves and current result to a chosen file; unfinished games use *. Save manually
before New Game or closing. Board colors, Stockfish path, thinking time and
strength are configured in chessreplay.ini. Default board colors are ivory/green.

PARSE PROJECTS

BNFPARSER: BNF/EBNF validation and SAL recognizer generation.
FORTHPARSER: lexical scan, syntax parsing and integer execution.
LISPPARSER: parsing, lexing, token table, syntax tree and integer evaluator.
LOGOPARSER: parsing and interpretation of its supported Logo subset.
Examples are included. Generated SAL programs must be compiled before running.

CALCULATE PROJECTS

Includes calculators, symbolic integration through Saint, Newton-Raphson root
finding and the Project Euler source picker. External dependencies and settings
are described in the component readmes. Histrepair is under Troubleshoot projects.
History backup and compile.dat backup are under Save projects.

PROJECT EULER (CALCULATE PROJECTS)

PROJECT EULER provides a numbered picker for 313 SAL solution source files.
Load a source or compile it with TSE and optionally execute the compiled macro.

PROJECT EULER PROBLEMS 1-313

Problem numbers and titles from https://projecteuler.net/archives
Retrieved 15 December 2026. Titles serve as short problem descriptions.
All 313 solution sources are included, including the separately supplied problem 311.

1	Multiples of 3 or 5
2	Even Fibonacci Numbers
3	Largest Prime Factor
4	Largest Palindrome Product
5	Smallest Multiple
6	Sum Square Difference
7	10 001st Prime
8	Largest Product in a Series
9	Special Pythagorean Triplet
10	Summation of Primes
11	Largest Product in a Grid
12	Highly Divisible Triangular Number
13	Large Sum
14	Longest Collatz Sequence
15	Lattice Paths
16	Power Digit Sum
17	Number Letter Counts
18	Maximum Path Sum I
19	Counting Sundays
20	Factorial Digit Sum
21	Amicable Numbers
22	Names Scores
23	Non-Abundant Sums
24	Lexicographic Permutations
25	1000-digit Fibonacci Number
26	Reciprocal Cycles
27	Quadratic Primes
28	Number Spiral Diagonals
29	Distinct Powers
30	Digit Fifth Powers
31	Coin Sums
32	Pandigital Products
33	Digit Cancelling Fractions
34	Digit Factorials
35	Circular Primes
36	Double-base Palindromes
37	Truncatable Primes
38	Pandigital Multiples
39	Integer Right Triangles
40	Champernowne's Constant
41	Pandigital Prime
42	Coded Triangle Numbers
43	Sub-string Divisibility
44	Pentagon Numbers
45	Triangular, Pentagonal, and Hexagonal
46	Goldbach's Other Conjecture
47	Distinct Primes Factors
48	Self Powers
49	Prime Permutations
50	Consecutive Prime Sum
51	Prime Digit Replacements
52	Permuted Multiples
53	Combinatoric Selections
54	Poker Hands
55	Lychrel Numbers
56	Powerful Digit Sum
57	Square Root Convergents
58	Spiral Primes
59	XOR Decryption
60	Prime Pair Sets
61	Cyclical Figurate Numbers
62	Cubic Permutations
63	Powerful Digit Counts
64	Odd Period Square Roots
65	Convergents of e
66	Diophantine Equation
67	Maximum Path Sum II
68	Magic 5-gon Ring
69	Totient Maximum
70	Totient Permutation
71	Ordered Fractions
72	Counting Fractions
73	Counting Fractions in a Range
74	Digit Factorial Chains
75	Singular Integer Right Triangles
76	Counting Summations
77	Prime Summations
78	Coin Partitions
79	Passcode Derivation
80	Square Root Digital Expansion
81	Path Sum: Two Ways
82	Path Sum: Three Ways
83	Path Sum: Four Ways
84	Monopoly Odds
85	Counting Rectangles
86	Cuboid Route
87	Prime Power Triples
88	Product-sum Numbers
89	Roman Numerals
90	Cube Digit Pairs
91	Right Triangles with Integer Coordinates
92	Square Digit Chains
93	Arithmetic Expressions
94	Almost Equilateral Triangles
95	Amicable Chains
96	Su Doku
97	Large Non-Mersenne Prime
98	Anagramic Squares
99	Largest Exponential
100	Arranged Probability
101	Optimum Polynomial
102	Triangle Containment
103	Special Subset Sums: Optimum
104	Pandigital Fibonacci Ends
105	Special Subset Sums: Testing
106	Special Subset Sums: Meta-testing
107	Minimal Network
108	Diophantine Reciprocals I
109	Darts
110	Diophantine Reciprocals II
111	Primes with Runs
112	Bouncy Numbers
113	Non-bouncy Numbers
114	Counting Block Combinations I
115	Counting Block Combinations II
116	Red, Green or Blue Tiles
117	Red, Green, and Blue Tiles
118	Pandigital Prime Sets
119	Digit Power Sum
120	Square Remainders
121	Disc Game Prize Fund
122	Efficient Exponentiation
123	Prime Square Remainders
124	Ordered Radicals
125	Palindromic Sums
126	Cuboid Layers
127	abc-hits
128	Hexagonal Tile Differences
129	Repunit Divisibility
130	Composites with Prime Repunit Property
131	Prime Cube Partnership
132	Large Repunit Factors
133	Repunit Nonfactors
134	Prime Pair Connection
135	Same Differences
136	Singleton Difference
137	Fibonacci Golden Nuggets
138	Special Isosceles Triangles
139	Pythagorean Tiles
140	Modified Fibonacci Golden Nuggets
141	Square Progressive Numbers
142	Perfect Square Collection
143	Torricelli Triangles
144	Laser Beam Reflections 
145	Reversible Numbers
146	Investigating a Prime Pattern 
147	Rectangles in Cross-hatched Grids
148	Exploring Pascal's Triangle
149	Maximum-sum Subsequence
150	Sub-triangle Sums
151	A Preference for A5
152	Sums of Square Reciprocals
153	Investigating Gaussian Integers
154	Exploring Pascal's Pyramid
155	Counting Capacitor Circuits
156	Counting Digits
157	Base-10 Diophantine Reciprocal
158	Lexicographical Neighbours
159	Digital Root Sums of Factorisations
160	Factorial Trailing Digits
161	Triominoes
162	Hexadecimal Numbers
163	Cross-hatched Triangles
164	Three Consecutive Digital Sum Limit
165	Intersections
166	Criss Cross
167	Investigating Ulam Sequences
168	Number Rotations
169	Sums of Powers of Two
170	Pandigital Concatenating Products
171	Square Sum of the Digital Squares
172	Few Repeated Digits
173	Hollow Square Laminae I
174	Hollow Square Laminae II
175	Fractions and Sum of Powers of Two
176	Common Cathetus Right-angled Triangles
177	Integer Angled Quadrilaterals
178	Step Numbers
179	Consecutive Positive Divisors
180	Golden Triplets
181	Grouping Two Different Coloured Objects
182	RSA Encryption
183	Maximum Product of Parts
184	Triangles Containing the Origin
185	Number Mind
186	Connectedness of a Network
187	Semiprimes
188	Hyperexponentiation
189	Tri-colouring a Triangular Grid
190	Maximising a Weighted Product
191	Prize Strings
192	Best Approximations
193	Squarefree Numbers
194	Coloured Configurations
195	60-degree Triangle Inscribed Circles
196	Prime Triplets
197	A Recursively Defined Sequence
198	Ambiguous Numbers
199	Iterative Circle Packing
200	Prime-proof Squbes
201	Subsets with a Unique Sum
202	Laserbeam
203	Squarefree Binomial Coefficients
204	Generalised Hamming Numbers
205	Dice Game
206	Concealed Square
207	Integer Partition Equations
208	Robot Walks
209	Circular Logic
210	Obtuse Angled Triangles
211	Divisor Square Sum
212	Combined Volume of Cuboids
213	Flea Circus
214	Totient Chains
215	Crack-free Walls
216	The Primality of 2n^2 - 1
217	Balanced Numbers
218	Perfect Right-angled Triangles
219	Skew-cost Coding
220	Heighway Dragon
221	Alexandrian Integers
222	Sphere Packing
223	Almost Right-angled Triangles I
224	Almost Right-angled Triangles II
225	Tribonacci Non-divisors
226	A Scoop of Blancmange
227	The Chase
228	Minkowski Sums
229	Four Representations Using Squares
230	Fibonacci Words
231	Prime Factorisation of Binomial Coefficients
232	The Race
233	Lattice Points on a Circle
234	Semidivisible Numbers
235	An Arithmetic Geometric Sequence
236	Luxury Hampers
237	Tours on a 4 \times N Playing Board
238	Infinite String Tour
239	Twenty-two Foolish Primes
240	Top Dice
241	Perfection Quotients
242	Odd Triplets
243	Resilience
244	Sliders
245	Coresilience
246	Tangents to an Ellipse
247	Squares Under a Hyperbola
248	Euler's Totient Function Equals 13!
249	Prime Subset Sums
250	250250
251	Cardano Triplets
252	Convex Holes
253	Tidying Up A
254	Sums of Digit Factorials
255	Rounded Square Roots
256	Tatami-Free Rooms
257	Angular Bisectors
258	A Lagged Fibonacci Sequence
259	Reachable Numbers
260	Stone Game
261	Pivotal Square Sums
262	Mountain Range
263	An Engineers' Dream Come True
264	Triangle Centres
265	Binary Circles
266	Pseudo Square Root
267	Billionaire
268	At Least Four Distinct Prime Factors Less Than 100
269	Polynomials with at Least One Integer Root
270	Cutting Squares
271	Modular Cubes, Part 1
272	Modular Cubes, Part 2
273	Sum of Squares
274	Divisibility Multipliers
275	Balanced Sculptures
276	Primitive Triangles
277	A Modified Collatz Sequence
278	Linear Combinations of Semiprimes
279	Triangles with Integral Sides and an Integral Angle 
280	Ant and Seeds
281	Pizza Toppings
282	The Ackermann Function
283	Integer Sided Triangles with Integral Area/perimeter Ratio
284	Steady Squares
285	Pythagorean Odds
286	Scoring Probabilities
287	Quadtree Encoding (a Simple Compression Algorithm)
288	An Enormous Factorial
289	Eulerian Cycles
290	Digital Signature
291	Panaitopol Primes
292	Pythagorean Polygons
293	Pseudo-Fortunate Numbers
294	Sum of Digits - Experience #23
295	Lenticular Holes
296	Angular Bisector and Tangent
297	Zeckendorf Representation
298	Selective Amnesia
299	Three Similar Triangles
300	Protein Folding
301	Nim
302	Strong Achilles Numbers
303	Multiples with Small Digits
304	Primonacci
305	Reflexive Position
306	Paper-strip Game
307	Chip Defects
308	An Amazing Prime-generating Automaton
309	Integer Ladders
310	Nim Square
311	Biclinic Integral Quadrilaterals
312	Cyclic Paths on Sierpiński Graphs
313	Sliding Game

AVAILABILITY

These lists describe packaged facilities, not proof that external compilers,
Windows voices or other tools are installed on your computer. Consult the
component readmes for paths and limitations. Step-by-step instructions are
available in the full readme.

Opening a project also accepts a full filename without .pj. The extension is
added automatically; an existing .PJ extension is recognized.

Removing a saved project deletes its .pj file and any adjacent same-name .hst
history snapshot and .tag file after confirmation. Source files are kept.

Project directory scans include only the project's Known file types. Defaults
cover every supplied Hello World file. Existing projects keep their own saved
list: add missing extensions there when introducing another computer language.

Compiler profiles: choose a project default per extension (.sql, .bas, .asm,
etc.) and optional individual-file overrides under Run projects > Run block
or files > Compiler profiles. This selects the product for PROJ0200 run actions;
ordinary TSE Ctrl-F9 retains its normal extension rules. Project settings are
saved inside .pj. See DOCS/compiler_profiles.md for setup and usage.


Learning courses include a connected Google Translate pane on the right, with
the course language as source and English as destination. Use Current phrase,
Typed answer or Translate text; Follow exercise is optional and off by default.
The Google Translate button hides/shows the pane. Internet and Microsoft
WebView2 Runtime are required for translation; offline practice remains usable.
The SDK support files are included once for the combined installation, and
standalone course builds can prepare their own copy. See DOCS/learning_google_translate.md.

Bundled Hello World examples automatically select their matching product when
run through PROJ0200, including Oracle/MySQL and other SQL products, BBC BASIC
versus Visual Basic, Node.js versus JavaScript, and CMD versus TCC. No manual
profile assignments are needed for these filenames. Explicit per-file profiles
still take priority. Other filenames use project defaults or normal extension
settings. Ordinary TSE Ctrl-F9 remains unchanged.

Learning TSV backups: in a course choose Progress > Back up TSV files, or
use Save projects > Back up learning TSV files for all installed courses.
Backups are verified timestamped ZIPs on D:\ by default. Change destination=
in learning_backup.ini for all courses, or backupDestination= in the course
INI for its own backup. Saved progress, course TSVs and personal flashcard
lists are included. See the full readme for restoration instructions.

Restore learning data using Progress > Restore / merge backup in a course,
or Save projects > Restore / merge learning TSV files for installed courses.
Restore replaces files found in the selected backup. Merge combines progress
by exercise ID using the later practice date, keeps current records on the
same date, and adds missing personal lists. Existing conflicting lists are kept.
Current TSVs are backed up before changes. Reopen the course after success.
The full readme explains conflict handling and combining several backups.

Language sessions default to 100 questions. Change questions=100 in each
course INI for a different default, or adjust Questions in the course window.

TSECommander provides incremental full-name search and configurable mouse
actions. Logging is off by default; change logging= in its INI when needed.
The normal build includes its optional sanity-test macro. See
TSECOMMANDER/tsecommander.txt for controls and console mouse requirements.

A* shortest-path demonstration: Run projects > Data structures and algorithms
> A* algorithm. Edit DATASTRUCTURES/algorithmastar.ini to supply a rectangular
grid with a start, goal and walls. The result appears in a new TSE buffer.
See its readme for sample data and limits.

LANGUAGE RESOURCES
All 62 installed language courses now have a Language links button beside Google Translate. It opens the corresponding user-supplied language resources page in the default browser, without sending exercise text or progress. For example, Slovenian opens https://bit.ly/3Z2HDOD. Change languageLinksUrl in the individual course INI if a short link changes; if that setting is missing, the shipped URL is used. The @ Learn projects menu also contains the central entry "Language: Natural: Can you give some links about many languages: Overview", which opens https://bit.ly/3On9Pqh. All 204 supplied language links are retained in LEARN/language_links.tsv for future reference. These external pages require internet access; the addresses are included as supplied and their redirects have not been independently checked.

Auto listen: OFF / ON is beside Listen in all 62 courses. OFF is the default, including dictation. ON speaks each new question automatically and may reveal the target-language answer. The toggle remembers its choice in the course INI (autoListen=false or true); no changes to voice selection or saved progress.
