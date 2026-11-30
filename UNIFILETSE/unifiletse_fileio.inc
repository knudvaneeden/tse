// UNIFILETSE 1.0.0.0.8 - content-copy loading and persistent UTF-16 identity.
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

integer proc ufOpenFile(integer nameI)
 string tempS[255] = ufTempName(nameI)
 integer errorI = 0
 integer recordI = 0
 if tempS == ''
  Warn('UNIFILETSE: Cannot obtain an ASCII temporary filename.')
  return(FALSE)
 endif
 if not ufJoin(nameI) or not ufAnsiWide(tempS, ufTextGI)
  Warn('UNIFILETSE: Cannot construct file path.')
  return(FALSE)
 endif
 // Reuse a still-open working buffer for the exact original path.
 if ufSelectExisting(ufWorkGI)
  return(TRUE)
 endif
 // TRUE = never overwrite an existing destination, including a collision.
 if not CopyFileW(ufWorkGI, ufTextGI, TRUE)
  errorI = GetLastError()
  Warn('UNIFILETSE: CopyFileW failed. Windows error: ', errorI)
  return(FALSE)
 endif
 // A copied read-only attribute must not prevent editing the working copy.
 if not SetFileAttributesW(ufTextGI, 128)
  errorI = GetLastError()
  Warn('UNIFILETSE: Cannot prepare working copy. Windows error: ', errorI)
  return(FALSE)
 endif
 if not ufWriteIdentity(tempS, ufWorkGI)
  Warn('UNIFILETSE: Cannot register original filename. Copy retained: ', tempS)
  return(FALSE)
 endif
 if not ufAnsiWide(tempS + '.ufbase', ufBackupGI)
  return(FALSE)
 endif
 ufAnsiWide(tempS, ufTextGI)
 if not CopyFileW(ufTextGI, ufBackupGI, TRUE)
  Warn('UNIFILETSE: Cannot create comparison snapshot.')
  return(FALSE)
 endif
 recordI = ufAssocAdd(tempS, ufWorkGI)
 if not recordI
  Warn('UNIFILETSE: Cannot register save association. Working copy retained.')
  return(FALSE)
 endif
 UpdateDisplay()
 if not EditThisFile(tempS, _DONT_PROMPT_)
  Warn('UNIFILETSE: Cannot load working copy: ', tempS)
  return(FALSE)
 endif
 if Lower(CurrFilename()) <> Lower(tempS)
  Warn('UNIFILETSE: Unexpected active filename. Working copy retained: ', tempS)
  return(FALSE)
 endif
 SetBufferStr('UNIFILETSE:Identity', tempS + '.uforig')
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
   Warn('UNIFILETSE: Invalid working path.')
  elseif not ufSuffix(originalI, stageI, suffixS + '.tmp', TRUE) or (backupB and not ufSuffix(originalI, backupI, suffixS + '.bak', FALSE))
   Warn('UNIFILETSE: Staging or backup path too long.')
  elseif not ufEqualFiles(originalI, baseI)
   Warn('UNIFILETSE: Original changed, missing or unreadable; save refused.')
  elseif not CopyFileW(memI, stageI, TRUE)
   errorI = GetLastError()
   Warn('UNIFILETSE: Staging failed. Windows error: ', errorI)
  else
   stagedB = TRUE
   if backupB and not CopyFileW(originalI, backupI, TRUE)
    errorI = GetLastError()
    Warn('UNIFILETSE: Backup failed. Windows error: ', errorI)
   elseif not ufEqualFiles(originalI, baseI)
    Warn('UNIFILETSE: Original changed during staging; save refused.')
   elseif ReplaceFileW(originalI, stageI, 0, 0, 0, 0)
    successB = TRUE
    stagedB = FALSE
    if not CopyFileW(memI, baseI, FALSE)
     Warn('UNIFILETSE: Original saved; comparison snapshot refresh failed.')
    endif
   else
    errorI = GetLastError()
    // Preserve stage on replacement failure: Windows can leave recovery data.
    stagedB = FALSE
    Warn('UNIFILETSE: Replacement failed. Windows error: ', errorI)
   endif
  endif
  if stagedB
   DeleteFileW(stageI)
  endif
  VirtualFree(memI, 0, 0x8000)
 endif
 if not successB
  FileChanged(TRUE)
  Warn('UNIFILETSE: Original save not confirmed. Edited working copy retained: ', pathS)
 endif
 ufSavingGB = FALSE
end
