FORWARD PROC Main()
FORWARD STRING PROC FNStringGetEquationRootNewtonraphsonOnlineS( STRING s1, STRING s2, STRING s3, STRING s4 )


// --- MAIN --- //

//
// #DEFINE DEBUG 1
#DEFINE DEBUG 0
//
// #DEFINE TSEREMOTESERVER 1
#DEFINE TSEREMOTESERVER 0
//
PROC Main()
 // STRING s1[255] = GetHistoryStr( _EDIT_HISTORY_, 1 ) // change this
 //
 STRING s1[255] = "x*x-2"
 STRING s2[255] = "2*x"
 STRING s3[255] = "3"
 STRING s4[255] = "10"
 //
 // STRING s1[255] = "x*x*x-x-1"
 // STRING s2[255] = "3*x*x-1"
 // STRING s3[255] = "1.5"
 // STRING s4[255] = "1"
 //
 // STRING s1[255] = "sin(x)"
 // STRING s2[255] = "cos(x)"
 // STRING s3[255] = "3"
 // STRING s4[255] = "10"
 //
 STRING s200[255] = ""
 STRING fileNameMacroS[255] = "c:/bbc/taal/getstnon.mac" // must be the exact name of this TSE macro
 STRING s[255] = ""
 //
 #IF TSEREMOTESERVER
  //
  s1 = GetGlobalStr( Format( "CmdLineParameter:", fileNameMacroS, ":1" ) )
  s2 = GetGlobalStr( Format( "CmdLineParameter:", fileNameMacroS, ":2" ) )
  s3 = GetGlobalStr( Format( "CmdLineParameter:", fileNameMacroS, ":3" ) )
  s4 = GetGlobalStr( Format( "CmdLineParameter:", fileNameMacroS, ":4" ) )
  //
 #ELSE
  IF EquiStr( Trim( Query( MacroCmdLine ) ), "" )
   //
   IF ( NOT ( Ask( "string: get: equation: root: newtonraphson: functionS = ", s1, _EDIT_HISTORY_ ) ) AND ( Length( s1 ) > 0 ) ) RETURN() ENDIF
   IF ( NOT ( Ask( "string: get: equation: root: newtonraphson: derivativeS = ", s2, _EDIT_HISTORY_ ) ) AND ( Length( s2 ) > 0 ) ) RETURN() ENDIF
   IF ( NOT ( Ask( "string: get: equation: root: newtonraphson: guessS = ", s3, _EDIT_HISTORY_ ) ) AND ( Length( s3 ) > 0 ) ) RETURN() ENDIF
   IF ( NOT ( Ask( "string: get: equation: root: newtonraphson: maxIterationS = ", s4, _EDIT_HISTORY_ ) ) AND ( Length( s4 ) > 0 ) ) RETURN() ENDIF
   //
  ELSE
   //
   s200 = Query( MacroCmdLine )
   s1 = GetToken( s200, " ", 1 )
   s2 = GetToken( s200, " ", 2 )
   s3 = GetToken( s200, " ", 3 )
   s4 = GetToken( s200, " ", 4 )
   //
  ENDIF
  //
 #ENDIF
 //
 s = FNStringGetEquationRootNewtonraphsonOnlineS( s1, s2, s3, s4 )
 IF Length( s ) == 0 RETURN() ENDIF
 Message( s )
 //
 #IF TSEREMOTESERVER
  //
  FWrite( _STDOUT_, s )
  Exit()
 #ELSE
  #IFDEF WIN32
    Message( s, ":", " ", "copied to the Microsoft Windows clipboard" ) // gives e.g. "-2"
  #ENDIF
  //
  #IFDEF LINUX
   CopyToClipboard( s )
   Message( s, ":", " ", "copied to the TSE clipboard" )
  #ENDIF
  //
 #ENDIF
 //
END

<Ctrl F12> Main()

// --- LIBRARY --- //

