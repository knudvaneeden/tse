// UNICODEEDITTSE 1.0.0.0.77 - content-copy loading and persistent UTF-16 identity.
// CopyFileW / MakeTempName / EditThisFile pattern informed by UniExplorer v19.
// Live-session association and guarded save-back.
string proc ufTempName(integer nameI)
 string dirS[255] = GetTempPath()
 string extS[32] = ''
 string tempS[255] = ''
 integer nI = ufWideLen(nameI, 260)
 integer iI = 0
 integer dotI = -1
 integer unitI = 0
 if dirS == ''
  return('')
 endif
 for iI = 0 to nI - 1
  if PeekWord(AdjPtr(nameI, iI * 2)) == 46
   dotI = iI
  endif
 endfor
 if dotI >= 0 and nI - dotI <= 16
  for iI = dotI + 1 to nI - 1
   unitI = PeekWord(AdjPtr(nameI, iI * 2))
   if (unitI >= 48 and unitI <= 57) or (unitI >= 65 and unitI <= 90) or (unitI >= 97 and unitI <= 122) or unitI == 95 or unitI == 45
    extS = extS + Chr(unitI)
   else
    extS = ''
    break
   endif
  endfor
 endif
 if extS == ''
  extS = 'tmp'
 endif
 if dirS[Length(dirS)] <> Chr(92)
  dirS = dirS + Chr(92)
 endif
 tempS = MakeTempName(dirS, '.' + extS)
 if tempS == '' or Length(tempS) > 245
  return('')
 endif
 // Require lossless ASCII paths for TSE 4.50.33 native file loading.
 for iI = 1 to Length(tempS)
  unitI = Asc(tempS[iI])
  if unitI < 32 or unitI > 126
   return('')
  endif
 endfor
 return(tempS)
end

integer proc ufWriteIdentity(string tempS, integer originalI)
 integer handleI = -1
 integer sizeI = (ufWideLen(originalI, UF_PATH_UNITS) + 1) * 2
 integer okB = FALSE
 if not ufAnsiWide(tempS + '.uforig', ufTextGI)
  return(FALSE)
 endif
 // CREATE_NEW, exclusive access. Identity is raw UTF-16LE with terminating NUL.
 handleI = CreateFileW(ufTextGI, 0x40000000, 0, 0, 1, 128, 0)
 if handleI == -1
  return(FALSE)
 endif
 PokeLong(ufRectGI, 0)
 if WriteFile(handleI, originalI, sizeI, ufRectGI, 0)
  okB = PeekLong(ufRectGI) == sizeI
 endif
 if not CloseHandle(handleI)
  okB = FALSE
 endif
 return(okB)
end

// Record layout: next pointer, ASCII working path (256 bytes), original UTF-16.
string proc ufRecordPath(integer recordI)
 string resultS[255] = ''
 integer iI = 0
 while iI < 255 and PeekByte(AdjPtr(recordI, 4 + iI))
  resultS = resultS + Chr(PeekByte(AdjPtr(recordI, 4 + iI)))
  iI = iI + 1
 endwhile
 return(resultS)
end
integer proc ufAssocAdd(string pathS, integer originalI)
 integer recordI = VirtualAlloc(0, 4356, 0x3000, 4)
 integer iI = 0
 if recordI
  PokeLong(recordI, ufAssocHeadGI)
  for iI = 1 to Length(pathS)
   PokeByte(AdjPtr(recordI, 3 + iI), Asc(pathS[iI]))
  endfor
  ufCopyWide(AdjPtr(recordI, 260), originalI, UF_PATH_UNITS)
  ufAssocHeadGI = recordI
 endif
 return(recordI)
end
integer proc ufSelectExisting(integer originalI)
 integer recordI = ufAssocHeadGI
 string pathS[255] = ''
 while recordI
  if CompareStringOrdinal(originalI, -1, AdjPtr(recordI, 260), -1, FALSE) == 2
   pathS = ufRecordPath(recordI)
   if GetBufferId(pathS)
    UpdateDisplay()
    if EditThisFile(pathS, _DONT_PROMPT_)
     return(Lower(CurrFilename()) == Lower(pathS))
    endif
   endif
  endif
  recordI = PeekLong(recordI)
 endwhile
 return(FALSE)
