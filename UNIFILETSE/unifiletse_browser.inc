// UNIFILETSE 1.0.0.0.8 - native directory enumeration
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
 integer nI = GetPrivateProfileStringA('Settings', keyS, defaultS, ufTextGI, 256, iniS)
 integer iI = 0
 while iI < nI
  valueS = valueS + Chr(PeekByte(AdjPtr(ufTextGI, iI)))
  iI = iI + 1
 endwhile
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

// Input is native SAL ANSI; enumeration/navigation remain UTF-16.
integer proc ufPrompt()
 string inputS[255] = ufInputGS
 string pathS[255] = ''
 string maskS[255] = '*'
 integer attrI = 0
 UpdateDisplay()
 if not Ask('Directory, filename or wildcard:', inputS, _EDIT_HISTORY_)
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
 ufAnsiWide(maskS, ufMaskGI)
 ufEnumerate()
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