// library: string: get: equation: root: newtonraphson: online <description></description> <version control></version control> <version>1.0.0.0.12</version> <version control></version control> (filenamemacro=getstnon.s) [<Program>] [<Research>] [kn, ri, mo, 07-07-2025 19:18:23]
STRING PROC FNStringGetEquationRootNewtonraphsonOnlineS( STRING functionS, STRING derivativeS, STRING guessS, STRING maxIterationS)
 // e.g. //
 // e.g. // #DEFINE DEBUG 1
 // e.g. #DEFINE DEBUG 0
 // e.g. //
 // e.g. // #DEFINE TSEREMOTESERVER 1
 // e.g. #DEFINE TSEREMOTESERVER 0
 // e.g. //
 // e.g. PROC Main()
 // e.g.  // STRING s1[255] = GetHistoryStr( _EDIT_HISTORY_, 1 ) // change this
 // e.g.  //
 // e.g.  STRING s1[255] = "x*x-2"
 // e.g.  STRING s2[255] = "2*x"
 // e.g.  STRING s3[255] = "3"
 // e.g.  STRING s4[255] = "10"
 // e.g.  //
 // e.g.  // STRING s1[255] = "x*x*x-x-1"
 // e.g.  // STRING s2[255] = "3*x*x-1"
 // e.g.  // STRING s3[255] = "1.5"
 // e.g.  // STRING s4[255] = "1"
 // e.g.  //
 // e.g.  // STRING s1[255] = "sin(x)"
 // e.g.  // STRING s2[255] = "cos(x)"
 // e.g.  // STRING s3[255] = "3"
 // e.g.  // STRING s4[255] = "10"
 // e.g.  //
 // e.g.  STRING s200[255] = ""
 // e.g.  STRING fileNameMacroS[255] = "c:/bbc/taal/getstnon.mac" // must be the exact name of this TSE macro
 // e.g.  STRING s[255] = ""
 // e.g.  //
 // e.g.  #IF TSEREMOTESERVER
 // e.g.   //
 // e.g.   s1 = GetGlobalStr( Format( "CmdLineParameter:", fileNameMacroS, ":1" ) )
 // e.g.   s2 = GetGlobalStr( Format( "CmdLineParameter:", fileNameMacroS, ":2" ) )
 // e.g.   s3 = GetGlobalStr( Format( "CmdLineParameter:", fileNameMacroS, ":3" ) )
 // e.g.   s4 = GetGlobalStr( Format( "CmdLineParameter:", fileNameMacroS, ":4" ) )
 // e.g.   //
 // e.g.  #ELSE
 // e.g.   IF EquiStr( Trim( Query( MacroCmdLine ) ), "" )
 // e.g.    //
 // e.g.    IF ( NOT ( Ask( "string: get: equation: root: newtonraphson: functionS = ", s1, _EDIT_HISTORY_ ) ) AND ( Length( s1 ) > 0 ) ) RETURN() ENDIF
 // e.g.    IF ( NOT ( Ask( "string: get: equation: root: newtonraphson: derivativeS = ", s2, _EDIT_HISTORY_ ) ) AND ( Length( s2 ) > 0 ) ) RETURN() ENDIF
 // e.g.    IF ( NOT ( Ask( "string: get: equation: root: newtonraphson: guessS = ", s3, _EDIT_HISTORY_ ) ) AND ( Length( s3 ) > 0 ) ) RETURN() ENDIF
 // e.g.    IF ( NOT ( Ask( "string: get: equation: root: newtonraphson: maxIterationS = ", s4, _EDIT_HISTORY_ ) ) AND ( Length( s4 ) > 0 ) ) RETURN() ENDIF
 // e.g.    //
 // e.g.   ELSE
 // e.g.    //
 // e.g.    s200 = Query( MacroCmdLine )
 // e.g.    s1 = GetToken( s200, " ", 1 )
 // e.g.    s2 = GetToken( s200, " ", 2 )
 // e.g.    s3 = GetToken( s200, " ", 3 )
 // e.g.    s4 = GetToken( s200, " ", 4 )
 // e.g.    //
 // e.g.   ENDIF
 // e.g.   //
 // e.g.  #ENDIF
 // e.g.  //
 // e.g.  Message( FNStringGetEquationRootNewtonraphsonOnlineS( s1, s2, s3, s4 ) ) // gives e.g. "1.4142137800472"
 // e.g.  //
 // e.g.  #IF TSEREMOTESERVER
 // e.g.   //
 // e.g.   s = GetStrFromWinClip()
 // e.g.   FWrite( _STDOUT_, s )
 // e.g.   Exit()
 // e.g.  #ELSE
 // e.g.   #IFDEF WIN32
 // e.g.     s = GetStrFromWinClip()
 // e.g.     Message( s, ":", " ", "copied to the Microsoft Windows clipboard" ) // gives e.g. "-2"
 // e.g.   #ENDIF
 // e.g.   //
 // e.g.   #IFDEF LINUX
 // e.g.    s = GetStrFromWinClip() // check further, this will not work
 // e.g.    CopyToClipboard( s )
 // e.g.    Message( s, ":", " ", "copied to the TSE clipboard" )
 // e.g.   #ENDIF
 // e.g.   //
 // e.g.  #ENDIF
 // e.g.  //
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
 // e.g. // QuickHelp( HELPDEFFNStringGetEquationRootNewtonraphsonOnlineS )
 // e.g. HELPDEF HELPDEFFNStringGetEquationRootNewtonraphsonOnlineS
 // e.g.  title = "FNStringGetEquationRootNewtonraphsonOnlineS( s1, s2, s3 ) help" // The help's caption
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
 INTEGER bufferI = 0
 INTEGER resultBufferI = 0
 INTEGER i = 0
 INTEGER dosResultI = 0
 INTEGER dosStatusI = 0
 STRING s[255] = ""
 STRING macroDirectoryS[255] = ""
 STRING plotPathS[255] = ""
 STRING plotLiteralS[255] = ""
 STRING markerPathS[255] = ""
 STRING scriptPathS[255] = ""
 STRING logPathS[255] = ""
 // Resolve the path of the executing .mac, not the current directory.
 macroDirectoryS = SplitPath( CurrMacroFilename(), _DRIVE_|_PATH_ )
 IF Length( macroDirectoryS ) == 0 OR Length( macroDirectoryS ) > 225
  Warn( "Cannot determine a valid macro directory for plot.png" )
  RETURN( "" )
 ENDIF
 IF macroDirectoryS[Length( macroDirectoryS )] <> Chr( 92 ) AND macroDirectoryS[Length( macroDirectoryS )] <> "/"
  macroDirectoryS = Format( macroDirectoryS, Chr( 92 ) )
 ENDIF
 plotPathS = Format( macroDirectoryS, "plot.png" )
 markerPathS = Format( plotPathS, ".ok" )
 scriptPathS = Format( macroDirectoryS, "getstnon.ps1" )
 logPathS = Format( macroDirectoryS, "getstnon_powershell.log" )
 // Escape apostrophes for a PowerShell single-quoted string literal.
 FOR i = 1 TO Length( plotPathS )
  IF Length( plotLiteralS ) > 220
   Warn( "Plot path is too long for the generated PowerShell line" )
   RETURN( "" )
  ENDIF
  IF plotPathS[i] == "'"
   plotLiteralS = Format( plotLiteralS, "''" )
  ELSE
   plotLiteralS = Format( plotLiteralS, plotPathS[i] )
  ENDIF
 ENDFOR
 //
 PushPosition() // 1
 bufferI = CreateTempBuffer()
 PopPosition() // 1
 //
 AddLine( Format( '# getstnon.ps1 - Version 1.0.0.0.12' ), bufferI )
 AddLine( Format( '# Newton-raphsonOnline Method Implementation with Visual Plot Generation' ), bufferI )
 AddLine( Format( '# Author: PowerShell Newton-raphsonOnline Visualizer' ), bufferI )
 AddLine( Format( '# Usage: .\NewtonraphsonOnlinePlot.ps1 -Function "x*x-2" -Derivative "2*x" -InitialGuess 1.5 -MaxIterations 10' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( 'param(' ), bufferI )
 AddLine( Format( '    [Parameter(Mandatory=$true)]' ), bufferI )
 AddLine( Format( '    [string]$Function,' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    [Parameter(Mandatory=$true)]' ), bufferI )
 AddLine( Format( '    [string]$Derivative,' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    [Parameter(Mandatory=$false)]' ), bufferI )
 AddLine( Format( '    [double]$InitialGuess = 1.0,' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    [Parameter(Mandatory=$false)]' ), bufferI )
 AddLine( Format( '    [int]$MaxIterations = 10,' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    [Parameter(Mandatory=$false)]' ), bufferI )
 AddLine( Format( '    [double]$Tolerance = 1e-6,' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    [Parameter(Mandatory=$false)]' ), bufferI )
 AddLine( Format( '    [string]$OutputPath = ', "'", plotLiteralS, "'", ',' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    [Parameter(Mandatory=$false)]' ), bufferI )
 AddLine( Format( '    [double]$PlotRangeMin = -3,' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    [Parameter(Mandatory=$false)]' ), bufferI )
 AddLine( Format( '    [double]$PlotRangeMax = 3' ), bufferI )
 AddLine( Format( ')' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '$ErrorActionPreference = "Stop"' ), bufferI )
 AddLine( Format( '$culture = [System.Globalization.CultureInfo]::InvariantCulture' ), bufferI )
 AddLine( Format( '[System.Threading.Thread]::CurrentThread.CurrentCulture = $culture' ), bufferI )
 AddLine( Format( '$script:LogPath = Join-Path $PSScriptRoot "getstnon_powershell.log"' ), bufferI )
 AddLine( Format( '[System.IO.File]::WriteAllText($script:LogPath, "")' ), bufferI )
 AddLine( Format( 'function Write-Log {' ), bufferI )
 AddLine( Format( '    param([string]$Level, [string]$Message, [System.Management.Automation.InvocationInfo]$Location = $null)' ), bufferI )
 AddLine( Format( '    if ($null -eq $Location) { $Location = $MyInvocation }' ), bufferI )
 AddLine( Format( '    $stamp = [DateTime]::Now.ToString("yyyy-MM-dd HH:mm:ss", [System.Globalization.CultureInfo]::InvariantCulture)' ), bufferI )
 AddLine( Format( '    $name = [System.IO.Path]::GetFileName($Location.ScriptName)' ), bufferI )
 AddLine( Format( '    if (-not $name) { $name = "getstnon.ps1" }' ), bufferI )
 AddLine( Format( '    $Message = $Message -replace "[\r\n]+", " "' ), bufferI )
 AddLine( Format( '    $entry = "{0} {1}:{2}:{3} {4} {5}" -f $stamp, $name, $Location.ScriptLineNumber, $Location.OffsetInLine, $Level, $Message' ), bufferI )
 AddLine( Format( '    [System.IO.File]::AppendAllText($script:LogPath, $entry + [Environment]::NewLine)' ), bufferI )
 AddLine( Format( '    Write-Host $entry' ), bufferI )
 AddLine( Format( '}' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( 'Write-Log INFO "Version: 1.0.0.0.12"' ), bufferI )
 AddLine( Format( 'Write-Log INFO "Requested output: $OutputPath"' ), bufferI )
 AddLine( Format( '# Load required assemblies' ), bufferI )
 AddLine( Format( 'try {' ), bufferI )
 AddLine( Format( '    Add-Type -AssemblyName System.Drawing' ), bufferI )
 AddLine( Format( '    Add-Type -AssemblyName System.Windows.Forms' ), bufferI )
 AddLine( Format( '} catch {' ), bufferI )
 AddLine( Format( '    Write-Log ERROR $_.Exception.Message $_.InvocationInfo' ), bufferI )
 AddLine( Format( '    exit 1' ), bufferI )
 AddLine( Format( '}' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '# Function to evaluate mathematical expressions' ), bufferI )
 AddLine( Format( 'function Evaluate-Expression {' ), bufferI )
 AddLine( Format( '    param([string]$Expression, [double]$x)' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    # Replace x with actual value and common math functions' ), bufferI )
 AddLine( Format( '    $expr = $Expression -creplace "\bx\b", "($($x.ToString([System.Globalization.CultureInfo]::InvariantCulture)))"' ), bufferI )
 AddLine( Format( '    if ($expr.Contains("^")) { throw "Use multiplication (x*x) or [Math]::Pow(x,2), not ^." }' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    # Handle math functions - be more careful with replacements' ), bufferI )
 AddLine( Format(    "$expr = $expr -replace '\bsin\b', '[Math]::Sin'" ), bufferI )
 AddLine( Format(    "$expr = $expr -replace '\bcos\b', '[Math]::Cos'" ), bufferI )
 AddLine( Format(    "$expr = $expr -replace '\btan\b', '[Math]::Tan'" ), bufferI )
 AddLine( Format(    "$expr = $expr -replace '\bln\b', '[Math]::Log'" ), bufferI )
 AddLine( Format(    "$expr = $expr -replace '\blog\b', '[Math]::Log10'" ), bufferI )
 AddLine( Format(    "$expr = $expr -replace '\bsqrt\b', '[Math]::Sqrt'" ), bufferI )
 AddLine( Format(    "$expr = $expr -replace '\bexp\b', '[Math]::Exp'" ), bufferI )
 AddLine( Format(    "$expr = $expr -replace '\babs\b', '[Math]::Abs'" ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    try {' ), bufferI )
 AddLine( Format( '        $result = Invoke-Expression $expr' ), bufferI )
 AddLine( Format( '        return $result' ), bufferI )
 AddLine( Format( '    }' ), bufferI )
 AddLine( Format( '    catch {' ), bufferI )
 AddLine( Format( '        Write-Log ERROR "Error evaluating: $expr (original: $Expression with x=$x)"' ), bufferI )
 AddLine( Format( '        throw "Error evaluating expression: $expr"' ), bufferI )
 AddLine( Format( '    }' ), bufferI )
 AddLine( Format( '}' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '# Newton-raphsonOnline implementation' ), bufferI )
 AddLine( Format( 'function Invoke-NewtonraphsonOnline {' ), bufferI )
 AddLine( Format( '    param(' ), bufferI )
 AddLine( Format( '        [string]$f,' ), bufferI )
 AddLine( Format( '        [string]$df,' ), bufferI )
 AddLine( Format( '        [double]$x0,' ), bufferI )
 AddLine( Format( '        [int]$maxIter,' ), bufferI )
 AddLine( Format( '        [double]$tol' ), bufferI )
 AddLine( Format( '    )' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    $iterations = @()' ), bufferI )
 AddLine( Format( '    $x = $x0' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    for ($i = 0; $i -lt $maxIter; $i++) {' ), bufferI )
 AddLine( Format( '        $fx = Evaluate-Expression $f $x' ), bufferI )
 AddLine( Format( '        $dfx = Evaluate-Expression $df $x' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '        if ([Math]::Abs($dfx) -lt 1e-12) {' ), bufferI )
 AddLine( Format( '            Write-Log WARN "Derivative is too small at x = $x. Stopping."' ), bufferI )
 AddLine( Format( '            break' ), bufferI )
 AddLine( Format( '        }' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '        $x_new = $x - ($fx / $dfx)' ), bufferI )
 AddLine( Format( '        Write-Log INFO "Iteration $($i+1): x=$x f(x)=$fx derivative=$dfx next=$x_new"' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '        # Store iteration data' ), bufferI )
 AddLine( Format( '        $iterations += [PSCustomObject]@{' ), bufferI )
 AddLine( Format( '            Iteration = $i' ), bufferI )
 AddLine( Format( '            X = $x' ), bufferI )
 AddLine( Format( '            FX = $fx' ), bufferI )
 AddLine( Format( '            DFX = $dfx' ), bufferI )
 AddLine( Format( '            X_New = $x_new' ), bufferI )
 AddLine( Format( '            Error = [Math]::Abs($x_new - $x)' ), bufferI )
 AddLine( Format( '        }' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '        if ([Math]::Abs($x_new - $x) -lt $tol) {' ), bufferI )
 AddLine( Format( '            Write-Log INFO "Converged after $($i+1) iterations."' ), bufferI )
 AddLine( Format( '            $x = $x_new' ), bufferI )
 AddLine( Format( '            break' ), bufferI )
 AddLine( Format( '        }' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '        $x = $x_new' ), bufferI )
 AddLine( Format( '    }' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    return [PSCustomObject]@{' ), bufferI )
 AddLine( Format( '        Iterations = $iterations' ), bufferI )
 AddLine( Format( '        Root = [double]$x' ), bufferI )
 AddLine( Format( '    }' ), bufferI )
 AddLine( Format( '}' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '# Create plot' ), bufferI )
 AddLine( Format( 'function Create-Plot {' ), bufferI )
 AddLine( Format( '    param(' ), bufferI )
 AddLine( Format( '        [string]$func,' ), bufferI )
 AddLine( Format( '        [array]$iterations,' ), bufferI )
 AddLine( Format( '        [double]$root,' ), bufferI )
 AddLine( Format( '        [double]$xMin,' ), bufferI )
 AddLine( Format( '        [double]$xMax,' ), bufferI )
 AddLine( Format( '        [string]$outputPath' ), bufferI )
 AddLine( Format( '    )' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    # Create bitmap and graphics' ), bufferI )
 AddLine( Format( '    $width = 800' ), bufferI )
 AddLine( Format( '    $height = 600' ), bufferI )
 AddLine( Format( '    $bitmap = New-Object System.Drawing.Bitmap($width, $height)' ), bufferI )
 AddLine( Format( '    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)' ), bufferI )
 AddLine( Format( '    $graphics.Clear([System.Drawing.Color]::White)' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    # Set up coordinate system' ), bufferI )
 AddLine( Format( '    $margin = 80' ), bufferI )
 AddLine( Format( '    $plotWidth = $width - 2 * $margin' ), bufferI )
 AddLine( Format( '    $plotHeight = $height - 2 * $margin' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    # Calculate function values for plotting' ), bufferI )
 AddLine( Format( '    $xValues = @()' ), bufferI )
 AddLine( Format( '    $yValues = @()' ), bufferI )
 AddLine( Format( '    $steps = 200' ), bufferI )
 AddLine( Format( '    $dx = ($xMax - $xMin) / $steps' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    for ($i = 0; $i -le $steps; $i++) {' ), bufferI )
 AddLine( Format( '        $x = $xMin + $i * $dx' ), bufferI )
 AddLine( Format( '        try {' ), bufferI )
 AddLine( Format( '            $y = Evaluate-Expression $func $x' ), bufferI )
 AddLine( Format( '            $xValues += $x' ), bufferI )
 AddLine( Format( '            $yValues += $y' ), bufferI )
 AddLine( Format( '        }' ), bufferI )
 AddLine( Format( '        catch {' ), bufferI )
 AddLine( Format( '            # Skip invalid points' ), bufferI )
 AddLine( Format( '        }' ), bufferI )
 AddLine( Format( '    }' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    # Find y-axis range' ), bufferI )
 AddLine( Format( '    $yMin = ($yValues | Measure-Object -Minimum).Minimum' ), bufferI )
 AddLine( Format( '    $yMax = ($yValues | Measure-Object -Maximum).Maximum' ), bufferI )
 AddLine( Format( '    $yRange = $yMax - $yMin' ), bufferI )
 AddLine( Format( '    $yMin -= $yRange * 0.1' ), bufferI )
 AddLine( Format( '    $yMax += $yRange * 0.1' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    # Transform coordinates to screen coordinates' ), bufferI )
 AddLine( Format( '    function Transform-X($x) {' ), bufferI )
 AddLine( Format( '        return $margin + ($x - $xMin) / ($xMax - $xMin) * $plotWidth' ), bufferI )
 AddLine( Format( '    }' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    function Transform-Y($y) {' ), bufferI )
 AddLine( Format( '        return $height - $margin - ($y - $yMin) / ($yMax - $yMin) * $plotHeight' ), bufferI )
 AddLine( Format( '    }' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    # Draw axes and labels' ), bufferI )
 AddLine( Format( '    $axisPen = New-Object System.Drawing.Pen([System.Drawing.Color]::Black, 2)' ), bufferI )
 AddLine( Format( '    $gridPen = New-Object System.Drawing.Pen([System.Drawing.Color]::LightGray, 1)' ), bufferI )
 AddLine( Format( '    $axisFont = New-Object System.Drawing.Font("Arial", 10)' ), bufferI )
 AddLine( Format( '    $labelFont = New-Object System.Drawing.Font("Arial", 12, [System.Drawing.FontStyle]::Bold)' ), bufferI )
 AddLine( Format( '    $blackBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::Black)' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    # X-axis' ), bufferI )
 AddLine( Format( '    $xAxisY = Transform-Y 0' ), bufferI )
 AddLine( Format( '    $graphics.DrawLine($axisPen, $margin, $xAxisY, $width - $margin, $xAxisY)' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    # Y-axis' ), bufferI )
 AddLine( Format( '    $yAxisX = Transform-X 0' ), bufferI )
 AddLine( Format( '    $graphics.DrawLine($axisPen, $yAxisX, $margin, $yAxisX, $height - $margin)' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    # X-axis labels and tick marks' ), bufferI )
 AddLine( Format( '    $xStep = ($xMax - $xMin) / 10' ), bufferI )
 AddLine( Format( '    for ($i = 0; $i -le 10; $i++) {' ), bufferI )
 AddLine( Format( '        $xVal = $xMin + $i * $xStep' ), bufferI )
 AddLine( Format( '        $xPos = Transform-X $xVal' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '        # Draw tick mark' ), bufferI )
 AddLine( Format( '        $graphics.DrawLine($axisPen, $xPos, $xAxisY - 5, $xPos, $xAxisY + 5)' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '        # Draw label' ), bufferI )
 AddLine( Format( '        if ([Math]::Abs($xVal) -lt 0.001) { $xVal = 0 }  # Clean up near-zero values' ), bufferI )
 AddLine( Format( '        $labelText = [Math]::Round($xVal, 2).ToString()' ), bufferI )
 AddLine( Format( '        $labelSize = $graphics.MeasureString($labelText, $axisFont)' ), bufferI )
 AddLine( Format( '        $graphics.DrawString($labelText, $axisFont, $blackBrush, $xPos - $labelSize.Width/2, $xAxisY + 10)' ), bufferI )
 AddLine( Format( '    }' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    # Y-axis labels and tick marks' ), bufferI )
 AddLine( Format( '    $yStep = ($yMax - $yMin) / 10' ), bufferI )
 AddLine( Format( '    for ($i = 0; $i -le 10; $i++) {' ), bufferI )
 AddLine( Format( '        $yVal = $yMin + $i * $yStep' ), bufferI )
 AddLine( Format( '        $yPos = Transform-Y $yVal' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '        # Draw tick mark' ), bufferI )
 AddLine( Format( '        $graphics.DrawLine($axisPen, $yAxisX - 5, $yPos, $yAxisX + 5, $yPos)' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '        # Draw label (skip the one at origin to avoid overlap)' ), bufferI )
 AddLine( Format( '        if ([Math]::Abs($yVal) -gt 0.001) {' ), bufferI )
 AddLine( Format( '            $labelText = [Math]::Round($yVal, 2).ToString()' ), bufferI )
 AddLine( Format( '            $labelSize = $graphics.MeasureString($labelText, $axisFont)' ), bufferI )
 AddLine( Format( '            $graphics.DrawString($labelText, $axisFont, $blackBrush, $yAxisX - $labelSize.Width - 10, $yPos - $labelSize.Height/2)' ), bufferI )
 AddLine( Format( '        }' ), bufferI )
 AddLine( Format( '    }' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    # Axis labels' ), bufferI )
 AddLine( Format( '    $graphics.DrawString("x", $labelFont, $blackBrush, $width - $margin - 20, $xAxisY + 25)' ), bufferI )
 AddLine( Format( '    $graphics.DrawString("f(x)", $labelFont, $blackBrush, $yAxisX - 35, $margin - 5)' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    # Draw function curve' ), bufferI )
 AddLine( Format( '    $funcPen = New-Object System.Drawing.Pen([System.Drawing.Color]::Blue, 2)' ), bufferI )
 AddLine( Format( '    for ($i = 0; $i -lt $xValues.Count - 1; $i++) {' ), bufferI )
 AddLine( Format( '        $x1 = Transform-X $xValues[$i]' ), bufferI )
 AddLine( Format( '        $y1 = Transform-Y $yValues[$i]' ), bufferI )
 AddLine( Format( '        $x2 = Transform-X $xValues[$i + 1]' ), bufferI )
 AddLine( Format( '        $y2 = Transform-Y $yValues[$i + 1]' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '        if ($y1 -ge 0 -and $y1 -le $height -and $y2 -ge 0 -and $y2 -le $height) {' ), bufferI )
 AddLine( Format( '            $graphics.DrawLine($funcPen, $x1, $y1, $x2, $y2)' ), bufferI )
 AddLine( Format( '        }' ), bufferI )
 AddLine( Format( '    }' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    # Draw Newton-raphsonOnline iterations' ), bufferI )
 AddLine( Format( '    $tangentPen = New-Object System.Drawing.Pen([System.Drawing.Color]::Red, 1)' ), bufferI )
 AddLine( Format( '    $iterationPen = New-Object System.Drawing.Pen([System.Drawing.Color]::Orange, 1)' ), bufferI )
 AddLine( Format( '    $pointBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::Red)' ), bufferI )
 AddLine( Format( '    $font = New-Object System.Drawing.Font("Arial", 8)' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    foreach ($iter in $iterations) {' ), bufferI )
 AddLine( Format( '        $x = $iter.X' ), bufferI )
 AddLine( Format( '        $fx = $iter.FX' ), bufferI )
 AddLine( Format( '        $dfx = $iter.DFX' ), bufferI )
 AddLine( Format( '        $x_new = $iter.X_New' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '        # Recalculate the function value to ensure consistency with the plotted curve' ), bufferI )
 AddLine( Format( '        $fx_actual = Evaluate-Expression $func $x' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '        # Draw point on curve using the actual function value' ), bufferI )
 AddLine( Format( '        $px = Transform-X $x' ), bufferI )
 AddLine( Format( '        $py = Transform-Y $fx_actual' ), bufferI )
 AddLine( Format( '        $graphics.FillEllipse($pointBrush, $px - 3, $py - 3, 6, 6)' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '        # Draw tangent line using the actual function value' ), bufferI )
 AddLine( Format( '        if ([Math]::Abs($dfx) -gt 1e-12) {' ), bufferI )
 AddLine( Format( '            # Calculate tangent line equation: y = fx_actual + dfx * (x - current_x)' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '            # Create tangent line that extends across a reasonable range' ), bufferI )
 AddLine( Format( '            $tangentRange = ($xMax - $xMin) * 0.4' ), bufferI )
 AddLine( Format( '            $x1_tangent = $x - $tangentRange' ), bufferI )
 AddLine( Format( '            $x2_tangent = $x + $tangentRange' ), bufferI )
 AddLine( Format( '            $y1_tangent = $fx_actual + $dfx * ($x1_tangent - $x)' ), bufferI )
 AddLine( Format( '            $y2_tangent = $fx_actual + $dfx * ($x2_tangent - $x)' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '            # Transform to screen coordinates' ), bufferI )
 AddLine( Format( '            $tx1 = Transform-X $x1_tangent' ), bufferI )
 AddLine( Format( '            $ty1 = Transform-Y $y1_tangent' ), bufferI )
 AddLine( Format( '            $tx2 = Transform-X $x2_tangent' ), bufferI )
 AddLine( Format( '            $ty2 = Transform-Y $y2_tangent' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '            # Only draw if both points are reasonable (not too far outside the plot)' ), bufferI )
 AddLine( Format( '            $maxScreenDistance = 2000  # pixels' ), bufferI )
 AddLine( Format( '            if ([Math]::Abs($tx1) -lt $maxScreenDistance -and [Math]::Abs($ty1) -lt $maxScreenDistance -and' ), bufferI )
 AddLine( Format( '                [Math]::Abs($tx2) -lt $maxScreenDistance -and [Math]::Abs($ty2) -lt $maxScreenDistance) {' ), bufferI )
 AddLine( Format( '                $graphics.DrawLine($tangentPen, $tx1, $ty1, $tx2, $ty2)' ), bufferI )
 AddLine( Format( '            }' ), bufferI )
 AddLine( Format( '        }' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '        # Draw line from current point to next iteration point on x-axis' ), bufferI )
 AddLine( Format( '        if ($x_new -ge $xMin -and $x_new -le $xMax) {' ), bufferI )
 AddLine( Format( '            $newPx = Transform-X $x_new' ), bufferI )
 AddLine( Format( '            $axisY = Transform-Y 0' ), bufferI )
 AddLine( Format( '            $graphics.DrawLine($iterationPen, $px, $py, $newPx, $axisY)' ), bufferI )
 AddLine( Format( '        }' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '        # Label iteration' ), bufferI )
 AddLine( Format( '        $graphics.DrawString("$($iter.Iteration)", $font, $pointBrush, $px + 5, $py - 15)' ), bufferI )
 AddLine( Format( '    }' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    # Draw root point' ), bufferI )
 AddLine( Format( '    $rootBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::Green)' ), bufferI )
 AddLine( Format( '    $rootX = Transform-X $root' ), bufferI )
 AddLine( Format( '    $rootY = Transform-Y 0' ), bufferI )
 AddLine( Format( '    $graphics.FillEllipse($rootBrush, $rootX - 4, $rootY - 4, 8, 8)' ), bufferI )
 AddLine( Format( '    $graphics.DrawString("Root: $([Math]::Round($root, 6))", $font, $rootBrush, $rootX + 10, $rootY - 20)' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    # Add title and labels' ), bufferI )
 AddLine( Format( '    $titleFont = New-Object System.Drawing.Font("Arial", 14, [System.Drawing.FontStyle]::Bold)' ), bufferI )
 AddLine( Format( '    $labelFont = New-Object System.Drawing.Font("Arial", 12)' ), bufferI )
 AddLine( Format( '    $blackBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::Black)' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    $graphics.DrawString("Newton-raphsonOnline Method: f(x) = $func", $titleFont, $blackBrush, 10, 10)' ), bufferI )
 AddLine( Format( '    $graphics.DrawString("Iterations: $($iterations.Count)", $labelFont, $blackBrush, 10, 35)' ), bufferI )
 AddLine( Format( '    $graphics.DrawString("Final Root: $([Math]::Round($root, 8))", $labelFont, $blackBrush, 10, 55)' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    # Use the absolute output path supplied by TSE' ), bufferI )
 AddLine( Format( '    $fullOutputPath = $outputPath' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    # Save the image' ), bufferI )
 AddLine( Format( '    $bitmap.Save($fullOutputPath, [System.Drawing.Imaging.ImageFormat]::Png)' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    # Clean up' ), bufferI )
 AddLine( Format( '    $graphics.Dispose()' ), bufferI )
 AddLine( Format( '    $bitmap.Dispose()' ), bufferI )
 AddLine( Format( '    $axisPen.Dispose()' ), bufferI )
 AddLine( Format( '    $gridPen.Dispose()' ), bufferI )
 AddLine( Format( '    $funcPen.Dispose()' ), bufferI )
 AddLine( Format( '    $tangentPen.Dispose()' ), bufferI )
 AddLine( Format( '    $iterationPen.Dispose()' ), bufferI )
 AddLine( Format( '    $pointBrush.Dispose()' ), bufferI )
 AddLine( Format( '    $rootBrush.Dispose()' ), bufferI )
 AddLine( Format( '    $blackBrush.Dispose()' ), bufferI )
 AddLine( Format( '    $font.Dispose()' ), bufferI )
 AddLine( Format( '    $titleFont.Dispose()' ), bufferI )
 AddLine( Format( '    $axisFont.Dispose()' ), bufferI )
 AddLine( Format( '    $labelFont.Dispose()' ), bufferI )
 AddLine( Format( '}' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '# Main execution' ), bufferI )
 AddLine( Format( 'try {' ), bufferI )
 AddLine( Format( '    Write-Log INFO "Starting Newton-raphsonOnline Method Analysis..."' ), bufferI )
 AddLine( Format( '    Write-Log INFO "Function: f(x) = $Function"' ), bufferI )
 AddLine( Format(    'Write-Log INFO "Derivative: f', "'", '(x) = $Derivative"' ), bufferI )
 AddLine( Format( '    Write-Log INFO "Initial Guess: $InitialGuess"' ), bufferI )
 AddLine( Format( '    Write-Log INFO "Max Iterations: $MaxIterations"' ), bufferI )
 AddLine( Format( '    Write-Log INFO "Tolerance: $Tolerance"' ), bufferI )
 AddLine( Format( '    Write-Log INFO ""' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    # Test function evaluation at initial guess' ), bufferI )
 AddLine( Format( '    $testValue = Evaluate-Expression $Function $InitialGuess' ), bufferI )
 AddLine( Format( '    Write-Log INFO "Function test: f($InitialGuess) = $testValue"' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    # Run Newton-raphsonOnline method' ), bufferI )
 AddLine( Format( '    $result = Invoke-NewtonraphsonOnline $Function $Derivative $InitialGuess $MaxIterations $Tolerance' ), bufferI )
 AddLine( Format( '    if ($null -eq $result -or $null -eq $result.Root) { throw "Newton-Raphson returned no root." }' ), bufferI )
 AddLine( Format( '    $iterations = @($result.Iterations)' ), bufferI )
 AddLine( Format( '    $root = [double]$result.Root' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    # Display results' ), bufferI )
 AddLine( Format( '    Write-Log INFO "Newton-raphsonOnline Iterations:"' ), bufferI )
 AddLine( Format( '    Write-Log INFO "=========================="' ), bufferI )
 AddLine( Format( '    $iterations | Format-Table -Property Iteration, X, FX, DFX, X_New, Error -AutoSize | Out-Host' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    Write-Log INFO "Final Root: $root"' ), bufferI )
 AddLine( Format( '# Copy with descriptive text' ), bufferI )
 AddLine( Format( '# "Root: $root" | Set-Clipboard' ), bufferI )

 AddLine( Format( '    Write-Log INFO "Verification: f($root) = $(Evaluate-Expression $Function $root)"' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '    # Create and save plot' ), bufferI )
 AddLine( Format( '    Write-Log INFO ""' ), bufferI )
 AddLine( Format( '    Write-Log INFO "Creating plot..."' ), bufferI )
 AddLine( Format( '    Create-Plot $Function $iterations $root $PlotRangeMin $PlotRangeMax $OutputPath' ), bufferI )
 AddLine( Format( '    $fullPath = $OutputPath' ), bufferI )
 AddLine( Format( '    Write-Log INFO "Plot saved to: $fullPath"' ), bufferI )
 AddLine( Format( '    $rootText = $root.ToString("G17", [System.Globalization.CultureInfo]::InvariantCulture)' ), bufferI )
 AddLine( Format( '    [System.IO.File]::WriteAllText(($fullPath + ".ok"), $rootText)' ), bufferI )
 AddLine( Format( '    Write-Log INFO "Root result saved: $rootText"' ), bufferI )
 #IF TSEREMOTESERVER
 #ELSE
  AddLine( Format( '    Write-Host "<Press any key>"' ), bufferI )
  AddLine( Format( '    $null = [Console]::ReadKey($true)' ), bufferI )
 #ENDIF
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '#  # Open the image if possible' ), bufferI )
 AddLine( Format( '#  if (Test-Path $fullPath) {' ), bufferI )
 AddLine( Format( '#      Write-Host "Opening plot image..."' ), bufferI )
 AddLine( Format( '#      Start-Process $fullPath' ), bufferI )
 AddLine( Format( '#  }' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( '} catch {' ), bufferI )
 AddLine( Format( '    Write-Log ERROR "An error occurred: $($_.Exception.Message)" $_.InvocationInfo' ), bufferI )
 AddLine( Format( '    Write-Log ERROR "Stack trace: $($_.ScriptStackTrace)"' ), bufferI )
 AddLine( Format( '    exit 1' ), bufferI )
 AddLine( Format( '}' ), bufferI )
 AddLine( Format( '' ), bufferI )
 AddLine( Format( 'exit 0' ), bufferI )
 AddLine( Format( '# Example usage:' ), bufferI )
 //
 GotoBufferId( bufferI )
 IF NOT SaveAs( scriptPathS, _OVERWRITE_ )
  Warn( "Cannot save the generated PowerShell script" )
  RETURN( "" )
 ENDIF
 //
 IF FileExists( markerPathS )
  EraseDiskFile( markerPathS )
 ENDIF
 IF FileExists( markerPathS )
  Warn( "Cannot remove previous plot completion marker" )
  RETURN( "" )
 ENDIF
 IF FileExists( logPathS )
  EraseDiskFile( logPathS )
 ENDIF
 IF Length( scriptPathS ) + Length( functionS ) + Length( derivativeS ) + Length( guessS ) + Length( maxIterationS ) + 110 > 255
  Warn( "PowerShell command is too long for a SAL string" )
  RETURN( "" )
 ENDIF
 dosResultI = Dos( Format( "powershell.exe", " ", '"', scriptPathS, '"', " ", "-Function", " ", "'", functionS, "'", " ", "-Derivative", " ", "'", derivativeS, "'", " ", '-InitialGuess ', guessS, " ", '-MaxIterations', " ", maxIterationS ), _DONT_PROMPT_|_RETURN_CODE_ )
 dosStatusI = DosIOResult()
 IF NOT FileExists( markerPathS ) OR NOT FileExists( plotPathS )
  Warn( Format( "No new plot. Dos=", dosResultI, " DosIOResult=", dosStatusI, ". See log:" ) )
  Warn( logPathS )
  Warn( plotPathS )
  RETURN( "" )
 ENDIF
 // Read result directly from disk, independent of the Windows clipboard.
 PushPosition()
 resultBufferI = CreateTempBuffer()
 IF LoadBuffer( markerPathS )
  BegFile()
  s = Trim( GetText( 1, 255 ) )
 ENDIF
 PopPosition()
 AbandonFile( resultBufferI )
 EraseDiskFile( markerPathS )
 IF Length( s ) == 0
  Warn( "Cannot read root result from completion file" )
  RETURN( "" )
 ENDIF
 //
 EditFile( plotPathS )
 //
 #IFDEF WIN32
  CopyToWinClip( s )
 #ENDIF
 //
 RETURN( s )
 //
END
