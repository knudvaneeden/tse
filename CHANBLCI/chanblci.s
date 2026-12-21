FORWARD INTEGER PROC FNBlockCheckChangeNumberRenumberCountColumnIncreaseB( INTEGER i1 )
FORWARD INTEGER PROC FNNumberColumnI( VAR STRING s1 )
FORWARD INTEGER PROC FNRenumberLevelB( VAR INTEGER i1, INTEGER i2, INTEGER i3, INTEGER i4, INTEGER i5, INTEGER i6 )
FORWARD PROC Main()


// --- MAIN --- //

PROC Main()
 INTEGER startNumberI = 1
 INTEGER showSuccessI = 1
 INTEGER resultI = FALSE
 STRING iniFileS[255] = ""
 //
 // Read configuration beside the executing compiled macro.
 iniFileS = Format( SplitPath( CurrMacroFilename(), _DRIVE_ | _PATH_ ), "chanblci.ini" )
 startNumberI = GetProfileInt( "chanblci", "startnumber", 1, iniFileS )
 showSuccessI = GetProfileInt( "chanblci", "showsuccess", 1, iniFileS )
 IF ( startNumberI < 1 )
  Warn( "CHANBLCI: startnumber must be positive" )
  RETURN()
 ENDIF
 resultI = FNBlockCheckChangeNumberRenumberCountColumnIncreaseB( startNumberI )
 IF ( ( NOT resultI ) OR ( showSuccessI <> 0 ) )
  Message( resultI )
 ENDIF
END

<F12> Main()

// --- LIBRARY --- //

// library: block: change: number: renumber: count: column: increase <description>mark a column block containing the numbers at all indentation levels, then run this macro</description> <version control></version control> <version>1.0.0.0.32</version> (filenamemacro=chanblci\chanblci.s) [<Program>] [<Research>] [kn, amv, mo, 04-04-2005 17:44:03]
INTEGER PROC FNBlockCheckChangeNumberRenumberCountColumnIncreaseB( INTEGER minI )
 // e.g. PROC Main()
 // e.g.  Message( FNBlockCheckChangeNumberRenumberCountColumnIncreaseB( 1 ) ) // gives e.g. TRUE if successfully increased all numbers with 1.
 // e.g. END
 // e.g.
 // e.g. <F12> Main()
 //
 INTEGER lineI = 0
 INTEGER lastLineI = 0
 INTEGER firstColI = 0
 INTEGER lastColI = 0
 INTEGER colI = 0
 STRING s[255] = ""
 //
 IF ( NOT ( IsBlockMarked() == _COLUMN_ ) )
  Warn( "Please mark a column block" )
  RETURN( FALSE )
 ENDIF
 GotoBlockBegin()
 lineI = Query( BlockBegLine )
 lastLineI = Query( BlockEndLine )
 firstColI = Query( BlockBegCol )
 lastColI = Query( BlockEndCol )
 //
 // Process the selected rows from top to bottom, without sorting.
 WHILE ( lineI <= lastLineI )
  GotoLine( lineI )
  colI = FNNumberColumnI( s )
  IF ( colI == 0 )
   lineI = lineI + 1
  ELSE
   IF ( NOT FNRenumberLevelB( lineI, lastLineI, colI, firstColI, lastColI, minI ) )
    Warn( "Renumbering could not be completed" )
    RETURN( FALSE )
   ENDIF
  ENDIF
 ENDWHILE
 RETURN( TRUE )
END

// library: number: column <description></description> <version control></version control> <version>1.0.0.0.2</version> <version control></version control> (filenamemacro=colununc.s) [<Program>] [<Research>] [kn, ri, su, 20-12-2026 01:54:31]
INTEGER PROC FNNumberColumnI( VAR STRING s )
 // e.g. PROC Main()
 // e.g.  STRING s[255] = "test"
 // e.g.  Message( FNNumberColumnI( s ) ) // gives e.g. 0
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
 // e.g. // QuickHelp( HELPDEFFNNumberColumnI )
 // e.g. HELPDEF HELPDEFFNNumberColumnI
 // e.g.  title = "FNNumberColumnI( VAR s1 ) help" // The help's caption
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
 // Return the column of the initial number followed by a period.
 // Ignore blank lines, unnumbered text, and non-positive numbers.
 // Spaces and hard tabs are accepted as indentation.
 INTEGER posI = 1
 INTEGER startI = 0
 STRING chS[1] = ""
 s = ""
 chS = GetText( posI, 1 )
 WHILE ( ( chS == " " ) OR ( chS == Chr( 9 ) ) )
  posI = posI + 1
  chS = GetText( posI, 1 )
 ENDWHILE
 startI = posI
 WHILE ( ( Length( chS ) == 1 ) AND ( StrFind( chS, "0123456789" ) > 0 ) )
  posI = posI + 1
  chS = GetText( posI, 1 )
 ENDWHILE
 IF ( ( posI == startI ) OR ( NOT ( chS == "." ) ) OR ( posI - startI > 255 ) )
  RETURN( 0 )
 ENDIF
 s = GetText( startI, posI - startI )
 IF ( Val( s ) <= 0 )
  RETURN( 0 )
 ENDIF
 GotoPos( startI )
 RETURN( CurrCol() )
