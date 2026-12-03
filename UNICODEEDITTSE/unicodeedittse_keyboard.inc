// UNICODEEDITTSE 1.0.0.0.59 - experimental Windows OSK integration.
// Confirmed asynchronous installation of missing Windows input languages.
integer ufPreviousLayoutGI = 0
integer ufSelectedLayoutGI = 0
integer ufOskCheckStartGI = 0
integer ufOskCheckGB = FALSE
integer ufOskSeenGB = FALSE
integer ufOskLastPollGI = 0
integer ufOskMissingGB = FALSE
integer ufRestorePendingGB = FALSE
integer ufRestoreStartGI = 0
integer ufRestoreLastGI = 0
integer ufRestoreFocusCountGI = 0

// Find an installed HKL by its low-word LANGID, respecting configured order.
integer proc ufFindKeyboard(string idsS)
 integer countI = GetKeyboardLayoutList(0, 0)
 integer memoryI = 0
 integer actualI = 0
 integer iI = 0
 integer jI = 0
 integer wantedI = 0
 integer resultI = 0
 integer candidateI = 0
 if countI < 1 or countI > 1024
  return(0)
 endif
 memoryI = VirtualAlloc(0, countI * 4, 0x3000, 4)
 if not memoryI
  return(0)
 endif
 actualI = GetKeyboardLayoutList(countI, memoryI)
 for jI = 1 to NumTokens(idsS, ' ')
  wantedI = Val(GetToken(idsS, ' ', jI), 16)
  for iI = 0 to actualI - 1
   candidateI = PeekLong(AdjPtr(memoryI, iI * 4))
   if (candidateI & 0xFFFF) == wantedI
    resultI = candidateI
    break
   endif
  endfor
  if resultI
   break
  endif
 endfor
 VirtualFree(memoryI, 0, 0x8000)
 return(resultI)
end

// Request a layout change on the actual editor focus window, not just
// the thread executing SAL. GUITHREADINFO is 48 bytes in 32-bit Windows.
integer proc ufEditorThread()
 return(GetWindowThreadProcessId(GetWinHandle(), 0))
end

integer proc ufEditorLayout()
 integer threadI = ufEditorThread()
 if threadI
  return(GetKeyboardLayout(threadI))
 endif
 return(0)
end

proc ufRequestLayout(integer targetI, integer synchronousB)
 integer windowI = GetWinHandle()
 integer threadI = ufEditorThread()
 integer memI = 0
 integer focusI = 0
 integer beforeI = ufEditorLayout()
 integer postI = 0
 if not targetI
  return()
 endif
 ActivateKeyboardLayout(targetI, 0x100)
 if threadI
  memI = VirtualAlloc(0, 48, 0x3000, 4)
  if memI
   PokeLong(memI, 48)
   if GetGUIThreadInfo(threadI, memI)
    focusI = PeekLong(AdjPtr(memI, 12))
   endif
   VirtualFree(memI, 0, 0x8000)
  endif
 endif
 if focusI and GetWindowThreadProcessId(focusI, 0) == threadI
  windowI = focusI
 endif
 if windowI
  if synchronousB
   postI = SendMessageTimeoutA(windowI, 0x0050, 0, targetI, 2, 500, 0)
  else
   postI = PostMessageA(windowI, 0x0050, 0, targetI)
  endif
 endif
 ufLog('INFO', Format('OSK layout request: target=', targetI; 'thread=', threadI; 'before=', beforeI; 'caller=', GetKeyboardLayout(0); 'editor=', ufEditorLayout(); 'post=', postI))
end

proc ufApplyRestore()
 ufRequestLayout(ufPreviousLayoutGI, FALSE)
end

proc ufClearKeyboardState()
 ufPreviousLayoutGI = 0
 ufSelectedLayoutGI = 0
 ufRestorePendingGB = FALSE
 ufOskCheckGB = FALSE
 ufOskSeenGB = FALSE
 ufOskMissingGB = FALSE
