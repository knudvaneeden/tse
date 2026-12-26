// UNICODEEDITTSE 1.0.0.0.92 - GDI Unicode browser overlay
// Direct Unicode drawing technique inspired by Carlo Hogeveen's Uniview.
proc ufSetRect(integer leftI, integer topI, integer rightI, integer bottomI)
 PokeLong(ufRectGI, leftI)
 PokeLong(AdjPtr(ufRectGI, 4), topI)
 PokeLong(AdjPtr(ufRectGI, 8), rightI)
 PokeLong(AdjPtr(ufRectGI, 12), bottomI)
end
proc ufDrawText(integer dcI, integer addressI, integer xI, integer yI, integer widthI, integer heightI, integer colorI)
 ufSetRect(xI, yI, widthI, yI + heightI)
 SetTextColor(dcI, colorI)
 ExtTextOutW(dcI, xI, yI, 4, ufRectGI, addressI, ufWideLen(addressI, UF_PATH_UNITS), 0)
 GdiFlush()
 KeyPressed()
end
proc ufDrawAnsi(integer dcI, string valueS, integer xI, integer yI, integer widthI, integer heightI, integer colorI)
 if ufAnsiWide(valueS, ufTextGI)
  ufDrawText(dcI, ufTextGI, xI, yI, widthI, heightI, colorI)
 endif
end
integer proc ufDraw(integer selectedI, integer topI)
 integer windowI = GetWinHandle()
 integer dcI = GetDC(windowI)
 integer widthI = 0
 integer heightI = 0
 integer cellWidthI = 0
 integer cellHeightI = 0
 integer fontI = 0
 integer oldFontI = 0
 integer bgI = 0
 integer highlightI = 0
 integer pageI = 0
 integer iI = 0
 integer indexI = 0
 integer rowI = 0
 integer yI = 0
 integer colorI = 0
 string statusS[255] = ''
 if not dcI
  return(0)
 endif
 GetClientRect(windowI, ufRectGI)
 widthI = PeekLong(AdjPtr(ufRectGI, 8))
 heightI = PeekLong(AdjPtr(ufRectGI, 12))
 GetCharWidthHeight(cellWidthI, cellHeightI)
 if cellHeightI < 12
  cellHeightI = 12
 endif
 cellHeightI = ufFontSizeGI + 6
 ufRowHeightGI = cellHeightI
 pageI = heightI / cellHeightI - 4
 if pageI > 0 and widthI > 80
  fontI = CreateFontA(-ufFontSizeGI, 0, 0, 0, 400, 0, 0, 0, 1, 0, 0, 0, 0, ufFontGS)
  bgI = CreateSolidBrush(0x00800000)
  highlightI = CreateSolidBrush(0x00AAAA00)
  if fontI and bgI and highlightI
   oldFontI = SelectObject(dcI, fontI)
   SetBkMode(dcI, 1)
   ufSetRect(0, 0, widthI, heightI)
   FillRect(dcI, ufRectGI, bgI)
   ufDrawAnsi(dcI, 'UNICODEEDITTSE 1.0.0.0.92 - Unicode browser (click path or F2 to edit)', 4, 0, widthI, cellHeightI, 0x00FFFFFF)
   ufDrawText(dcI, ufPathGI, 4, cellHeightI, widthI, cellHeightI, 0x0000FFFF)
   for iI = 0 to pageI - 1
    indexI = topI + iI
    if indexI >= ufCountGI
     break
    endif
    rowI = ufRow(indexI)
    yI = (iI + 2) * cellHeightI
    colorI = 0x00FFFFFF
    if indexI == selectedI
     ufSetRect(0, yI, widthI, yI + cellHeightI)
     FillRect(dcI, ufRectGI, highlightI)
     colorI = 0
    endif
    if PeekLong(rowI) == 1
     ufDrawAnsi(dcI, '[D]', 4, yI, widthI, cellHeightI, colorI)
    endif
    ufDrawText(dcI, AdjPtr(rowI, 4), 44, yI, widthI, cellHeightI, colorI)
   endfor
   statusS = Format(ufCountGI; 'entries. Enter: open | Backspace: parent | F5: refresh | Esc: exit')
   if ufErrorGI
    statusS = Format('Windows enumeration error:'; ufErrorGI; '| Backspace: parent | F5: refresh | Esc: exit')
   elseif ufTruncatedGB
    statusS = 'LIMIT: first 100000 entries only. Backspace: parent | Esc: exit'
   endif
   if ufCountGI and not ufErrorGI and not ufTruncatedGB
    if PeekLong(ufRow(selectedI)) == 0
     statusS = 'Enter: load working copy | Backspace: parent | F5: refresh | Esc'
    endif
   endif
   if ufPrefixGS <> ''
    statusS = Format('Search: ' + ufPrefixGS; ' | Backspace: erase | Tab: next')
   endif
   ufDrawAnsi(dcI, statusS, 4, (pageI + 2) * cellHeightI, widthI, cellHeightI, 0x00FFFFFF)
   ufDrawAnsi(dcI, 'F2: path/filter | F3: history | Type: search | Left click: select/open | Right: exit', 4, (pageI + 3) * cellHeightI, widthI, cellHeightI, 0x00FFFFFF)
   SelectObject(dcI, oldFontI)
  else
   pageI = 0
  endif
 else
  pageI = 0
 endif
 if fontI
  DeleteObject(fontI)
 endif
 if bgI
  DeleteObject(bgI)
 endif
 if highlightI
  DeleteObject(highlightI)
 endif
 ReleaseDC(windowI, dcI)
 return(pageI)
end
