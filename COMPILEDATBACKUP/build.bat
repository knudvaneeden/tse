@echo off
rem build.bat - COMPILEDATBACKUP version 1.0.0.0.1
rem Date: 2026-12-19
rem Compiles compiledatbackup.s using SemWare's SAL compiler.
rem Compatible with CMD.EXE and TCC.EXE.

setlocal
rem ============================================================
rem USER SETTINGS
rem ============================================================
rem Use sc32.exe from PATH, or replace with its full filename.
set "SALCOMPILER=sc32.exe"

rem ============================================================
rem BUILD LOGIC
rem ============================================================
pushd "%~dp0"
if errorlevel 1 goto directory_error

echo COMPILEDATBACKUP build version 1.0.0.0.1
"%SALCOMPILER%" compiledatbackup.s
if errorlevel 1 goto compile_error
if not exist "compiledatbackup.mac" goto compile_error

echo Build OK: compiledatbackup.mac
popd
endlocal
exit /b 0

:compile_error
echo ERROR: SAL compilation failed or no .mac file was generated.
popd
endlocal
exit /b 1

:directory_error
echo ERROR: Cannot enter the build directory.
endlocal
exit /b 1
