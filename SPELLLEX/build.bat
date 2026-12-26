@echo off
setlocal
set BCCROOT=G:\language\computer\cpp\embarcadero\borland\bcc55
rem Build with Borland C++ 5.5 command line compiler.
pushd "%~dp0"
"%BCCROOT%\Bin\bcc32.exe" -I"%BCCROOT%\Include" -L"%BCCROOT%\Lib" -O2 -espelllex.exe spelllex.c spellcore.c
set RC=%ERRORLEVEL%
popd
exit /b %RC%
