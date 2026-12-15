@echo off
rem Version: 1.0.0.0.2
rem Read build settings and invoke the existing TSE COMLEAN.BAT.
setlocal
set "MP_SOURCE=%~dp0mathproduct2integers5atend.lean"
set "MP_CONFIG=%~dp0mathproduct2integers5atend.ini"
set "MP_COMLEAN=COMLEAN.BAT"
if not exist "%MP_CONFIG%" goto missing_config
for /f "usebackq eol=; tokens=1,* delims==" %%A in ("%MP_CONFIG%") do if /i "%%A"=="comlean" set "MP_COMLEAN=%%B"
if not exist "%MP_SOURCE%" goto missing_source
echo mathproduct2integers5atend version 1.0.0.0.2
call "%MP_COMLEAN%" "%MP_SOURCE%"
set "MP_RESULT=%errorlevel%"
endlocal & exit /b %MP_RESULT%
:missing_config
echo ERROR: Missing INI file: "%MP_CONFIG%"
endlocal & exit /b 1
:missing_source
echo ERROR: Missing Lean source: "%MP_SOURCE%"
endlocal & exit /b 1