end
proc ufAssocClear()
 integer nextI = 0
 while ufAssocHeadGI
  nextI = PeekLong(ufAssocHeadGI)
  VirtualFree(ufAssocHeadGI, 0, 0x8000)
  ufAssocHeadGI = nextI
 endwhile
end

// Diagnostic only: do not modify or silently repair loaded content.
proc ufValidateLoaded()
 string encodingS[32] = GetBufferStr('unicode:CharacterCodeFormat')
 integer lineI = 0
 integer posI = 0
 integer lengthI = 0
 integer sizeI = 0
 integer badI = 0
 integer longI = 0
 integer controlI = 0
 integer tokensI = 0
 integer tokenTotalI = 0
 if SubStr(encodingS, 1, 3) <> 'UTF'
  ufLog('INFO', 'Load validation skipped: encoding=' + encodingS)
  return()
 endif
 PushLocation()
 BegFile()
 repeat
  lineI = CurrLine()
  lengthI = CurrLineLen()
  if lengthI > 255
   longI = longI + 1
   if longI <= 10
    ufLog('INFO', Format('Long internal line: line=', lineI; 'bytes=', lengthI))
   endif
  endif
  posI = 1
  tokensI = 0
  while posI <= lengthI
   sizeI = ufTokenSize(posI, lengthI)
   if not sizeI
    badI = badI + 1
    if badI <= 10
     ufLog('ERROR', Format('Malformed loaded token: line=', lineI; 'raw position=', posI))
    endif
    break
   endif
   if sizeI == 1 and CurrChar(posI) < 32 and CurrChar(posI) <> 9
    controlI = controlI + 1
    if controlI <= 10
     ufLog('WARN', Format('Loaded control byte: line=', lineI; 'raw position=', posI; 'value=', CurrChar(posI)))
    endif
   endif
   tokensI = tokensI + 1
   posI = posI + sizeI
  endwhile
  tokenTotalI = tokenTotalI + tokensI
  if lengthI > 255 and longI <= 10
   ufLog('INFO', Format('Long line scan: line=', lineI; 'bytes=', lengthI; 'tokens=', tokensI; 'scanned=', posI - 1))
  endif
 until not Down()
 PopLocation()
 ufLog('INFO', Format('Load validation: lines=', NumLines(); 'long lines=', longI; 'malformed lines=', badI; 'control bytes=', controlI; 'tokens=', tokenTotalI))
end

