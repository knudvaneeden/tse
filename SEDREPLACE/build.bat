@echo off
setlocal
rem SEDREPLACE 1.0.0.0.3 - compile the TSE SAL macro.
sc32 sedreplace.s
if errorlevel 1 goto build_error
echo.
echo Built SEDREPLACE.MAC successfully.
goto end
:build_error
echo.
echo Build failed. Review the SAL compiler messages above.
:end
endlocal
