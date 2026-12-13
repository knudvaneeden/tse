@echo off
rem Newton-Raphson for TSE SAL
rem Package version: 1.0.0.0.12
setlocal
pushd "%~dp0" || exit /b 1
sc32.exe getstnon.s
set "rc1=%errorlevel%"
sc32.exe image.s
set "rc2=%errorlevel%"
popd
if not "%rc1%"=="0" echo Compilation of getstnon.s failed with exit code %rc1%.
if not "%rc2%"=="0" echo Compilation of image.s failed with exit code %rc2%.
if not "%rc1%"=="0" exit /b %rc1%
exit /b %rc2%
