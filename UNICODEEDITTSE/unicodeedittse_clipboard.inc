// UNICODEEDITTSE 1.0.0.0.77 - multiline direct Windows Unicode clipboard.
// Included in unicode.s after its conversion and token routines.
dll "<Kernel32.dll>"
 integer proc GlobalFree(integer handleI)
 integer proc GlobalSize(integer handleI)
end
integer proc ue_clip_managed()
 return(GetBufferStr('UNICODEEDITTSE:Identity') <> '' and SubStr(GetBufferStr(varname_character_encoding), 1, 3) == 'UTF')
end
// Normalize endpoints outward; TSE BlockEndCol is the last selected byte.
integer proc ue_clip_edge(integer posI, integer endB)
 integer edgeI = ufBoundary(posI)
 integer sizeI = 0
 if posI < 1 or posI > CurrLineLen() + 1 or not edgeI
  return(0)
 endif
 if endB and edgeI < posI
  sizeI = ufTokenSize(edgeI, CurrLineLen())
  if not sizeI
   return(0)
  endif
  edgeI = edgeI + sizeI
 endif
 return(edgeI)
end
integer proc ue_clip_copy(integer cutB)
 integer kindI = isBlockInCurrFile()
 integer firstLineI = Query(BlockBegLine)
 integer lastLineI = Query(BlockEndLine)
 integer firstI = Query(BlockBegCol)
 integer lastI = Query(BlockEndCol) + 1
 integer lineI = 0
 integer fromI = 0
 integer toI = 0
 integer posI = 0
 integer sizeI = 0
 integer cpI = 0
 integer countI = 0
 integer handleI = 0
 integer ptrI = 0
 integer offsetI = 0
 integer okB = TRUE
 string tokenS[8] = ''
 if kindI <> _INCLUSIVE_ and kindI <> _NONINCLUSIVE_ and kindI <> _LINE_
  Warn('UNICODEEDITTSE: Mark a character or line block first.')
  return(FALSE)
 endif
 if cutB and BrowseMode()
  return(FALSE)
 endif
 PushPosition()
 GotoLine(firstLineI)
 if kindI == _LINE_
  firstI = 1
 else
  firstI = ue_clip_edge(firstI, FALSE)
 endif
 GotoLine(lastLineI)
 if kindI == _LINE_
  lastI = CurrLineLen() + 1
 else
  lastI = ue_clip_edge(lastI, TRUE)
 endif
 if not firstI or not lastI or (firstLineI == lastLineI and firstI >= lastI and kindI <> _LINE_)
  okB = FALSE
 endif
 // Size upper bound; cap at 16 MiB UTF-16 allocation.
 if okB
  for lineI = firstLineI to lastLineI
   GotoLine(lineI)
   countI = countI + CurrLineLen() + 2
   if countI > 4194303
    okB = FALSE
    break
   endif
  endfor
 endif
 if okB
  handleI = GlobalAlloc(GMEM_MOVEABLE, countI * 4 + 2)
  if handleI
   ptrI = GlobalLock(handleI)
  endif
  okB = ptrI <> 0
 endif
 if okB
  for lineI = firstLineI to lastLineI
   GotoLine(lineI)
   fromI = 1
   toI = CurrLineLen() + 1
   if lineI == firstLineI
    fromI = firstI
   endif
   if lineI == lastLineI
    toI = lastI
   endif
   posI = fromI
   while posI < toI
    sizeI = ufTokenSize(posI, CurrLineLen())
    if not sizeI or posI + sizeI > toI
     okB = FALSE
     break
    endif
    tokenS = GetText(posI, sizeI)
    ansi_to_codepoint(tokenS, cpI)
    if cpI == 0
     okB = FALSE
     break
    endif
    if cpI > 65535
     cpI = cpI - 65536
     PokeWord(AdjPtr(ptrI, offsetI), 0xD800 + cpI / 1024)
     offsetI = offsetI + 2
     cpI = 0xDC00 + cpI mod 1024
    endif
    PokeWord(AdjPtr(ptrI, offsetI), cpI)
    offsetI = offsetI + 2
    posI = posI + sizeI
   endwhile
   if not okB
    break
   endif
   if lineI < lastLineI or kindI == _LINE_
    PokeWord(AdjPtr(ptrI, offsetI), 13)
    PokeWord(AdjPtr(ptrI, offsetI + 2), 10)
    offsetI = offsetI + 4
   endif
  endfor
  PokeWord(AdjPtr(ptrI, offsetI), 0)
  GlobalUnlock(handleI)
 endif
 PopPosition()
 if okB
  okB = FALSE
  if OpenClipboard(GetWinHandle())
   if EmptyClipboard()
    if SetClipboardData(CF_UNICODETEXT, handleI)
     handleI = 0
     okB = TRUE
    endif
   endif
   CloseClipboard()
  endif
 endif
 if handleI
  GlobalFree(handleI)
 endif
 if okB and cutB
  UnMarkBlock()
  GotoLine(firstLineI)
  GotoPos(firstI)
  if kindI == _LINE_
   MarkLine(firstLineI, lastLineI)
   okB = DelBlock()
  elseif firstLineI == lastLineI
   okB = DelChar(lastI - firstI)
  else
   MarkChar()
   GotoLine(lastLineI)
   GotoPos(lastI)
   MarkChar()
   if Query(BlockBegLine) == firstLineI and Query(BlockBegCol) == firstI and Query(BlockEndLine) == lastLineI and Query(BlockEndCol) == lastI - 1
    okB = DelBlock()
   else
    UnMarkBlock()
    okB = FALSE
   endif
  endif
 endif
 if not okB
  Warn('UNICODEEDITTSE: Clipboard copy or cut refused or failed.')
 endif
 return(okB)
