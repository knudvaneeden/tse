@echo off
setlocal
rem TSELIST 1.0.0.0.13 - install macro in TSE mac directory first.
set "TSE=F:\WORDPROC\tse32_v45033\g32.exe"
if not exist "%TSE%" (echo Editor not found: %TSE% & exit /b 1)
rem Start editor; invoke tselist using Macro Execute. Arguments are not forwarded.
"%TSE%"