end

// Keep the original HKL until focus has returned and restoration has
// been observed on several consecutive idle polls. Bounded retries.
proc ufRestoreKeyboardIdle()
 integer nowI = GetTickCount()
 integer activeI = 0
 if not ufRestorePendingGB
  UnHook(ufRestoreKeyboardIdle)
  return()
 endif
 if nowI - ufRestoreStartGI >= 30000
  if ufEditorLayout() == ufPreviousLayoutGI
   ufLog('INFO', Format('OSK restore observed at timeout (focus stability not verified): editor=', ufEditorLayout(); 'caller=', GetKeyboardLayout(0)))
  else
   ufLog('WARN', Format('OSK restore verification timed out: target=', ufPreviousLayoutGI; 'editor=', ufEditorLayout(); 'caller=', GetKeyboardLayout(0)))
  endif
  ufClearKeyboardState()
  UnHook(ufRestoreKeyboardIdle)
  return()
 endif
 if nowI - ufRestoreLastGI < 250
  return()
 endif
 ufRestoreLastGI = nowI
 if GetForegroundWindow() <> GetWinHandle() or QueryEditState()
  ufRestoreFocusCountGI = 0
  return()
 endif
 activeI = ufEditorLayout()
 if activeI and activeI <> ufPreviousLayoutGI and activeI <> ufSelectedLayoutGI
  ufLog('INFO', 'OSK restore stopped: another keyboard was selected.')
  ufClearKeyboardState()
  UnHook(ufRestoreKeyboardIdle)
  return()
 endif
 if activeI == ufPreviousLayoutGI
  ufRestoreFocusCountGI = ufRestoreFocusCountGI + 1
  if ufRestoreFocusCountGI >= 8
   ufLog('INFO', Format('OSK restore verified after focus: editor=', activeI; 'caller=', GetKeyboardLayout(0)))
   ufClearKeyboardState()
   UnHook(ufRestoreKeyboardIdle)
  endif
 else
  ufRestoreFocusCountGI = 0
  ufApplyRestore()
 endif
end

proc ufRestoreKeyboard()
 ufOskCheckGB = FALSE
 if ufPreviousLayoutGI and ufSelectedLayoutGI and Lower(ufIni('oskrestorepreviouslayout', 'true', ufPickerIni())) == 'true'
  if ufEditorLayout() == ufSelectedLayoutGI or ufEditorLayout() == ufPreviousLayoutGI or GetKeyboardLayout(0) == ufSelectedLayoutGI
   ufApplyRestore()
   ufRestorePendingGB = TRUE
   ufRestoreStartGI = GetTickCount()
   ufRestoreLastGI = ufRestoreStartGI
   ufRestoreFocusCountGI = 0
   UnHook(ufRestoreKeyboardIdle)
   Hook(_IDLE_, ufRestoreKeyboardIdle)
   return()
  endif
 endif
 ufClearKeyboardState()
end

// No deferred hooks during editor abandonment or macro purge.
proc ufRestoreKeyboardFinal()
 if ufPreviousLayoutGI and Lower(ufIni('oskrestorepreviouslayout', 'true', ufPickerIni())) == 'true'
  if ufEditorLayout() == ufSelectedLayoutGI or ufEditorLayout() == ufPreviousLayoutGI or GetKeyboardLayout(0) == ufSelectedLayoutGI
   ufApplyRestore()
  endif
 endif
 ufClearKeyboardState()
 UnHook(ufRestoreKeyboardIdle)
end

string ufInstallResultGS[255] = ''
string ufInstallLanguageGS[40] = ''
string ufInstallIdsGS[255] = ''
integer ufInstallBufferGI = 0
integer ufInstallStartGI = 0
integer ufInstallWarnedGB = FALSE
integer ufInstallRegisteredGB = FALSE
integer ufInstallReadyStartGI = 0
integer ufInstallReadyLastGI = 0
string ufBasicVerifiedGS[80] = ' '