end
// Stage decoded text in a private TSE buffer, then native Paste once.
integer proc ue_paste_utf16(integer directPtrI, integer directBytesI)
 integer handleI = 0
 integer ptrI = 0
 integer bytesI = 0
 integer offsetI = 0
 integer cpI = 0
 integer lowI = 0
 integer okB = FALSE
 integer posI = 0
 integer sourceI = GetBufferId()
 integer stageI = 0
 integer clipI = 0
 integer oldClipI = Query(ClipBoardId)
 integer oldUnmarkI = Query(UnMarkAfterPaste)
 integer oldInsertI = Query(Insert)
 integer leftI = 0
 integer rightI = 0
 integer gapI = 0
 integer padI = 0
 integer stageLengthI = 0
 string padS[255] = ''
 integer skipLfB = FALSE
 integer rowsI = 1
 integer shortB = FALSE
 string textS[255] = ''
 string tokenS[8] = ''
 if BrowseMode()
  return(FALSE)
 endif
 posI = ufBoundary(CurrPos())
 if not posI or posI > MAXLINELEN + 1
  return(FALSE)
 endif
 if posI > CurrLineLen() + 1
  if not directPtrI
   return(FALSE)
  endif
  gapI = posI - CurrLineLen() - 1
  posI = CurrLineLen() + 1
  SetGlobalInt('UNICODEEDITTSE:IMETraceGap', gapI)
 endif
 leftI = posI - 1
 rightI = CurrLineLen() - leftI
 if not directPtrI
  if not OpenClipboard(GetWinHandle())
   return(FALSE)
  endif
 endif
 PushLocation()
 PushBlock()
 stageI = CreateTempBuffer()
 if stageI
  UnMarkBlock()
  if NumLines() == 0
   AddLine()
  endif
  BegFile()
  if directPtrI
   ptrI = directPtrI
   bytesI = directBytesI
  else
   handleI = GetClipboardData(CF_UNICODETEXT)
   if handleI
    bytesI = GlobalSize(handleI)
    if bytesI <= 16777216
     ptrI = GlobalLock(handleI)
    endif
   endif
  endif
  if ptrI
    while offsetI + 2 <= bytesI
     cpI = PeekWord(AdjPtr(ptrI, offsetI))
     offsetI = offsetI + 2
     if cpI == 0
      okB = offsetI > 2 and CurrLineLen() + rightI <= MAXLINELEN
      break
     endif
     if cpI == 10 and skipLfB
      skipLfB = FALSE
     elseif cpI == 13 or cpI == 10
      skipLfB = cpI == 13
      if not SplitLine()
       break
      endif
      Down()
      BegLine()
      rowsI = rowsI + 1
     else
      skipLfB = FALSE
      if cpI >= 0xD800 and cpI <= 0xDBFF
       if offsetI + 2 > bytesI
        break
       endif
       lowI = PeekWord(AdjPtr(ptrI, offsetI))
       if lowI < 0xDC00 or lowI > 0xDFFF
        break
       endif
       offsetI = offsetI + 2
       cpI = 65536 + (cpI - 0xD800) * 1024 + lowI - 0xDC00
      elseif cpI >= 0xDC00 and cpI <= 0xDFFF
       break
      endif
      if cpI < 32 and cpI <> 9
       break
      endif
      codepoint_to_ansi(cpI, tokenS)
      if CurrLineLen() + Length(tokenS) > MAXLINELEN
       break
      endif
      if rowsI == 1 and CurrLineLen() + Length(tokenS) + leftI + gapI > MAXLINELEN
       break
      endif
      if not InsertText(tokenS, _INSERT_)
       break
      endif
     endif
    endwhile
   if not directPtrI
    GlobalUnlock(handleI)
   endif
  endif
 endif
 if not directPtrI
  CloseClipboard()
 endif
 // Prefix virtual spaces to decoded text, not to the live trailing EOL.
 // The first staged line must contain text so TSE cannot trim the prefix.
 if okB and stageI and gapI
  BegFile()
  stageLengthI = CurrLineLen()
  if not stageLengthI or stageLengthI + gapI + leftI > MAXLINELEN
   okB = FALSE
  else
   padI = gapI
   while padI > 0 and okB
    padS = ''
    while padI > 0 and Length(padS) < 255
     padS = padS + ' '
     padI = padI - 1
    endwhile
    BegLine()
    okB = InsertText(padS, _INSERT_)
   endwhile
   okB = okB and CurrLineLen() == stageLengthI + gapI
  endif
  if not okB
   SetGlobalInt('UNICODEEDITTSE:IMETraceStage', 32)
  endif
 endif
 if okB and stageI and rowsI == 1 and CurrLineLen() <= 255
  textS = GetText(1, CurrLineLen())
  shortB = TRUE
 endif
 if okB and stageI and not shortB
  clipI = CreateTempBuffer()
  okB = clipI <> 0
  if okB
   Set(ClipBoardId, clipI)
   GotoBufferId(stageI)
   UnMarkBlock()
   MarkAll()
   okB = Copy()
  endif
 endif
 PopLocation()
 PopBlock()
 if okB and GetBufferId() == sourceI
  GotoPos(posI)
  if shortB
   okB = InsertText(textS, _INSERT_)
  else
   UnMarkBlock()
   Set(Insert, TRUE)
   Set(UnMarkAfterPaste, TRUE)
   okB = Paste()
   Set(UnMarkAfterPaste, oldUnmarkI)
   Set(Insert, oldInsertI)
  endif
 endif
 Set(ClipBoardId, oldClipI)
 if clipI
  AbandonFile(clipI)
 endif
 if stageI
  AbandonFile(stageI)
 endif
 if not okB and not directPtrI
  Warn('UNICODEEDITTSE: Paste refused (invalid UTF-16, size or line limit, or editor failure).')
 endif
 return(okB)