integer proc ufOpenFile(integer nameI)
 string tempS[255] = ufTempName(nameI)
 integer errorI = 0
 integer recordI = 0
 if not ufEnsureDependencies(not GetGlobalInt('UNICODEEDITTSE:ViewDisabled'))
  return(FALSE)
 endif
 if tempS == ''
  ufLog('ERROR', 'Cannot obtain an ASCII temporary filename.')
  Warn('UNICODEEDITTSE: Cannot obtain an ASCII temporary filename.')
  return(FALSE)
 endif
 if not ufJoin(nameI) or not ufAnsiWide(tempS, ufTextGI)
  ufLog('ERROR', 'Cannot construct file path.')
  Warn('UNICODEEDITTSE: Cannot construct file path.')
  return(FALSE)
 endif
 // Reuse a still-open working buffer for the exact original path.
 if ufSelectExisting(ufWorkGI)
  return(TRUE)
 endif
 // TRUE = never overwrite an existing destination, including a collision.
 if not CopyFileW(ufWorkGI, ufTextGI, TRUE)
  errorI = GetLastError()
  ufLog('ERROR', 'CopyFileW failed. Windows error: ')
  Warn('UNICODEEDITTSE: CopyFileW failed. Windows error: ', errorI)
  return(FALSE)
 endif
 // A copied read-only attribute must not prevent editing the working copy.
 if not SetFileAttributesW(ufTextGI, 128)
  errorI = GetLastError()
  ufLog('ERROR', 'Cannot prepare working copy. Windows error: ')
  Warn('UNICODEEDITTSE: Cannot prepare working copy. Windows error: ', errorI)
  return(FALSE)
 endif
 if not ufWriteIdentity(tempS, ufWorkGI)
  ufLog('ERROR', 'Cannot register original filename. Copy retained: ')
  Warn('UNICODEEDITTSE: Cannot register original filename. Copy retained: ', tempS)
  return(FALSE)
 endif
 if not ufAnsiWide(tempS + '.ufbase', ufBackupGI)
  return(FALSE)
 endif
 ufAnsiWide(tempS, ufTextGI)
 if not CopyFileW(ufTextGI, ufBackupGI, TRUE)
  ufLog('ERROR', 'Cannot create comparison snapshot.')
  Warn('UNICODEEDITTSE: Cannot create comparison snapshot.')
  return(FALSE)
 endif
 recordI = ufAssocAdd(tempS, ufWorkGI)
 if not recordI
  ufLog('ERROR', 'Cannot register save association. Working copy retained.')
  Warn('UNICODEEDITTSE: Cannot register save association. Working copy retained.')
  return(FALSE)
 endif
 ufTrace('before file load')
 UpdateDisplay()
 if not EditThisFile(tempS, _DONT_PROMPT_)
  ufLog('ERROR', 'Cannot load working copy: ')
  Warn('UNICODEEDITTSE: Cannot load working copy: ', tempS)
  return(FALSE)
 endif
 if Lower(CurrFilename()) <> Lower(tempS)
  ufLog('ERROR', 'Unexpected active filename. Working copy retained: ')
  Warn('UNICODEEDITTSE: Unexpected active filename. Working copy retained: ', tempS)
  return(FALSE)
 endif
 ufTrace('after file load')
 SetBufferStr('UNICODEEDITTSE:Identity', tempS + '.uforig')
 if ufLogGB
  ufValidateLoaded()
 endif
 return(TRUE)
end

integer proc ufEqualFiles(integer firstI, integer secondI)
  integer aI = -1
  integer bI = -1
  integer memI = 0
  integer countAI = 0
  integer countBI = 0
  integer offsetI = 0
  integer equalB = FALSE
  integer resultI = 0
  aI = CreateFileW(firstI, 0x80000000, 1, 0, 3, 128, 0)
  if aI <> -1
    bI = CreateFileW(secondI, 0x80000000, 1, 0, 3, 128, 0)
    if bI <> -1
      memI = VirtualAlloc(0, 131088, 0x3000, 4)
      if memI
        repeat
          if not ReadFile(aI, memI, 65536, AdjPtr(memI, 131072), 0)
            break
          endif
          if not ReadFile(bI, AdjPtr(memI, 65536), 65536, AdjPtr(memI, 131076), 0)
            break
          endif
          countAI = PeekLong(AdjPtr(memI, 131072))
          countBI = PeekLong(AdjPtr(memI, 131076))
          if countAI <> countBI
            break
          endif
          if not countAI
            equalB = TRUE
            break
          endif
          offsetI = 0
          while offsetI + 4 <= countAI
            if PeekLong(AdjPtr(memI, offsetI)) <> PeekLong(AdjPtr(memI, 65536 + offsetI))
              break
            endif
            offsetI = offsetI + 4
          endwhile
          // A mismatch in a complete word must not be skipped.
          if offsetI + 4 <= countAI
            break
          endif
          while offsetI < countAI
            if PeekByte(AdjPtr(memI, offsetI)) <> PeekByte(AdjPtr(memI, 65536 + offsetI))
              break
            endif
            offsetI = offsetI + 1
          endwhile
          if offsetI <> countAI
            break
          endif
        until FALSE
        VirtualFree(memI, 0, 0x8000)
      endif
      resultI = CloseHandle(bI)
    endif
    resultI = CloseHandle(aI)
  endif
  return(equalB)
end ufEqualFiles


