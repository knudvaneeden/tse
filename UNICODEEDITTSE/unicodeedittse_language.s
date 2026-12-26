// UNICODEEDITTSE 1.0.0.0.91 - separately compiled language detector and picker.
// Runs in the current editor buffer; no hooks or key bindings.
dll "<kernel32.dll>"
 integer proc VirtualAlloc(integer addressI, integer sizeI, integer typeI, integer protectI)
 integer proc VirtualFree(integer addressI, integer sizeI, integer typeI)
 integer proc CreateFileA(string pathS:cstrval, integer accessI, integer shareI, integer securityI, integer creationI, integer attrI, integer templateI)
 integer proc GetCurrentProcessId()
 proc GetLocalTime(integer timeI)
 integer proc WriteFile(integer handleI, integer dataI, integer sizeI, integer writtenI, integer overlapI)
 integer proc CloseHandle(integer handleI)
 integer proc GetPrivateProfileStringA(string sectionS:cstrval, string keyS:cstrval, string defaultS:cstrval, integer outputI, integer capacityI, string pathS:cstrval)
 integer proc WritePrivateProfileStringA(string sectionS:cstrval, string keyS:cstrval, string valueS:cstrval, string pathS:cstrval)
end
integer ufLogGB = FALSE
string ufTracePathGS[255] = ''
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
string proc ufCharacterIni()
 return(GetGlobalStr('UNICODEEDITTSE:DetectorIni'))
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
#include ["unicodeedittse_tokens.inc"]
// Fold accented Latin letters to ASCII for vocabulary matching only.
// The document and its original Unicode codepoints are never modified.
string proc ufLanguageLetter(integer cpI)
 case cpI
  when 65 .. 90
   return(Chr(cpI + 32))
  when 97 .. 122
   return(Chr(cpI))
  when 0x00C0 .. 0x00C5, 0x00E0 .. 0x00E5, 0x0102, 0x0103
   return('a')
  when 0x00C6, 0x00E6
   return('ae')
  when 0x00C7, 0x00E7, 0x0106, 0x0107, 0x010C, 0x010D
   return('c')
  when 0x00C8 .. 0x00CB, 0x00E8 .. 0x00EB
   return('e')
  when 0x00CC .. 0x00CF, 0x00EC .. 0x00EF
   return('i')
  when 0x00D1, 0x00F1
   return('n')
  when 0x00D2 .. 0x00D6, 0x00F2 .. 0x00F6, 0x00D8, 0x00F8, 0x0150, 0x0151
   return('o')
  when 0x0152, 0x0153, 0x008C, 0x009C
   return('oe')
  when 0x00D9 .. 0x00DC, 0x00F9 .. 0x00FC, 0x0170, 0x0171
   return('u')
  when 0x00DD, 0x00FD, 0x00FF, 0x0178
   return('y')
  when 0x00DF, 0x1E9E
   return('ss')
  when 0x015E, 0x015F, 0x0160, 0x0161, 0x0218, 0x0219, 0x008A, 0x009A
   return('s')
  when 0x0162, 0x0163, 0x021A, 0x021B
   return('t')
  when 0x017D, 0x017E, 0x008E, 0x009E
   return('z')
  when 0x0100, 0x0101, 0x0104, 0x0105
   return('a')
  when 0x010E, 0x010F, 0x0110, 0x0111
   return('d')
  when 0x0112, 0x0113, 0x0116, 0x0117, 0x0118, 0x0119, 0x011A, 0x011B
   return('e')
  when 0x011E, 0x011F, 0x0122, 0x0123
   return('g')
  when 0x012A, 0x012B, 0x012E, 0x012F, 0x0130, 0x0131
   return('i')
  when 0x0136, 0x0137
   return('k')
  when 0x0139, 0x013A, 0x013B, 0x013C, 0x013D, 0x013E, 0x0141, 0x0142
   return('l')
  when 0x0143, 0x0144, 0x0145, 0x0146, 0x0147, 0x0148
   return('n')
  when 0x0154, 0x0155, 0x0158, 0x0159
   return('r')
  when 0x015A, 0x015B
   return('s')
  when 0x0164, 0x0165
   return('t')
  when 0x016A, 0x016B, 0x016E, 0x016F, 0x0172, 0x0173
   return('u')
  when 0x0179, 0x017A, 0x017B, 0x017C
   return('z')
 endcase
 return(' ')