end

// Short IME commits do not need temporary buffers, clipboard or modal warnings.
// Return 2 when the general paste path is required.
integer proc ue_ime_short(integer ptrI, integer bytesI)
 integer offsetI = 0
 integer cpI = 0
 integer lowI = 0
 integer posI = 0
 integer originalPosI = CurrPos()
 integer lengthI = CurrLineLen()
 integer gapI = 0
 integer padI = 0
 string textS[255] = ''
 string tokenS[8] = ''
 if BrowseMode()
  SetGlobalInt('UNICODEEDITTSE:IMETraceStage', 21)
  return(FALSE)
 endif
 posI = ufBoundary(originalPosI)
 if not posI or posI > MAXLINELEN + 1
  SetGlobalInt('UNICODEEDITTSE:IMETraceStage', 22)
  return(FALSE)
 endif
 case CurrChar()
  when _AT_EOL_
   posI = lengthI + 1
  when _BEYOND_EOL_
   // Keep the intended virtual column, but insert from stored EOL.
   posI = lengthI + 1
 endcase
 if originalPosI > lengthI + 1
  gapI = originalPosI - lengthI - 1
  posI = lengthI + 1
 endif
 SetGlobalInt('UNICODEEDITTSE:IMETraceGap', gapI)
 if gapI >= 255
  SetGlobalInt('UNICODEEDITTSE:IMETraceStage', 30)
  return(2)
 endif
 padI = gapI
 while padI > 0
  textS = textS + ' '
  padI = padI - 1
 endwhile
 while offsetI + 2 <= bytesI
  cpI = PeekWord(AdjPtr(ptrI, offsetI))
  offsetI = offsetI + 2
  if cpI == 0
   if Length(textS) <= gapI or CurrLineLen() + Length(textS) > MAXLINELEN
    SetGlobalInt('UNICODEEDITTSE:IMETraceStage', 23)
    return(FALSE)
   endif
   GotoPos(posI)
   SetGlobalInt('UNICODEEDITTSE:IMETraceStage', 24)
   if InsertText(textS, _INSERT_)
    return(TRUE)
   endif
   if CurrLineLen() == lengthI
    GotoPos(originalPosI)
   endif
   return(FALSE)
  endif
  if cpI == 13 or cpI == 10
   SetGlobalInt('UNICODEEDITTSE:IMETraceStage', 25)
   return(2)
  endif
  if cpI >= 0xD800 and cpI <= 0xDBFF
   if offsetI + 2 > bytesI
    SetGlobalInt('UNICODEEDITTSE:IMETraceStage', 26)
    return(FALSE)
   endif
   lowI = PeekWord(AdjPtr(ptrI, offsetI))
   if lowI < 0xDC00 or lowI > 0xDFFF
    SetGlobalInt('UNICODEEDITTSE:IMETraceStage', 27)
    return(FALSE)
   endif
   offsetI = offsetI + 2
   cpI = 65536 + (cpI - 0xD800) * 1024 + lowI - 0xDC00
  elseif cpI >= 0xDC00 and cpI <= 0xDFFF
   SetGlobalInt('UNICODEEDITTSE:IMETraceStage', 28)
   return(FALSE)
  endif
  if cpI < 32 and cpI <> 9
   SetGlobalInt('UNICODEEDITTSE:IMETraceStage', 29)
   return(FALSE)
  endif
  codepoint_to_ansi(cpI, tokenS)
  if Length(textS) + Length(tokenS) > 255
   SetGlobalInt('UNICODEEDITTSE:IMETraceStage', 30)
   return(2)
  endif
  textS = textS + tokenS
 endwhile
 SetGlobalInt('UNICODEEDITTSE:IMETraceStage', 31)
 return(FALSE)
end

// Normal clipboard path remains the default.
integer proc ue_clip_paste()
 return(ue_paste_utf16(0, 0))
end
