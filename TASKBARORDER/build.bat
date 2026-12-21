@echo off
rem taskbarorder 1.0.0.0.4
rem Run in CMD or TCC. Builds using Windows' .NET Framework C# compiler.
rem No PowerShell or external downloads are required.
rem Optional: set SALCOMPILER to full path of sc32.exe.
setlocal
set "SALCOMPILER=sc32.exe"
set "FW=%SystemRoot%\Microsoft.NET\Framework64\v4.0.30319"
if not exist "%FW%\csc.exe" set "FW=%SystemRoot%\Microsoft.NET\Framework\v4.0.30319"
pushd "%~dp0"
if errorlevel 1 goto fail_no_pop
if not exist "%FW%\csc.exe" goto no_csc
if not exist "%FW%\WPF\UIAutomationClient.dll" goto no_csc
if not exist "%FW%\WPF\UIAutomationTypes.dll" goto no_csc
if not exist "%FW%\WPF\WindowsBase.dll" goto no_csc
"%FW%\csc.exe" /nologo /target:winexe /platform:anycpu /optimize+ /out:taskbarorder.exe /reference:"%FW%\WPF\UIAutomationClient.dll" /reference:"%FW%\WPF\UIAutomationTypes.dll" /reference:"%FW%\WPF\WindowsBase.dll" /reference:System.Windows.Forms.dll taskbarorder.cs
if errorlevel 1 goto fail
echo taskbarorder.exe built successfully.
if exist "%SALCOMPILER%" goto build_sal
"%SystemRoot%\System32\where.exe" "%SALCOMPILER%" >nul 2>nul
if errorlevel 1 goto no_sal
:build_sal
"%SALCOMPILER%" taskbarorder.s
if errorlevel 1 goto fail
if not exist taskbarorder.mac goto fail
echo taskbarorder.mac built successfully.
popd
exit /b 0
:no_sal
echo sc32.exe not found. Compile taskbarorder.s in TSE or configure SALCOMPILER above.
popd
exit /b 0
:no_csc
echo ERROR: Windows .NET Framework 4.x compiler or WPF assemblies not found.
goto fail
:fail
echo ERROR: build failed.
popd
:fail_no_pop
exit /b 1