// A native cmd.exe can resolve and shell-launch the native OSK without
// asking the 32-bit process to start the UIAccess executable directly.
integer proc ufLaunchOskCommand(string pathS, string oskS)
 integer memI = VirtualAlloc(0, 596, 0x3000, 4)
 integer resultI = 0
 integer errorI = 0
 integer iI = 0
 string commandS[255] = ''
 if not memI
  return(0)
 endif
 commandS = Format(Chr(34), pathS, Chr(34), ' /d /c start "" ', Chr(34), oskS, Chr(34))
 if Length(commandS) >= 255
  VirtualFree(memI, 0, 0x8000)
  return(0)
 endif
 for iI = 1 to Length(commandS)
  PokeByte(AdjPtr(memI, 83 + iI), Asc(commandS[iI]))
 endfor
 PokeLong(memI, 68)
 resultI = CreateProcessA(pathS, AdjPtr(memI, 84), 0, 0, 0, 0x08000000, 0, 0, memI, AdjPtr(memI, 68))
 if resultI
  CloseHandle(PeekLong(AdjPtr(memI, 68)))
  CloseHandle(PeekLong(AdjPtr(memI, 72)))
 else
  errorI = GetLastError()
 endif
 VirtualFree(memI, 0, 0x8000)
 ufLog('INFO', Format('OSK native command: ', pathS; 'ok=', resultI; 'error=', errorI))
 if resultI
  return(33)
 endif
 return(errorI)
end

// Keep monitoring after detection. Require two absent samples to avoid
// restoring on transient window recreation during a layout change.
proc ufOskCheckIdle()
 integer nowI = GetTickCount()
 if not ufOskCheckGB
  UnHook(ufOskCheckIdle)
  return()
 endif
 if nowI - ufOskLastPollGI < 250
  return()
 endif
 ufOskLastPollGI = nowI
 if FindWindowA('OSKMainClass', 0)
  ufOskMissingGB = FALSE
  if not ufOskSeenGB
   ufOskSeenGB = TRUE
   ufLog('INFO', 'OSK window detected after launch request.')
  endif
  return()
 endif
 if ufOskSeenGB
  if not ufOskMissingGB
   ufOskMissingGB = TRUE
   return()
  endif
  ufLog('INFO', 'OSK window closed; restoring previous keyboard layout.')
 elseif nowI - ufOskCheckStartGI < 15000
  return()
 else
  ufLog('WARN', 'OSK window not detected within 15 seconds; restoring previous layout.')
 endif
 ufRestoreKeyboard()
 UnHook(ufOskCheckIdle)
end

