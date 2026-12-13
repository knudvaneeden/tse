# Newton-Raphson for TSE SAL

Package version: 1.0.0.0.12 (2026-12-13)

## Installation

Extract the getstnon directory to a writable location. Run build.bat to compile
getstnon.s and image.s using sc32.exe on PATH. Load image.mac in Windows GUI TSE
before executing getstnon.mac; keep it loaded for subsequent calculations.
Windows PowerShell and IrfanView are required. The supplied Image macro retains
its existing IrfanView executable lookup paths. No Python is required.

## Local files

Keep getstnon.s, getstnon.mac, image.s, image.mac, getstnon.ini and build.bat in
the same directory. The running macro directory is obtained using
CurrMacroFilename() and SplitPath(). Generated files in this directory:

- getstnon.ps1 (generated inside SAL; input to PowerShell)
- getstnon_powershell.log (structured PowerShell log)
- plot.png (graph)
- plot.png.ok (temporary completion file containing the calculated root, removed after reading)
- Temporary PPM conversion files (created by the bundled image.mac and removed
  after loading, as before).

The current directory is not explicitly changed. No c:\temp dependency remains.
An already loaded image.mac from a different directory must be replaced with the
bundled version if its temporary files are also to be local. IrfanView and
PowerShell themselves remain external dependencies.

getstnon.ini documents sample input and configuration; the SAL source does not
read it. Inputs are supplied through Ask() or macro command-line parameters.
Example: x*x-2, 2*x, 3, 10. Expected root approximately 1.41421356.

## PROJ0200 integration

Calculate projects > Numerical analysis: Root finding: Newton-Raphson...
Load image.mac if necessary, then execute getstnon.mac using relative paths.
TSEREMOTESERVER and DEBUG remain 0. The Newton-Raphson method and viewer
rendering/keyboard behavior are unchanged. The supplied active QuitFile() is
retained. Do not autoload a second copy of Image simultaneously.

## Logging and numerical formatting

The generated script uses invariant culture for decimal numbers, including x
substitution and clipboard output. Variable substitution matches standalone x,
so function names such as exp remain intact. Use x*x or [Math]::Pow(x,2);
PowerShell 5.1 does not support ^ or ** as an exponentiation operator.

Each log entry is appended immediately in the following format:
YYYY-MM-DD HH:MM:SS filename:linenumber:columnnumber INFO|WARN|ERROR message
Line and column refer to the generated PowerShell script, not the SAL source.
Errors include the PowerShell invocation position when available. The log is
recreated for each run. Errors before the script starts (e.g. parameter binding)
may not be captured. The iteration loop now retains the newest approximation on
convergence and returns a named object containing the iteration collection and root.

## History

1.0.0.0.12: Flush the iteration table to the console, then wait for a fresh key after the calculation and plot output are complete, before returning to TSE to display the graph. No extra warning or simulated Enter after/before image display. Remote mode skips the console pause. Image unchanged.

1.0.0.0.11: PowerShell writes the invariant root into the completion file; SAL reads it and copies it to the Windows clipboard after the image display. No clipboard-based result transport. Image unchanged.

1.0.0.0.10: Return a named PowerShell object, extract the root and iteration array explicitly, publish the clipboard only after successful plot generation, and stop SAL Main on an empty result. Image unchanged.

1.0.0.0.9: Invariant numeric formatting, structured logging, iteration logging,
standalone x substitution, convergence result correction and explicit rejection
of unsupported exponent notation. Image v1.0.4 unchanged.


1.0.0.0.8: Move generated PowerShell script and transcript beside getstnon.mac,
retain absolute plot and completion marker paths, reject oversized commands,
and update bundled Image to v1.0.4 solely to localize PPM temporary files.

1.0.0.0.7: Add completion marker and PowerShell transcript diagnostics.
1.0.0.0.6: Resolve plot path from macro directory and wait for PowerShell.
1.0.0.0.5: Initial portable package with image dependency and build script.

Static checks and ZIP integrity checks only; Windows SAL compilation and runtime
verification are still required.
