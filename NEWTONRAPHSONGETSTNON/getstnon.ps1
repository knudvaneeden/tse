# getstnon.ps1 - Version 1.0.0.0.12
# Newton-raphsonOnline Method Implementation with Visual Plot Generation
# Author: PowerShell Newton-raphsonOnline Visualizer
# Usage: .\NewtonraphsonOnlinePlot.ps1 -Function "x*x-2" -Derivative "2*x" -InitialGuess 1.5 -MaxIterations 10

param(
    [Parameter(Mandatory=$true)]
    [string]$Function,

    [Parameter(Mandatory=$true)]
    [string]$Derivative,

    [Parameter(Mandatory=$false)]
    [double]$InitialGuess = 1.0,

    [Parameter(Mandatory=$false)]
    [int]$MaxIterations = 10,

    [Parameter(Mandatory=$false)]
    [double]$Tolerance = 1e-6,

    [Parameter(Mandatory=$false)]
    [string]$OutputPath = 'f:\BBC\taal\newtonraphsongetstnon\plot.png',

    [Parameter(Mandatory=$false)]
    [double]$PlotRangeMin = -3,

    [Parameter(Mandatory=$false)]
    [double]$PlotRangeMax = 3
)

$ErrorActionPreference = "Stop"
$culture = [System.Globalization.CultureInfo]::InvariantCulture
[System.Threading.Thread]::CurrentThread.CurrentCulture = $culture
$script:LogPath = Join-Path $PSScriptRoot "getstnon_powershell.log"
[System.IO.File]::WriteAllText($script:LogPath, "")
function Write-Log {
    param([string]$Level, [string]$Message, [System.Management.Automation.InvocationInfo]$Location = $null)
    if ($null -eq $Location) { $Location = $MyInvocation }
    $stamp = [DateTime]::Now.ToString("yyyy-MM-dd HH:mm:ss", [System.Globalization.CultureInfo]::InvariantCulture)
    $name = [System.IO.Path]::GetFileName($Location.ScriptName)
    if (-not $name) { $name = "getstnon.ps1" }
    $Message = $Message -replace "[\r\n]+", " "
    $entry = "{0} {1}:{2}:{3} {4} {5}" -f $stamp, $name, $Location.ScriptLineNumber, $Location.OffsetInLine, $Level, $Message
    [System.IO.File]::AppendAllText($script:LogPath, $entry + [Environment]::NewLine)
    Write-Host $entry
}

Write-Log INFO "Version: 1.0.0.0.12"
Write-Log INFO "Requested output: $OutputPath"
# Load required assemblies
try {
    Add-Type -AssemblyName System.Drawing
    Add-Type -AssemblyName System.Windows.Forms
} catch {
    Write-Log ERROR $_.Exception.Message $_.InvocationInfo
    exit 1
}

# Function to evaluate mathematical expressions
function Evaluate-Expression {
    param([string]$Expression, [double]$x)

    # Replace x with actual value and common math functions
    $expr = $Expression -creplace "\bx\b", "($($x.ToString([System.Globalization.CultureInfo]::InvariantCulture)))"
    if ($expr.Contains("^")) { throw "Use multiplication (x*x) or [Math]::Pow(x,2), not ^." }

    # Handle math functions - be more careful with replacements
$expr = $expr -replace '\bsin\b', '[Math]::Sin'
$expr = $expr -replace '\bcos\b', '[Math]::Cos'
$expr = $expr -replace '\btan\b', '[Math]::Tan'
$expr = $expr -replace '\bln\b', '[Math]::Log'
$expr = $expr -replace '\blog\b', '[Math]::Log10'
$expr = $expr -replace '\bsqrt\b', '[Math]::Sqrt'
$expr = $expr -replace '\bexp\b', '[Math]::Exp'
$expr = $expr -replace '\babs\b', '[Math]::Abs'

    try {
        $result = Invoke-Expression $expr
        return $result
    }
    catch {
        Write-Log ERROR "Error evaluating: $expr (original: $Expression with x=$x)"
        throw "Error evaluating expression: $expr"
    }
}