proc ufActivateKeyboard(string languageS, integer layoutI)
 string windowsS[255] = GetEnvStr('WINDIR')
 integer oldI = 0
 integer resultI = 0
 integer attemptI = 0
 if windowsS == '' or Length(windowsS) > 220
  Warn('UNICODEEDITTSE: Cannot locate Windows directory.')
  return()
 endif
 if ufRestorePendingGB
  Message('UNICODEEDITTSE: Previous keyboard restoration pending.')
  return()
 endif
 oldI = ufEditorLayout()
 if not oldI
  oldI = GetKeyboardLayout(0)
 endif
 if oldI <> layoutI
  // Do not discard the original layout during repeated OSK language changes.
  if not ufPreviousLayoutGI or oldI <> ufSelectedLayoutGI
   ufPreviousLayoutGI = oldI
  endif
  ufSelectedLayoutGI = layoutI
  for attemptI = 1 to 3
   if attemptI > 1
    Sleep(200)
   endif
   ufRequestLayout(layoutI, TRUE)
   ufLog('INFO', Format('OSK activation attempt=', attemptI; 'target=', layoutI; 'editor=', ufEditorLayout(); 'caller=', GetKeyboardLayout(0)))
   if ufEditorLayout() == layoutI
    break
   endif
  endfor
  if ufEditorLayout() <> layoutI
   ufLog('WARN', Format('OSK activation not verified: requested=', layoutI; 'active=', ufEditorLayout()))
   // Activation may have partially changed the input profile. Restore even
   // when the resulting HKL is neither the old nor requested handle.
   if ufPreviousLayoutGI and Lower(ufIni('oskrestorepreviouslayout', 'true', ufPickerIni())) == 'true'
    ufSelectedLayoutGI = ufEditorLayout()
    if not ufSelectedLayoutGI
     ufSelectedLayoutGI = GetKeyboardLayout(0)
    endif
    if ufSelectedLayoutGI
     ufRestoreKeyboard()
    else
     ufApplyRestore()
     ufClearKeyboardState()
    endif
   else
    ufClearKeyboardState()
   endif
   Warn('UNICODEEDITTSE: Keyboard activation failed. Use Win Space and retry. CtrlAlt F12 opens Unicode input.')
   return()
  endif
 endif
 // TSE is 32-bit; use native system directory on 64-bit Windows.
 resultI = ufLaunchOskCommand(windowsS + '\Sysnative\cmd.exe', windowsS + '\System32\osk.exe')
 if resultI <= 32
  resultI = ufLaunchOskCommand(windowsS + '\System32\cmd.exe', 'osk.exe')
 endif
 ufLog('INFO', Format('OSK language=', languageS; 'old=', oldI; 'active=', GetKeyboardLayout(0); 'editor=', ufEditorLayout(); 'launch=', resultI))
 if languageS == 'chinese' or languageS == 'japanese' or languageS == 'korean'
  ufLog('INFO', 'OSK HKL matched; IME composition/readiness not verified. CtrlAlt F12 provides Unicode input dialog.')
 endif
 if resultI <= 32
  ufRestoreKeyboard()
  Warn('UNICODEEDITTSE: Cannot open Windows On-Screen Keyboard. Error ', resultI)
 else
  ufOskCheckStartGI = GetTickCount()
  ufOskLastPollGI = ufOskCheckStartGI
  ufOskSeenGB = FALSE
  ufOskMissingGB = FALSE
  UnHook(ufOskCheckIdle)
  ufOskCheckGB = TRUE
  Hook(_IDLE_, ufOskCheckIdle)
  Message('UNICODEEDITTSE: OSK launch requested for ', languageS, '. Close OSK to restore layout.')
 endif
end

