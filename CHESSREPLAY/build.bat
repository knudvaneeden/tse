@echo off
setlocal
rem Independent game build. Run from CMD; optional first argument: full sc32.exe path.
if not defined GAME_CSC set "GAME_CSC=%SystemRoot%\Microsoft.NET\Framework\v4.0.30319\csc.exe"
if not exist "%GAME_CSC%" set "GAME_CSC=%SystemRoot%\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
set "GAME_SC32=sc32.exe"
if not "%~1"=="" set "GAME_SC32=%~1"
pushd "%~dp0" || exit /b 1
if not exist "%GAME_CSC%" (echo Windows .NET Framework csc.exe was not found. & goto failed)
"%GAME_CSC%" /nologo /target:winexe /reference:System.Windows.Forms.dll /reference:System.Drawing.dll /out:chessplay.exe chessplay.cs
if errorlevel 1 goto failed
start "" /wait "%CD%\chessplay.exe" --selftest
if errorlevel 1 goto failed
"%GAME_SC32%" chessreplay.s
if errorlevel 1 goto failed
echo chessreplay: build completed.
popd
exit /b 0
:failed
echo chessreplay: build or self-test failed.
popd
exit /b 1