// Build a staging or backup filename in the original directory, using a short
// ASCII leaf for staging; backup retains the original Unicode name plus suffix.
integer proc ufSuffix(integer sourceI, integer destI, string suffixS, integer stageB)
 integer nI = ufWideLen(sourceI, UF_PATH_UNITS)
 integer iI = 0
 if stageB
  while nI > 0 and PeekWord(AdjPtr(sourceI, (nI - 1) * 2)) <> 92
   nI = nI - 1
  endwhile
 endif
 if nI + Length(suffixS) >= UF_PATH_UNITS
  return(FALSE)
 endif
 for iI = 0 to nI - 1
  PokeWord(AdjPtr(destI, iI * 2), PeekWord(AdjPtr(sourceI, iI * 2)))
 endfor
 for iI = 1 to Length(suffixS)
  PokeWord(AdjPtr(destI, (nI + iI - 1) * 2), Asc(suffixS[iI]))
 endfor
 PokeWord(AdjPtr(destI, (nI + Length(suffixS)) * 2), 0)
 return(TRUE)
end
proc ufAfterSave()
 integer recordI = ufAssocHeadGI
 integer originalI = 0
 integer memI = 0
 integer baseI = 0
 integer stageI = 0
 integer backupI = 0
 integer backupB = FALSE
 integer successB = FALSE
 integer stagedB = FALSE
 integer errorI = 0
 string pathS[255] = CurrFilename()
 string iniS[255] = SplitPath(CurrMacroFilename(), _DRIVE_|_PATH_|_NAME_) + '.ini'
 string suffixS[80] = ''
 if ufSavingGB
  return()
 endif
 while recordI
  if Lower(ufRecordPath(recordI)) == Lower(pathS)
   break
  endif
  recordI = PeekLong(recordI)
 endwhile
 if not recordI
  return()
 endif
 ufLog('INFO', 'After-file-save hook reached: ' + pathS)
 if not isMacroLoaded('Unicode') or not GetBufferInt('UNICODEEDITTSE:EncodedSave')
  FileChanged(TRUE)
  ufLog('ERROR', 'Unicode save not authorized. Original unchanged; working copy retained.')
  Warn('UNICODEEDITTSE: Unicode save not authorized. Original unchanged; working copy retained.')
  return()
 endif
 SetBufferInt('UNICODEEDITTSE:EncodedSave', FALSE)
 ufLog('INFO', 'Save-back started: ' + pathS)
 ufSavingGB = TRUE
 originalI = AdjPtr(recordI, 260)
 memI = VirtualAlloc(0, 20480, 0x3000, 4)
 if memI
  baseI = AdjPtr(memI, 4096)
  stageI = AdjPtr(memI, 8192)
  backupI = AdjPtr(memI, 12288)
  GetPrivateProfileStringA('Settings', 'backup', 'false', AdjPtr(memI, 16384), 32, iniS)
  // Accept true, yes or 1, case-insensitively via direct ANSI bytes.
  errorI = PeekByte(AdjPtr(memI, 16384))
  backupB = errorI == 49 or errorI == 84 or errorI == 116 or errorI == 89 or errorI == 121
  suffixS = Format('.uf-'; GetCurrentProcessId(); '-'; GetTickCount())
  if not ufAnsiWide(pathS, memI) or not ufAnsiWide(pathS + '.ufbase', baseI)
   ufLog('ERROR', 'Invalid working path.')
   Warn('UNICODEEDITTSE: Invalid working path.')
  elseif not ufSuffix(originalI, stageI, suffixS + '.tmp', TRUE) or (backupB and not ufSuffix(originalI, backupI, suffixS + '.bak', FALSE))
   ufLog('ERROR', 'Staging or backup path too long.')
   Warn('UNICODEEDITTSE: Staging or backup path too long.')
  elseif not ufEqualFiles(originalI, baseI)
   ufLog('ERROR', 'Original changed, missing or unreadable; save refused.')
   Warn('UNICODEEDITTSE: Original changed, missing or unreadable; save refused.')
  elseif not CopyFileW(memI, stageI, TRUE)
   errorI = GetLastError()
   ufLog('ERROR', 'Staging failed. Windows error: ')
   Warn('UNICODEEDITTSE: Staging failed. Windows error: ', errorI)
  else
   stagedB = TRUE
   if not ufEqualFiles(memI, stageI)
    ufLog('ERROR', 'Staged copy verification failed; original unchanged.')
    Warn('UNICODEEDITTSE: Staged copy verification failed; original unchanged.')
   elseif backupB and not CopyFileW(originalI, backupI, TRUE)
    errorI = GetLastError()
    ufLog('ERROR', 'Backup failed. Windows error: ')
    Warn('UNICODEEDITTSE: Backup failed. Windows error: ', errorI)
   elseif not ufEqualFiles(originalI, baseI)
    ufLog('ERROR', 'Original changed during staging; save refused.')
    Warn('UNICODEEDITTSE: Original changed during staging; save refused.')
   elseif ReplaceFileW(originalI, stageI, 0, 0, 0, 0)
    stagedB = FALSE
    if not ufEqualFiles(memI, originalI)
     ufLog('ERROR', 'Post-replacement verification failed; original may have changed. Working copy and old snapshot retained.')
     Warn('UNICODEEDITTSE: Original may have changed; verification failed. Recover from working copy or old snapshot.')
    else
     successB = TRUE
     ufSaveConfirmedGB = TRUE
     ufLog('INFO', 'Original saved and byte-verified against encoded working copy: ' + pathS)
     if not CopyFileW(memI, baseI, FALSE)
     ufLog('WARN', 'Original saved; comparison snapshot refresh failed.')
      Warn('UNICODEEDITTSE: Original saved; comparison snapshot refresh failed.')
     endif
    endif
   else
    errorI = GetLastError()
    // Preserve stage on replacement failure: Windows can leave recovery data.
    stagedB = FALSE
    ufLog('ERROR', 'Replacement failed. Windows error: ')
    Warn('UNICODEEDITTSE: Replacement failed. Windows error: ', errorI)
   endif
  endif
  if stagedB
   DeleteFileW(stageI)
  endif
  VirtualFree(memI, 0, 0x8000)
 endif
 if not successB
  FileChanged(TRUE)
  ufLog('ERROR', 'Original save not confirmed. Edited working copy retained: ' + pathS)
  Warn('UNICODEEDITTSE: Original save not confirmed. Edited working copy retained: ', pathS)
 endif
 ufSavingGB = FALSE