# Newton-raphsonOnline implementation
function Invoke-NewtonraphsonOnline {
    param(
        [string]$f,
        [string]$df,
        [double]$x0,
        [int]$maxIter,
        [double]$tol
    )

    $iterations = @()
    $x = $x0

    for ($i = 0; $i -lt $maxIter; $i++) {
        $fx = Evaluate-Expression $f $x
        $dfx = Evaluate-Expression $df $x

        if ([Math]::Abs($dfx) -lt 1e-12) {
            Write-Log WARN "Derivative is too small at x = $x. Stopping."
            break
        }

        $x_new = $x - ($fx / $dfx)
        Write-Log INFO "Iteration $($i+1): x=$x f(x)=$fx derivative=$dfx next=$x_new"

        # Store iteration data
        $iterations += [PSCustomObject]@{
            Iteration = $i
            X = $x
            FX = $fx
            DFX = $dfx
            X_New = $x_new
            Error = [Math]::Abs($x_new - $x)
        }

        if ([Math]::Abs($x_new - $x) -lt $tol) {
            Write-Log INFO "Converged after $($i+1) iterations."
            $x = $x_new
            break
        }

        $x = $x_new
    }

    return [PSCustomObject]@{
        Iterations = $iterations
        Root = [double]$x
    }
}

