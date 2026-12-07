// UNICODEEDITTSE - Version 1.0.0.0.88
// Stage 3: native UTF-16 browsing, loading and guarded save-back.
// Inspired by Carlo Hogeveen's Unibrowse, Uniview and UniExplorer.
#include ["unicodeedittse_winapi.inc"]
#define UF_MAX_ROWS 100000
#define UF_ROW_BYTES 528
#define UF_PATH_UNITS 2048
integer ufMemoryGI = 0
integer ufEffectsStoredGB = FALSE
integer ufOldEffectsGI = 0
integer ufSessionFinishedGB = TRUE
integer ufOwnStatusGB = FALSE
integer ufOwnUnicodeGB = FALSE
integer ufOwnUniviewGB = FALSE
integer ufOwnPaletteGB = FALSE
integer ufOriginalFontStoredGB = FALSE
string ufOriginalFontGS[255] = ''
integer ufOriginalFontSizeGI = 0
integer ufOriginalFontFlagsGI = 0
string ufActiveFontGS[255] = ''
integer ufActiveFontSizeGI = 0
integer ufActiveFontFlagsGI = 0
integer ufUrduSizeGI = 10
integer ufUrduSizeActiveGB = FALSE
integer ufBeforeUrduSizeGI = 0
integer ufFontGuardBusyGB = FALSE
integer ufDeferredStartGB = FALSE
integer ufDeferredQueuedGB = FALSE
integer ufDeferredLastGI = 0
integer ufDeferredAttemptsGI = 0
integer ufFontFailuresGI = 0
integer ufFontSuspendedGB = FALSE
integer ufPathHistoryFallbackGB = FALSE
forward integer proc ufEnsureEditorFont()
forward proc ufEditorShutdown()
forward proc ufDeferredCommand()
forward proc ufSessionEnd(string reasonS)
forward proc ufJapaneseBridgeBeforeCommand()

// SpecialEffects is a bit mask, not two independently queryable settings.
proc ufDisable3D()
 if not ufEffectsStoredGB
  ufOldEffectsGI = Query(SpecialEffects)
  ufEffectsStoredGB = TRUE
 endif
 Set(SpecialEffects, Query(SpecialEffects) & ~ (_USE_3D_CHARS_ | _USE_3D_BUTTONS_))
end

proc ufRestore3D()
 if ufEffectsStoredGB
  // Restore just our two bits; preserve unrelated changes during editing.
  Set(SpecialEffects, (Query(SpecialEffects) & ~ (_USE_3D_CHARS_ | _USE_3D_BUTTONS_)) | (ufOldEffectsGI & (_USE_3D_CHARS_ | _USE_3D_BUTTONS_)))
  ufEffectsStoredGB = FALSE
 endif
end
integer ufTraceCountGI = 0
integer ufLogGB = FALSE
integer ufCodepointEditGB = TRUE
integer ufKeyboardConvertGB = TRUE
integer ufPickerShortcutGB = TRUE
integer ufOpenedForKeyboardGB = FALSE
integer ufPathHistoryGI = 0
integer ufHistoryTriedGB = FALSE
string ufTracePathGS[255] = ''
string ufTraceLastGS[255] = ''
string ufFontMetricsLastGS[255] = ''
// Diagnostic log: local time, severity, message; append and close each entry.
proc ufLog(string levelS, string messageS)
 string lineS[255] = ''
 integer memI = 0
 integer handleI = -1
 integer iI = 0
 if not ufLogGB
  return()
 endif
 memI = VirtualAlloc(0, 512, 0x3000, 4)
 if not memI
  return()
 endif
 GetLocalTime(AdjPtr(memI, 272))
 ufTracePathGS = SplitPath(CurrMacroFilename(), _DRIVE_|_PATH_) + Format('unicodeedittse-', PeekWord(AdjPtr(memI, 272)):4:'0', PeekWord(AdjPtr(memI, 274)):2:'0', PeekWord(AdjPtr(memI, 278)):2:'0', '.log')
 lineS = Format(PeekWord(AdjPtr(memI, 272)):4:'0', '-', PeekWord(AdjPtr(memI, 274)):2:'0', '-', PeekWord(AdjPtr(memI, 278)):2:'0', ' ', PeekWord(AdjPtr(memI, 280)):2:'0', ':', PeekWord(AdjPtr(memI, 282)):2:'0', ':', PeekWord(AdjPtr(memI, 284)):2:'0'; levelS; Format('[PID=', GetCurrentProcessId(), ']'); SubStr(messageS, 1, 195)) + Chr(13) + Chr(10)
 handleI = CreateFileA(ufTracePathGS, 4, 3, 0, 4, 128, 0)
 if handleI <> -1
  for iI = 1 to Length(lineS)
   PokeByte(AdjPtr(memI, iI - 1), Asc(lineS[iI]))
  endfor
  WriteFile(handleI, memI, Length(lineS), AdjPtr(memI, 256), 0)
  CloseHandle(handleI)
 endif
 VirtualFree(memI, 0, 0x8000)
end
proc ufTrace(string phaseS)
 string fontS[255] = ''
 string lineS[255] = ''
 integer sizeI = 0
 integer flagsI = 0
 integer widthI = 0
 integer heightI = 0
 if not ufLogGB
  return()
 endif
 GetFont(fontS, sizeI, flagsI)
 GetCharWidthHeight(widthI, heightI)
 lineS = Format('font=', SubStr(fontS, 1, 64); 'size=', sizeI; 'flags=', flagsI; 'cell=', widthI, 'x', heightI; 'unicode=', isMacroLoaded('unicode'); 'uniview=', isMacroLoaded('uniview'); 'disabled=', GetGlobalInt('UNICODEEDITTSE:ViewDisabled'))
 if phaseS == 'idle' and lineS == ufTraceLastGS and ufTraceCountGI >= 3
  return()
 endif
 ufTraceLastGS = lineS
 if phaseS == 'idle'
  ufTraceCountGI = ufTraceCountGI + 1
 endif
 ufLog('INFO', Format(phaseS; lineS))
end
integer ufAssocHeadGI = 0
integer ufSavingGB = FALSE
integer ufSaveConfirmedGB = FALSE
integer ufDependenciesResetGB = FALSE
integer ufResumeGI = 0
integer ufResumeSelectedGI = 0
integer ufResumeTopGI = 0
integer ufPathGI = 0
integer ufWorkGI = 0
integer ufDataGI = 0
integer ufTextGI = 0
integer ufRectGI = 0
integer ufRowsGI = 0
integer ufMaskGI = 0
integer ufBackupGI = 0
integer ufFontSizeGI = 20
integer ufRowHeightGI = 26
string ufInputGS[255] = ''
string ufPrefixGS[255] = ''
integer ufCountGI = 0
integer ufErrorGI = 0
integer ufTruncatedGB = FALSE
integer ufHiddenGB = FALSE
string ufFontGS[255] = 'Segoe UI'
// Use one stable named history; never allocate on each Ask.
proc ufInitHistory()
 string repairS[255] = ''
 if not isMacroLoaded('HistRepair')
  repairS = SplitPath(CurrMacroFilename(), _DRIVE_|_PATH_) + 'histrepair.mac'
  if not FileExists(repairS)
   repairS = LoadDir() + 'mac\HistRepair.mac'
  endif
  if FileExists(repairS)
   LoadMacro(repairS)
  endif
 endif
 if not ufHistoryTriedGB
  ufHistoryTriedGB = TRUE
  ufPathHistoryGI = GetFreeHistory('UNICODEEDITTSE:Path')
  if ufPathHistoryGI >= 1 and ufPathHistoryGI <= 127
   ufLog('INFO', Format('Dedicated path history slot=', ufPathHistoryGI))
  else
   ufPathHistoryGI = _EDIT_HISTORY_
   ufPathHistoryFallbackGB = TRUE
   ufLog('WARN', 'No dedicated history slot; plain Ask with separate F3 edit history. HistRepair can reclaim slots at normal exit.')
  endif
  if not isMacroLoaded('HistRepair')
   ufLog('WARN', 'HistRepair not loaded; install it in the TSE mac directory for history maintenance.')
  endif
 endif
