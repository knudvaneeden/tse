// UNICODEEDITTSE 1.0.0.0.79 - codepoint-aware editing.
// A Unicode token is byte 127, 1..6 hex digits, byte 127.
// Native positions are byte positions, not rendered glyph positions.
integer proc ufEditManaged()
 string encodingS[32] = GetBufferStr('unicode:CharacterCodeFormat')
 if encodingS == ''
  encodingS = GetBufferStr('UNICODE:CharacterCodeFormat')
 endif
 return(ufCodepointEditGB and not BrowseMode() and not GetGlobalInt('UNICODEEDITTSE:BrowserActive') and isMacroLoaded('unicode') and GetBufferStr('UNICODEEDITTSE:Identity') <> '' and SubStr(encodingS, 1, 3) == 'UTF')
end

// action 1=left, 2=right, 3=delete, 4=backspace.
proc ufNativeEdit(integer actionI)
 case actionI
  when 1
   Left()
  when 2
   Right()
  when 3
   if not DelChar()
    JoinLine()
   endif
  when 4
   if not BackSpace()
    if PrevChar()
     JoinLine()
    endif
   endif
 endcase
end

proc ufEditCodepoint(integer actionI)
 integer posI = CurrPos()
 integer lengthI = CurrLineLen()
 integer startI = 1
 integer sizeI = 0
 integer prevI = 0
 integer prevSizeI = 0
 integer targetI = 0
 integer countI = 0
 if not ufEditManaged()
  ufNativeEdit(actionI)
  return()
 endif
 if isBlockInCurrFile() and actionI >= 3
  Message('UNICODEEDITTSE: Unmark block before codepoint deletion.')
  return()
 endif
 // Scan from start to distinguish opening from closing delimiters.
 while startI <= lengthI and startI <= posI
  sizeI = ufTokenSize(startI, lengthI)
  if not sizeI
   ufLog('WARN', 'Malformed Unicode token; codepoint editing refused.')
   Message('UNICODEEDITTSE: Malformed Unicode token; edit refused.')
   return()
  endif
  if posI < startI + sizeI
   break
  endif
  prevI = startI
  prevSizeI = sizeI
  startI = startI + sizeI
 endwhile
 case actionI
  when 1
   if posI > startI and startI <= lengthI
    GotoPos(startI)
   elseif prevI and posI <= lengthI + 1
    GotoPos(prevI)
   else
    Left()
   endif
  when 2
   if startI <= lengthI and sizeI
    GotoPos(startI + sizeI)
   else
    Right()
   endif
  when 3
   if startI <= lengthI and sizeI
    targetI = startI
    countI = sizeI
   else
    ufNativeEdit(actionI)
   endif
  when 4
   if posI > startI and startI <= lengthI
    targetI = startI
    countI = sizeI
   elseif prevI and posI <= lengthI + 1
    targetI = prevI
    countI = prevSizeI
   else
    ufNativeEdit(actionI)
   endif
 endcase
 if countI
  GotoPos(targetI)
  DelChar(countI)
  ufLog('INFO', Format('Codepoint deletion: line=', CurrLine(); 'position=', targetI; 'requested bytes=', countI; 'line length before=', lengthI; 'after=', CurrLineLen()))
 endif
 ufLog('INFO', Format('Codepoint key: action=', actionI; 'raw before=', posI; 'raw after=', CurrPos(); 'line=', CurrLine(); 'xoffset=', CurrXoffset(); 'windowcols=', Query(WindowCols)))
 // Native movement needs no forced full screen refresh. Deletion still
 // clears stale trailing characters; Uniview repaints after the command.
 if actionI >= 3
  UpdateDisplay(_ALL_WINDOWS_REFRESH_)
 endif
 SetGlobalInt('UNICODEEDITTSE:ViewRedraw', TRUE)
 if not GetGlobalInt('UNICODEEDITTSE:ViewDisabled') and GetGlobalInt('UNICODEEDITTSE:ShowCurrentUnicode')
  SetGlobalInt('UNICODEEDITTSE:ViewEditRedraw', TRUE)
 endif
end

// Native typing protection: insert first, then remove the complete old token
// only if the self-insert event and observed buffer changes agree.
integer ufTypePendingGB = FALSE
integer ufTypeOverwriteGB = FALSE
integer ufTypeBufferGI = 0
integer ufTypeLineGI = 0
integer ufTypePosGI = 0
integer ufTypeLengthGI = 0
integer ufTypeModeGI = -1
string ufTypeOldGS[8] = ''
proc ufRestoreTypingMode()
 if ufTypePendingGB and ufTypeOverwriteGB
  Set(Insert, FALSE)
 endif
 ufTypePendingGB = FALSE
 ufTypeOverwriteGB = FALSE
