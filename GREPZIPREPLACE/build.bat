@echo off
setlocal
rem GREPZIPREPLACE 1.0.0.0.7 - compile the TSE SAL macro.
sc32 grepzipreplace.s
if errorlevel 1 goto build_error
echo.
echo Built GREPZIPREPLACE.MAC successfully.
goto end
:build_error
echo.
echo Build failed. Review the SAL compiler messages above.
:end
endlocal
