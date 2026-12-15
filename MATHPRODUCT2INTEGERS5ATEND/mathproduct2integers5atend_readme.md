# mathproduct2integers5atend

Version: 1.0.0.0.2  
Date: 2026-12-15

## Installation and running

1. Extract the ZIP into one directory.
2. Use your existing TSE Lean compiler configuration and COMLEAN.BAT (previously version 1.0.0.0.8, Lean 4.34.1).
3. Open `mathproduct2integers5atend.lean` in TSE and invoke the usual compiler command. This is the preferred method and preserves TSE error navigation.
4. Alternatively, run `build.bat` from TCC or CMD. It calls COMLEAN.BAT with the full source filename using the supported single-argument interface. The direct build uses COMLEAN's default diagnostic file rather than TSE's six-argument error-navigation interface.
5. If COMLEAN.BAT is not found, edit `comlean=` in the INI file to its full filename, without quotes. No PATH changes are made.

No PROJ0200, Mathlib or Lake project is required by the source. It imports Lean and uses its built-in tactics. The existing COMLEAN.BAT is not included or modified.

## Mathematical proof

For every integer n:

```
(10*n + 5)^2
= 100*n^2 + 50*n + 50*n + 25
= 100*n^2 + 100*n + 25
= 100*n*(n+1) + 25
```

The five theorems establish the identity, the remainder 25 modulo 100, the evenness of the product of consecutive integers, the remainder 25 modulo 200, and the general result for any integer congruent to 5 modulo 10. Negative integers are included.

Examples: 15^2 = 225; 25^2 = 625; 35^2 = 1225; 45^2 = 2025.

The program checks concrete examples, prints the axioms used by the theorems, and runs a numerical demonstration when COMLEAN.BAT is configured to run main after successful checking.

## Files

- `mathproduct2integers5atend.lean`: standalone formal proof and demonstration.
- `leantest.lean`: basic Lean execution diagnostic.
- `leantest2.lean`: Lean library import diagnostic.
- `mathproduct2integers5atend_output.txt`: original successful version 1.0.0.0.1 console transcript, supplied by the user.
- `build.bat`: optional command-line build wrapper.
- `mathproduct2integers5atend.ini`: build wrapper configuration, not read by Lean itself.
- `mathproduct2integers5atend_readme.md`: this file.

All files use ASCII and Windows CRLF line endings.

## Testing status

Version 1.0.0.0.1 was successfully checked and executed in TSE on 2026-12-15 using COMLEAN.BAT 1.0.0.0.8, TCC and Lean 4.34.1. All five theorems were accepted; the printed axiom lists contain no sorryAx. Both diagnostic programs also passed. Proof checking may take noticeable time; COMLEAN checks the source and then checks it again when running main.

Version 1.0.0.0.2 preserves the proof logic and adds diagnostic files and the original console transcript. The new archive has not been rerun in TSE.

## HISTORY

### 1.0.0.0.2 - 2026-12-15

Added both diagnostic tests and the original successful console output; updated testing status.

### 1.0.0.0.1 - 2026-12-15

Initial packaged release, based on the standalone squareendingin5 proof version 1.0.0.0.2.