end
// Scan at most 255 internal bytes on a line, not the entire document.
string proc ufDetectLine()
 integer iI = 1
 integer nI = Min(CurrLineLen(), 255)
 integer sizeI = 0
 integer cpI = 0
 integer greekI = 0
 integer cyrI = 0
 integer ukI = 0
 integer beI = 0
 integer srI = 0
 integer bgI = 0
 integer kanaI = 0
 integer hanI = 0
 integer hindiI = 0
 integer thaiI = 0
 integer vietnameseI = 0
 integer esperantoI = 0
 integer hangulI = 0
 integer hebI = 0
 integer arabI = 0
 integer urduI = 0
 integer mathI = 0
 integer jI = 0
 integer kI = 0
 integer scoreI = 0
 string wordS[40] = ''
 string textS[255] = ''
 string langS[40] = ''
 string wordsS[255] = ''
 while iI <= nI
  sizeI = ufTokenSize(iI, CurrLineLen())
  if not sizeI
   return('')
  endif
  cpI = CurrChar(iI)
  if sizeI > 1
   cpI = Val(GetText(iI + 1, sizeI - 2), 16)
  endif
  case cpI
   when 0x0108, 0x0109, 0x011C, 0x011D, 0x0124, 0x0125, 0x0134, 0x0135, 0x015C, 0x015D, 0x016C, 0x016D
    esperantoI = esperantoI + 1
   when 0x01A0, 0x01A1, 0x01AF, 0x01B0, 0x1EA0 .. 0x1EF9
    vietnameseI = vietnameseI + 1
  endcase
  // Urdu-specific evidence within the shared Arabic script.
  case cpI
   when 0x0679, 0x0688, 0x0691, 0x06BA, 0x06BE, 0x06D2, 0x06D3
    urduI = urduI + 1
  endcase
  // Additional language hints; vocabulary resolves shared Latin letters.
  case cpI
   when 0x0104, 0x0105, 0x0106, 0x0107, 0x0118, 0x0119, 0x0141, 0x0142, 0x0143, 0x0144, 0x015A, 0x015B, 0x0179, 0x017A, 0x017B, 0x017C
    SetGlobalInt('UE:score:polish', GetGlobalInt('UE:score:polish') + 2)
   when 0x0158, 0x0159, 0x011A, 0x011B, 0x016E, 0x016F
    SetGlobalInt('UE:score:czech', GetGlobalInt('UE:score:czech') + 4)
   when 0x0139, 0x013A, 0x013D, 0x013E, 0x0154, 0x0155, 0x00D4, 0x00F4
    SetGlobalInt('UE:score:slovak', GetGlobalInt('UE:score:slovak') + 2)
   when 0x0116, 0x0117, 0x012E, 0x012F, 0x0172, 0x0173
    SetGlobalInt('UE:score:lithuanian', GetGlobalInt('UE:score:lithuanian') + 4)
   when 0x0122, 0x0123, 0x0136, 0x0137, 0x013B, 0x013C, 0x0145, 0x0146
    SetGlobalInt('UE:score:latvian', GetGlobalInt('UE:score:latvian') + 4)
   when 0x00D5, 0x00F5
    SetGlobalInt('UE:score:estonian', GetGlobalInt('UE:score:estonian') + 1)
   when 0x011E, 0x011F, 0x0130, 0x0131
    SetGlobalInt('UE:score:turkish', GetGlobalInt('UE:score:turkish') + 4)
   when 0x00CB, 0x00EB
    SetGlobalInt('UE:score:albanian', GetGlobalInt('UE:score:albanian') + 1)
  endcase
  // Distinctive codepoints, including native CP1252 bytes.
  case cpI
   when 0x0218, 0x0219, 0x021A, 0x021B, 0x0102, 0x0103, 0x015E, 0x015F, 0x0162, 0x0163
    SetGlobalInt('UE:score:romanian', GetGlobalInt('UE:score:romanian') + 6)
   when 0x00DF, 0x1E9E
    SetGlobalInt('UE:score:german', GetGlobalInt('UE:score:german') + 6)
   when 0x0150, 0x0151, 0x0170, 0x0171
    SetGlobalInt('UE:score:hungarian', GetGlobalInt('UE:score:hungarian') + 6)
   when 0x00D1, 0x00F1, 0x00BF, 0x00A1
    SetGlobalInt('UE:score:spanish', GetGlobalInt('UE:score:spanish') + 4)
   when 0x00C3, 0x00E3, 0x00D5, 0x00F5
    SetGlobalInt('UE:score:portuguese', GetGlobalInt('UE:score:portuguese') + 5)
   when 0x0152, 0x0153, 0x008C, 0x009C
    SetGlobalInt('UE:score:french', GetGlobalInt('UE:score:french') + 4)
   when 0x00C5, 0x00E5
    SetGlobalInt('UE:score:swedish', GetGlobalInt('UE:score:swedish') + 1)
    SetGlobalInt('UE:score:norwegian', GetGlobalInt('UE:score:norwegian') + 1)
    SetGlobalInt('UE:score:danish', GetGlobalInt('UE:score:danish') + 1)
   when 0x00D8, 0x00F8, 0x00C6, 0x00E6
    SetGlobalInt('UE:score:norwegian', GetGlobalInt('UE:score:norwegian') + 2)
    SetGlobalInt('UE:score:danish', GetGlobalInt('UE:score:danish') + 2)
   when 0x00CC, 0x00EC, 0x00D2, 0x00F2
    SetGlobalInt('UE:score:italian', GetGlobalInt('UE:score:italian') + 2)
   when 0x00C4, 0x00E4, 0x00D6, 0x00F6
    SetGlobalInt('UE:score:german', GetGlobalInt('UE:score:german') + 1)
    SetGlobalInt('UE:score:swedish', GetGlobalInt('UE:score:swedish') + 1)
    SetGlobalInt('UE:score:finnish', GetGlobalInt('UE:score:finnish') + 1)
   when 0x010C, 0x010D, 0x0160, 0x0161, 0x017D, 0x017E, 0x008A, 0x009A, 0x008E, 0x009E
    SetGlobalInt('UE:score:slovenian', GetGlobalInt('UE:score:slovenian') + 3)
  endcase
  case cpI
   when 0x0370 .. 0x03FF, 0x1F00 .. 0x1FFF
    greekI = greekI + 1
   when 0x0400 .. 0x052F
    cyrI = cyrI + 1
    case cpI
     when 0x040E, 0x045E
      beI = beI + 1
     when 0x0402, 0x0452, 0x0408, 0x0458, 0x0409, 0x0459, 0x040A, 0x045A, 0x040B, 0x045B, 0x040F, 0x045F
      srI = srI + 1
     when 0x042A, 0x044A
      bgI = bgI + 1
    endcase
    if cpI == 0x0404 or cpI == 0x0454 or cpI == 0x0406 or cpI == 0x0456 or cpI == 0x0407 or cpI == 0x0457 or cpI == 0x0490 or cpI == 0x0491
     ukI = ukI + 1
    endif
   when 0x0E00 .. 0x0E7F
    thaiI = thaiI + 1
   when 0x0900 .. 0x097F
    hindiI = hindiI + 1
   when 0x3040 .. 0x30FF
    kanaI = kanaI + 1
   when 0x1100 .. 0x11FF, 0x3130 .. 0x318F, 0xA960 .. 0xA97F, 0xAC00 .. 0xD7FF
    hangulI = hangulI + 1
   when 0x3400 .. 0x9FFF
    hanI = hanI + 1
   when 0x0590 .. 0x05FF
    hebI = hebI + 1
   when 0x0600 .. 0x06FF
    arabI = arabI + 1
   when 0x2200 .. 0x22FF, 0x1D400 .. 0x1D7FF
    mathI = mathI + 1
  endcase
  if Length(textS) <= 250
   textS = textS + ufLanguageLetter(cpI)
  endif
  iI = iI + sizeI
 endwhile
 if thaiI >= 2
  return('thai')
 endif
 if vietnameseI >= 2
  return('vietnamese')
 endif
 if esperantoI >= 2
  return('esperanto')
 endif
 if hindiI >= 1 and hindiI >= hangulI and hindiI >= kanaI and hindiI >= hanI and hindiI >= greekI and hindiI >= cyrI and hindiI >= hebI and hindiI >= arabI
  return('hindi')
 endif
 if hangulI >= 1 and hangulI >= kanaI and hangulI >= greekI and hangulI >= cyrI
  return('korean')
 endif
 if greekI >= 2 and greekI >= cyrI and greekI >= hanI and greekI >= kanaI and greekI >= hebI and greekI >= arabI
  return('greek')
 endif
 if cyrI >= 2 and cyrI >= hanI and cyrI >= kanaI and cyrI >= hebI and cyrI >= arabI
  if srI
   return('serbian-cyrillic')
  endif
  if beI
   return('belarusian')
  endif
  if ukI
   return('ukrainian')
  endif
  if bgI >= 2
   return('bulgarian')
  endif
  return('russian')
 endif
 if kanaI >= 1
  return('japanese')
 endif
 if hanI >= 2
  return('chinese')
 endif
 if hebI >= 2
  return('hebrew')
 endif
 if arabI >= 2
  if urduI >= 2
   return('urdu')
  endif
  return('arabic')
 endif
 if mathI >= 2
  return('mathematics')
 endif
 // Match whole ASCII words; ambiguous or short samples fall back.
 for jI = 1 to 256
  langS = ufLanguageAt(jI)
  if langS == ''
   break
  endif
  wordsS = ufIni(langS + 'words', '', ufCharacterIni())
  scoreI = 0
  for kI = 1 to NumTokens(wordsS, ' ')
   wordS = GetToken(wordsS, ' ', kI)
   if Pos(' ' + wordS + ' ', ' ' + textS + ' ')
    scoreI = scoreI + 1
   endif
  endfor
  if scoreI > 0
   ufLog('INFO', Format('Language score: line=', CurrLine(); langS; scoreI))
  endif
  SetGlobalInt('UE:score:' + langS, GetGlobalInt('UE:score:' + langS) + scoreI)
 endfor
 return('')
