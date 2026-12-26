// UNICODEEDITTSE 1.0.0.0.91 - native directory enumeration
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

// The separately compiled helper owns the prompts and file creation.
// The main macro owns the browser rows, history persistence and font guard.
integer proc ufPrompt(integer modeI)
 string pathS[255] = SplitPath(CurrMacroFilename(), _DRIVE_|_PATH_) + 'unicodeedittse_open.mac'
 string inputS[255] = ''
 string maskS[255] = ''
 integer resultI = 0
 integer ownedB = not isMacroLoaded('unicodeedittse_open')
 if not ufEnsureEditorFont()
  Warn('UNICODEEDITTSE: Consolas not active; cannot open directory prompt.')
  return(FALSE)
 endif
 if ownedB
  LoadMacro(pathS)
 endif
 if not isMacroLoaded('unicodeedittse_open')
  Warn('UNICODEEDITTSE: Missing open helper; compile sc32 *.s')
  return(FALSE)
 endif
 SetGlobalInt('UNICODEEDITTSE:OpenMemory', ufMemoryGI)
 SetGlobalInt('UNICODEEDITTSE:OpenMode', modeI)
 SetGlobalInt('UNICODEEDITTSE:OpenHistory', ufPathHistoryGI)
 SetGlobalInt('UNICODEEDITTSE:OpenHistoryFallback', ufPathHistoryFallbackGB)
 SetGlobalStr('UNICODEEDITTSE:OpenInput', ufInputGS)
 SetGlobalInt('UNICODEEDITTSE:OpenResult', 0)
 ExecMacro('unicodeedittse_open')
 resultI = GetGlobalInt('UNICODEEDITTSE:OpenResult')
 inputS = GetGlobalStr('UNICODEEDITTSE:OpenInput')
 maskS = GetGlobalStr('UNICODEEDITTSE:OpenMask')
 SetGlobalInt('UNICODEEDITTSE:OpenMemory', 0)
 SetGlobalInt('UNICODEEDITTSE:OpenResult', 0)
 SetGlobalStr('UNICODEEDITTSE:OpenInput', '')
 SetGlobalStr('UNICODEEDITTSE:OpenMask', '')
 if ownedB
  PurgeMacro('unicodeedittse_open')
 endif
 if resultI == 3
  ufLog('INFO', 'Created new UTF-8+BOM file: ' + inputS)
 endif
 if not ufEnsureEditorFont()
  if resultI
   ufCopyWide(ufPathGI, ufBackupGI, UF_PATH_UNITS)
  endif
  Warn('UNICODEEDITTSE: Cannot verify Consolas after directory prompt.')
  return(FALSE)
 endif
 if not resultI
  return(FALSE)
 endif
 ufInputGS = inputS
 if not WritePrivateProfileStringA('Settings', 'directory', ufInputGS, SplitPath(CurrMacroFilename(), _DRIVE_|_PATH_|_NAME_) + '.ini')
  Warn('UNICODEEDITTSE: Cannot remember directory in INI.')
 endif
 if ufPathHistoryFallbackGB and ufInputGS <> ''
  AddHistoryStr(ufInputGS, ufPathHistoryGI)
 endif
 ufLog('INFO', 'Directory Ask accepted: ' + ufInputGS)
 ufDirectGB = resultI >= 2
 ufAnsiWide(maskS, ufMaskGI)
 if ufDirectGB
  PokeLong(ufRowsGI, 0)
  ufCopyWide(AdjPtr(ufRowsGI, 4), ufMaskGI, 260)
  ufCountGI = 1
  ufErrorGI = 0
  ufTruncatedGB = FALSE
  ufAnsiWide('*', ufMaskGI)
  ufLog('INFO', 'Direct filename open: ' + inputS)
 else
  ufEnumerate()
 endif
 return(TRUE)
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
