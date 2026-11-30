// UNIFILETSE - Version 1.0.0.0.8
// Stage 3: native UTF-16 browsing, loading and guarded save-back.
// Inspired by Carlo Hogeveen's Unibrowse, Uniview and UniExplorer.
#include ["unifiletse_winapi.inc"]
#define UF_MAX_ROWS 100000
#define UF_ROW_BYTES 528
#define UF_PATH_UNITS 2048
integer ufMemoryGI = 0
integer ufAssocHeadGI = 0
integer ufSavingGB = FALSE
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
#include ["unifiletse_browser.inc"]
#include ["unifiletse_display.inc"]
#include ["unifiletse_fileio.inc"]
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
 string iniS[255] = SplitPath(CurrMacroFilename(), _DRIVE_|_PATH_|_NAME_) + '.ini'
 if ufMemoryGI
  return()
 endif
 ufMemoryGI = VirtualAlloc(0, 32768 + UF_MAX_ROWS * UF_ROW_BYTES, 0x3000, 0x04)
 if not ufMemoryGI
  Warn('UNIFILETSE: Cannot allocate browser memory.')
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
 ufFontSizeGI = Val(ufIni('fontsize', '20', iniS))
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
        if ufOpenFile(AdjPtr(rowI, 4))
         doneB = TRUE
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
 VirtualFree(ufMemoryGI, 0, 0x8000)
 ufMemoryGI = 0
 Set(Transparency, Query(Transparency))
 UpdateDisplay()
end

proc Main()
 ufRun(FALSE)
end

keydef ufReturnKeys
 <CtrlAlt G> ufRun(TRUE)
end

proc WhenLoaded()
 Enable(ufReturnKeys)
 Hook(_AFTER_FILE_SAVE_, ufAfterSave)
end

proc WhenPurged()
 Disable(ufReturnKeys)
 UnHook(ufAfterSave)
 ufAssocClear()
 if ufResumeGI
  VirtualFree(ufResumeGI, 0, 0x8000)
  ufResumeGI = 0
 endif
end