end
string proc ufDetectLanguage()
 string languageS[40] = ''
 string itemS[40] = ''
 string bestS[40] = ''
 integer lineI = CurrLine()
 integer iI = 0
 integer jI = 0
 integer scoreI = 0
 integer bestI = 0
 for jI = 1 to 256
  itemS = ufLanguageAt(jI)
  if itemS == ''
   break
  endif
  SetGlobalInt('UE:score:' + itemS, 0)
 endfor
 PushPosition()
 // Current line first for script detection, then nearby lines, then a bounded sample.
 languageS = ufDetectLine()
 if languageS == ''
  for iI = Max(1, lineI - 5) to Min(NumLines(), lineI + 5)
   if iI <> lineI
    GotoLine(iI)
    languageS = ufDetectLine()
    if languageS <> ''
     break
    endif
   endif
  endfor
 endif
 if languageS == ''
  for iI = 1 to Min(NumLines(), 20)
   if iI < lineI - 5 or iI > lineI + 5
    GotoLine(iI)
    languageS = ufDetectLine()
    if languageS <> ''
     break
    endif
   endif
  endfor
 endif
 PopPosition()
 if languageS <> ''
  return(languageS)
 endif
 for jI = 1 to 256
  itemS = ufLanguageAt(jI)
  if itemS == ''
   break
  endif
  scoreI = GetGlobalInt('UE:score:' + itemS)
  if scoreI > 0
   ufLog('INFO', Format('Language total: ', itemS; scoreI))
  endif
  if scoreI > bestI
   bestI = scoreI
   bestS = itemS
  elseif scoreI == bestI
   bestS = ''
  endif
 endfor
 if bestI >= 2
  return(bestS)
 endif
 return('')
