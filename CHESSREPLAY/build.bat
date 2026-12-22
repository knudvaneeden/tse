@echo off
rem Set the compiler path here if sc32.exe is not on PATH.
set "SC32=sc32.exe"
pushd "%~dp0"
"%SC32%" chessreplay.s
set "RC=%ERRORLEVEL%"
popd
exit /b %RC%