// Poll only while a confirmed asynchronous installation is pending.
proc ufKeyboardInstallIdle()
 string statusS[40] = ''
 string detailS[255] = ''
 integer layoutI = 0
 if ufInstallResultGS == '' or QueryEditState() or GetForegroundWindow() <> GetWinHandle()
  return()
 endif
 if ufInstallRegisteredGB
  if GetTickCount() - ufInstallReadyLastGI < 500
   return()
  endif
  ufInstallReadyLastGI = GetTickCount()
  if GetBufferId() <> ufInstallBufferGI or not ufEditManaged()
   ufInstallResultGS = ''
   ufInstallRegisteredGB = FALSE
   UnHook(ufKeyboardInstallIdle)
   Message('UNICODEEDITTSE: Keyboard registered. Press Ctrl F12 in the desired file.')
   return()
  endif
  layoutI = ufFindKeyboard(ufInstallIdsGS)
  if layoutI
   ufLog('INFO', Format('OSK registered layout available: elapsed ms=', GetTickCount() - ufInstallReadyStartGI; 'HKL=', layoutI))
   ufInstallResultGS = ''
   ufInstallRegisteredGB = FALSE
   UnHook(ufKeyboardInstallIdle)
   ufActivateKeyboard(ufInstallLanguageGS, layoutI)
  elseif GetTickCount() - ufInstallReadyStartGI >= 30000
   ufLog('WARN', 'OSK registration succeeded but HKL unavailable after 30 seconds; IME readiness not verified.')
   ufInstallResultGS = ''
   ufInstallRegisteredGB = FALSE
   UnHook(ufKeyboardInstallIdle)
   Warn('UNICODEEDITTSE: Registered, but not ready. Check Windows Language options and retry Ctrl F12.')
  endif
  return()
 endif
 if not FileExists(ufInstallResultGS)
  if not ufInstallWarnedGB and GetTickCount() - ufInstallStartGI > 120000
   ufInstallWarnedGB = TRUE
   ufLog('WARN', 'OSK installer still pending after two minutes.')
   Message('UNICODEEDITTSE: Keyboard installation still pending.')
  endif
  return()
 endif
 statusS = ufIni('status', '', ufInstallResultGS)
 detailS = ufIni('detail', '', ufInstallResultGS)
 if statusS == ''
  return()
 endif
 ufLog('INFO', 'OSK installer result=' + statusS + ' ' + detailS)
 ufLog('INFO', 'OSK PowerShell diagnostics appended to daily log in macro directory.')
 EraseDiskFile(ufInstallResultGS)
 if statusS <> 'ok'
  ufInstallResultGS = ''
  UnHook(ufKeyboardInstallIdle)
  Warn('UNICODEEDITTSE: Keyboard installation failed: ', detailS)
  return()
 endif
 if ufInstallLanguageGS == 'chinese' or ufInstallLanguageGS == 'japanese' or ufInstallLanguageGS == 'korean'
  if not Pos(' ' + ufInstallLanguageGS + ' ', ufBasicVerifiedGS)
   ufBasicVerifiedGS = ufBasicVerifiedGS + ufInstallLanguageGS + ' '
  endif
 endif
 ufInstallRegisteredGB = TRUE
 ufInstallReadyStartGI = GetTickCount()
 ufInstallReadyLastGI = ufInstallReadyStartGI - 500
 ufLog('INFO', 'OSK input profile registered; waiting for HKL availability. IME readiness is not guaranteed.')
 Message('UNICODEEDITTSE: Keyboard registered; checking availability...')
end

proc ufStartKeyboardInstall(string languageS, string idsS)
 string answerS[8] = 'y'
 string tagS[40] = ufIni(languageS + 'tag', '', ufCharacterIni())
 string tempS[255] = GetEnvStr('TEMP')
 string windowsS[255] = GetEnvStr('WINDIR')
 string scriptS[255] = SplitPath(CurrMacroFilename(), _DRIVE_|_PATH_) + 'unicodeedittse_installkeyboard.ps1'
 string resultS[255] = ''
 string argsS[255] = ''
 integer launchI = 0
 if Lower(ufIni('oskinstallmissing', 'true', ufPickerIni())) <> 'true'
  Warn('UNICODEEDITTSE: Keyboard missing; automatic installation disabled.')
  return()
 endif
 if tagS == '' or tempS == '' or windowsS == '' or not FileExists(scriptS)
  Warn('UNICODEEDITTSE: Missing keyboard installer, language tag or Windows path.')
  return()
 endif
 // Always require explicit affirmative input, default Yes.
 if languageS == 'chinese' or languageS == 'japanese' or languageS == 'korean'
  if not Ask('Check/install ' + languageS + ' keyboard and Basic typing (admin)? [Y/n]', answerS, _EDIT_HISTORY_)
   return()
  endif
 else
  if not Ask('Install Windows keyboard for ' + languageS + ' (' + tagS + ')? [Y/n]', answerS, _EDIT_HISTORY_)
   return()
  endif
 endif
 if Lower(answerS) <> 'y' and Lower(answerS) <> 'yes'
  ufLog('INFO', 'OSK installation declined: ' + languageS)
  return()
 endif
 if Length(tempS) > 180 or Length(windowsS) > 180
  Warn('UNICODEEDITTSE: Installer path too long.')
  return()
 endif
 resultS = tempS + '\unicodeedittse-osk-' + Str(GetCurrentProcessId()) + '-' + Str(GetTickCount()) + '.ini'
 if Length(scriptS) + Length(resultS) + Length(tagS) + 100 > 255
  Warn('UNICODEEDITTSE: Installer command exceeds SAL string limit. Use a shorter macro or TEMP path.')
  return()
 endif
 if FileExists(resultS)
  Warn('UNICODEEDITTSE: Installer result path already exists.')
  return()
 endif
 argsS = '-NoProfile -NonInteractive -ExecutionPolicy Bypass -File "' + scriptS + '" "' + tagS + '" "' + resultS + '"'
 launchI = ShellExecuteA(0, 'open', windowsS + '\Sysnative\WindowsPowerShell\v1.0\powershell.exe', argsS, '', 0)
 if launchI <= 32
  launchI = ShellExecuteA(0, 'open', windowsS + '\System32\WindowsPowerShell\v1.0\powershell.exe', argsS, '', 0)
 endif
 if launchI <= 32
  Warn('UNICODEEDITTSE: Cannot launch keyboard installer. Error ', launchI)
  return()
 endif
 ufInstallResultGS = resultS
 ufInstallLanguageGS = languageS
 ufInstallIdsGS = idsS
 ufInstallBufferGI = GetBufferId()
 ufInstallStartGI = GetTickCount()
 ufInstallWarnedGB = FALSE
 ufInstallRegisteredGB = FALSE
 Hook(_IDLE_, ufKeyboardInstallIdle)
 ufLog('INFO', 'OSK confirmed installation started: ' + languageS + ' ' + tagS)
 Message('UNICODEEDITTSE: Installing ', languageS, ' keyboard...')
