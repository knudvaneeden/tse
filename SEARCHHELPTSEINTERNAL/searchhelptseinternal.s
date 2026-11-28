// searchhelptseinternal.s
// Version: 1.0.0.0.2
// Date: 2026-11-28

FORWARD INTEGER PROC FNTextSearchHelpTseB()
FORWARD PROC Main()


// --- MAIN --- //

PROC Main()
 Message( FNTextSearchHelpTseB() ) // gives e.g. TRUE
END

<Ctrl F12> Main()

// --- LIBRARY --- //

// library: text: search: help: tse <description></description> <version control></version control> <version>1.0.0.0.2</version> <version control></version control> (filenamemacro=searteht.s) [<Program>] [<Research>] [kn, ri, sa, 28-11-2026 15:21:28]
INTEGER PROC FNTextSearchHelpTseB()
 // e.g. PROC Main()
 // e.g.  Message( FNTextSearchHelpTseB() ) // gives e.g. TRUE
 // e.g. END
 // e.g.
 // e.g. <Ctrl F12> Main()
 //
 // ===
 //
 // Use case =
 //
 // ===
 //
 // ===
 //
 // Method =
 //
 // ===
 //
 // ===
 //
 // Example:
 //
 // Input:
 //
 /*
--- cut here: begin --------------------------------------------------
--- cut here: end ----------------------------------------------------
 */
 //
 // Output:
 //
 /*
--- cut here: begin --------------------------------------------------
--- cut here: end ----------------------------------------------------
 */
 //
 // ===
 //
 // e.g. // QuickHelp( HELPDEFFNTextSearchHelpTseB )
 // e.g. HELPDEF HELPDEFFNTextSearchHelpTseB
 // e.g.  title = "FNTextSearchHelpTseB() help" // The help's caption
 // e.g.  x = 100 // Location
 // e.g.  y = 3 // Location
 // e.g.  //
 // e.g.  // The actual help text
 // e.g.  //
 // e.g.  "Usage:"
 // e.g.  "//"
 // e.g.  "1. Run this TSE macro"
 // e.g.  "2. Then press <CtrlAlt F1> to show this help."
 // e.g.  "3. Press <Shift Escape> to quit."
 // e.g.  "//"
 // e.g.  ""
 // e.g.  "Key: Definitions:"
 // e.g.  ""
 // e.g.  "<> = do something"
 // e.g. END
 //
 INTEGER B = FALSE
 //
 PushKey( <A> )
 //
 SearchHelp()
 //
 B = TRUE
 //
 RETURN( B )
 //
END
