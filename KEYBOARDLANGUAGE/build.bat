@echo off
rem keyboardlanguage 1.0.0.0.11
echo Building keyboardlanguage 1.0.0.0.11
setlocal
set "SC=F:\WORDPROC\tse32_v45033\sc32.exe"
pushd "%~dp0"
echo Source directory: %CD%
"%SC%" keyboardlanguage.s
set "RC=%ERRORLEVEL%"
if "%RC%"=="0" echo Compiled macro: %CD%\keyboardlanguage.mac
if not "%RC%"=="0" echo Compilation failed - do not use an older macro.
popd
exit /b %RC%