end
#include ["unicodeedittse_browser.inc"]
#include ["unicodeedittse_display.inc"]
// Load dependencies without executing their interactive Main menus.
integer proc ufLoadDependency(string nameS)
 string pathS[255] = SplitPath(CurrMacroFilename(), _DRIVE_|_PATH_) + nameS + '.mac'
 string actualS[255] = ''
 integer sizeI = 0
 integer flagsI = 0
 integer resultI = 0
 if isMacroLoaded(nameS)
  return(TRUE)
 endif
 if not FileExists(pathS)
  Warn('UNICODEEDITTSE: Missing dependency: ', pathS, '. Compile all bundled sources in the package directory.')
  return(FALSE)
 endif
 ufLog('INFO', 'Loading dependency: ' + pathS)
 resultI = LoadMacro(pathS)
 if isMacroLoaded(nameS)
  case nameS
   when 'status'
    ufOwnStatusGB = TRUE
   when 'unicode'
    ufOwnUnicodeGB = TRUE
   when 'uniview'
    ufOwnUniviewGB = TRUE
  endcase
  ufLog('INFO', 'Session owns dependency: ' + nameS)
 endif
 if not isMacroLoaded(nameS)
  GetFont(actualS, sizeI, flagsI)
  Warn('UNICODEEDITTSE: Dependency not resident after LoadMacro: ', pathS,
       Chr(13), 'Return=', Str(resultI), ' Font=', actualS,
       ' Size=', Str(sizeI), ' Flags=', Str(flagsI))
  return(FALSE)
 endif
 return(TRUE)
end

// Capture once per macro residency, before any dependency changes the font.
proc ufStoreOriginalFont()
 if not ufOriginalFontStoredGB
  GetFont(ufOriginalFontGS, ufOriginalFontSizeGI, ufOriginalFontFlagsGI)
  ufOriginalFontStoredGB = TRUE
 endif
end

proc ufRestoreOriginalFont()
 string actualS[255] = ''
 integer actualSizeI = 0
 integer actualFlagsI = 0
 integer resultB = FALSE
 if ufOriginalFontStoredGB
  GetFont(actualS, actualSizeI, actualFlagsI)
  if Lower(actualS) == Lower(ufOriginalFontGS) and actualSizeI == ufOriginalFontSizeGI and actualFlagsI == ufOriginalFontFlagsGI
   resultB = TRUE
  else
   resultB = SetFont(ufOriginalFontGS, ufOriginalFontSizeGI, ufOriginalFontFlagsGI)
  endif
  GetFont(actualS, actualSizeI, actualFlagsI)
  if resultB and Lower(actualS) == Lower(ufOriginalFontGS) and actualSizeI == ufOriginalFontSizeGI and actualFlagsI == ufOriginalFontFlagsGI
   ufLog('INFO', Format('Original font restored: ', actualS; 'size=', actualSizeI; 'flags=', actualFlagsI))
  else
   ufLog('WARN', Format('Original font restore not verified: requested=', ufOriginalFontGS; 'size=', ufOriginalFontSizeGI; 'flags=', ufOriginalFontFlagsGI; 'actual=', actualS; 'size=', actualSizeI; 'flags=', actualFlagsI; 'result=', resultB))
  endif
  ufOriginalFontStoredGB = FALSE
 endif
end

// Verify actual editor font, not just the SetFont return code.
integer proc ufFontMatches(string nameS, integer sizeI, integer flagsI)
 string actualS[255] = ''
 integer actualSizeI = 0
 integer actualFlagsI = 0
 integer widthI = 0
 integer heightI = 0
 GetFont(actualS, actualSizeI, actualFlagsI)
 GetCharWidthHeight(widthI, heightI)
 return(Lower(actualS) == Lower(nameS) and actualSizeI == sizeI and actualFlagsI == flagsI and widthI > 0 and heightI > 0 and (actualFlagsI & _FONT_OEM_) == 0)
end

integer proc ufTryEditorFont(string requestedS, integer sizeI, integer flagsI)
 integer resultB = FALSE
 string actualS[255] = ''
 integer actualSizeI = 0
 integer actualFlagsI = 0
 integer widthI = 0
 integer heightI = 0
 flagsI = flagsI & _FONT_BOLD_
 if ufFontMatches(requestedS, sizeI, flagsI)
  return(TRUE)
 endif
 resultB = SetFont(requestedS, sizeI, flagsI)
 GetFont(actualS, actualSizeI, actualFlagsI)
 GetCharWidthHeight(widthI, heightI)
 ufLog('INFO', Format('SetFont requested=', requestedS; 'size=', sizeI; 'flags=', flagsI; 'result=', resultB; 'actual=', actualS; 'size=', actualSizeI; 'flags=', actualFlagsI; 'cell=', widthI, 'x', heightI))
 if ufFontMatches(requestedS, sizeI, flagsI)
  UpdateDisplay(_ALL_WINDOWS_REFRESH_)
  return(ufFontMatches(requestedS, sizeI, flagsI))
 endif
 return(FALSE)
end

integer proc ufUrduSizeWanted()
 return(not GetGlobalInt('UNICODEEDITTSE:BrowserActive') and GetBufferStr('UNICODEEDITTSE:PaletteLanguage') == 'urdu' and GetBufferStr('UNICODEEDITTSE:Identity') <> '')
end

integer proc ufEnsureEditorFont()
 string oldNameS[255] = ''
 integer oldSizeI = 0
 integer oldFlagsI = 0
 integer sizeI = 0
 integer flagsI = 0
 integer urduB = ufUrduSizeWanted()
 integer transitionB = FALSE
 integer previousI = 0
 if Query(SpecialEffects) & (_USE_3D_CHARS_ | _USE_3D_BUTTONS_)
  ufDisable3D()
  ufLog('INFO', Format('3D effects corrected: active=', Query(SpecialEffects)))
 endif
 GetFont(oldNameS, oldSizeI, oldFlagsI)
 if Lower(oldNameS) == 'consolas' and oldSizeI >= 6 and oldSizeI <= 72 and ufActiveFontGS <> ''
  // Accept a deliberate size change while the compatible face is active.
  sizeI = oldSizeI
  flagsI = oldFlagsI & _FONT_BOLD_
 elseif ufActiveFontGS <> ''
  sizeI = ufActiveFontSizeGI
  flagsI = ufActiveFontFlagsGI
 else
  sizeI = Val(ufIni('fontsize', '10', SplitPath(CurrMacroFilename(), _DRIVE_|_PATH_|_NAME_) + '.ini'))
  if sizeI < 6 or sizeI > 72
   sizeI = 10
  endif
  flagsI = oldFlagsI & _FONT_BOLD_
 endif
 if not GetGlobalInt('UNICODEEDITTSE:BrowserActive') and urduB <> ufUrduSizeActiveGB
  transitionB = TRUE
  previousI = sizeI
  if urduB
   sizeI = ufUrduSizeGI
  elseif ufBeforeUrduSizeGI >= 6 and ufBeforeUrduSizeGI <= 72
   sizeI = ufBeforeUrduSizeGI
  endif
 endif
 if ufTryEditorFont('Consolas', sizeI, flagsI)
  if transitionB
   ufUrduSizeActiveGB = urduB
   if urduB
    ufBeforeUrduSizeGI = previousI
   else
    ufBeforeUrduSizeGI = 0
   endif
   ufLog('INFO', Format('Urdu editor font transition: active=', urduB; 'previous=', previousI; 'size=', sizeI))
  endif
  if ufActiveFontGS <> '' and ufActiveFontSizeGI <> sizeI
   ufLog('INFO', Format('Accepted editor font size=', sizeI; 'previous=', ufActiveFontSizeGI))
   ufActiveFontSizeGI = sizeI
   ufActiveFontFlagsGI = flagsI
   SetGlobalInt('UNICODEEDITTSE:ViewRedraw', TRUE)
  endif
  SetGlobalInt('UNICODEEDITTSE:FontBlocked', FALSE)
  return(TRUE)
 endif
 SetGlobalInt('UNICODEEDITTSE:FontBlocked', TRUE)
 ufLog('WARN', 'Consolas activation not verified; Unicode overlay suspended.')
 return(FALSE)