end
#define UF_PATH_UNITS 2048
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
string proc ufRecordPath(integer recordI)
 string resultS[255] = ''
 integer iI = 0
 while iI < 255 and PeekByte(AdjPtr(recordI, 4 + iI))
  resultS = resultS + Chr(PeekByte(AdjPtr(recordI, 4 + iI)))
  iI = iI + 1
 endwhile
 return(resultS)
end
// Extract the original leaf, not the numeric temporary filename.
string proc ufOriginalLanguage()
 integer recordI = GetGlobalInt('UNICODEEDITTSE:DetectorAssoc')
 integer pathI = 0
 integer iI = 0
 integer startI = 0
 integer unitI = 0
 integer jI = 0
 string leafS[255] = ''
 string itemS[40] = ''
 while recordI
  if Lower(ufRecordPath(recordI)) == Lower(CurrFilename())
   pathI = AdjPtr(recordI, 260)
   break
  endif
  recordI = PeekLong(recordI)
 endwhile
 if not pathI
  return('')
 endif
 for iI = 0 to ufWideLen(pathI, UF_PATH_UNITS) - 1
  unitI = PeekWord(AdjPtr(pathI, iI * 2))
  if unitI == 92 or unitI == 47
   startI = iI + 1
  endif
 endfor
 for iI = startI to Min(startI + 254, ufWideLen(pathI, UF_PATH_UNITS) - 1)
  unitI = PeekWord(AdjPtr(pathI, iI * 2))
  if unitI > 127
   break
  endif
  leafS = leafS + Chr(unitI)
 endfor
 leafS = Lower(leafS)
 for jI = 1 to 256
  itemS = ufLanguageAt(jI)
  if itemS == ''
   break
  endif
  if itemS == 'mathematics' or itemS == 'esperanto' or ufIni(itemS + 'keyboard', '', ufCharacterIni()) <> ''
   if leafS == itemS or SubStr(leafS, 1, Length(itemS) + 1) == (itemS + '.') or SubStr(leafS, 1, Length(itemS) + 1) == (itemS + '_') or SubStr(leafS, 1, Length(itemS) + 1) == (itemS + '-')
    ufLog('INFO', 'Language from original filename: ' + itemS)
    return(itemS)
   endif
  endif
 endfor
 return('')
end
string proc ufPickerIni()
 return(SplitPath(CurrMacroFilename(), _DRIVE_|_PATH_) + 'unicodeedittse.ini')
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
proc ufChooseLanguage()
 string languageS[40] = ufIni('language', 'auto', ufPickerIni())
 string itemS[40] = ''
 integer originalI = GetBufferId()
 integer listI = 0
 integer selectedI = 0
 integer iI = 0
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
proc Main()
 SetGlobalStr('UNICODEEDITTSE:DetectorResult', '')
 ufLogGB = GetGlobalInt('UNICODEEDITTSE:DetectorLog')
 if GetGlobalStr('UNICODEEDITTSE:DetectorIni') <> ''
  if GetGlobalInt('UNICODEEDITTSE:DetectorChoose')
   ufChooseLanguage()
   return()
  endif
  SetGlobalStr('UNICODEEDITTSE:DetectorResult', ufOriginalLanguage())
  if GetGlobalStr('UNICODEEDITTSE:DetectorResult') == ''
   SetGlobalStr('UNICODEEDITTSE:DetectorResult', ufDetectLanguage())
  endif
 endif
end
