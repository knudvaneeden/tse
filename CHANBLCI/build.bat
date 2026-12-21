@echo off
rem CHANBLCI build.bat - version 1.0.0.0.2
rem Windows CMD / TCC. Compile in the package directory.
rem ===== User settings =====
setlocal
rem Set SC32_EXE to the full path if sc32.exe is not on PATH.
if not defined SC32_EXE set "SC32_EXE=sc32.exe"
rem ===== Build logic =====
pushd "%~dp0"
if errorlevel 1 goto failed_dir
echo CHANBLCI package 1.0.0.0.2 - macro 1.0.0.0.32
"%SC32_EXE%" chanblci.s
if errorlevel 1 goto failed
if not exist "chanblci.mac" goto failed
echo Build OK: chanblci.mac
popd
endlocal
exit /b 0
:failed
echo ERROR: Compilation failed or chanblci.mac was not created.
popd
endlocal
exit /b 1
:failed_dir
echo ERROR: Cannot enter the package directory.
endlocal
exit /b 1
