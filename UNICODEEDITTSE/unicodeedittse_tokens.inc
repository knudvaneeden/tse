// UNICODEEDITTSE 1.0.0.0.77 - shared internal token scanner.
integer proc ufTokenSize(integer startI, integer lengthI)
 integer iI = 0
 integer valueI = 0
 string digitsS[6] = ''
 string chS[1] = ''
 if CurrChar(startI) <> 127
  return(1)
 endif
 for iI = startI + 1 to Min(startI + 7, lengthI)
  chS = GetText(iI, 1)
  if chS == Chr(127)
   if Length(digitsS) == 0
    return(0)
   endif
   valueI = Val(digitsS, 16)
   if valueI > 0x10FFFF or (valueI >= 0xD800 and valueI <= 0xDFFF)
    return(0)
   endif
   return(iI - startI + 1)
  endif
  if Pos(Upper(chS), '0123456789ABCDEF') == 0 or Length(digitsS) >= 6
   return(0)
  endif
  digitsS = digitsS + chS
 endfor
 return(0)
end

// Return token start at or before a raw position; zero on malformed prefix.
integer proc ufBoundary(integer posI)
 integer startI = 1
 integer lengthI = CurrLineLen()
 integer sizeI = 0
 while startI <= lengthI and startI <= posI
  sizeI = ufTokenSize(startI, lengthI)
  if not sizeI
   return(0)
  endif
  if posI < startI + sizeI
   return(startI)
  endif
  startI = startI + sizeI
 endwhile
 return(posI)
end
