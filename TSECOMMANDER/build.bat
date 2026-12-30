@echo off
setlocal
rem TSE Commander 1.0.0.0.20 - freeware - build with TSE Pro SC32.
rem Usage: build.bat ["full path to sc32.exe"]
rem Or set TSE_SC32 below / in your environment.
rem No other compiler or installation is required.

if not defined TSE_SC32 set "TSE_SC32=sc32.exe"
if not "%~1"=="" set "TSE_SC32=%~1"

pushd "%~dp0" || exit /b 1
"%TSE_SC32%" tsecommander.s
if errorlevel 1 goto failed
if not exist tsecommander.mac goto failed
"%TSE_SC32%" tsecommandersanity.s
if errorlevel 1 goto failed
if not exist tsecommandersanity.mac goto failed
echo tsecommander: build completed.
popd
exit /b 0

:failed
echo tsecommander: build failed. Check SC32 output.
popd
exit /b 1