end

proc ufOpenKeyboard()
 string languageS[40] = ''
 string idsS[255] = ''
 integer layoutI = 0
 if ufInstallResultGS <> ''
  Message('UNICODEEDITTSE: Keyboard installation pending.')
  return()
 endif
 if QueryEditState() or not ufEditManaged()
  Message('UNICODEEDITTSE: Open a managed UTF file first.')
  return()
 endif
 if Lower(ufIni('oskenabled', 'true', ufPickerIni())) <> 'true'
  return()
 endif
 if Lower(ufIni('oskfollowselectedlanguage', 'true', ufPickerIni())) == 'true'
  languageS = ufResolveLanguage()
 else
  languageS = Lower(ufIni('osklanguage', 'english', ufPickerIni()))
 endif
 idsS = ufIni(languageS + 'keyboard', '', ufCharacterIni())
 if idsS == ''
  Warn('UNICODEEDITTSE: No keyboard for ', languageS, '. Select a natural language with Shift F12.')
  return()
 endif
 // Verify Basic typing even for profiles registered by earlier releases.
 if languageS == 'chinese' or languageS == 'japanese' or languageS == 'korean'
  if not Pos(' ' + languageS + ' ', ufBasicVerifiedGS)
   ufStartKeyboardInstall(languageS, idsS)
   return()
  endif
 endif
 layoutI = ufFindKeyboard(idsS)
 if not layoutI
  ufLog('WARN', 'OSK layout missing: ' + languageS + ' ' + idsS)
  ufStartKeyboardInstall(languageS, idsS)
  return()
 endif
 ufActivateKeyboard(languageS, layoutI)
end

// Optional Unicode-aware input dialog. The Windows Forms helper owns its
// Unicode IME context. Track process lifetime, not a ShellExecute success code.
integer ufInputProcessGI = 0
integer ufInputStartGI = 0
integer ufInputPollGI = 0
integer ufInputShownGB = FALSE
integer ufInputSlowGB = FALSE
string ufInputResultGS[255] = ''

integer proc ufLaunchInputProcess(string exeS, string argsS)
 integer memI = VirtualAlloc(0, 1024, 0x3000, 4)
 integer iI = 0
 integer nI = 0
 integer resultI = 0
 integer errorI = 0
 if not memI
  return(0)
 endif
 // STARTUPINFOA (68 bytes), PROCESS_INFORMATION (16 bytes), command line.
 // Construct separately in native memory: the full command can exceed 255 bytes.
 PokeLong(memI, 68)
 PokeByte(AdjPtr(memI, 84), 34)
 nI = 85
 for iI = 1 to Length(exeS)
  PokeByte(AdjPtr(memI, nI), Asc(exeS[iI]))
  nI = nI + 1
 endfor
 PokeByte(AdjPtr(memI, nI), 34)
 PokeByte(AdjPtr(memI, nI + 1), 32)
 nI = nI + 2
 for iI = 1 to Length(argsS)
  PokeByte(AdjPtr(memI, nI), Asc(argsS[iI]))
  nI = nI + 1
 endfor
 PokeByte(AdjPtr(memI, nI), 0)
 // CREATE_NO_WINDOW hides only the console; do not request SW_HIDE for the form.
 resultI = CreateProcessA(exeS, AdjPtr(memI, 84), 0, 0, 0, 0x08000000, 0, 0, memI, AdjPtr(memI, 68))
 if resultI
  ufInputProcessGI = PeekLong(AdjPtr(memI, 68))
  CloseHandle(PeekLong(AdjPtr(memI, 72)))
  ufLog('INFO', Format('Unicode input process started: child PID=', PeekLong(AdjPtr(memI, 76))))
 else
  errorI = GetLastError()
 endif
 VirtualFree(memI, 0, 0x8000)
 ufLog('INFO', Format('Unicode input executable: ', exeS))
 ufLog('INFO', Format('Unicode input CreateProcess: ok=', resultI; 'Win32 error=', errorI))
 return(resultI)
end

proc ufInputDialogCleanup()
 if ufInputProcessGI
  CloseHandle(ufInputProcessGI)
  ufInputProcessGI = 0
 endif
 ufInputResultGS = ''
 ufInputShownGB = FALSE
end

proc ufInputDialogIdle()
 integer memI = 0
 integer exitI = 259
 integer okI = 0
 string stateS[40] = ''
 string detailS[255] = ''
 if not ufInputProcessGI or GetTickCount() - ufInputPollGI < 250
  return()
 endif
 ufInputPollGI = GetTickCount()
 if FileExists(ufInputResultGS)
  stateS = ufIni('status', '', ufInputResultGS)
  detailS = ufIni('detail', '', ufInputResultGS)
 endif
 if stateS == 'shown' and not ufInputShownGB
  ufInputShownGB = TRUE
  ufLog('INFO', 'Unicode input dialog shown: ' + detailS)
  Message('UNICODEEDITTSE: Unicode input dialog open. Copy and close, then Ctrl V.')
 endif
 memI = VirtualAlloc(0, 4, 0x3000, 4)
 if not memI
  return()
 endif
 okI = GetExitCodeProcess(ufInputProcessGI, memI)
 if okI
  exitI = PeekLong(memI)
 endif
 VirtualFree(memI, 0, 0x8000)
 if not okI
  ufLog('ERROR', 'Unicode input process status unavailable.')
  UnHook(ufInputDialogIdle)
  ufInputDialogCleanup()
  Message('UNICODEEDITTSE: Cannot check input helper. See daily log.')
  return()
 endif
 if exitI == 259
  if not ufInputShownGB and not ufInputSlowGB and GetTickCount() - ufInputStartGI >= 30000
   ufInputSlowGB = TRUE
   ufLog('WARN', 'Unicode input helper still running; no dialog confirmation after 30 seconds.')
   Message('UNICODEEDITTSE: Input helper pending; see daily log.')
  endif
  return()
 endif
 // Re-read after the process exits, to avoid a race with final status write.
 if FileExists(ufInputResultGS)
  stateS = ufIni('status', '', ufInputResultGS)
  detailS = ufIni('detail', '', ufInputResultGS)
 endif
 ufLog('INFO', Format('Unicode input process exit=', exitI; 'status=', stateS; detailS))
 if FileExists(ufInputResultGS)
  EraseDiskFile(ufInputResultGS)
 endif
 UnHook(ufInputDialogIdle)
 ufInputDialogCleanup()
 if exitI == 0 and stateS == 'copied'
  Message('UNICODEEDITTSE: Unicode text copied. Press Ctrl V in the desired buffer.')
 elseif exitI == 0 and stateS == 'cancelled'
  Message('UNICODEEDITTSE: Unicode input cancelled.')
 else
  ufLog('ERROR', 'Unicode input helper failed or exited without final confirmation.')
  Message('UNICODEEDITTSE: Unicode input failed. See daily log. Exit=', exitI)
 endif
end

proc ufOpenUnicodeInput()
 string languageS[40] = ''
 string tagS[40] = ''
 string scriptS[255] = SplitPath(CurrMacroFilename(), _DRIVE_|_PATH_) + 'unicodeedittse_unicodeinput.ps1'
 string windowsS[255] = GetEnvStr('WINDIR')
 string tempS[255] = GetEnvStr('TEMP')
 string resultS[255] = ''
 string argsS[255] = ''
 integer launchI = 0
 if ufInputProcessGI
  Message('UNICODEEDITTSE: Unicode input helper already running.')
  return()
 endif
 if QueryEditState() or not ufEditManaged()
  Message('UNICODEEDITTSE: Open a managed UTF file first.')
  return()
 endif
 if Lower(ufIni('unicodeinputdialog', 'true', ufPickerIni())) <> 'true'
  return()
 endif
 if ufInstallResultGS <> '' or ufRestorePendingGB
  Message('UNICODEEDITTSE: Keyboard installation or restoration pending.')
  return()
 endif
 languageS = ufResolveLanguage()
 tagS = ufIni(languageS + 'tag', '', ufCharacterIni())
 if tagS == ''
  tagS = 'en-US'
 endif
 if windowsS == '' or tempS == '' or not FileExists(scriptS)
  ufLog('ERROR', 'Unicode input script or environment path missing: ' + scriptS)
  Warn('UNICODEEDITTSE: Unicode input helper missing.')
  return()
 endif
 if Length(tempS) > 180 or Length(windowsS) > 180
  Warn('UNICODEEDITTSE: Unicode input environment path too long.')
  return()
 endif
 resultS = tempS + '\ue-input-' + Str(GetCurrentProcessId()) + '-' + Str(GetTickCount()) + '.ini'
 if Length(scriptS) + Length(resultS) + Length(tagS) + 72 > 255
  Warn('UNICODEEDITTSE: Unicode input command too long. Use shorter macro or TEMP path.')
  return()
 endif
 if FileExists(resultS)
  Warn('UNICODEEDITTSE: Unicode input status path already exists.')
  return()
 endif
 argsS = '-NoProfile -STA -ExecutionPolicy Bypass -File "' + scriptS + '" "' + tagS + '" "' + resultS + '" "' + Str(ufLogGB) + '"'
 ufLog('INFO', 'Unicode input script: ' + scriptS)
 ufLog('INFO', 'Unicode input tag=' + tagS + ' status=' + resultS)
 ufLog('INFO', 'Unicode input args: ' + argsS)
 ufRestoreNativeCursor()
 launchI = ufLaunchInputProcess(windowsS + '\Sysnative\WindowsPowerShell\v1.0\powershell.exe', argsS)
 if not launchI
  launchI = ufLaunchInputProcess(windowsS + '\System32\WindowsPowerShell\v1.0\powershell.exe', argsS)
 endif
 if not launchI
  Warn('UNICODEEDITTSE: Cannot start Unicode input helper. See daily log.')
  return()
 endif
 ufInputResultGS = resultS
 ufInputStartGI = GetTickCount()
 ufInputPollGI = ufInputStartGI
 ufInputShownGB = FALSE
 ufInputSlowGB = FALSE
 Hook(_IDLE_, ufInputDialogIdle)
 Message('UNICODEEDITTSE: Starting Unicode input dialog...')
end