# Create plot
function Create-Plot {
    param(
        [string]$func,
        [array]$iterations,
        [double]$root,
        [double]$xMin,
        [double]$xMax,
        [string]$outputPath
    )

    # Create bitmap and graphics
    $width = 800
    $height = 600
    $bitmap = New-Object System.Drawing.Bitmap($width, $height)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $graphics.Clear([System.Drawing.Color]::White)

    # Set up coordinate system
    $margin = 80
    $plotWidth = $width - 2 * $margin
    $plotHeight = $height - 2 * $margin

    # Calculate function values for plotting
    $xValues = @()
    $yValues = @()
    $steps = 200
    $dx = ($xMax - $xMin) / $steps

    for ($i = 0; $i -le $steps; $i++) {
        $x = $xMin + $i * $dx
        try {
            $y = Evaluate-Expression $func $x
            $xValues += $x
            $yValues += $y
        }
        catch {
            # Skip invalid points
        }
    }

    # Find y-axis range
    $yMin = ($yValues | Measure-Object -Minimum).Minimum
    $yMax = ($yValues | Measure-Object -Maximum).Maximum
    $yRange = $yMax - $yMin
    $yMin -= $yRange * 0.1
    $yMax += $yRange * 0.1

    # Transform coordinates to screen coordinates
    function Transform-X($x) {
        return $margin + ($x - $xMin) / ($xMax - $xMin) * $plotWidth
    }

    function Transform-Y($y) {
        return $height - $margin - ($y - $yMin) / ($yMax - $yMin) * $plotHeight
    }

    # Draw axes and labels
    $axisPen = New-Object System.Drawing.Pen([System.Drawing.Color]::Black, 2)
    $gridPen = New-Object System.Drawing.Pen([System.Drawing.Color]::LightGray, 1)
    $axisFont = New-Object System.Drawing.Font("Arial", 10)
    $labelFont = New-Object System.Drawing.Font("Arial", 12, [System.Drawing.FontStyle]::Bold)
    $blackBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::Black)

    # X-axis
    $xAxisY = Transform-Y 0
    $graphics.DrawLine($axisPen, $margin, $xAxisY, $width - $margin, $xAxisY)

    # Y-axis
    $yAxisX = Transform-X 0
    $graphics.DrawLine($axisPen, $yAxisX, $margin, $yAxisX, $height - $margin)

    # X-axis labels and tick marks
    $xStep = ($xMax - $xMin) / 10
    for ($i = 0; $i -le 10; $i++) {
        $xVal = $xMin + $i * $xStep
        $xPos = Transform-X $xVal

        # Draw tick mark
        $graphics.DrawLine($axisPen, $xPos, $xAxisY - 5, $xPos, $xAxisY + 5)

        # Draw label
        if ([Math]::Abs($xVal) -lt 0.001) { $xVal = 0 }  # Clean up near-zero values
        $labelText = [Math]::Round($xVal, 2).ToString()
        $labelSize = $graphics.MeasureString($labelText, $axisFont)
        $graphics.DrawString($labelText, $axisFont, $blackBrush, $xPos - $labelSize.Width/2, $xAxisY + 10)
    }

    # Y-axis labels and tick marks
    $yStep = ($yMax - $yMin) / 10
    for ($i = 0; $i -le 10; $i++) {
        $yVal = $yMin + $i * $yStep
        $yPos = Transform-Y $yVal

        # Draw tick mark
        $graphics.DrawLine($axisPen, $yAxisX - 5, $yPos, $yAxisX + 5, $yPos)

        # Draw label (skip the one at origin to avoid overlap)
        if ([Math]::Abs($yVal) -gt 0.001) {
            $labelText = [Math]::Round($yVal, 2).ToString()
            $labelSize = $graphics.MeasureString($labelText, $axisFont)
            $graphics.DrawString($labelText, $axisFont, $blackBrush, $yAxisX - $labelSize.Width - 10, $yPos - $labelSize.Height/2)
        }
    }

    # Axis labels
    $graphics.DrawString("x", $labelFont, $blackBrush, $width - $margin - 20, $xAxisY + 25)
    $graphics.DrawString("f(x)", $labelFont, $blackBrush, $yAxisX - 35, $margin - 5)

    # Draw function curve
    $funcPen = New-Object System.Drawing.Pen([System.Drawing.Color]::Blue, 2)
    for ($i = 0; $i -lt $xValues.Count - 1; $i++) {
        $x1 = Transform-X $xValues[$i]
        $y1 = Transform-Y $yValues[$i]
        $x2 = Transform-X $xValues[$i + 1]
        $y2 = Transform-Y $yValues[$i + 1]

        if ($y1 -ge 0 -and $y1 -le $height -and $y2 -ge 0 -and $y2 -le $height) {
            $graphics.DrawLine($funcPen, $x1, $y1, $x2, $y2)
        }
    }

    # Draw Newton-raphsonOnline iterations
    $tangentPen = New-Object System.Drawing.Pen([System.Drawing.Color]::Red, 1)
    $iterationPen = New-Object System.Drawing.Pen([System.Drawing.Color]::Orange, 1)
    $pointBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::Red)
    $font = New-Object System.Drawing.Font("Arial", 8)

    foreach ($iter in $iterations) {
        $x = $iter.X
        $fx = $iter.FX
        $dfx = $iter.DFX
        $x_new = $iter.X_New

        # Recalculate the function value to ensure consistency with the plotted curve
        $fx_actual = Evaluate-Expression $func $x

        # Draw point on curve using the actual function value
        $px = Transform-X $x
        $py = Transform-Y $fx_actual
        $graphics.FillEllipse($pointBrush, $px - 3, $py - 3, 6, 6)

        # Draw tangent line using the actual function value
        if ([Math]::Abs($dfx) -gt 1e-12) {
            # Calculate tangent line equation: y = fx_actual + dfx * (x - current_x)

            # Create tangent line that extends across a reasonable range
            $tangentRange = ($xMax - $xMin) * 0.4
            $x1_tangent = $x - $tangentRange
            $x2_tangent = $x + $tangentRange
            $y1_tangent = $fx_actual + $dfx * ($x1_tangent - $x)
            $y2_tangent = $fx_actual + $dfx * ($x2_tangent - $x)

            # Transform to screen coordinates
            $tx1 = Transform-X $x1_tangent
            $ty1 = Transform-Y $y1_tangent
            $tx2 = Transform-X $x2_tangent
            $ty2 = Transform-Y $y2_tangent

            # Only draw if both points are reasonable (not too far outside the plot)
            $maxScreenDistance = 2000  # pixels
            if ([Math]::Abs($tx1) -lt $maxScreenDistance -and [Math]::Abs($ty1) -lt $maxScreenDistance -and
                [Math]::Abs($tx2) -lt $maxScreenDistance -and [Math]::Abs($ty2) -lt $maxScreenDistance) {
                $graphics.DrawLine($tangentPen, $tx1, $ty1, $tx2, $ty2)
            }
        }

        # Draw line from current point to next iteration point on x-axis
        if ($x_new -ge $xMin -and $x_new -le $xMax) {
            $newPx = Transform-X $x_new
            $axisY = Transform-Y 0
            $graphics.DrawLine($iterationPen, $px, $py, $newPx, $axisY)
        }

        # Label iteration
        $graphics.DrawString("$($iter.Iteration)", $font, $pointBrush, $px + 5, $py - 15)
    }

    # Draw root point
    $rootBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::Green)
    $rootX = Transform-X $root
    $rootY = Transform-Y 0
    $graphics.FillEllipse($rootBrush, $rootX - 4, $rootY - 4, 8, 8)
    $graphics.DrawString("Root: $([Math]::Round($root, 6))", $font, $rootBrush, $rootX + 10, $rootY - 20)

    # Add title and labels
    $titleFont = New-Object System.Drawing.Font("Arial", 14, [System.Drawing.FontStyle]::Bold)
    $labelFont = New-Object System.Drawing.Font("Arial", 12)
    $blackBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::Black)

    $graphics.DrawString("Newton-raphsonOnline Method: f(x) = $func", $titleFont, $blackBrush, 10, 10)
    $graphics.DrawString("Iterations: $($iterations.Count)", $labelFont, $blackBrush, 10, 35)
    $graphics.DrawString("Final Root: $([Math]::Round($root, 8))", $labelFont, $blackBrush, 10, 55)

    # Use the absolute output path supplied by TSE
    $fullOutputPath = $outputPath

    # Save the image
    $bitmap.Save($fullOutputPath, [System.Drawing.Imaging.ImageFormat]::Png)

    # Clean up
    $graphics.Dispose()
    $bitmap.Dispose()
    $axisPen.Dispose()
    $gridPen.Dispose()
    $funcPen.Dispose()
    $tangentPen.Dispose()
    $iterationPen.Dispose()
    $pointBrush.Dispose()
    $rootBrush.Dispose()
    $blackBrush.Dispose()
    $font.Dispose()
    $titleFont.Dispose()
    $axisFont.Dispose()
    $labelFont.Dispose()
}