end

proc ufRememberActiveFont()
 GetFont(ufActiveFontGS, ufActiveFontSizeGI, ufActiveFontFlagsGI)
 ufFontFailuresGI = 0
 ufFontSuspendedGB = FALSE
end

// Idle detects only. Queue a normal editor command instead of changing fonts
// from the keyboard polling hook. A quiet interval lets enclosing menus finish.
proc ufTraceIdle()
 integer nowI = GetTickCount()
 integer needB = FALSE
 integer dependenciesB = TRUE
 string actualS[255] = ''
 integer sizeI = 0
 integer flagsI = 0
 if ufSessionFinishedGB or not ufOriginalFontStoredGB or ufFontGuardBusyGB
  return()
 endif
 if QueryEditState() or BrowseMode() or GetGlobalInt('UNICODEEDITTSE:BrowserActive')
  return()
 endif
 if ufDeferredStartGB
  needB = TRUE
 elseif ufActiveFontGS <> ''
  GetFont(actualS, sizeI, flagsI)
  if Lower(actualS) == 'consolas' and sizeI >= 6 and sizeI <= 72 and (flagsI & _FONT_OEM_) == 0
   if sizeI <> ufActiveFontSizeGI or flagsI <> ufActiveFontFlagsGI
    ufActiveFontSizeGI = sizeI
    ufActiveFontFlagsGI = flagsI
    SetGlobalInt('UNICODEEDITTSE:ViewRedraw', TRUE)
    ufLog('INFO', Format('User font accepted: ', actualS; 'size=', sizeI; 'flags=', flagsI))
   endif
  endif
  dependenciesB = isMacroLoaded('unicode') and (GetGlobalInt('UNICODEEDITTSE:ViewDisabled') or isMacroLoaded('uniview'))
  needB = not dependenciesB or not ufFontMatches(ufActiveFontGS, ufActiveFontSizeGI, ufActiveFontFlagsGI) or (Query(SpecialEffects) & (_USE_3D_CHARS_ | _USE_3D_BUTTONS_)) <> 0 or ufUrduSizeWanted() <> ufUrduSizeActiveGB
  if needB
   SetGlobalInt('UNICODEEDITTSE:FontBlocked', TRUE)
  else
   if GetGlobalInt('UNICODEEDITTSE:FontBlocked')
    SetGlobalInt('UNICODEEDITTSE:FontBlocked', FALSE)
    SetGlobalInt('UNICODEEDITTSE:ViewRedraw', TRUE)
   endif
   if nowI - ufDeferredLastGI >= 5000 or nowI < ufDeferredLastGI
    ufFontFailuresGI = 0
    ufFontSuspendedGB = FALSE
   endif
  endif
 endif
 if needB and not ufFontSuspendedGB and not ufDeferredStartGB and ufFontFailuresGI >= 3
  ufFontSuspendedGB = TRUE
  ufLog('ERROR', 'Repeated font changes; recovery suspended. CtrlAltShift F12 retries.')
  Message('UNICODEEDITTSE: Repeated font changes. Press CtrlAltShift F12 to retry.')
 endif
 if needB and not ufFontSuspendedGB
  if ufDeferredQueuedGB
   if nowI - ufDeferredLastGI >= 2000 or nowI < ufDeferredLastGI
    ufDeferredQueuedGB = FALSE
   endif
  endif
  if not ufDeferredQueuedGB and (nowI - ufDeferredLastGI >= 300 or nowI < ufDeferredLastGI)
   if ufDeferredAttemptsGI < 3
    ufDeferredLastGI = nowI
    ufDeferredAttemptsGI = ufDeferredAttemptsGI + 1
    ufDeferredQueuedGB = PushKey(<CtrlAltShift F12>)
    ufLog('INFO', Format('Deferred editor command queued: startup=', ufDeferredStartGB; 'attempt=', ufDeferredAttemptsGI; 'result=', ufDeferredQueuedGB))
   else
    ufFontSuspendedGB = TRUE
    if not ufDeferredStartGB and GetGlobalInt('UNICODEEDITTSE:PaletteActive')
     ufLog('INFO', 'Palette font recovery: direct fallback after queued dispatch failure.')
     ufDeferredCommand()
     return()
    endif
    ufLog('ERROR', 'Deferred command not dispatched; use CtrlAltShift F12 manually.')
    Message('UNICODEEDITTSE: Font recovery dispatch failed.')
   endif
  endif
 endif
 if GetGlobalStr('UNICODEEDITTSE:NewFontMetrics') <> ufFontMetricsLastGS
  ufFontMetricsLastGS = GetGlobalStr('UNICODEEDITTSE:NewFontMetrics')
  if ufFontMetricsLastGS <> ''
   ufLog('INFO', 'Unicode font metrics: ' + ufFontMetricsLastGS)
  endif
 endif
 ufTrace('idle')
end

// Validate the package without purging extensions belonging to another session.
integer proc ufResetDependencies()
 string dirS[255] = SplitPath(CurrMacroFilename(), _DRIVE_|_PATH_)
 if ufDependenciesResetGB
  if isMacroLoaded('status') and isMacroLoaded('unicode')
   return(TRUE)
  endif
  ufDependenciesResetGB = FALSE
 endif
 if not FileExists(dirS + 'unicode.mac') or not FileExists(dirS + 'uniview.mac') or not FileExists(dirS + 'status.mac') or not FileExists(dirS + 'unicodeedittse_language.mac')
  Warn('UNICODEEDITTSE: Compile all bundled sources before startup: ', dirS)
  return(FALSE)
 endif
 if isMacroLoaded('unicode') or isMacroLoaded('uniview')
  Warn('UNICODEEDITTSE: Unicode or Uniview already resident. Save and close Unicode buffers, then purge those macros yourself before retrying.')
  return(FALSE)
 endif
 SetGlobalInt('UNICODEEDITTSE:UnicodeReady', FALSE)
 SetGlobalInt('UNICODEEDITTSE:UnicodeIntegration', 0)
 SetGlobalInt('UNICODEEDITTSE:ViewIntegration', 0)
 SetGlobalInt('UNICODEEDITTSE:ViewRedraw', FALSE)
 ufDependenciesResetGB = TRUE
 return(TRUE)
end

integer proc ufPurgeOwned(string nameS, integer ownedB)
 if ownedB and isMacroLoaded(nameS)
  PurgeMacro(nameS)
  if isMacroLoaded(nameS)
   ufLog('ERROR', 'Dependency still resident: ' + nameS)
   Message('UNICODEEDITTSE: Could not purge ' + nameS)
   return(FALSE)
  endif
  ufLog('INFO', 'Purged owned dependency: ' + nameS)
 endif
 return(TRUE)
