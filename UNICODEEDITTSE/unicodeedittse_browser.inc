// UNICODEEDITTSE 1.0.0.0.61 - native directory enumeration
// All offsets are bytes; all Windows W capacities are UTF-16 code units.
integer proc ufWideLen(integer addressI, integer limitI)
 integer nI = 0
 while nI < limitI
  if not PeekWord(AdjPtr(addressI, nI * 2))
   break
  endif
  nI = nI + 1
 endwhile
 return(nI)
end
proc ufCopyWide(integer destI, integer sourceI, integer limitI)
 integer nI = ufWideLen(sourceI, limitI - 1)
 integer iI = 0
 while iI < nI
  PokeWord(AdjPtr(destI, iI * 2), PeekWord(AdjPtr(sourceI, iI * 2)))
  iI = iI + 1
 endwhile
 PokeWord(AdjPtr(destI, nI * 2), 0)
end
integer proc ufAnsiWide(string valueS, integer outputI)
 integer nI = 0
 if Length(valueS)
  nI = MultiByteToWideChar(0, 0, AdjPtr(Addr(valueS), 2), Length(valueS), outputI, UF_PATH_UNITS - 1)
  if not nI
   return(FALSE)
  endif
 endif
 PokeWord(AdjPtr(outputI, nI * 2), 0)
 return(TRUE)
end
string proc ufIni(string keyS, string defaultS, string iniS)
 string valueS[255] = ''
 integer bufferI = 0
 integer nI = 0
 integer iI = 0
 // INI reads must work before browser memory exists and after it is freed.
 bufferI = VirtualAlloc(0, 256, 0x3000, 0x04)
 if not bufferI
  Warn('UNICODEEDITTSE: Cannot allocate INI buffer; using default for ', keyS)
  return(defaultS)
 endif
 nI = GetPrivateProfileStringA('Settings', keyS, defaultS, bufferI, 256, iniS)
 while iI < nI and iI < 255
  valueS = valueS + Chr(PeekByte(AdjPtr(bufferI, iI)))
  iI = iI + 1
 endwhile
 VirtualFree(bufferI, 0, 0x8000)
 return(valueS)
end
integer proc ufStart(string directoryS)
 integer nI = 0
 if directoryS == ''
  nI = GetCurrentDirectoryW(UF_PATH_UNITS, ufPathGI)
 else
  if not ufAnsiWide(directoryS, ufWorkGI)
   return(FALSE)
  endif
  nI = GetFullPathNameW(ufWorkGI, UF_PATH_UNITS, ufPathGI, 0)
 endif
 return(nI > 0 and nI < UF_PATH_UNITS)
end
integer proc ufRow(integer indexI)
 return(AdjPtr(ufRowsGI, indexI * UF_ROW_BYTES))
end
// Build a path without converting any enumerated filename to ANSI.
integer proc ufJoin(integer nameI)
 integer nI = ufWideLen(ufPathGI, UF_PATH_UNITS)
 integer mI = ufWideLen(nameI, 260)
 if nI + mI + 2 >= UF_PATH_UNITS or not nI
  return(FALSE)
 endif
 ufCopyWide(ufWorkGI, ufPathGI, UF_PATH_UNITS)
 if PeekWord(AdjPtr(ufWorkGI, (nI - 1) * 2)) <> 92
  PokeWord(AdjPtr(ufWorkGI, nI * 2), 92)
  nI = nI + 1
 endif
 ufCopyWide(AdjPtr(ufWorkGI, nI * 2), nameI, UF_PATH_UNITS - nI)
 return(TRUE)