end
proc ufNormalizePosition()
 integer posI = CurrPos()
 integer boundaryI = ufBoundary(posI)
 if boundaryI and boundaryI <> posI
  GotoPos(boundaryI)
  ufLog('INFO', Format('Boundary correction: line=', CurrLine(); 'raw before=', posI; 'after=', boundaryI))
  SetGlobalInt('UNICODEEDITTSE:ViewRedraw', TRUE)
 endif
end
proc ufBeforeEditCommand()
 integer keyI = Query(Key)
 integer sizeI = 0
 integer boundaryI = 0
 ufJapaneseBridgeBeforeCommand()
 if ufTypePendingGB
  return()
 endif
 if QueryEditState() or not ufEditManaged()
  return()
 endif
 if isBlockInCurrFile()
  return()
 endif
 ufNormalizePosition()
 if not isTypeableKey(keyI)
  return()
 endif
 ufTypePosGI = CurrPos()
 ufTypeLengthGI = CurrLineLen()
 ufTypeLineGI = CurrLine()
 ufTypeBufferGI = GetBufferId()
 ufTypeOldGS = ''
 boundaryI = ufBoundary(ufTypePosGI)
 if boundaryI and ufTypePosGI <= ufTypeLengthGI
  sizeI = ufTokenSize(ufTypePosGI, ufTypeLengthGI)
  if sizeI
   ufTypeOldGS = GetText(ufTypePosGI, sizeI)
  endif
 endif
 ufTypeOverwriteGB = not Query(Insert)
 ufTypePendingGB = TRUE
 if ufTypeOverwriteGB
  // Do not allow the native self-insert to overwrite a raw byte.
  Set(Insert, TRUE)
 endif
end
// Legacy single-byte input is sometimes delivered in the layout codepage,
// rather than the editor ANSI codepage. Do not guess for multibyte IMEs.
integer proc ufKeyboardCodepage(integer layoutI)
 integer memI = VirtualAlloc(0, 16, 0x3000, 4)
 integer resultI = 0
 integer iI = 0
 string digitsS[12] = ''
 if not memI
  return(0)
 endif
 // LOCALE_IDEFAULTANSICODEPAGE = 0x1004.
 if GetLocaleInfoA(layoutI & 0xFFFF, 0x1004, memI, 12)
  for iI = 0 to 10
   if not PeekByte(AdjPtr(memI, iI))
    break
   endif
   digitsS = digitsS + Chr(PeekByte(AdjPtr(memI, iI)))
  endfor
  resultI = Val(digitsS)
 endif
 VirtualFree(memI, 0, 0x8000)
 return(resultI)
end

integer ufConvertingKeyGB = FALSE
// Return the cursor position after the converted character. The original
// native byte is removed only after successful insertion of a complete token.
integer proc ufConvertTypedByte(integer posI)
 integer byteI = CurrChar(posI)
 integer layoutI = GetKeyboardLayout(0)
 integer pageI = 0
 integer cpI = 0
 integer memI = 0
 integer oldLenI = CurrLineLen()
 string tokenS[8] = ''
 if byteI == 63
  if (layoutI & 0xFFFF) == 0x0418 or (layoutI & 0x03FF) == 4 or (layoutI & 0xFFFF) == 0x0411 or (layoutI & 0xFFFF) == 0x0412
   ufLog('INFO', Format('Possible lossy input: native byte 63; layout=', layoutI; 'literal retained; CtrlAlt F12 available.'))
  endif
 endif
 if not ufKeyboardConvertGB or byteI < 128 or byteI > 255
  return(posI + 1)
 endif
 pageI = ufKeyboardCodepage(layoutI)
 ufLog('INFO', Format('Keyboard byte=', byteI; 'hex=', Str(byteI, 16); 'layout=', layoutI; 'codepage=', pageI))
 // Only single-byte Windows pages other than the existing Western ANSI page.
 if pageI <> 874 and (pageI < 1250 or pageI > 1258 or pageI == 1252)
  return(posI + 1)
 endif
 memI = VirtualAlloc(0, 8, 0x3000, 4)
 if not memI
  return(posI + 1)
 endif
 PokeByte(memI, byteI)
 if MultiByteToWideChar(pageI, 8, memI, 1, AdjPtr(memI, 4), 1) == 1
  cpI = PeekWord(AdjPtr(memI, 4))
 endif
 VirtualFree(memI, 0, 0x8000)
 if cpI < 32 or cpI == 127 or cpI == 0xFFFD
  ufLog('WARN', 'Keyboard conversion failed; original input byte retained.')
  return(posI + 1)
 endif
 if cpI <= 126 or (cpI >= 160 and cpI <= 255)
  tokenS = Chr(cpI)
 else
  tokenS = Chr(127) + Upper(Str(cpI, 16)) + Chr(127)
 endif
 if tokenS == Chr(byteI)
  return(posI + 1)
 endif
 if oldLenI + Length(tokenS) > MAXLINELEN
  ufLog('WARN', 'Keyboard conversion exceeds line capacity; original byte retained.')
  return(posI + 1)
 endif
 ufConvertingKeyGB = TRUE
 GotoPos(posI)
 if InsertText(tokenS, _INSERT_)
  if CurrLineLen() == oldLenI + Length(tokenS) and GetText(posI + Length(tokenS), 1) == Chr(byteI)
   GotoPos(posI + Length(tokenS))
   DelChar(1)
   ufLog('INFO', Format('Keyboard converted: byte=', byteI; 'codepage=', pageI; 'U+', Upper(Str(cpI, 16)); 'token bytes=', Length(tokenS); 'overwrite=', ufTypeOverwriteGB))
  else
   ufLog('ERROR', 'Keyboard conversion insertion verification failed; use Undo.')
  endif
 else
  ufLog('WARN', 'Keyboard conversion insertion failed; original byte retained.')
  GotoPos(posI + 1)
 endif
 ufConvertingKeyGB = FALSE
 return(CurrPos())
