@echo off
setlocal
pushd "%~dp0"
set "EXE=%CD%\spelllex.exe"
set "REF=%CD%\semware.lex"
set "WORK=%TEMP%\spelllex-test-%RANDOM%-%RANDOM%"
mkdir "%WORK%" || goto failed
pushd "%WORK%" || goto failed
copy /b "%REF%" semware.lex >nul || goto failedwork
"%EXE%" expand semware.lex words.txt || goto failedwork
"%EXE%" compress words.txt round.lex || goto failedwork
"%EXE%" expand round.lex words2.txt || goto failedwork
%COMSPEC% /d /c fc /b words.txt words2.txt || goto failedwork
 echo Round trip OK
(echo spelllextest&echo semwaretestword&echo knudtestword)>extra.txt
"%EXE%" add semware.lex extra.txt added.lex || goto failedwork
"%EXE%" find added.lex spelllextest || goto failedwork
"%EXE%" find semware.lex spelllextest
if not "%ERRORLEVEL%"=="2" goto failedwork
"%EXE%" remove added.lex extra.txt removed.lex || goto failedwork
"%EXE%" expand removed.lex removed.txt || goto failedwork
%COMSPEC% /d /c fc /b words.txt removed.txt || goto failedwork
"%EXE%" merge removed.lex added.lex merged.lex || goto failedwork
"%EXE%" expand added.lex added.txt || goto failedwork
"%EXE%" expand merged.lex merged.txt || goto failedwork
%COMSPEC% /d /c fc /b added.txt merged.txt || goto failedwork
"%EXE%" compare semware.lex added.lex || goto failedwork
"%EXE%" info merged.lex || goto failedwork
"%EXE%" verify merged.lex || goto failedwork
echo All tests OK
echo Test files: %WORK%
popd
popd
exit /b 0
:failedwork
popd
:failed
echo Test failed. Files retained: %WORK%
popd
exit /b 1