end
proc ufEnumerate()
 integer handleI = 0
 integer nameI = AdjPtr(ufDataGI, 44)
 integer attrI = 0
 integer rowI = 0
 integer moreB = FALSE
 integer dotB = FALSE
 ufCountGI = 0
 ufErrorGI = 0
 ufTruncatedGB = FALSE
 ufAnsiWide('*', ufTextGI)
 if not ufJoin(ufTextGI)
  ufErrorGI = 206
  return()
 endif
 handleI = FindFirstFileW(ufWorkGI, ufDataGI)
 if handleI == -1
  ufErrorGI = GetLastError()
  // ERROR_FILE_NOT_FOUND may mean an empty directory.
  if ufErrorGI == 2
   ufErrorGI = 0
  endif
  return()
 endif
 repeat
  attrI = PeekLong(ufDataGI)
  dotB = PeekWord(nameI) == 46 and (PeekWord(AdjPtr(nameI, 2)) == 0 or (PeekWord(AdjPtr(nameI, 2)) == 46 and PeekWord(AdjPtr(nameI, 4)) == 0))
  if not dotB and (ufHiddenGB or ((attrI shr 1) mod 2 == 0)) and ((attrI shr 4) mod 2 == 1 or PathMatchSpecW(nameI, ufMaskGI))
   if ufCountGI >= UF_MAX_ROWS
    ufTruncatedGB = TRUE
    break
   endif
   rowI = ufRow(ufCountGI)
   PokeLong(rowI, (attrI shr 4) mod 2)
   ufCopyWide(AdjPtr(rowI, 4), nameI, 260)
   ufCountGI = ufCountGI + 1
  endif
  moreB = FindNextFileW(handleI, ufDataGI)
  if not moreB
   ufErrorGI = GetLastError()
   if ufErrorGI == 18
    ufErrorGI = 0
   endif
  endif
 until not moreB
 FindClose(handleI)
end
integer proc ufNavigate(integer nameI)
 integer nI = 0
 if not nameI
  ufAnsiWide('..', ufTextGI)
  nameI = ufTextGI
 endif
 if not ufJoin(nameI)
  return(FALSE)
 endif
 nI = GetFullPathNameW(ufWorkGI, UF_PATH_UNITS, ufTextGI, 0)
 if nI <= 0 or nI >= UF_PATH_UNITS
  return(FALSE)
 endif
 ufCopyWide(ufPathGI, ufTextGI, UF_PATH_UNITS)
 ufEnumerate()
 return(TRUE)
end

// Save an ANSI-representable directory, including its trailing separator.
// A Unicode-only directory cannot be represented in native Ask; retain
// the explicit input in that case instead of silently substituting '?'.
string proc ufDirectoryInput(string fallbackS)
 string valueS[255] = ''
 integer nI = 0
 integer iI = 0
 PokeLong(AdjPtr(ufTextGI, 256), 0)
 nI = WideCharToMultiByte(0, 0x400, ufPathGI, ufWideLen(ufPathGI, UF_PATH_UNITS), ufTextGI, 254, 0, AdjPtr(ufTextGI, 256))
 if nI < 1 or PeekLong(AdjPtr(ufTextGI, 256))
  return(fallbackS)
 endif
 for iI = 0 to nI - 1
  valueS = valueS + Chr(PeekByte(AdjPtr(ufTextGI, iI)))
 endfor
 if SubStr(valueS, Length(valueS), 1) <> '\'
  valueS = valueS + '\'
 endif
 return(valueS)
end

