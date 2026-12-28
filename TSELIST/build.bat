@echo off
setlocal
rem TSELIST 1.0.0.0.13 - build with TSE Pro 4.50.33
set "SC=F:\WORDPROC\tse32_v45033\sc32.exe"
if not "%~1"=="" set "SC=%~1"
pushd "%~dp0"
if not exist "%SC%" (echo Compiler not found: %SC% & popd & exit /b 1)
"%SC%" tselist.s
if errorlevel 1 (popd & exit /b 1)
if not exist tselist.mac (popd & exit /b 1)
popd
exit /b 0
