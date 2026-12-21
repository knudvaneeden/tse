@echo off
rem attribset 1.0.0.0.1 - Compile using the TSE SAL compiler.
rem Run from CMD or use CMD /C BUILD.BAT from TCC.
rem USER CONFIGURATION: full compiler path or executable on PATH.
setlocal
set "SC32=sc32.exe"

rem CONSTANT LOGIC
pushd "%~dp0" || exit /b 1
"%SC32%" attribset.s
set "BUILD_RC=%ERRORLEVEL%"
popd
exit /b %BUILD_RC%