// Input is native SAL ANSI; enumeration/navigation remain UTF-16.
integer proc ufPrompt()
 string inputS[255] = ufInputGS
 string pathS[255] = ''
 string maskS[255] = '*'
 integer attrI = 0
 integer acceptedB = FALSE
 if not ufEnsureEditorFont()
  Warn('UNICODEEDITTSE: Consolas not active; cannot open directory prompt.')
  return(FALSE)
 endif
 UpdateDisplay()
 if ufPathHistoryFallbackGB
  // Do not pass _EDIT_HISTORY_ to Ask: native UI may add filename controls.
  acceptedB = Ask('Directory, filename or wildcard:', inputS)
 else
  acceptedB = Ask('Directory, filename or wildcard:', inputS, ufPathHistoryGI)
 endif
 if not ufEnsureEditorFont()
  Warn('UNICODEEDITTSE: Cannot verify Consolas after directory prompt.')
  return(FALSE)
 endif
 if not acceptedB
  return(FALSE)
 endif
 inputS = Trim(inputS)
 ufAnsiWide(inputS, ufWorkGI)
 attrI = GetFileAttributesW(ufWorkGI)
 if inputS == '' or (attrI <> -1 and (attrI shr 4) mod 2 == 1)
  pathS = inputS
 else
  pathS = SplitPath(inputS, _DRIVE_|_PATH_)
  maskS = SplitPath(inputS, _NAME_|_EXT_)
  if maskS == ''
   maskS = '*'
  endif
 endif
 ufCopyWide(ufBackupGI, ufPathGI, UF_PATH_UNITS)
 if not ufStart(pathS)
  ufCopyWide(ufPathGI, ufBackupGI, UF_PATH_UNITS)
  Warn('Cannot resolve directory.')
  return(FALSE)
 endif
 attrI = GetFileAttributesW(ufPathGI)
 if attrI == -1 or (attrI shr 4) mod 2 == 0
  ufCopyWide(ufPathGI, ufBackupGI, UF_PATH_UNITS)
  Warn('Directory does not exist or is inaccessible.')
  return(FALSE)
 endif
 ufInputGS = inputS
 if inputS == '' or pathS == inputS
  ufInputGS = ufDirectoryInput(inputS)
 endif
 // Persist the accepted input, including a filename or wildcard if supplied.
 if not WritePrivateProfileStringA('Settings', 'directory', ufInputGS, SplitPath(CurrMacroFilename(), _DRIVE_|_PATH_|_NAME_) + '.ini')
  Warn('UNICODEEDITTSE: Cannot remember directory in INI.')
 endif
 if ufPathHistoryFallbackGB and ufInputGS <> ''
  AddHistoryStr(ufInputGS, ufPathHistoryGI)
 endif
 ufLog('INFO', 'Directory Ask accepted: ' + ufInputGS)
 ufAnsiWide(maskS, ufMaskGI)
 ufEnumerate()
 return(TRUE)
end
// Explicit history selection, independent of native filename completion.
integer proc ufPromptHistory()
 integer originalI = GetBufferId()
 integer listI = 0
 integer iI = 0
 string previousS[255] = ufInputGS
 string choiceS[255] = ''
 if NumHistoryItems(ufPathHistoryGI) < 1
  Message('UNICODEEDITTSE: Directory history is empty.')
  return(FALSE)
 endif
 listI = CreateTempBuffer()
 if not listI
  return(FALSE)
 endif
 PushBlock()
 GotoBufferId(listI)
 UnMarkBlock()
 for iI = 1 to NumHistoryItems(ufPathHistoryGI)
  AddLine(GetHistoryStr(ufPathHistoryGI, iI))
 endfor
 BegFile()
 if lList('Directory history', Min(72, Query(ScreenCols) - 4), Min(NumLines(), Query(ScreenRows) - 3), _ENABLE_HSCROLL_)
  choiceS = GetText(1, 255)
 endif
 GotoBufferId(originalI)
 PopBlock()
 AbandonFile(listI)
 if choiceS == ''
  return(FALSE)
 endif
 ufInputGS = choiceS
 if ufPrompt()
  return(TRUE)
 endif
 ufInputGS = previousS
 return(FALSE)
end
integer proc ufSearch(string prefixS, integer startI)
 integer iI = 0
 integer indexI = 0
 integer nameI = 0
 integer lengthI = 0
 if not ufCountGI or prefixS == ''
  return(-1)
 endif
 ufAnsiWide(prefixS, ufTextGI)
 lengthI = ufWideLen(ufTextGI, 255)
 if not lengthI
  return(-1)
 endif
 for iI = 0 to ufCountGI - 1
  indexI = (startI + iI) mod ufCountGI
  nameI = AdjPtr(ufRow(indexI), 4)
  if ufWideLen(nameI, 260) >= lengthI
   if CompareStringOrdinal(nameI, lengthI, ufTextGI, lengthI, TRUE) == 2
    return(indexI)
   endif
  endif
 endfor
 return(-1)
end