END

// library: renumber: level <description></description> <version control></version control> <version>1.0.0.0.2</version> <version control></version control> (filenamemacro=levererl.s) [<Program>] [<Research>] [kn, ri, su, 20-12-2026 01:53:45]
INTEGER PROC FNRenumberLevelB( VAR INTEGER lineI, INTEGER lastLineI, INTEGER levelI, INTEGER firstColI, INTEGER lastColI, INTEGER minI )
 // e.g. PROC Main()
 // e.g.  INTEGER lineI = 1
 // e.g.  STRING s2[255] = "2"
 // e.g.  STRING s3[255] = "3"
 // e.g.  STRING s4[255] = "4"
 // e.g.  STRING s5[255] = "5"
 // e.g.  STRING s6[255] = "6"
 // e.g.  Message( FNRenumberLevelB( lineI, Val( s2 ), Val( s3 ), Val( s4 ), Val( s5 ), Val( s6 ) ) ) // gives e.g. ...""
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
 //
 // Each call handles one sibling group at a single indentation level.
 // A deeper group starts at 1; returning from it resumes the parent count.
 // A lower indentation ends this group. lineI is left on that next entry.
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
 // e.g. // QuickHelp( HELPDEFFNRenumberLevelB, Val, Val, Val, Val, Val ) )
 // e.g. HELPDEF HELPDEFFNRenumberLevelB, Val, Val, Val, Val, Val )
 // e.g.  title = "FNRenumberLevelB( VAR Val( s1 ), Val( s2 ), Val( s3 ), Val( s4 ), Val( s5 ), Val( s6 ) ) help" // The help's caption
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
 INTEGER scanI = 0
 INTEGER colI = 0
 INTEGER widthI = 0
 INTEGER countI = 0
 STRING s[255] = ""
 STRING numberS[255] = ""
 scanI = lineI
 countI = minI - 1
 //
 // Determine the zero-padding style of this group before editing.
 // Thus even an original "12." can become "01." in a padded group.
 WHILE ( scanI <= lastLineI )
  GotoLine( scanI )
  colI = FNNumberColumnI( s )
  IF ( ( colI > 0 ) AND ( colI < levelI ) )
   BREAK
  ENDIF
  IF ( ( colI == levelI ) AND ( colI >= firstColI ) AND ( colI + Length( s ) - 1 <= lastColI ) )
   IF ( ( SubStr( s, 1, 1 ) == "0" ) AND ( Length( s ) > widthI ) )
    widthI = Length( s )
   ENDIF
  ENDIF
  scanI = scanI + 1
 ENDWHILE
 //
 WHILE ( lineI <= lastLineI )
  GotoLine( lineI )
  colI = FNNumberColumnI( s )
  IF ( colI == 0 )
   // Blank and unnumbered lines do not interrupt a group.
   lineI = lineI + 1
  ELSE
   IF ( colI < levelI )
    RETURN( TRUE )
   ENDIF
   IF ( colI > levelI )
    IF ( NOT FNRenumberLevelB( lineI, lastLineI, colI, firstColI, lastColI, 1 ) )
     RETURN( FALSE )
    ENDIF
   ELSE
    // Edit only numbers fully inside the marked columns.
    IF ( ( colI >= firstColI ) AND ( colI + Length( s ) - 1 <= lastColI ) )
     countI = countI + 1
     numberS = Str( countI )
     WHILE ( Length( numberS ) < widthI )
      numberS = Format( "0", numberS )
     ENDWHILE
     IF ( NOT ( s == numberS ) )
      // Replace exactly one occurrence on the current line, starting
      // at the number. Do not change repeated numbers in the line text.
      IF ( NOT LReplace( s, numberS, "c1" ) )
       RETURN( FALSE )
      ENDIF
     ENDIF
    ENDIF
    lineI = lineI + 1
   ENDIF
  ENDIF
 ENDWHILE
 RETURN( TRUE )
END