# Main execution
try {
    Write-Log INFO "Starting Newton-raphsonOnline Method Analysis..."
    Write-Log INFO "Function: f(x) = $Function"
Write-Log INFO "Derivative: f'(x) = $Derivative"
    Write-Log INFO "Initial Guess: $InitialGuess"
    Write-Log INFO "Max Iterations: $MaxIterations"
    Write-Log INFO "Tolerance: $Tolerance"
    Write-Log INFO ""

    # Test function evaluation at initial guess
    $testValue = Evaluate-Expression $Function $InitialGuess
    Write-Log INFO "Function test: f($InitialGuess) = $testValue"

    # Run Newton-raphsonOnline method
    $result = Invoke-NewtonraphsonOnline $Function $Derivative $InitialGuess $MaxIterations $Tolerance
    if ($null -eq $result -or $null -eq $result.Root) { throw "Newton-Raphson returned no root." }
    $iterations = @($result.Iterations)
    $root = [double]$result.Root

    # Display results
    Write-Log INFO "Newton-raphsonOnline Iterations:"
    Write-Log INFO "=========================="
    $iterations | Format-Table -Property Iteration, X, FX, DFX, X_New, Error -AutoSize | Out-Host

    Write-Log INFO "Final Root: $root"
# Copy with descriptive text
# "Root: $root" | Set-Clipboard
    Write-Log INFO "Verification: f($root) = $(Evaluate-Expression $Function $root)"

    # Create and save plot
    Write-Log INFO ""
    Write-Log INFO "Creating plot..."
    Create-Plot $Function $iterations $root $PlotRangeMin $PlotRangeMax $OutputPath
    $fullPath = $OutputPath
    Write-Log INFO "Plot saved to: $fullPath"
    $rootText = $root.ToString("G17", [System.Globalization.CultureInfo]::InvariantCulture)
    [System.IO.File]::WriteAllText(($fullPath + ".ok"), $rootText)
    Write-Log INFO "Root result saved: $rootText"
    Write-Host "<Press any key>"
    $null = [Console]::ReadKey($true)

#  # Open the image if possible
#  if (Test-Path $fullPath) {
#      Write-Host "Opening plot image..."
#      Start-Process $fullPath
#  }

} catch {
    Write-Log ERROR "An error occurred: $($_.Exception.Message)" $_.InvocationInfo
    Write-Log ERROR "Stack trace: $($_.ScriptStackTrace)"
    exit 1
}

exit 0
# Example usage:
