@echo off
setlocal
set "SC=F:\WORDPROC\tse32_v45033\sc32.exe"
pushd "%~dp0"
"%SC%" keyboardlanguage.s
set "RC=%ERRORLEVEL%"
popd
exit /b %RC%