end

integer proc ufEnsureDependencies(integer renderB)
 if not ufEnsureEditorFont()
  return(FALSE)
 endif
 if not ufResetDependencies()
  return(FALSE)
 endif
 if not ufLoadDependency('status')
  return(FALSE)
 endif
 if not ufEnsureEditorFont()
  return(FALSE)
 endif
 if not ufLoadDependency('unicode')
  return(FALSE)
 endif
 // Reject an older or unpatched Unicode before executing a private command.
 if GetGlobalInt('UNICODEEDITTSE:UnicodeIntegration') <> 2
  Warn('UNICODEEDITTSE: Unicode integration mismatch. Compile bundled unicode.s and reload UNICODEEDITTSE.')
  return(FALSE)
 endif
 SetGlobalInt('UNICODEEDITTSE:UnicodeReady', FALSE)
 ExecMacro('unicode unicodeedittseinit')
 if not GetGlobalInt('UNICODEEDITTSE:UnicodeReady')
  Warn('UNICODEEDITTSE: Unicode initialization failed.')
  return(FALSE)
 endif
 if renderB
  if not ufLoadDependency('uniview')
   return(FALSE)
  endif
  if GetGlobalInt('UNICODEEDITTSE:ViewIntegration') <> 58
   Warn('UNICODEEDITTSE: Uniview integration mismatch. Compile bundled uniview.s and reload UNICODEEDITTSE.')
   return(FALSE)
  endif
 endif
 if not ufEnsureEditorFont()
  return(FALSE)
 endif
 return(TRUE)
end

#include ["unicodeedittse_tokens.inc"]
#include ["unicodeedittse_fileio.inc"]
#include ["unicodeedittse_edit.inc"]
integer proc ufHasManagedBuffers()
 integer recordI = ufAssocHeadGI
 while recordI
  if GetBufferId(ufRecordPath(recordI))
   return(TRUE)
  endif
  recordI = PeekLong(recordI)
 endwhile
 return(FALSE)
end
proc ufRestoreNativeCursor()
  if GetGlobalInt('UNICODEEDITTSE:NativeCursorHidden')
    Set(InsertCursorSize, GetGlobalInt('UNICODEEDITTSE:OldInsertCursor'))
    Set(OverwriteCursorSize, GetGlobalInt('UNICODEEDITTSE:OldOverwriteCursor'))
    SetGlobalInt('UNICODEEDITTSE:NativeCursorHidden', FALSE)
  endif
end

proc ufRun(integer resumeB)
 integer keyI = 0
 integer readyB = FALSE
 integer selectedI = 0
 integer topI = 0
 integer pageI = 1
 integer doneB = FALSE
 integer rowI = 0
 integer matchI = 0
 integer mouseRowI = 0
 integer leftB = FALSE
 integer rightB = FALSE
 integer oldLeftB = FALSE
 integer oldRightB = FALSE
 integer mouseI = 0
 integer renderB = FALSE
 string iniS[255] = SplitPath(CurrMacroFilename(), _DRIVE_|_PATH_|_NAME_) + '.ini'
 if ufMemoryGI
  return()
 endif
 SetGlobalInt('UNICODEEDITTSE:BrowserActive', TRUE)
 SetGlobalInt('UNICODEEDITTSE:ViewEditRedraw', FALSE)
 ufRestoreNativeCursor()
 ufLogGB = Lower(ufIni('log', 'true', iniS)) == 'true'
 ufLog('INFO', Format('Original font captured: ', ufOriginalFontGS; 'size=', ufOriginalFontSizeGI; 'flags=', ufOriginalFontFlagsGI))
 ufLog('INFO', Format('3D effects disabled: original=', ufOldEffectsGI; 'active=', Query(SpecialEffects)))
 ufCodepointEditGB = Lower(ufIni('codepointediting', 'true', iniS)) == 'true'
 ufKeyboardConvertGB = Lower(ufIni('keyboardlegacyconversion', 'true', iniS)) == 'true'
 ufPickerShortcutGB = Lower(ufIni('characterpickershortcut', 'true', iniS)) == 'true'
 renderB = Lower(ufIni('renderunicode', 'true', iniS)) == 'true'
 SetGlobalInt('UNICODEEDITTSE:ViewDisabled', not renderB)
 SetGlobalInt('UNICODEEDITTSE:RtlShaping', Lower(ufIni('rtlshaping', 'true', iniS)) == 'true')
 SetGlobalStr('UNICODEEDITTSE:HindiFont', ufIni('hindifont', 'Nirmala UI', iniS))
 SetGlobalInt('UNICODEEDITTSE:HindiFontWidth', Max(0, Min(100, Val(ufIni('hindifontwidth', '0', iniS)))))
 SetGlobalInt('UNICODEEDITTSE:HindiFontScale', Max(50, Min(200, Val(ufIni('hindifontscale', '100', iniS)))))
 ufUrduSizeGI = Max(6, Min(72, Val(ufIni('urdufontsize', '10', iniS))))
 SetGlobalStr('UNICODEEDITTSE:UrduFont', ufIni('urdufont', 'Tahoma', iniS))
 SetGlobalInt('UNICODEEDITTSE:UrduFontWidth', Max(0, Min(100, Val(ufIni('urdufontwidth', '0', iniS)))))
 SetGlobalInt('UNICODEEDITTSE:UrduFontScale', Max(50, Min(200, Val(ufIni('urdufontscale', '100', iniS)))))
 SetGlobalInt('UNICODEEDITTSE:VisualCaret', Lower(ufIni('visualcaret', 'true', iniS)) == 'true' and ufCodepointEditGB)
 SetGlobalInt('UNICODEEDITTSE:HideNativeCursor', Lower(ufIni('hidenativecursor', 'true', iniS)) == 'true')
 SetGlobalInt('UNICODEEDITTSE:BlinkCaret', Lower(ufIni('blinkcaret', 'true', iniS)) == 'true')
 SetGlobalInt('UNICODEEDITTSE:ShowCurrentUnicode', Lower(ufIni('showunicodevaluesoncurrentline', 'false', iniS)) == 'false')
 SetGlobalInt('UNICODEEDITTSE:ViewRedraw', TRUE)
 ufInitHistory()
 ufTrace('startup')
 if not ufEnsureDependencies(renderB)
  ufLog('ERROR', 'Dependency initialization failed.')
  Warn('UNICODEEDITTSE: Cannot initialize dependencies or verify Consolas. Execute UNICODEEDITTSE again to retry.')
  SetGlobalInt('UNICODEEDITTSE:BrowserActive', FALSE)
  if not ufHasManagedBuffers()
   ufSessionEnd('browser initialization failure')
  endif
  return()
 endif
 if ufActiveFontGS == ''
  ufRememberActiveFont()
 endif
 ufLog('INFO', 'Verified package macro: ' + CurrMacroFilename())
 ufLog('INFO', 'Current directory: ' + CurrDir())
 UnHook(ufTraceIdle)
 Hook(_IDLE_, ufTraceIdle)
 ufTrace('dependencies ready')
 // Register after Unicode so its save hook is initialized first.
 UnHook(ufAfterSave)
 Hook(_AFTER_FILE_SAVE_, ufAfterSave)
 ufMemoryGI = VirtualAlloc(0, 32768 + UF_MAX_ROWS * UF_ROW_BYTES, 0x3000, 0x04)
 if not ufMemoryGI
  ufLog('ERROR', 'Cannot allocate browser memory.')
  Warn('UNICODEEDITTSE: Cannot allocate browser memory.')
  SetGlobalInt('UNICODEEDITTSE:BrowserActive', FALSE)
  if not ufHasManagedBuffers()
   ufSessionEnd('browser initialization failure')
  endif
  return()
 endif
 ufPathGI = ufMemoryGI
 ufWorkGI = AdjPtr(ufMemoryGI, 4096)
 ufDataGI = AdjPtr(ufMemoryGI, 8192)
 ufTextGI = AdjPtr(ufMemoryGI, 12288)
 ufRectGI = AdjPtr(ufMemoryGI, 16384)
 ufMaskGI = AdjPtr(ufMemoryGI, 20480)
 ufBackupGI = AdjPtr(ufMemoryGI, 24576)
 mouseI = AdjPtr(ufMemoryGI, 28672)
 ufRowsGI = AdjPtr(ufMemoryGI, 32768)
 ufAnsiWide('*', ufMaskGI)
 ufFontSizeGI = Val(ufIni('browserfontsize', '20', iniS))
 if ufFontSizeGI < 10 or ufFontSizeGI > 72
  ufFontSizeGI = 20
 endif
 ufFontGS = ufIni('fontname', 'Segoe UI', iniS)
 ufHiddenGB = Lower(ufIni('showhiddenfiles', 'false', iniS)) == 'true'
 ufPrefixGS = ''
 if resumeB and ufResumeGI
  ufCopyWide(ufPathGI, ufResumeGI, UF_PATH_UNITS)
  ufCopyWide(ufMaskGI, AdjPtr(ufResumeGI, 4096), UF_PATH_UNITS)
  ufEnumerate()
  if ufCountGI
   selectedI = ufResumeSelectedGI
   if selectedI >= ufCountGI
    selectedI = ufCountGI - 1
   endif
   topI = ufResumeTopGI
   if topI > selectedI
    topI = selectedI
   endif
  endif
  readyB = TRUE
 else
  ufInputGS = ufIni('directory', '', iniS)
  readyB = ufStart('') and ufPrompt()
 endif
 if readyB
  oldLeftB = (GetAsyncKeyState(1) shr 15) mod 2 <> 0
  oldRightB = (GetAsyncKeyState(2) shr 15) mod 2 <> 0
  repeat
   pageI = ufDraw(selectedI, topI)
   if pageI < 1
    doneB = TRUE
   else
    keyI = 0
    repeat
     leftB = (GetAsyncKeyState(1) shr 15) mod 2 <> 0
     rightB = (GetAsyncKeyState(2) shr 15) mod 2 <> 0
     if GetForegroundWindow() == GetWinHandle()
      if rightB and not oldRightB
       keyI = <Escape>
      elseif leftB and not oldLeftB
       if GetCursorPos(mouseI) and ScreenToClient(GetWinHandle(), mouseI)
        mouseRowI = PeekLong(AdjPtr(mouseI, 4)) / ufRowHeightGI - 2
        if PeekLong(mouseI) >= 0 and PeekLong(AdjPtr(mouseI, 4)) >= 2 * ufRowHeightGI and mouseRowI >= 0 and mouseRowI < pageI and topI + mouseRowI < ufCountGI
         if selectedI == topI + mouseRowI
          keyI = <Enter>
         else
          ufPrefixGS = ''
          selectedI = topI + mouseRowI
          keyI = -1
         endif
        endif
       endif
      endif
     endif
     oldLeftB = leftB
     oldRightB = rightB
     if KeyPressed()
      if not keyI
       keyI = GetKey()
      else
       GetKey()
      endif
     endif
     if not keyI
      Delay(1)
     endif
    until keyI

    case keyI
     when <Escape>
      doneB = TRUE
     when <CursorUp>, <GreyCursorUp>
      if selectedI > 0
       selectedI = selectedI - 1
      endif
     when <CursorDown>, <GreyCursorDown>
      if selectedI + 1 < ufCountGI
       selectedI = selectedI + 1
      endif
     when <Home>, <GreyHome>
      selectedI = 0
     when <End>, <GreyEnd>
      if ufCountGI
       selectedI = ufCountGI - 1
      endif
     when <F2>
      ufPrefixGS = ''
      if ufPrompt()
       selectedI = 0
       topI = 0
      endif
     when <F3>
      ufPrefixGS = ''
      if ufPromptHistory()
       selectedI = 0
       topI = 0
      endif
     when <Tab>
      matchI = ufSearch(ufPrefixGS, selectedI + 1)
      if matchI >= 0
       selectedI = matchI
      endif
     when <F5>
      ufPrefixGS = ''
      ufEnumerate()
      selectedI = 0
      topI = 0
     when <BackSpace>
      if ufPrefixGS <> ''
       if Length(ufPrefixGS) == 1
        ufPrefixGS = ''
       else
        ufPrefixGS = SubStr(ufPrefixGS, 1, Length(ufPrefixGS) - 1)
       endif
       matchI = ufSearch(ufPrefixGS, 0)
       if matchI >= 0
        selectedI = matchI
       endif
      elseif ufNavigate(0)
       selectedI = 0
       topI = 0
      endif
     when <Enter>, <GreyEnter>
      ufPrefixGS = ''
      if ufCountGI
       rowI = ufRow(selectedI)
       if PeekLong(rowI) == 1
        if ufNavigate(AdjPtr(rowI, 4))
         selectedI = 0
         topI = 0
        endif
       else
        if ufEnsureEditorFont() and ufOpenFile(AdjPtr(rowI, 4))
         if not ufEnsureEditorFont()
          ufLog('WARN', 'Font changed while loading file; overlay suspended pending recovery.')
         endif
         doneB = TRUE
         ufOpenedForKeyboardGB = TRUE
         if not ufResumeGI
          ufResumeGI = VirtualAlloc(0, 8192, 0x3000, 4)
         endif
         if ufResumeGI
          ufCopyWide(ufResumeGI, ufPathGI, UF_PATH_UNITS)
          ufCopyWide(AdjPtr(ufResumeGI, 4096), ufMaskGI, UF_PATH_UNITS)
          ufResumeSelectedGI = selectedI
          ufResumeTopGI = topI
         endif
        endif
       endif
      endif
     otherwise
      if keyI >= 32 and keyI <= 255 and Length(ufPrefixGS) < 255
       ufPrefixGS = ufPrefixGS + Chr(keyI)
       matchI = ufSearch(ufPrefixGS, 0)
       if matchI >= 0
        selectedI = matchI
       endif
      endif
    endcase
    if selectedI < topI
     topI = selectedI
    elseif selectedI >= topI + pageI
     topI = selectedI - pageI + 1
    endif
   endif
  until doneB
 endif
 ufTrace('browser exit before refresh')
 VirtualFree(ufMemoryGI, 0, 0x8000)
 ufMemoryGI = 0
 if not ufOpenedForKeyboardGB and not ufHasManagedBuffers()
  ufSessionEnd('browser cancelled or no file opened')
  return()
 endif
 UpdateDisplay(_ALL_WINDOWS_REFRESH_)
 if ufEnsureEditorFont()
  SetGlobalInt('UNICODEEDITTSE:ViewRedraw', TRUE)
 else
  ufLog('WARN', 'Browser exit: font verification failed; deferred recovery pending.')
 endif
 SetGlobalInt('UNICODEEDITTSE:BrowserActive', FALSE)
 SetGlobalInt('UNICODEEDITTSE:ViewRedraw', TRUE)
 ufTrace('browser exit after font verification')
 ufTraceCountGI = 0
 UnHook(ufTraceIdle)
 Hook(_IDLE_, ufTraceIdle)
end


// Clipboard shortcuts use the Unicode macro's direct managed-file path.
proc ufClipboard(integer actionI)
 integer undoI = UndoCount()
 if not ufEditManaged()
  case actionI
   when 1
    CopyToWinClip()
   when 2
    CutToWinClip()
   when 3
    PasteFromWinClip()
  endcase
  return()
 endif
 SetGlobalInt('UNICODEEDITTSE:ClipboardResult', FALSE)
 ufLog('INFO', Format('Clipboard start: action=', actionI; 'undo=', undoI; 'block=', isBlockInCurrFile()))
 case actionI
  when 1
   ExecMacro('unicode copy')
  when 2
   ExecMacro('unicode cut')
  when 3
   ExecMacro('unicode paste')
 endcase
 ufLog('INFO', Format('Clipboard end: action=', actionI; 'result=', GetGlobalInt('UNICODEEDITTSE:ClipboardResult'); 'undo before=', undoI; 'undo after=', UndoCount()))
 if not GetGlobalInt('UNICODEEDITTSE:ClipboardResult')
  Message('UNICODEEDITTSE: Clipboard operation refused or failed.')
 endif
end

// Use native Undo; do not modify the undo list or create a second history.
proc ufUndo()
 integer undoI = UndoCount()
 integer enabledB = UndoMode()
 integer resultB = FALSE
 if not ufEditManaged()
  Undo()
  return()
 endif
 resultB = Undo()
 if resultB
  SetGlobalInt('UNICODEEDITTSE:ViewRedraw', TRUE)
 endif
 ufLog('INFO', Format('Undo: enabled=', enabledB; 'result=', resultB; 'undo before=', undoI; 'undo after=', UndoCount(); 'redo=', RedoCount()))
 if not resultB
  Message('UNICODEEDITTSE: Nothing undone.')
 endif
end

// Use native Redo; do not modify the redo list or create a second history.
proc ufRedo()
 integer redoI = RedoCount()
 integer enabledB = UndoMode()
 integer resultB = FALSE
 if not ufEditManaged()
  Redo()
  return()
 endif
 resultB = Redo()
 if resultB
  SetGlobalInt('UNICODEEDITTSE:ViewRedraw', TRUE)
 endif
 ufLog('INFO', Format('Redo: enabled=', enabledB; 'result=', resultB; 'redo before=', redoI; 'redo after=', RedoCount(); 'undo=', UndoCount()))
 if not resultB
  Message('UNICODEEDITTSE: Nothing redone.')
 endif
end

// Normalize the native character-block endpoint without editing the buffer.
proc ufMarkCharacter()
 integer undoI = UndoCount()
 if ufEditManaged()
  ufNormalizePosition()
 endif
 MarkChar()
 if ufEditManaged()
  SetGlobalInt('UNICODEEDITTSE:ViewRedraw', TRUE)
  ufLog('INFO', Format('MarkChar: kind=', isBlockInCurrFile(); 'line=', CurrLine(); 'position=', CurrPos(); 'undo before=', undoI; 'undo after=', UndoCount()))
  if isBlockInCurrFile()
   ufLog('INFO', Format('Mark bounds: first line=', Query(BlockBegLine); 'first col=', Query(BlockBegCol); 'last line=', Query(BlockEndLine); 'last col=', Query(BlockEndCol)))
  endif
 endif
end

// Select complete lines so no internal Unicode token can be split.
proc ufSelectAll()
 if QueryEditState() or not ufEditManaged()
  return()
 endif
 UnMarkBlock()
 if NumLines() > 0
  MarkLine(1, NumLines())
  SetGlobalInt('UNICODEEDITTSE:ViewRedraw', TRUE)
  ufLog('INFO', Format('Select all: lines=', NumLines()))
 endif
end

// Compact picker configuration and bounded script/word detection.
string proc ufPickerIni()
 return(SplitPath(CurrMacroFilename(), _DRIVE_|_PATH_|_NAME_) + '.ini')
end
string proc ufCharacterIni()
 return(SplitPath(CurrMacroFilename(), _DRIVE_|_PATH_) + 'unicodeedittse_characters.ini')
end
// Each configured language occupies its own INI value and list row.
// Legacy unnumbered languages= remains supported for older custom INIs.
string proc ufLanguageAt(integer indexI)
 if indexI < 1 or indexI > 256
  return('')
 endif
 if ufIni('language1', '', ufCharacterIni()) == ''
  return(GetToken(ufIni('languages', 'common', ufCharacterIni()), ' ', indexI))
 endif
 return(ufIni('language' + Str(indexI), '', ufCharacterIni()))
end
integer proc ufKnownLanguage(string languageS)
 integer iI = 1
 string itemS[40] = ufLanguageAt(iI)
 while itemS <> ''
  if itemS == languageS
   return(TRUE)
  endif
  iI = iI + 1
  itemS = ufLanguageAt(iI)
 endwhile
 return(FALSE)
end
// Run the separately compiled filename and content detector.
string proc ufDetectLanguage()
 string pathS[255] = SplitPath(CurrMacroFilename(), _DRIVE_|_PATH_) + 'unicodeedittse_language.mac'
 string resultS[40] = ''
 integer ownedB = not isMacroLoaded('unicodeedittse_language')
 if ownedB
  if not FileExists(pathS)
   ufLog('WARN', 'Missing language detector; compile sc32 *.s')
   return('')
  endif
  LoadMacro(pathS)
 endif
 if not isMacroLoaded('unicodeedittse_language')
  ufLog('WARN', 'Cannot load language detector.')
  return('')
 endif
 SetGlobalInt('UNICODEEDITTSE:DetectorAssoc', ufAssocHeadGI)
 SetGlobalStr('UNICODEEDITTSE:DetectorIni', ufCharacterIni())
 SetGlobalInt('UNICODEEDITTSE:DetectorLog', ufLogGB)
 SetGlobalStr('UNICODEEDITTSE:DetectorResult', '')
 ExecMacro('unicodeedittse_language')
 resultS = GetGlobalStr('UNICODEEDITTSE:DetectorResult')
 SetGlobalInt('UNICODEEDITTSE:DetectorAssoc', 0)
 SetGlobalStr('UNICODEEDITTSE:DetectorIni', '')
 SetGlobalStr('UNICODEEDITTSE:DetectorResult', '')
 SetGlobalInt('UNICODEEDITTSE:DetectorLog', FALSE)
 if ownedB
  ufPurgeOwned('unicodeedittse_language', TRUE)
 endif
 return(resultS)
end
proc ufChooseLanguage()
 string languageS[40] = ufIni('language', 'auto', ufPickerIni())
 string itemS[40] = ''
 integer originalI = GetBufferId()
 integer listI = 0
 integer selectedI = 0
 integer iI = 0
 if QueryEditState() or not ufEditManaged()
  return()
 endif
 listI = CreateTempBuffer()
 if not listI
  return()
 endif
 PushBlock()
 GotoBufferId(listI)
 UnMarkBlock()
 AddLine('auto  -  Automatic detection')
 for iI = 1 to 256
  itemS = ufLanguageAt(iI)
  if itemS == ''
   break
  endif
  AddLine(itemS)
 endfor
 BegFile()
 if languageS <> 'auto'
  for iI = 1 to NumLines()
   GotoLine(iI)
   if GetToken(GetText(1, 80), ' ', 1) == languageS
    break
   endif
  endfor
 endif
 ufRestoreNativeCursor()
 if Lower(ufIni('elist', 'true', ufPickerIni())) == 'true'
  SetGlobalInt('UNICODEEDITTSE:LanguageChoice', 0)
  ExecMacro('unicode uechooselanguage')
  selectedI = GetGlobalInt('UNICODEEDITTSE:LanguageChoice')
 else
  if lList('Select language', 40, Min(NumLines(), Query(ScreenRows) - 3), _ENABLE_HSCROLL_)
   selectedI = CurrLine()
  endif
 endif
 GotoBufferId(listI)
 if selectedI > 0 and selectedI <= NumLines()
  GotoLine(selectedI)
  languageS = GetToken(GetText(1, 80), ' ', 1)
  if languageS == 'auto' or ufKnownLanguage(languageS)
   if WritePrivateProfileStringA('Settings', 'language', languageS, ufPickerIni())
    Message('UNICODEEDITTSE: F12 language: ', languageS)
   else
    Warn('UNICODEEDITTSE: Cannot write language setting.')
   endif
  endif
 endif
 GotoBufferId(originalI)
 PopBlock()
 AbandonFile(listI)
 SetGlobalInt('UNICODEEDITTSE:ViewRedraw', TRUE)
end
string proc ufResolveLanguage()
 string languageS[40] = ''
 languageS = Lower(ufIni('language', 'auto', ufPickerIni()))
 if languageS == 'auto'
  if Lower(ufIni('autodetectlanguage', 'true', ufPickerIni())) == 'true'
   languageS = ufDetectLanguage()
  else
   languageS = ''
  endif
  if languageS == ''
   languageS = 'common'
   ufLog('INFO', 'Language detection inconclusive; common, not previous file language.')
  endif
 endif
 if not ufKnownLanguage(languageS)
  languageS = 'common'
 endif
 if Lower(ufIni('rememberlanguage', 'true', ufPickerIni())) == 'true'
  WritePrivateProfileStringA('Settings', 'lastlanguage', languageS, ufPickerIni())
 endif
 SetBufferStr('UNICODEEDITTSE:PaletteLanguage', languageS)
 ufLog('INFO', 'Language resolved=' + languageS + ' mode=' + ufIni('language', 'auto', ufPickerIni()))
 return(languageS)
end
proc ufPreparePicker(integer compactB)
 string languageS[40] = ''
 string codesS[255] = ''
 integer iI = 0
 SetGlobalInt('UNICODEEDITTSE:CompactPicker', compactB)
 SetGlobalInt('UNICODEEDITTSE:PlainPicker', Lower(ufIni('elist', 'true', ufPickerIni())) <> 'true')
 if not compactB
  return()
 endif
 languageS = ufResolveLanguage()
 SetGlobalStr('UNICODEEDITTSE:PickerLanguage', languageS)
 for iI = 1 to 16
  codesS = ufIni(languageS + Str(iI), '', ufCharacterIni())
  SetGlobalStr('UNICODEEDITTSE:PickerCodes' + Str(iI), codesS)
 endfor
 ufLog('INFO', 'Compact picker language=' + languageS)
end

// Reuse Unicode's existing incremental character-name search and glyph preview.
proc ufPickCharacter(integer compactB)
 integer undoI = UndoCount()
 if not ufPickerShortcutGB
  return()
 endif
 if QueryEditState() or not ufEditManaged()
  Message('UNICODEEDITTSE: Open a managed UTF file first.')
  return()
 endif
 if isBlockInCurrFile()
  Message('UNICODEEDITTSE: Unmark block before using character picker.')
  return()
 endif
 if not ufBoundary(CurrPos()) or CurrPos() > CurrLineLen() + 1
  Message('UNICODEEDITTSE: Invalid Unicode insertion position.')
  return()
 endif
 ufNormalizePosition()
 SetGlobalInt('UNICODEEDITTSE:PickerResult', FALSE)
 SetGlobalStr('UNICODEEDITTSE:PickerCodepoint', '')
 ufPreparePicker(compactB)
 ufRestoreNativeCursor()
 ufLog('INFO', Format('Character picker start: insert=', Query(Insert); 'line=', CurrLine(); 'position=', CurrPos(); 'undo=', undoI))
 ExecMacro('unicode insertcharacter')
 SetGlobalInt('UNICODEEDITTSE:CompactPicker', FALSE)
 SetGlobalInt('UNICODEEDITTSE:PlainPicker', FALSE)
 SetGlobalInt('UNICODEEDITTSE:ViewRedraw', TRUE)
 ufLog('INFO', Format('Character picker end: result=', GetGlobalInt('UNICODEEDITTSE:PickerResult'); 'codepoint=', GetGlobalStr('UNICODEEDITTSE:PickerCodepoint'); 'undo before=', undoI; 'undo after=', UndoCount()))
end

#include ["unicodeedittse_keyboard.inc"]
proc ufRunKeyboard(integer resumeB)
 ufClosePalette()
 ufOpenedForKeyboardGB = FALSE
 ufRun(resumeB)
 if ufOpenedForKeyboardGB and Lower(ufIni('onscreenkeyboardload', 'true', ufPickerIni())) == 'true'
  ufOpenKeyboard()
 elseif ufOpenedForKeyboardGB
  ufResolveLanguage()
 endif
 if ufOpenedForKeyboardGB and (ufUrduSizeWanted() or ufUrduSizeActiveGB)
  if ufEnsureEditorFont()
   SetGlobalInt('UNICODEEDITTSE:ViewRedraw', TRUE)
  endif
 endif
end
// A normal editor key command runs after the calling menu has unwound.
// This also provides a manual recovery key if an enclosing macro consumed the queue.
proc ufDeferredCommand()
 integer startB = ufDeferredStartGB
 if ufSessionFinishedGB or ufFontGuardBusyGB or QueryEditState() or BrowseMode() or GetGlobalInt('UNICODEEDITTSE:BrowserActive')
  return()
 endif
 ufDeferredQueuedGB = FALSE
 ufDeferredAttemptsGI = 0
 if ufFontSuspendedGB
  ufFontFailuresGI = 0
  ufFontSuspendedGB = FALSE
 endif
 ufFontGuardBusyGB = TRUE
 if startB or ufActiveFontGS == ''
  ufDeferredStartGB = FALSE
  ufLog('INFO', 'Deferred startup dispatched in editor command context.')
  ufRunKeyboard(FALSE)
  if not ufSessionFinishedGB
   UnHook(ufEditorShutdown)
   Hook(_ON_ABANDON_EDITOR_, ufEditorShutdown)
  endif
 else
  ufTrace('deferred font recovery before')
  ufFontFailuresGI = ufFontFailuresGI + 1
  if isMacroLoaded('unicode') and (GetGlobalInt('UNICODEEDITTSE:ViewDisabled') or isMacroLoaded('uniview')) and ufEnsureEditorFont()
   SetGlobalInt('UNICODEEDITTSE:FontBlocked', FALSE)
   SetGlobalInt('UNICODEEDITTSE:ViewRedraw', TRUE)
   UpdateDisplay(_ALL_WINDOWS_REFRESH_)
   ufTrace('deferred font recovery verified')
  else
   SetGlobalInt('UNICODEEDITTSE:FontBlocked', TRUE)
   if ufFontFailuresGI >= 3
    ufFontSuspendedGB = TRUE
    ufLog('ERROR', 'Font/dependency recovery stopped after 3 attempts; CtrlAltShift F12 retries.')
    Message('UNICODEEDITTSE: Font recovery failed. Select Consolas or press CtrlAltShift F12 to retry.')
   endif
  endif
 endif
 ufDeferredLastGI = GetTickCount()
 ufFontGuardBusyGB = FALSE
end

proc ufCloseKeyboard()
 ufClosePalette()
 ufRestoreKeyboard()
end

proc ufOpenExtraPalette()
 string languageS[40] = ''
 if QueryEditState() or not ufEditManaged()
  return()
 endif
 languageS = ufResolveLanguage()
 if languageS == 'thai' or languageS == 'vietnamese'
  ufRestoreKeyboard()
  if languageS == 'thai'
   ufOpenPalette(4)
  else
   ufOpenPalette(3)
  endif
 else
  ufOpenKeyboard()
 endif
end
keydef ufReturnKeys
 <CtrlAltShift F12> ufDeferredCommand()
 <Ctrl F12> ufOpenKeyboard()
 <CtrlAltShift F11> ufOpenExtraPalette()
 <CtrlAlt F12> ufOpenUnicodeInput()
 <CtrlShift F12> ufCloseKeyboard()
 <F12> ufPickCharacter(TRUE)
 <Shift F12> ufChooseLanguage()
 <CtrlAlt U> ufPickCharacter(FALSE)
 <Alt A> ufMarkCharacter()
 <Ctrl Z> ufUndo()
 <Ctrl Y> ufRedo()
 <Ctrl S> ufSaveCurrent()
 <Ctrl A> ufSelectAll()
 <Ctrl C> ufClipboard(1)
 <Ctrl X> ufClipboard(2)
 <Ctrl V> ufClipboard(3)
 <CursorLeft> ufEditCodepoint(1)
 <GreyCursorLeft> ufEditCodepoint(1)
 <CursorRight> ufEditCodepoint(2)
 <GreyCursorRight> ufEditCodepoint(2)
 <Del> ufEditCodepoint(3)
 <BackSpace> ufEditCodepoint(4)
 <CtrlAlt G> ufRunKeyboard(TRUE)
end

proc ufSessionEnd(string reasonS)
 if ufSessionFinishedGB
  return()
 endif
 ufSessionFinishedGB = TRUE
 ufDeferredStartGB = FALSE
 ufDeferredQueuedGB = FALSE
 UnHook(ufEditorShutdown)
 SetGlobalInt('UNICODEEDITTSE:SessionActive', FALSE)
 SetGlobalInt('UNICODEEDITTSE:FontBlocked', TRUE)
 ufLog('INFO', 'Session cleanup trigger: ' + reasonS)
 UnHook(ufTraceIdle)
 // Stop the renderer before restoring incompatible display settings.
 SetGlobalInt('UNICODEEDITTSE:ViewDisabled', TRUE)
 UnHook(ufKeyboardInstallIdle)
 UnHook(ufInputDialogIdle)
 ufInputDialogCleanup()
 UnHook(ufRestoreKeyboardFinal)
 UnHook(ufOskCheckIdle)
 if ufOwnPaletteGB
  ufOwnPaletteGB = not ufPurgeOwned('unicodeedittse_math', TRUE)
 else
  ufClosePalette()
 endif
 ufRestoreKeyboardFinal()
 SetGlobalInt('UNICODEEDITTSE:BrowserActive', FALSE)
 SetGlobalInt('UNICODEEDITTSE:ViewEditRedraw', FALSE)
 ufRestoreNativeCursor()
 SetGlobalInt('UNICODEEDITTSE:HideNativeCursor', FALSE)
 SetGlobalInt('UNICODEEDITTSE:JapaneseNativeCaret', FALSE)
 ufRestoreTypingMode()
 UnHook(ufBeforeEditCommand)
 UnHook(ufAfterSelfInsert)
 UnHook(ufAfterEditCommand)
 Disable(ufReturnKeys)
 SetGlobalInt('UNICODEEDITTSE:VisualCaret', FALSE)
 SetGlobalInt('UNICODEEDITTSE:BlinkCaret', FALSE)
 UnHook(ufAfterSave)
 UnHook(ufTraceIdle)
 ufAssocClear()
 if ufResumeGI
  VirtualFree(ufResumeGI, 0, 0x8000)
  ufResumeGI = 0
 endif
 // Reverse load order: renderer, converter, status service.
 if ufOwnUniviewGB
  ufOwnUniviewGB = not ufPurgeOwned('uniview', TRUE)
 endif
 if ufOwnUnicodeGB and not ufOwnUniviewGB
  ufOwnUnicodeGB = not ufPurgeOwned('unicode', TRUE)
 endif
 if ufOwnStatusGB and not ufOwnUnicodeGB and not ufOwnUniviewGB
  ufOwnStatusGB = not ufPurgeOwned('status', TRUE)
 endif
 ufDependenciesResetGB = FALSE
 SetGlobalInt('UNICODEEDITTSE:PaletteActive', FALSE)
 SetGlobalInt('UNICODEEDITTSE:UnicodeReady', FALSE)
 SetGlobalStr('UNICODEEDITTSE:NewFontMetrics', '')
 ufActiveFontGS = ''
 ufUrduSizeActiveGB = FALSE
 ufBeforeUrduSizeGI = 0
 ufRestoreOriginalFont()
 UpdateDisplay(_ALL_WINDOWS_REFRESH_)
 ufLog('INFO', 'Session cleanup complete; restoring original 3D effects.')
 ufRestore3D()
end

proc ufEditorShutdown()
 ufSessionEnd('editor abandon hook')
end

proc ufBeginSession()
 ufSessionFinishedGB = FALSE
 ufDisable3D()
 ufStoreOriginalFont()
 Enable(ufReturnKeys)
 Hook(_BEFORE_COMMAND_, ufBeforeEditCommand)
 Hook(_ON_SELFINSERT_, ufAfterSelfInsert)
 Hook(_AFTER_COMMAND_, ufAfterEditCommand)
 Hook(_ON_ABANDON_EDITOR_, ufEditorShutdown)
 Hook(_IDLE_, ufTraceIdle)
end

// Preserve the tested v59 load-time hook registration on first invocation.
proc WhenLoaded()
 if not isMacroLoaded('unicode') and not isMacroLoaded('uniview')
  ufBeginSession()
 endif
end

proc WhenPurged()
 UnHook(ufEditorShutdown)
 ufSessionEnd('macro purge')
end

proc Main()
 if ufMemoryGI or ufFontGuardBusyGB
  return()
 endif
 if ufSessionFinishedGB
  if not isMacroLoaded('status')
   ufOwnStatusGB = FALSE
  endif
  if not isMacroLoaded('unicode')
   ufOwnUnicodeGB = FALSE
  endif
  if not isMacroLoaded('uniview')
   ufOwnUniviewGB = FALSE
  endif
  if not isMacroLoaded('unicodeedittse_math')
   ufOwnPaletteGB = FALSE
  endif
  if ufOwnStatusGB or ufOwnUnicodeGB or ufOwnUniviewGB
   Warn('UNICODEEDITTSE: Previous cleanup incomplete. Restart TSE before retrying.')
   return()
  endif
  if isMacroLoaded('unicode') or isMacroLoaded('uniview')
   Warn('UNICODEEDITTSE: Existing Unicode or Uniview left resident. Save and close Unicode files and purge them manually before starting.')
   return()
  endif
  ufBeginSession()
 endif
 ufLogGB = Lower(ufIni('log', 'true', SplitPath(CurrMacroFilename(), _DRIVE_|_PATH_|_NAME_) + '.ini')) == 'true'
 SetGlobalInt('UNICODEEDITTSE:SessionActive', TRUE)
 SetGlobalInt('UNICODEEDITTSE:FontBlocked', TRUE)
 ufDeferredStartGB = FALSE
 ufDeferredQueuedGB = FALSE
 ufDeferredAttemptsGI = 0
 ufFontSuspendedGB = FALSE
 ufDeferredLastGI = GetTickCount()
 ufLog('INFO', 'Direct browser startup: ' + CurrMacroFilename())
 ufFontGuardBusyGB = TRUE
 ufRunKeyboard(FALSE)
 ufFontGuardBusyGB = FALSE
 if not ufSessionFinishedGB
  UnHook(ufEditorShutdown)
  Hook(_ON_ABANDON_EDITOR_, ufEditorShutdown)
 endif
end