end

// Scan the changed line only, never silently repair or rewrite it.
proc ufLogTypedValidation(integer byteI, integer beforeI, integer atI)
 integer posI = 1
 integer lengthI = CurrLineLen()
 integer sizeI = 0
 integer badI = 0
 integer boundaryI = 0
 if not ufLogGB
  return()
 endif
 while posI <= lengthI
  sizeI = ufTokenSize(posI, lengthI)
  if not sizeI
   badI = posI
   break
  endif
  posI = posI + sizeI
 endwhile
 boundaryI = ufBoundary(CurrPos())
 ufLog('INFO', Format('Typed validation: byte=', byteI; 'hex=', Str(byteI, 16); 'insert=', not ufTypeOverwriteGB; 'at=', atI; 'before=', beforeI; 'after=', lengthI; 'raw cursor=', CurrPos(); 'boundary=', boundaryI; 'bad token=', badI))
 ufLog('INFO', Format('Typed viewport: native xoffset=', CurrXoffset(); 'windowcols=', Query(WindowCols); 'prior visual left px=', GetGlobalInt('UNICODEEDITTSE:VisualLeftPixels'); 'prior logical caret px=', GetGlobalInt('UNICODEEDITTSE:LogicalCaretPixels')))
 ufLog('INFO', Format('Typed RTL layout: active=', GetGlobalInt('UNICODEEDITTSE:RtlCaretActive'); 'prior width px=', GetGlobalInt('UNICODEEDITTSE:RtlWidthPixels')))
 if badI
  ufLog('ERROR', Format('Malformed token after typing: line=', CurrLine(); 'position=', badI; 'Use Undo; content not automatically changed.'))
 endif
end

proc ufAfterSelfInsert()
 integer sizeI = Length(ufTypeOldGS)
 integer newPosI = CurrPos()
 integer typedByteI = 0
 if not ufTypePendingGB or ufConvertingKeyGB
  return()
 endif
 if GetBufferId() == ufTypeBufferGI and CurrLine() == ufTypeLineGI and newPosI == ufTypePosGI + 1 and CurrLineLen() == ufTypeLengthGI + 1
  typedByteI = CurrChar(ufTypePosGI)
  newPosI = ufConvertTypedByte(ufTypePosGI)
  if ufTypeOverwriteGB and sizeI
   if GetText(newPosI, sizeI) == ufTypeOldGS
    DelChar(sizeI)
    ufLog('INFO', Format('Typed overwrite: line=', CurrLine(); 'position=', ufTypePosGI; 'replaced bytes=', sizeI; 'line length=', CurrLineLen()))
   else
    ufLog('WARN', 'Overwrite target changed; retained inserted character, did not delete.')
   endif
  else
   ufLog('INFO', Format('Typed insertion: line=', CurrLine(); 'position=', ufTypePosGI; 'line length=', CurrLineLen()))
  endif
  ufLogTypedValidation(typedByteI, ufTypeLengthGI, ufTypePosGI)
 else
  ufLog('WARN', Format('Native typing mismatch: key=', Query(Key); 'line=', CurrLine(); 'position=', newPosI; 'expected=', ufTypePosGI + 1; 'length=', CurrLineLen(); 'expected length=', ufTypeLengthGI + 1))
  ufLog('WARN', 'No overwrite deletion attempted.')
 endif
 ufRestoreTypingMode()
 SetGlobalInt('UNICODEEDITTSE:ViewRedraw', TRUE)
end
proc ufAfterEditCommand()
 if ufConvertingKeyGB
  return()
 endif
 ufRestoreTypingMode()
 if QueryEditState() or not ufEditManaged()
  return()
 endif
 if Query(Insert) <> ufTypeModeGI
  ufTypeModeGI = Query(Insert)
  ufLog('INFO', Format('Editing mode: insert=', ufTypeModeGI))
 endif
 if not isBlockInCurrFile()
  ufNormalizePosition()
 endif
end