end

// Explicit Ctrl S binding: native SaveFile invokes Unicode conversion hooks.
proc ufSaveCurrent()
 integer recordI = ufAssocHeadGI
 integer savedB = FALSE
 string pathS[255] = CurrFilename()
 while recordI
  if Lower(ufRecordPath(recordI)) == Lower(pathS)
   break
  endif
  recordI = PeekLong(recordI)
 endwhile
 if not recordI
  SaveFile()
  return()
 endif
 ufLog('INFO', 'Ctrl S received for managed file: ' + pathS)
 if not isMacroLoaded('Unicode')
  ufLog('ERROR', 'Save refused: Unicode macro is not loaded.')
  Warn('UNICODEEDITTSE: Save refused: Unicode macro is not loaded.')
  return()
 endif
 ufSaveConfirmedGB = FALSE
 SetBufferInt('UNICODEEDITTSE:EncodedSave', FALSE)
 savedB = SaveFile()
 if GetBufferInt('UNICODEEDITTSE:InvalidLine')
  ufLog('ERROR', Format('Save validation failed: line=', GetBufferInt('UNICODEEDITTSE:InvalidLine'); 'raw position=', GetBufferInt('UNICODEEDITTSE:InvalidPos')))
 endif
 ufLog('INFO', Format('Native SaveFile result=', savedB; 'verified=', ufSaveConfirmedGB))
 if not savedB or not ufSaveConfirmedGB
  FileChanged(TRUE)
  ufLog('ERROR', 'Ctrl S did not confirm original save: ' + pathS)
  Warn('UNICODEEDITTSE: Original save not confirmed. Do not discard the edited buffer.')
 else
  FileChanged(FALSE)
  Message('UNICODEEDITTSE: Original saved and verified.')
 endif
end ufSaveCurrent
