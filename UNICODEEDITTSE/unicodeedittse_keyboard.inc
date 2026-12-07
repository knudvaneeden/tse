// UNICODEEDITTSE 1.0.0.0.84 - experimental Windows OSK integration.
// Confirmed asynchronous installation of missing Windows input languages.
integer ufPreviousLayoutGI = 0
integer ufSelectedLayoutGI = 0
integer ufOskCheckStartGI = 0
integer ufOskCheckGB = FALSE
integer ufOskSeenGB = FALSE
integer ufOskLastPollGI = 0
integer ufOskMissingGB = FALSE
integer ufOskLabelGI = 0
integer ufOskLabelLayoutGI = 0

proc ufCloseOskLabel()
 if ufOskLabelGI
  DestroyWindow(ufOskLabelGI)
  ufOskLabelGI = 0
 endif
 ufOskLabelLayoutGI = 0
end

// Non-activating label; never attempt to modify protected OSK's title.
proc ufUpdateOskLabel(integer oskI, integer layoutI)
 integer memI = 0
 integer iI = 0
 integer langI = layoutI & 0xFFFF
 integer xI = 0
 integer yI = 0
 integer widthI = 0
 string nameS[120] = ''
 if Lower(ufIni('oskshowlanguage', 'true', ufPickerIni())) <> 'true' or not oskI
  ufCloseOskLabel()
  return()
 endif
 if not IsWindowVisible(oskI)
  if ufOskLabelGI
   ShowWindow(ufOskLabelGI, 0)
  endif
  return()
 endif
 memI = VirtualAlloc(0, 256, 0x3000, 4)
 if not memI
  return()
 endif
 if layoutI <> ufOskLabelLayoutGI or not ufOskLabelGI
  case langI
   when 0x241A
    nameS = 'Serbian (Latin)'
   when 0x281A
    nameS = 'Serbian (Cyrillic)'
   otherwise
    if GetLocaleInfoA(langI, 0x1001, AdjPtr(memI, 32), 120)
     for iI = 0 to 118
      if not PeekByte(AdjPtr(memI, 32 + iI))
       break
      endif
      nameS = nameS + Chr(PeekByte(AdjPtr(memI, 32 + iI)))
     endfor
    endif
  endcase
  if nameS == ''
   nameS = 'Unknown language'
  endif
  nameS = 'TSE: ' + nameS + ' (HKL ' + Str(layoutI, 16) + ')'
  if not ufOskLabelGI
   // WS_EX_NOACTIVATE | WS_EX_TOOLWINDOW | WS_EX_TOPMOST; WS_POPUP | WS_BORDER | SS_CENTER
   ufOskLabelGI = CreateWindowExA(0x08000088, 'STATIC', nameS, 0x80800001, 0, 0, 340, 23, GetWinHandle(), 0, 0, 0)
  endif
  if ufOskLabelGI
   SetWindowTextA(ufOskLabelGI, nameS)
   ufOskLabelLayoutGI = layoutI
   ufLog('INFO', 'OSK actual editor input: ' + nameS)
  else
   ufLog('WARN', 'OSK language label creation failed.')
  endif
 endif
 if ufOskLabelGI and GetWindowRect(oskI, memI)
  xI = PeekLong(memI)
  yI = PeekLong(AdjPtr(memI, 4))
  widthI = Min(340, Max(100, PeekLong(AdjPtr(memI, 8)) - xI))
  // If OSK is at the top of the monitor, use its empty upper area.
  if yI >= 24
   yI = yI - 23
  else
   yI = yI + 32
  endif
  SetWindowPos(ufOskLabelGI, -1, xI, yI, widthI, 23, 0x50)
 endif
 VirtualFree(memI, 0, 0x8000)
end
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

// Japanese/Korean/Chinese native caret experiment. Diagnostic log never includes entered text.
integer ufJapaneseProbeGB = FALSE
integer ufIMELangGI = 0
string ufIMELanguageGS[16] = 'japanese'
integer ufJapaneseActivatePendingGB = FALSE
string ufJapaneseLastGS[255] = ''

// Japanese/Korean/Chinese optional native IME result bridge (32-bit GUI).
integer ufIMEBridgeModuleGI = 0
integer ufIMEBridgeProcGI = 0
integer ufIMEBridgeWindowGI = 0
integer ufIMEBridgeBufferGI = 0
integer ufIMEBridgeBusyGB = FALSE
integer ufIMEBridgeFailedGB = FALSE
integer ufIMEBridgeLastFailuresGI = 0
integer ufIMEBridgeLastPlacementsGI = 0
integer ufIMEBridgeRetryGI = 0
integer ufIMEBridgeRetryLineGI = 0
integer ufIMEBridgeRetryPosGI = 0
integer ufIMEBridgeRetryLengthGI = 0
integer ufIMEBridgeRetryBlockedGB = FALSE
integer ufIMETraceGB = TRUE
string ufIMETraceLastGS[255] = ''
string ufIMETraceCaretGS[255] = ''
integer ufIMETraceSequenceGI = 0
integer ufIMETraceCapturesGI = 0

proc ufIMETraceState(string stateS)
 if ufIMETraceGB and stateS <> ufIMETraceLastGS
  ufIMETraceLastGS = stateS
  ufLog('INFO', ufIMELanguageGS + ' IME state: ' + stateS)
 endif
end

integer proc ufIMEBridgeCall(integer operationI, integer firstI, integer secondI)
 if not ufIMEBridgeProcGI or not ufIMEBridgeWindowGI
  return(0)
 endif
 return(CallWindowProcA(ufIMEBridgeProcGI, ufIMEBridgeWindowGI, 0x8000 + operationI, firstI, secondI))
end

proc ufIMEBridgeStop()
 integer pendingI = 0
 integer stoppedI = 1
 if ufIMEBridgeWindowGI
  pendingI = ufIMEBridgeCall(5, 0, 0)
  if ufIMETraceGB
   ufLog('INFO', Format(ufIMELanguageGS + ' IME detach context: buffer=', GetBufferId(); 'owner=', ufIMEBridgeBufferGI; 'focus=', GetFocus(); 'editstate=', QueryEditState(); 'layout=', ufEditorLayout()))
  endif
  stoppedI = ufIMEBridgeCall(2, 0, 0)
  ufLog('INFO', Format(ufIMELanguageGS + ' IME bridge detach: result=', stoppedI; 'pending units=', pendingI))
  if pendingI > 0
   ufLog('WARN', ufIMELanguageGS + ' IME bridge discarded pending text on context change; re-enter it.')
  endif
 endif
 ufIMETraceLastGS = ''
 ufIMETraceCaretGS = ''
 ufIMEBridgeWindowGI = 0
 ufIMEBridgeBufferGI = 0
 ufIMEBridgeRetryGI = 0
 ufIMEBridgeRetryBlockedGB = FALSE
 if ufIMEBridgeModuleGI
  if stoppedI == 1
   FreeLibrary(ufIMEBridgeModuleGI)
  else
   // A live native callback must never point to unloaded code.
   ufLog('ERROR', ufIMELanguageGS + ' IME bridge detach failed; DLL retained until editor exit.')
   ufIMEBridgeFailedGB = TRUE
  endif
 endif
 ufIMEBridgeModuleGI = 0
 ufIMEBridgeProcGI = 0
end

proc ufIMEBridgeStart(integer focusI)
 string pathS[255] = ''
 integer resultI = 0
 integer errorI = 0
 if ufIMEBridgeFailedGB or ufIMEBridgeWindowGI or not focusI
  return()
 endif
 if Lower(ufIni(ufIMELanguageGS + 'imebridge', 'true', ufPickerIni())) <> 'true'
  return()
 endif
 if GetCurrentThreadId() <> ufEditorThread()
  ufLog('WARN', ufIMELanguageGS + ' IME bridge unavailable: SAL not on editor GUI thread.')
  ufIMEBridgeFailedGB = TRUE
  return()
 endif
 pathS = SplitPath(CurrMacroFilename(), _DRIVE_|_PATH_) + 'unicodeedittse_ime.dll'
 if ufIMELanguageGS == 'romanian'
  pathS = SplitPath(CurrMacroFilename(), _DRIVE_|_PATH_) + 'unicodeedittse_romanian.dll'
 endif
 // Search only the DLL directory and System32 for its dependencies.
 ufIMEBridgeModuleGI = LoadLibraryExA(pathS, 0, 0x900)
 if not ufIMEBridgeModuleGI
  errorI = GetLastError()
  ufLog('ERROR', Format(ufIMELanguageGS + ' IME DLL LoadLibraryExA failed: error=', errorI))
  ufLog('INFO', 'IME DLL path: ' + pathS)
 else
  ufLog('INFO', ufIMELanguageGS + ' IME DLL loaded.')
  ufIMEBridgeProcGI = GetProcAddress(ufIMEBridgeModuleGI, 'BridgeControl')
  if not ufIMEBridgeProcGI
   errorI = GetLastError()
   ufLog('ERROR', Format(ufIMELanguageGS + ' IME DLL GetProcAddress failed: error=', errorI))
  else
   ufLog('INFO', ufIMELanguageGS + ' IME DLL BridgeControl resolved.')
   ufIMEBridgeWindowGI = focusI
   resultI = ufIMEBridgeCall(1, 0, 0)
   errorI = GetLastError()
  endif
 endif
 if resultI <> 1
  ufLog('WARN', Format(ufIMELanguageGS + ' IME bridge unavailable: attach=', resultI; 'error=', errorI))
  ufIMEBridgeWindowGI = 0
  ufIMEBridgeStop()
  ufIMEBridgeFailedGB = TRUE
  return()
 endif
 ufIMETraceGB = Lower(ufIni('imetrace', 'true', ufPickerIni())) == 'true'
 ufIMETraceCapturesGI = 0
 ufIMETraceLastGS = ''
 ufIMETraceCaretGS = ''
 ufIMEBridgeBufferGI = GetBufferId()
 ufIMEBridgeLastFailuresGI = 0
 ufIMEBridgeLastPlacementsGI = 0
 ufLog('INFO', Format(ufIMELanguageGS + ' IME bridge attached: hwnd=', focusI; 'buffer=', ufIMEBridgeBufferGI))
end

proc ufIMEBridgePoll()
 integer memI = 0
 integer unitsI = 0
 integer resultI = 0
 integer failureI = 0
 integer placementI = 0
 integer lineI = 0
 integer posI = 0
 integer lengthI = 0
 integer pendingI = 0
 integer capturesI = 0
 integer ackI = 0
 if not ufIMEBridgeWindowGI or ufIMEBridgeBusyGB
  return()
 endif
 if ufIMELanguageGS == 'chinese' or ufIMELanguageGS == 'hindi'
  if (ufEditorLayout() & 0xFFFF) <> ufIMELangGI
   ufLog('INFO', ufIMELanguageGS + ' IME detach reason: layout changed')
   ufIMEBridgeStop()
   return()
  endif
  if ufIMETraceGB
   capturesI = ufIMEBridgeCall(5, 1, 0)
   if capturesI <> ufIMETraceCapturesGI
    ufIMETraceCapturesGI = capturesI
    ufLog('INFO', Format(ufIMELanguageGS + ' IME capture count=', capturesI; 'queued units=', ufIMEBridgeCall(5, 0, 0)))
   endif
  endif
  // Temporary dialogs and candidate focus are not buffer changes.
  if QueryEditState() or GetFocus() <> ufIMEBridgeWindowGI or GetForegroundWindow() <> GetWinHandle()
   ufIMETraceState(Format('paused: editstate=', QueryEditState(); 'focus=', GetFocus(); 'foreground=', GetForegroundWindow()))
   return()
  endif
  if not ufEditManaged() or GetBufferId() <> ufIMEBridgeBufferGI
   ufLog('INFO', ufIMELanguageGS + ' IME detach reason: managed buffer changed')
   ufIMEBridgeStop()
   return()
  endif
  if ufIMEBridgeRetryBlockedGB
   ufIMETraceState('retry blocked')
   return()
  endif
  if ufIMEBridgeRetryGI
   if CurrLine() <> ufIMEBridgeRetryLineGI or CurrPos() <> ufIMEBridgeRetryPosGI or CurrLineLen() <> ufIMEBridgeRetryLengthGI
    ufIMEBridgeRetryBlockedGB = TRUE
    ufLog('WARN', ufIMELanguageGS + ' IME retry stopped: insertion location changed; restart IME to clear pending input.')
    return()
   endif
   if GetTickCount() - ufIMEBridgeRetryGI < 500
    return()
   endif
  endif
 else
  if QueryEditState() or not ufEditManaged() or GetBufferId() <> ufIMEBridgeBufferGI or (ufEditorLayout() & 0xFFFF) <> ufIMELangGI or GetFocus() <> ufIMEBridgeWindowGI
   ufIMEBridgeStop()
   return()
  endif
 endif
 ufIMETraceState('ready')
 failureI = ufIMEBridgeCall(5, 2, 0)
 placementI = ufIMEBridgeCall(5, 3, 0)
 if failureI <> ufIMEBridgeLastFailuresGI or placementI <> ufIMEBridgeLastPlacementsGI
  if ufIMELanguageGS == 'romanian'
   ufLog('INFO', Format('romanian bridge counters: capture failures=', failureI; 'translated key captures=', placementI))
  else
  ufLog('INFO', Format(ufIMELanguageGS + ' IME bridge counters: capture failures=', failureI; 'caret placements=', placementI))
  endif
  ufIMEBridgeLastFailuresGI = failureI
  ufIMEBridgeLastPlacementsGI = placementI
 endif
 pendingI = ufIMEBridgeCall(5, 0, 0)
 if pendingI <= 0
  return()
 endif
 memI = VirtualAlloc(0, 8192, 0x3000, 4)
 if not memI
  ufIMETraceState('snapshot allocation failed')
  return()
 endif
 unitsI = ufIMEBridgeCall(3, 4096, memI)
 if ufIMETraceGB and (unitsI <= 0 or unitsI >= 4096)
  ufLog('WARN', Format('IME snapshot failed: pending=', pendingI; 'result=', unitsI))
 endif
 if unitsI > 0 and unitsI < 4096
  ufIMEBridgeBusyGB = TRUE
  lineI = CurrLine()
  posI = CurrPos()
  lengthI = CurrLineLen()
  SetGlobalInt('UNICODEEDITTSE:ChineseIME', ufIMELanguageGS == 'chinese' or ufIMELanguageGS == 'hindi' or ufIMELanguageGS == 'romanian')
  SetGlobalInt('UNICODEEDITTSE:IMEPastePtr', memI)
  SetGlobalInt('UNICODEEDITTSE:IMEPasteBytes', (unitsI + 1) * 2)
  SetGlobalInt('UNICODEEDITTSE:IMEPasteResult', FALSE)
  SetGlobalInt('UNICODEEDITTSE:IMETraceStage', 0)
  SetGlobalInt('UNICODEEDITTSE:IMETraceGap', 0)
  if ufIMETraceGB
   ufIMETraceSequenceGI = ufIMETraceSequenceGI + 1
   ufLog('INFO', Format(ufIMELanguageGS + ' IME attempt=', ufIMETraceSequenceGI; 'units=', unitsI; 'buffer=', GetBufferId(); 'line=', lineI; 'pos=', posI; 'len=', lengthI; 'char=', CurrChar()))
  endif
  ExecMacro('unicode ueimepaste')
  if ufIMETraceGB
   ufLog('INFO', Format('IME insertion stage=', GetGlobalInt('UNICODEEDITTSE:IMETraceStage'); 'buffer=', GetBufferId(); 'line=', CurrLine(); 'pos=', CurrPos(); 'len=', CurrLineLen(); 'EOL gap=', GetGlobalInt('UNICODEEDITTSE:IMETraceGap')))
  endif
  resultI = GetGlobalInt('UNICODEEDITTSE:IMEPasteResult')
  SetGlobalInt('UNICODEEDITTSE:IMEPastePtr', 0)
  SetGlobalInt('UNICODEEDITTSE:IMEPasteBytes', 0)
  SetGlobalInt('UNICODEEDITTSE:ChineseIME', FALSE)
  if resultI or (ufIMELanguageGS <> 'chinese' and ufIMELanguageGS <> 'hindi')
   ackI = ufIMEBridgeCall(4, unitsI, 0)
   if ufIMETraceGB
    ufLog('INFO', Format('IME acknowledge=', ackI; 'remaining units=', ufIMEBridgeCall(5, 0, 0)))
   endif
   ufIMEBridgeRetryGI = 0
  else
   if GetBufferId() == ufIMEBridgeBufferGI and CurrLine() == lineI and CurrLineLen() == lengthI and CurrPos() == posI
    if GetGlobalInt('UNICODEEDITTSE:IMETraceStage') == 22 or GetGlobalInt('UNICODEEDITTSE:IMETraceStage') == 23 or GetGlobalInt('UNICODEEDITTSE:IMETraceStage') == 32
     ufIMEBridgeRetryBlockedGB = TRUE
    endif
    ufIMEBridgeRetryGI = GetTickCount()
    ufIMEBridgeRetryLineGI = lineI
    ufIMEBridgeRetryPosGI = posI
    ufIMEBridgeRetryLengthGI = lengthI
   else
    ufIMEBridgeRetryBlockedGB = TRUE
   endif
   ufLog('WARN', Format(ufIMELanguageGS + ' IME retained pending text: line=', lineI; 'pos=', posI; 'length=', lengthI; 'actual pos=', CurrPos(); 'actual length=', CurrLineLen(); 'retry blocked=', ufIMEBridgeRetryBlockedGB))
  endif
  ufIMEBridgeBusyGB = FALSE
  ufLog('INFO', Format(ufIMELanguageGS + ' IME bridge committed: UTF16 units=', unitsI; 'insert result=', resultI))
  if not resultI and (ufIMELanguageGS <> 'chinese' and ufIMELanguageGS <> 'hindi')
   Message('UNICODEEDITTSE: IME insertion failed. Re-enter text; see log.')
  endif
 endif
 VirtualFree(memI, 0, 0x8000)
end

proc ufJapaneseBridgeBeforeCommand()
 if ufIMEBridgeBusyGB or not ufIMEBridgeWindowGI
  return()
 endif
 ufIMEBridgePoll()
 // Disarm before non-typing commands (menus, browser, buffer switches).
 if not isTypeableKey(Query(Key))
  // Composition keys must not tear down the Chinese IME subclass.
  if ufIMELanguageGS == 'chinese' or ufIMELanguageGS == 'hindi'
   case Query(Key)
    when <Enter>, <GreyEnter>, <Tab>, <BackSpace>, <CursorLeft>, <GreyCursorLeft>, <CursorRight>, <GreyCursorRight>, <CursorUp>, <GreyCursorUp>, <CursorDown>, <GreyCursorDown>, <Escape>
     return()
   endcase
   ufLog('INFO', Format(ufIMELanguageGS + ' IME detach reason: editor command key=', Query(Key)))
  endif
  ufIMEBridgeStop()
 endif
end

proc ufJapaneseEnd()
 if ufIMEBridgeWindowGI and ufIMETraceGB
  ufLog('INFO', ufIMELanguageGS + ' IME detach reason: session end')
 endif
 ufIMEBridgeStop()
 ufIMEBridgeFailedGB = FALSE
 ufJapaneseActivatePendingGB = FALSE
 if ufJapaneseProbeGB
  ufJapaneseProbeGB = FALSE
  ufIMELangGI = 0
  ufJapaneseLastGS = ''
  SetGlobalInt('UNICODEEDITTSE:JapaneseNativeCaret', FALSE)
  SetGlobalInt('UNICODEEDITTSE:ViewRedraw', TRUE)
  ufLog('INFO', ufIMELanguageGS + ' IME probe ended.')
 endif
end

proc ufJapaneseProbe()
 integer memI = 0
 integer focusI = 0
 integer caretI = 0
 integer ctxI = 0
 integer openI = -1
 integer imeI = 0
 integer unicodeI = 0
 integer modeMemI = 0
 integer modeI = -1
 integer sentenceI = 0
 integer openedB = 0
 integer convertedB = 0
 integer leftI = 0
 integer topI = 0
 integer rightI = 0
 integer bottomI = 0
 string detailS[255] = ''
 if not ufJapaneseProbeGB
  return()
 endif
 if QueryEditState() or GetForegroundWindow() <> GetWinHandle()
  return()
 endif
 if (ufEditorLayout() & 0xFFFF) <> ufIMELangGI or not ufEditManaged()
  ufJapaneseEnd()
  return()
 endif
 memI = VirtualAlloc(0, 48, 0x3000, 4)
 if not memI
  return()
 endif
 PokeLong(memI, 48)
 if GetGUIThreadInfo(ufEditorThread(), memI)
  focusI = PeekLong(AdjPtr(memI, 12))
  caretI = PeekLong(AdjPtr(memI, 28))
  leftI = PeekLong(AdjPtr(memI, 32))
  topI = PeekLong(AdjPtr(memI, 36))
  rightI = PeekLong(AdjPtr(memI, 40))
  bottomI = PeekLong(AdjPtr(memI, 44))
 endif
 VirtualFree(memI, 0, 0x8000)
 if focusI and GetWindowThreadProcessId(focusI, 0) == ufEditorThread()
  if (ufIMELanguageGS == 'chinese' or ufIMELanguageGS == 'hindi') and focusI <> ufIMEBridgeWindowGI and ufIMEBridgeWindowGI
   return()
  endif
  ufIMEBridgeStart(focusI)
  if ufIMELanguageGS == 'romanian'
   return()
  endif
  if (ufIMELanguageGS == 'chinese' or ufIMELanguageGS == 'hindi') and GetGlobalInt('UNICODEEDITTSE:IMECaretBuffer') == GetBufferId() and GetGlobalInt('UNICODEEDITTSE:IMECaretLine') == CurrLine() and GetGlobalInt('UNICODEEDITTSE:IMECaretPos') == CurrPos()
   ufIMEBridgeCall(7, GetGlobalInt('UNICODEEDITTSE:IMECaretX'), GetGlobalInt('UNICODEEDITTSE:IMECaretY'))
   detailS = Format('x=', GetGlobalInt('UNICODEEDITTSE:IMECaretX'); 'y=', GetGlobalInt('UNICODEEDITTSE:IMECaretY'); 'line=', CurrLine(); 'pos=', CurrPos())
   if ufIMETraceGB and detailS <> ufIMETraceCaretGS
    ufIMETraceCaretGS = detailS
    ufLog('INFO', ufIMELanguageGS + ' IME visual caret: ' + detailS)
   endif
  elseif ufIMELanguageGS == 'chinese' or ufIMELanguageGS == 'hindi'
   ufIMEBridgeCall(7, -1, -1)
   if ufIMETraceGB and ufIMETraceCaretGS <> 'invalid'
    ufIMETraceCaretGS = 'invalid'
    ufLog('INFO', ufIMELanguageGS + ' IME visual caret unavailable; native fallback')
   endif
  endif
  unicodeI = IsWindowUnicode(focusI)
  imeI = ImmGetDefaultIMEWnd(focusI)
  ctxI = ImmGetContext(focusI)
  if ctxI
   openI = ImmGetOpenStatus(ctxI)
   // One request per Ctrl F12, never override later manual mode changes.
   if ufJapaneseActivatePendingGB
    ufJapaneseActivatePendingGB = FALSE
    if GetCurrentThreadId() == ufEditorThread()
     openedB = ImmSetOpenStatus(ctxI, TRUE)
     modeMemI = VirtualAlloc(0, 8, 0x3000, 4)
     if modeMemI
      if ImmGetConversionStatus(ctxI, modeMemI, AdjPtr(modeMemI, 4))
       modeI = PeekLong(modeMemI)
       sentenceI = PeekLong(AdjPtr(modeMemI, 4))
       // NATIVE | FULLSHAPE, without KATAKANA; preserve other flags.
       if ufIMELanguageGS == 'hindi'
        // Hindi Phonetic: leave conversion flags under Windows control.
        convertedB = FALSE
       elseif ufIMELanguageGS == 'chinese'
        // Request native Chinese input; preserve other conversion flags.
        convertedB = ImmSetConversionStatus(ctxI, modeI | 1, sentenceI)
       elseif ufIMELangGI == 0x0412
        // Korean native Hangul, without Japanese full-shape/Katakana flags.
        convertedB = ImmSetConversionStatus(ctxI, (modeI | 1) & ~10, sentenceI)
       else
        convertedB = ImmSetConversionStatus(ctxI, (modeI | 9) & ~2, sentenceI)
       endif
      endif
      VirtualFree(modeMemI, 0, 0x8000)
     endif
     openI = ImmGetOpenStatus(ctxI)
     ufLog('INFO', Format(ufIMELanguageGS + ' IME activation: setopen=', openedB; 'setconversion=', convertedB; 'prior mode=', modeI; 'open after=', openI))
    else
     ufLog('WARN', ufIMELanguageGS + ' IME activation skipped: SAL not on editor GUI thread.')
    endif
   endif
   ImmReleaseContext(focusI, ctxI)
  endif
 endif
 // Log state changes, not characters, and not every idle tick.
 detailS = Format(ufIMELanguageGS + ' IME: focus=', focusI; 'unicode=', unicodeI; 'caret=', caretI; 'rect=', leftI, ',', topI, ',', rightI, ',', bottomI; 'ctx=', ctxI; 'open=', openI; 'ime=', imeI)
 if detailS <> ufJapaneseLastGS
  ufJapaneseLastGS = detailS
  ufLog('INFO', detailS)
 endif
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
 ufCloseOskLabel()
 ufJapaneseEnd()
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
 ufCloseOskLabel()
 ufJapaneseEnd()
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
integer ufHindiRegistrationNoticeGB = FALSE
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
 integer oskI = 0
 if not ufOskCheckGB
  UnHook(ufOskCheckIdle)
  return()
 endif
 ufIMEBridgePoll()
 if nowI - ufOskLastPollGI < 250
  return()
 endif
 ufOskLastPollGI = nowI
 ufJapaneseProbe()
 oskI = FindWindowA('OSKMainClass', 0)
 if oskI
  ufUpdateOskLabel(oskI, ufEditorLayout())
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
 ufJapaneseEnd()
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
 if FindWindowA('OSKMainClass', 0)
  resultI = 33
 else
  resultI = ufLaunchOskCommand(windowsS + '\Sysnative\cmd.exe', windowsS + '\System32\osk.exe')
  if resultI <= 32
   resultI = ufLaunchOskCommand(windowsS + '\System32\cmd.exe', 'osk.exe')
  endif
 endif
 ufLog('INFO', Format('OSK language=', languageS; 'old=', oldI; 'active=', GetKeyboardLayout(0); 'editor=', ufEditorLayout(); 'launch=', resultI))
 if languageS == 'chinese' or languageS == 'japanese' or languageS == 'korean' or languageS == 'hindi'
  ufLog('INFO', 'OSK HKL matched; IME composition/readiness not verified. CtrlAlt F12 provides Unicode input dialog.')
 endif
 if resultI <= 32
  ufRestoreKeyboard()
  Warn('UNICODEEDITTSE: Cannot open Windows On-Screen Keyboard. Error ', resultI)
 else
  if (languageS == 'japanese' or languageS == 'korean' or languageS == 'chinese' or languageS == 'hindi' or languageS == 'romanian') and Lower(ufIni(languageS + 'imeprobe', 'true', ufPickerIni())) == 'true'
   ufIMELanguageGS = languageS
   ufIMELangGI = layoutI & 0xFFFF
   ufJapaneseProbeGB = TRUE
   ufJapaneseActivatePendingGB = languageS <> 'romanian' and Lower(ufIni(languageS + 'imeactivate', 'true', ufPickerIni())) == 'true'
   ufJapaneseLastGS = ''
   if languageS <> 'romanian' and Lower(ufIni(languageS + 'nativecaret', 'true', ufPickerIni())) == 'true'
    SetGlobalInt('UNICODEEDITTSE:JapaneseNativeCaret', TRUE)
    ufRestoreNativeCursor()
    SetGlobalInt('UNICODEEDITTSE:ViewRedraw', TRUE)
   endif
   ufLog('INFO', Format(ufIMELanguageGS + ' IME probe started: native caret=', GetGlobalInt('UNICODEEDITTSE:JapaneseNativeCaret')))
  endif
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
 if ufInstallLanguageGS == 'hindi' and not ufHindiRegistrationNoticeGB
  if FileExists(ufInstallResultGS + '.registered')
   ufHindiRegistrationNoticeGB = TRUE
   ufLog('INFO', 'Hindi Phonetic registration confirmed; waiting for Basic typing servicing result.')
   Message('UNICODEEDITTSE: Hindi registered. Basic typing pending; check servicing window.')
  endif
 endif
 if not FileExists(ufInstallResultGS)
  if not ufInstallWarnedGB and GetTickCount() - ufInstallStartGI > 120000
   ufInstallWarnedGB = TRUE
   ufLog('WARN', 'OSK installer still pending after two minutes.')
   if ufInstallLanguageGS == 'hindi'
    Message('UNICODEEDITTSE: Hindi setup pending. Check servicing window or Windows Language options.')
   else
    Message('UNICODEEDITTSE: Keyboard installation still pending.')
   endif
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
 if ufInstallLanguageGS == 'hindi' and FileExists(ufInstallResultGS + '.registered')
  EraseDiskFile(ufInstallResultGS + '.registered')
 endif
 if statusS <> 'ok'
  ufInstallResultGS = ''
  UnHook(ufKeyboardInstallIdle)
  Warn('UNICODEEDITTSE: Keyboard installation failed: ', detailS)
  return()
 endif
 if ufInstallLanguageGS == 'chinese' or ufInstallLanguageGS == 'japanese' or ufInstallLanguageGS == 'korean' or ufInstallLanguageGS == 'hindi'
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
 if languageS == 'chinese' or languageS == 'japanese' or languageS == 'korean' or languageS == 'hindi'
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
 ufHindiRegistrationNoticeGB = FALSE
 ufInstallRegisteredGB = FALSE
 Hook(_IDLE_, ufKeyboardInstallIdle)
 ufLog('INFO', 'OSK confirmed installation started: ' + languageS + ' ' + tagS)
 Message('UNICODEEDITTSE: Installing ', languageS, ' keyboard...')
end

proc ufClosePalette()
 if isMacroLoaded('unicodeedittse_math')
  ExecMacro('unicodeedittse_math 0')
 endif
end
proc ufOpenPalette(integer modeI)
 string pathS[255] = SplitPath(CurrMacroFilename(), _DRIVE_|_PATH_) + 'unicodeedittse_math.mac'
 if not isMacroLoaded('unicodeedittse_math')
  LoadMacro(pathS)
  ufOwnPaletteGB = isMacroLoaded('unicodeedittse_math')
  if ufOwnPaletteGB
   ufLog('INFO', 'Session owns dependency: unicodeedittse_math')
  endif
 endif
 if isMacroLoaded('unicodeedittse_math')
  ExecMacro('unicodeedittse_math ' + Str(modeI))
  ufLog('INFO', Format('Unicode palette mode=', modeI; 'active=', GetGlobalInt('UNICODEEDITTSE:PaletteActive')))
 else
  Warn('UNICODEEDITTSE: Compile unicodeedittse_math.s first.')
 endif
end
proc ufOpenKeyboard()
 string languageS[40] = ''
 string idsS[255] = ''
 integer layoutI = 0
 if ufInstallResultGS <> ''
  if ufInstallLanguageGS == 'hindi' and ufHindiRegistrationNoticeGB
   Message('UNICODEEDITTSE: Hindi registered; Basic typing pending. Check servicing window.')
  else
   Message('UNICODEEDITTSE: Keyboard installation pending.')
  endif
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
 ufClosePalette()
 if languageS == 'vietnamese' and Lower(ufIni('vietnamesenativekeyboard', 'false', ufPickerIni())) <> 'true'
  ufRestoreKeyboard()
  ufLog('INFO', 'Vietnamese: direct Unicode keyboard selected; native composition bypassed.')
  ufOpenPalette(3)
  return()
 endif
 if languageS == 'urdu' and Lower(ufIni('urdunativekeyboard', 'false', ufPickerIni())) <> 'true'
  ufRestoreKeyboard()
  ufLog('INFO', 'Urdu: direct Unicode keyboard selected.')
  ufOpenPalette(6)
  return()
 endif
 if languageS == 'latin'
  ufRestoreKeyboard()
  ufOpenPalette(5)
  return()
 endif
 if languageS == 'mathematics' or languageS == 'esperanto'
  ufRestoreKeyboard()
  if languageS == 'mathematics'
   ufOpenPalette(1)
  else
   ufOpenPalette(2)
  endif
  return()
 endif
 idsS = ufIni(languageS + 'keyboard', '', ufCharacterIni())
 ufLog('INFO', 'OSK requested language=' + languageS + ' LANGIDs=' + idsS)
 if idsS == ''
  Warn('UNICODEEDITTSE: No keyboard for ', languageS, '. Select a natural language with Shift F12.')
  return()
 endif
 // Japanese/Korean/Chinese: an available HKL is sufficient to attempt activation.
 // Do not require a fresh elevated Basic typing check on every session.
 if languageS == 'japanese' or languageS == 'korean' or languageS == 'chinese' or languageS == 'hindi'
  layoutI = ufFindKeyboard(idsS)
  if languageS == 'hindi' and (ufEditorLayout() & 0xFFFF) == 0x0439
   layoutI = ufEditorLayout()
  endif
  if layoutI
   ufLog('INFO', Format(languageS + ' layout already available; skipping installer: HKL=', layoutI))
   if languageS == 'hindi'
    ufLog('INFO', 'Hindi HKL is not proof of Phonetic profile or dictionary readiness. Use Win Space to select Hindi Phonetic if needed.')
   endif
   ufActivateKeyboard(languageS, layoutI)
   return()
  endif
 endif
 // Preserve the existing verification path for other languages and missing layouts.
 if languageS == 'chinese' or languageS == 'japanese' or languageS == 'korean' or languageS == 'hindi'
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
