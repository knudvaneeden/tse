// chessreplay 1.0.0.0.17
// Native TSE SAL chess game viewer. Open a PGN or SAN buffer and run this macro.
// Board order: a1..h1, a2..h2, ... a8..h8. Uppercase = White.
// Native SAL replay engine. Unicode display uses Windows system DLLs only.

string cbBoard[64], cbError[255], cbWhite[80], cbBlack[80], cbResult[16]
integer cbSide, cbEP, cbWK, cbWQ, cbBK, cbBQ
integer cbFrom, cbTo, cbHist, cbFirst, cbCount, cbDone
integer cbArtwork
integer cbLightSquare, cbDarkSquare, cbLightTse, cbDarkTse

// --- Windows Unicode display bridge ---------------------------------------
// The TSE grid is ANSI/OEM. Draw UTF-16 chess glyphs on a GDI bitmap, then
// display that bitmap in a non-focusable STATIC child of the TSE GUI window.
// Only Windows system DLLs are used. The existing text board is the fallback.
dll "<user32.dll>"
    integer proc cbWinDC(integer hwndI) : "GetDC"
    integer proc cbWinReleaseDC(integer hwndI, integer dcI) : "ReleaseDC"
    integer proc cbWinRect(integer hwndI, integer rectPtr) : "GetClientRect"
    integer proc cbWinCreate(integer exStyle, string classS : cstrval, string titleS : cstrval, integer styleI, integer xI, integer yI, integer wI, integer hI, integer parentI, integer menuI, integer instanceI, integer paramI) : "CreateWindowExA"
    integer proc cbWinSend(integer hwndI, integer msgI, integer wpI, integer lpI) : "SendMessageA"
    integer proc cbWinDestroy(integer hwndI) : "DestroyWindow"
    integer proc cbWinShow(integer hwndI, integer cmdI) : "ShowWindow"
    integer proc cbWinInvalidate(integer hwndI, integer rectPtr, integer eraseI) : "InvalidateRect"
    integer proc cbWinUpdate(integer hwndI) : "UpdateWindow"
    integer proc cbWinFill(integer dcI, integer rectPtr, integer brushI) : "FillRect"
    integer proc cbWinDrawText(integer dcI, integer textPtr, integer countI, integer rectPtr, integer flagsI) : "DrawTextW"
end

dll "<gdi32.dll>"
    integer proc cbGdiDC(integer dcI) : "CreateCompatibleDC"
    integer proc cbGdiDeleteDC(integer dcI) : "DeleteDC"
    integer proc cbGdiBitmap(integer dcI, integer wI, integer hI) : "CreateCompatibleBitmap"
    integer proc cbGdiSelect(integer dcI, integer objI) : "SelectObject"
    integer proc cbGdiDelete(integer objI) : "DeleteObject"
    integer proc cbGdiBrush(integer rgbI) : "CreateSolidBrush"
    integer proc cbGdiFont(integer hI, integer wI, integer escapeI, integer orientI, integer weightI, integer italicI, integer underlineI, integer strikeI, integer charsetI, integer outI, integer clipI, integer qualityI, integer pitchI, string faceS : cstrval) : "CreateFontA"
    integer proc cbGdiGlyphs(integer dcI, integer textPtr, integer countI, integer glyphPtr, integer flagsI) : "GetGlyphIndicesW"
    integer proc cbGdiBkMode(integer dcI, integer modeI) : "SetBkMode"
    integer proc cbGdiTextColor(integer dcI, integer rgbI) : "SetTextColor"
end

integer cbUniWindow, cbUniParent, cbUniFont, cbUniBitmap
integer cbUniCellW, cbUniCellH, cbUniX, cbUniY
string cbUniFontName[64], cbUniError[80]



integer proc cbFile(integer sq)
    return((sq - 1) mod 8 + 1)
end

integer proc cbRank(integer sq)
    return((sq - 1) / 8 + 1)
end

integer proc cbSquare(integer ff, integer rr)
    return((rr - 1) * 8 + ff)
end

integer proc cbSign(integer nn)
    if nn > 0
        return(1)
    elseif nn < 0
        return(-1)
    endif
    return(0)
end

integer proc cbAt(integer sq)
    return(Asc(SubStr(cbBoard, sq, 1)))
end

integer proc cbOwner(integer pc)
    if pc >= 65 and pc <= 90
        return(1)
    elseif pc >= 97 and pc <= 122
        return(-1)
    endif
    return(0)
end

integer proc cbKind(integer pc)
    if cbOwner(pc) == -1
        return(pc - 32)
    endif
    return(pc)
end

proc cbPut(integer sq, integer pc)
    string leftS[64], rightS[64]
    leftS = ""
    rightS = ""
    if sq > 1
        leftS = SubStr(cbBoard, 1, sq - 1)
    endif
    if sq < 64
        rightS = SubStr(cbBoard, sq + 1, 64 - sq)
    endif
    cbBoard = leftS + Chr(pc) + rightS
end

string proc cbName(integer sq)
    if sq < 1 or sq > 64
        return("--")
    endif
    return(Chr(96 + cbFile(sq)) + Str(cbRank(sq)))
end

integer proc cbReadSquare(string ss)
    integer ff, rr
    if Length(ss) <> 2
        return(0)
    endif
    ff = Asc(SubStr(ss, 1, 1)) - 96
    rr = Asc(SubStr(ss, 2, 1)) - 48
    if ff < 1 or ff > 8 or rr < 1 or rr > 8
        return(0)
    endif
    return(cbSquare(ff, rr))
end

// Geometry and obstruction. For a pawn, this tests its attack, not a push.
integer proc cbAttacks(integer src, integer dst)
    integer dx, dy, pc, sx, sy, ff, rr
    if src == dst
        return(FALSE)
    endif
    pc = cbKind(cbAt(src))
    dx = cbFile(dst) - cbFile(src)
    dy = cbRank(dst) - cbRank(src)
    if pc == 80
        return(Abs(dx) == 1 and dy == cbOwner(cbAt(src)))
    elseif pc == 78
        return((Abs(dx) == 1 and Abs(dy) == 2) or (Abs(dx) == 2 and Abs(dy) == 1))
    elseif pc == 75
        return(Abs(dx) <= 1 and Abs(dy) <= 1)
    elseif pc == 66
        if Abs(dx) <> Abs(dy)
            return(FALSE)
        endif
    elseif pc == 82
        if dx <> 0 and dy <> 0
            return(FALSE)
        endif
    elseif pc == 81
        if dx <> 0 and dy <> 0 and Abs(dx) <> Abs(dy)
            return(FALSE)
        endif
    else
        return(FALSE)
    endif
    sx = cbSign(dx)
    sy = cbSign(dy)
    ff = cbFile(src) + sx
    rr = cbRank(src) + sy
    while ff <> cbFile(dst) or rr <> cbRank(dst)
        if cbAt(cbSquare(ff, rr)) <> 46
            return(FALSE)
        endif
        ff = ff + sx
        rr = rr + sy
    endwhile
    return(TRUE)
end

integer proc cbThreat(integer sq, integer enemy)
    integer ii
    for ii = 1 to 64
        if cbOwner(cbAt(ii)) == enemy
            if cbAttacks(ii, sq)
                return(TRUE)
            endif
        endif
    endfor
    return(FALSE)
end

integer proc cbInCheck(integer sideI)
    integer ii
    for ii = 1 to 64
        if cbOwner(cbAt(ii)) == sideI and cbKind(cbAt(ii)) == 75
            return(cbThreat(ii, -sideI))
        endif
    endfor
    return(TRUE)
end

// Move a piece, including the en-passant capture or promotion, on the working board.
proc cbMove(integer src, integer dst, integer promote)
    integer pc
    pc = cbAt(src)
    if cbKind(pc) == 80 and cbFile(src) <> cbFile(dst) and cbAt(dst) == 46
        cbPut(dst - 8 * cbOwner(pc), 46)
    endif
    cbPut(src, 46)
    if promote <> 0
        if cbOwner(pc) == -1
            promote = promote + 32
        endif
        pc = promote
    endif
    cbPut(dst, pc)
end

integer proc cbLegal(integer src, integer dst, integer captureI, integer promote)
    integer pc, dx, dy, tgt, ok
    string oldS[64]
    if src == dst
        return(FALSE)
    endif
    pc = cbAt(src)
    tgt = cbAt(dst)
    if cbOwner(pc) <> cbSide or cbOwner(tgt) == cbSide or cbKind(tgt) == 75
        return(FALSE)
    endif
    dx = cbFile(dst) - cbFile(src)
    dy = cbRank(dst) - cbRank(src)
    if cbKind(pc) == 80
        if captureI
            if not (Abs(dx) == 1 and dy == cbSide)
                return(FALSE)
            endif
            if tgt == 46
                if dst <> cbEP
                    return(FALSE)
                endif
                if cbOwner(cbAt(dst - 8 * cbSide)) <> -cbSide or cbKind(cbAt(dst - 8 * cbSide)) <> 80
                    return(FALSE)
                endif
            endif
        else
            if dx <> 0 or tgt <> 46
                return(FALSE)
            endif
            if dy <> cbSide
                if dy <> 2 * cbSide
                    return(FALSE)
                endif
                if (cbSide == 1 and cbRank(src) <> 2) or (cbSide == -1 and cbRank(src) <> 7)
                    return(FALSE)
                endif
                if cbAt(src + 8 * cbSide) <> 46
                    return(FALSE)
                endif
            endif
        endif
        if cbRank(dst) == 1 or cbRank(dst) == 8
            if promote == 0
                return(FALSE)
            endif
        elseif promote <> 0
            return(FALSE)
        endif
    else
        if promote <> 0 or (captureI and tgt == 46) or (not captureI and tgt <> 46)
            return(FALSE)
        endif
        if not cbAttacks(src, dst)
            return(FALSE)
        endif
    endif
    oldS = cbBoard
    cbMove(src, dst, promote)
    ok = not cbInCheck(cbSide)
    cbBoard = oldS
    return(ok)
end

proc cbRights(integer src, integer dst)
    if src == 5
        cbWK = 0
        cbWQ = 0
    elseif src == 61
        cbBK = 0
        cbBQ = 0
    endif
    if src == 1 or dst == 1
        cbWQ = 0
    endif
    if src == 8 or dst == 8
        cbWK = 0
    endif
    if src == 57 or dst == 57
        cbBQ = 0
    endif
    if src == 64 or dst == 64
        cbBK = 0
    endif
end

integer proc cbCastle(integer longI)
    integer src, dst, rookS, rookD, allowed, stepI, ii, rookP
    string oldS[64]
    src = 5
    allowed = cbWK
    if cbSide == -1
        src = 61
        allowed = cbBK
    endif
    stepI = 1
    rookS = src + 3
    if longI
        stepI = -1
        rookS = src - 4
        allowed = cbWQ
        if cbSide == -1
            allowed = cbBQ
        endif
    endif
    dst = src + stepI * 2
    rookD = src + stepI
    if not allowed or cbOwner(cbAt(src)) <> cbSide or cbKind(cbAt(src)) <> 75
        return(FALSE)
    endif
    rookP = cbAt(rookS)
    if cbOwner(rookP) <> cbSide or cbKind(rookP) <> 82
        return(FALSE)
    endif
    ii = src + stepI
    while ii <> rookS
        if cbAt(ii) <> 46
            return(FALSE)
        endif
        ii = ii + stepI
    endwhile
    if cbInCheck(cbSide) or not cbLegal(src, rookD, FALSE, 0)
        return(FALSE)
    endif
    oldS = cbBoard
    cbMove(src, dst, 0)
    cbMove(rookS, rookD, 0)
    if cbInCheck(cbSide)
        cbBoard = oldS
        return(FALSE)
    endif
    cbRights(src, dst)
    cbFrom = src
    cbTo = dst
    cbEP = 0
    return(TRUE)
end

// Parse one SAN token and resolve its unique legal origin.
integer proc cbApply(string sanS)
    string ss[255], preS[255], chS[1]
    integer nn, ii, jj, pc, dst, src, countI, captureI, promote, fileI, rankI, cc, epNew
    ss = sanS
    nn = Length(ss)
    while nn > 0
        chS = SubStr(ss, nn, 1)
        if Pos(chS, "+#!?") == 0
            break
        endif
        nn = nn - 1
        ss = SubStr(ss, 1, nn)
    endwhile
    if ss == "O-O" or ss == "0-0"
        return(cbCastle(FALSE))
    elseif ss == "O-O-O" or ss == "0-0-0"
        return(cbCastle(TRUE))
    endif
    promote = 0
    ii = Pos("=", ss)
    if ii > 0
        if ii <> nn - 1
            return(FALSE)
        endif
        promote = Asc(SubStr(ss, nn, 1))
        if promote <> 81 and promote <> 82 and promote <> 66 and promote <> 78
            return(FALSE)
        endif
        nn = nn - 2
        ss = SubStr(ss, 1, nn)
    endif
    if nn < 2
        return(FALSE)
    endif
    dst = cbReadSquare(SubStr(ss, nn - 1, 2))
    if dst == 0
        return(FALSE)
    endif
    pc = 80
    jj = 1
    cc = Asc(SubStr(ss, 1, 1))
    if cc == 75 or cc == 81 or cc == 82 or cc == 66 or cc == 78
        pc = cc
        jj = 2
    endif
    preS = SubStr(ss, jj, nn - 1 - jj)
    captureI = FALSE
    ii = Length(preS)
    if ii > 0
        if SubStr(preS, ii, 1) == "x"
            captureI = TRUE
            preS = SubStr(preS, 1, ii - 1)
        endif
    endif
    fileI = 0
    rankI = 0
    for ii = 1 to Length(preS)
        cc = Asc(SubStr(preS, ii, 1))
        if cc >= 97 and cc <= 104 and fileI == 0 and rankI == 0
            fileI = cc - 96
        elseif cc >= 49 and cc <= 56 and rankI == 0
            rankI = cc - 48
        else
            return(FALSE)
        endif
    endfor
    if pc == 80
        if captureI and (fileI == 0 or rankI <> 0)
            return(FALSE)
        elseif not captureI and Length(preS) <> 0
            return(FALSE)
        endif
    endif
    countI = 0
    src = 0
    for ii = 1 to 64
        if cbKind(cbAt(ii)) == pc and cbOwner(cbAt(ii)) == cbSide
            if (fileI == 0 or cbFile(ii) == fileI) and (rankI == 0 or cbRank(ii) == rankI)
                if cbLegal(ii, dst, captureI, promote)
                    src = ii
                    countI = countI + 1
                endif
            endif
        endif
    endfor
    if countI <> 1
        return(FALSE)
    endif
    epNew = 0
    if pc == 80 and Abs(dst - src) == 16
        epNew = (dst + src) / 2
    endif
    cbMove(src, dst, promote)
    cbRights(src, dst)
    cbEP = epNew
    cbFrom = src
    cbTo = dst
    return(TRUE)
end

proc cbInit()
    cbBoard = "RNBQKBNRPPPPPPPP................................pppppppprnbqkbnr"
    cbSide = 1
    cbEP = 0
    cbWK = 1
    cbWQ = 1
    cbBK = 1
    cbBQ = 1
    cbFrom = 0
    cbTo = 0
    cbCount = 0
    cbDone = FALSE
    cbError = ""
    cbWhite = "White"
    cbBlack = "Black"
    cbResult = ""
end

// Store position snapshots in a private system buffer, not the source file.
// Format: 64 board chars + two origin chars + two destination chars + SAN.
proc cbSave(string moveS)
    if not AddLine(cbBoard + cbName(cbFrom) + cbName(cbTo) + moveS, cbHist)
        cbError = "Not enough memory to store the next position."
        cbDone = TRUE
    endif
end

proc cbToken(string rawS)
    string ss[255]
    integer ii, cc
    ss = rawS
    if cbDone or Length(ss) == 0
        return()
    endif
    if ss == "1-0" or ss == "0-1" or ss == "1/2-1/2" or ss == "*"
        cbResult = ss
        cbDone = TRUE
        return()
    endif
    // Remove move numbers such as 1., 1.e4 or 17...Be6.
    ii = 1
    while ii <= Length(ss)
        cc = Asc(SubStr(ss, ii, 1))
        if cc < 48 or cc > 57
            break
        endif
        ii = ii + 1
    endwhile
    if ii <= Length(ss)
        if SubStr(ss, ii, 1) == "."
            while ii <= Length(ss)
                if SubStr(ss, ii, 1) <> "."
                    break
                endif
                ii = ii + 1
            endwhile
            ss = SubStr(ss, ii, Length(ss) - ii + 1)
        endif
    endif
    if ss == "" or ss == "..." or ss == "e.p." or ss == "ep"
        return()
    endif
    if ss == "!" or ss == "?" or ss == "!!" or ss == "??" or ss == "!?" or ss == "?!"
        return()
    endif
    if not cbApply(ss)
        cbError = "Cannot resolve move " + Str(cbCount / 2 + 1) + ": " + ss
        cbDone = TRUE
        return()
    endif
    cbSave(ss)
    if not cbDone
        cbCount = cbCount + 1
        cbSide = -cbSide
    endif
end

proc cbTag(string tagS)
    integer ii, jj
    string nameS[32], valueS[80]
    ii = Pos(" ", tagS)
    if ii == 0
        return()
    endif
    nameS = SubStr(tagS, 1, ii - 1)
    if nameS == "FEN" or nameS == "SetUp"
        if nameS == "FEN" or Pos('"1"', tagS) > 0
            cbError = "Custom starting positions (FEN/SetUp) are not supported."
            cbDone = TRUE
        endif
        return()
    endif
    ii = Pos('"', tagS)
    if ii == 0
        return()
    endif
    jj = ii + 1
    while jj <= Length(tagS)
        if SubStr(tagS, jj, 1) == '"'
            break
        endif
        jj = jj + 1
    endwhile
    valueS = SubStr(tagS, ii + 1, jj - ii - 1)
    if nameS == "White"
        cbWhite = valueS
    elseif nameS == "Black"
        cbBlack = valueS
    endif
end

// Read one game, including long PGN lines, without modifying original text.
proc cbParse()
    integer ii, nn, cc, braceI, varI, tagI, nagI, quoteI, escapeI
    string tokenS[255], tagS[255], chS[1]
    braceI = 0
    varI = 0
    tagI = 0
    nagI = 0
    quoteI = 0
    escapeI = 0
    tokenS = ""
    tagS = ""
    BegFile()
    loop
        nn = CurrLineLen()
        // PGN percent escape line. A BOM should be removed before running.
        if GetText(1, 1) <> "%"
            for ii = 1 to nn
                if cbDone
                    break
                endif
                chS = GetText(ii, 1)
                cc = Asc(chS)
                if braceI
                    if chS == "}"
                        braceI = 0
                    endif
                elseif tagI
                    if escapeI
                        escapeI = 0
                    elseif cc == 92 and quoteI
                        escapeI = 1
                    elseif cc == 34
                        quoteI = not quoteI
                    endif
                    if chS == "]" and not quoteI
                        cbTag(tagS)
                        tagI = 0
                    elseif Length(tagS) < 255
                        tagS = tagS + chS
                    endif
                elseif chS == ";"
                    break
                elseif chS == "{"
                    cbToken(tokenS)
                    tokenS = ""
                    braceI = 1
                elseif chS == "("
                    cbToken(tokenS)
                    tokenS = ""
                    varI = varI + 1
                elseif chS == ")"
                    if varI > 0
                        varI = varI - 1
                    else
                        cbError = "Unexpected closing variation."
                        cbDone = TRUE
                    endif
                elseif varI > 0
                    // Ignore variation text.
                    NoOp()
                elseif chS == "["
                    cbToken(tokenS)
                    tokenS = ""
                    if cbCount > 0
                        cbDone = TRUE
                    else
                        tagI = 1
                        tagS = ""
                        quoteI = 0
                        escapeI = 0
                    endif
                elseif chS == "$"
                    cbToken(tokenS)
                    tokenS = ""
                    nagI = 1
                elseif nagI and cc >= 48 and cc <= 57
                    // Skip numeric annotation glyph.
                    NoOp()
                else
                    nagI = 0
                    if cc <= 32
                        cbToken(tokenS)
                        tokenS = ""
                    elseif Length(tokenS) < 255
                        tokenS = tokenS + chS
                    else
                        cbError = "Move token exceeds 255 characters."
                        cbDone = TRUE
                    endif
                endif
            endfor
        endif
        if not tagI and not braceI and varI == 0
            cbToken(tokenS)
            tokenS = ""
        endif
        nagI = 0
        if cbDone
            break
        endif
        if not Down()
            break
        endif
    endloop
    if cbError == "" and (braceI or varI or tagI)
        cbError = "Unclosed PGN comment, variation or tag."
    endif
end

// --- Native coloured TSE popup ------------------------------------------------

string proc cbSnapshot(integer ply)
    integer oldId
    string rowS[255]
    oldId = GetBufferId()
    GotoBufferId(cbHist)
    GotoLine(cbFirst + ply)
    rowS = GetText(1, 255)
    GotoBufferId(oldId)
    return(rowS)
end

// Read local settings. No changes to the current working directory.
// Windows COLORREF uses BGR; INI hexadecimal values use ordinary RRGGBB.
integer proc cbSquareColor(string valueS, integer fallbackI)
    string textS[40] = Lower(Trim(valueS))
    integer ii, digitI, colorI
    case textS
        when "lightblue", "light blue" return(0x00E6D8AD)
        when "lightgreen", "light green" return(0x0090EE90)
        when "blue" return(0x00FF0000)
        when "green" return(0x00008000)
        when "white" return(0x00FFFFFF)
        when "black" return(0)
        when "ivory" return(0x00F0FFFF)
        when "beige" return(0x00DCF5F5)
        when "tan" return(0x008CB4D2)
        when "brown" return(0x002A2AA5)
        when "gray", "grey" return(0x00808080)
        when "lightgray", "lightgrey", "light gray", "light grey" return(0x00D3D3D3)
        when "yellow" return(0x0000FFFF)
        when "cyan" return(0x00FFFF00)
        when "red" return(0x000000FF)
    endcase
    if SubStr(textS, 1, 1) == "#"
        textS = SubStr(textS, 2, Length(textS) - 1)
    endif
    if Length(textS) <> 6
        return(fallbackI)
    endif
    colorI = 0
    for ii = 1 to 6
        digitI = Pos(SubStr(textS, ii, 1), "0123456789abcdef") - 1
        if digitI < 0
            return(fallbackI)
        endif
        colorI = colorI * 16 + digitI
    endfor
    return((colorI / 65536) + ((colorI / 256) mod 256) * 256 + (colorI mod 256) * 65536)
end

proc cbReadSettings()
    string iniS[255], macS[255], styleS[32]
    cbLightSquare = 0x00D2EEEE
    cbDarkSquare = 0x00569676
    cbLightTse = 7
    cbDarkTse = 3
    cbArtwork = 3 // 3 = Unicode, 2 = pixel art, 1 = outlines, 0 = characters
    cbUniFontName = "Segoe UI Symbol"
    cbUniError = ""
    macS = CurrMacroFilename()
    iniS = ""
    if macS <> ""
        iniS = SplitPath(macS, _DRIVE_ | _PATH_) + "chessreplay.ini"
    endif
    if iniS == "" or not FileExists(iniS)
        iniS = SearchPath("chessreplay.ini", Query(TSEPath), "mac")
    endif
    if iniS <> ""
        if FileExists(iniS)
            cbLightSquare = cbSquareColor(GetProfileStr("chessreplay", "lightSquareColor", "default", iniS), cbLightSquare)
            cbDarkSquare = cbSquareColor(GetProfileStr("chessreplay", "darkSquareColor", "default", iniS), cbDarkSquare)
            cbLightTse = Max(0, Min(15, GetProfileInt("chessreplay", "lightSquareTse", 7, iniS)))
            cbDarkTse = Max(0, Min(15, GetProfileInt("chessreplay", "darkSquareTse", 3, iniS)))
            styleS = GetProfileStr("chessreplay", "pieceStyle", "unicode", iniS)
            cbUniFontName = GetProfileStr("chessreplay", "unicodeFont", "Segoe UI Symbol", iniS)
            if EquiStr(styleS, "characters")
                cbArtwork = FALSE
            elseif EquiStr(styleS, "outlines")
                cbArtwork = 1
            elseif EquiStr(styleS, "artwork")
                cbArtwork = 2
            endif
        endif
    endif
end

// Original character mode, retained exactly as in version 1.
// The six-column cells have a different crest for each piece.
string proc cbCrest(integer pc)
    pc = cbKind(pc)
    if pc == 75
        return("  +   ")
    elseif pc == 81
        return(" * *  ")
    elseif pc == 82
        return(" |_|  ")
    elseif pc == 66
        return("  /   ")
    elseif pc == 78
        return(" /)   ")
    elseif pc == 80
        return("  o   ")
    endif
    return("      ")
end

string proc cbBody(integer pc)
    if pc == 46
        return("      ")
    endif
    return(" (" + Chr(pc) + ")  ")
end

// Original ASCII silhouettes. Each design is four rows of six columns.
// Chr(92) is used for the backslash so compiler string-escape settings
// cannot change the drawing. The six types have distinct crowns or heads.
string proc cbArt(integer pc, integer rowI, integer cellH, integer cellW)
    string artS[24], slashS[1], partS[8]
    slashS = Chr(92)
    pc = cbKind(pc)
    if pc == 75
        // King: cross, broad crown, stem, pedestal.
        artS = "  +   " + " /#" + slashS + "  " + "  #   " + " [==] "
    elseif pc == 81
        // Queen: three-point crown, curved shoulders, stem, pedestal.
        artS = " *^*  " + " " + slashS + "#/  " + "  #   " + " [==] "
    elseif pc == 82
        // Rook: crenellated tower and straight sides.
        artS = " |_|  " + " |#|  " + " |#|  " + " [==] "
    elseif pc == 66
        // Bishop: pointed mitre with a diagonal slit.
        artS = "  /" + slashS + "  " + " (/)  " + "  #   " + " [==] "
    elseif pc == 78
        // Knight: ears, eye and curved horse's neck.
        artS = "  /|  " + " /o|  " + " _/|  " + " [==] "
    elseif pc == 80
        // Pawn: round head and narrow stem.
        artS = "  ()  " + "  )(  " + "  ||  " + " [==] "
    else
        artS = "                        "
    endif
    // Compact displays retain the distinct two upper rows.
    // Three rows retain the pedestal; four display the full artwork.
    if cellH == 3 and rowI == 3
        rowI = 4
    endif
    partS = SubStr(artS, (rowI - 1) * 6 + 1, 6)
    if cellW == 8
        partS = " " + partS + " "
    endif
    return(partS)
end

// Pixel artwork: "." is transparent, "#" is outline, "O" is fill.
// Two pixel rows are paired into each TSE character cell using OEM half blocks.
// This provides an 8x8 pixel icon in an 8x4 character square, without Unicode.
string proc cbPixelMask8(integer pc)
    string maskS[64]
    pc = cbKind(pc)
    if pc == 75
        maskS = "...##..."
        maskS = maskS + "..####.."
        maskS = maskS + "...##..."
        maskS = maskS + ".##OO##."
        maskS = maskS + "..#OO#.."
        maskS = maskS + ".#OOOO#."
        maskS = maskS + ".######."
        maskS = maskS + "........"
    elseif pc == 81
        maskS = ".#.##.#."
        maskS = maskS + ".######."
        maskS = maskS + "..#OO#.."
        maskS = maskS + "...##..."
        maskS = maskS + "..#OO#.."
        maskS = maskS + ".#OOOO#."
        maskS = maskS + ".######."
        maskS = maskS + "........"
    elseif pc == 82
        maskS = ".##..##."
        maskS = maskS + ".######."
        maskS = maskS + "..#OO#.."
        maskS = maskS + "..#OO#.."
        maskS = maskS + "..#OO#.."
        maskS = maskS + ".#OOOO#."
        maskS = maskS + ".######."
        maskS = maskS + "........"
    elseif pc == 66
        maskS = "...##..."
        maskS = maskS + "..#O##.."
        maskS = maskS + "..##O#.."
        maskS = maskS + "...##..."
        maskS = maskS + "..#OO#.."
        maskS = maskS + ".#OOOO#."
        maskS = maskS + ".######."
        maskS = maskS + "........"
    elseif pc == 78
        maskS = "...##..."
        maskS = maskS + "..#O##.."
        maskS = maskS + ".#O#O#.."
        maskS = maskS + ".###O#.."
        maskS = maskS + "...#O#.."
        maskS = maskS + "..#OOO#."
        maskS = maskS + ".######."
        maskS = maskS + "........"
    elseif pc == 80
        maskS = "........"
        maskS = maskS + "...##..."
        maskS = maskS + "..#OO#.."
        maskS = maskS + "...##..."
        maskS = maskS + "..#OO#.."
        maskS = maskS + ".#OOOO#."
        maskS = maskS + ".######."
        maskS = maskS + "........"
    else
        maskS = ""
    endif
    return(maskS)
end

string proc cbPixelMask6(integer pc)
    string maskS[36]
    pc = cbKind(pc)
    if pc == 75
        maskS = "..##.."
        maskS = maskS + ".####."
        maskS = maskS + "..##.."
        maskS = maskS + ".#OO#."
        maskS = maskS + ".#OO#."
        maskS = maskS + "######"
    elseif pc == 81
        maskS = "#.##.#"
        maskS = maskS + ".####."
        maskS = maskS + ".#OO#."
        maskS = maskS + "..##.."
        maskS = maskS + ".#OO#."
        maskS = maskS + "######"
    elseif pc == 82
        maskS = "##..##"
        maskS = maskS + "######"
        maskS = maskS + ".#OO#."
        maskS = maskS + ".#OO#."
        maskS = maskS + ".#OO#."
        maskS = maskS + "######"
    elseif pc == 66
        maskS = "..##.."
        maskS = maskS + ".#O##."
        maskS = maskS + ".##O#."
        maskS = maskS + "..##.."
        maskS = maskS + ".#OO#."
        maskS = maskS + "######"
    elseif pc == 78
        maskS = "..##.."
        maskS = maskS + ".#O##."
        maskS = maskS + "#O#O#."
        maskS = maskS + "###O#."
        maskS = maskS + "..#OO#"
        maskS = maskS + "######"
    elseif pc == 80
        maskS = "......"
        maskS = maskS + "..##.."
        maskS = maskS + ".#OO#."
        maskS = maskS + "..##.."
        maskS = maskS + ".#OO#."
        maskS = maskS + "######"
    else
        maskS = ""
    endif
    return(maskS)
end

integer proc cbPixelColor(string pixelS, integer bg, integer outlineI, integer fillI)
    if pixelS == "#"
        return(outlineI)
    elseif pixelS == "O"
        return(fillI)
    endif
    return(bg)
end

proc cbPixelPiece(integer xx, integer yy, integer pc, integer bg, integer cellH, integer cellW)
    integer rowI, colI, topI, bottomI, topOffset, lowerOffset, outlineI, fillI
    string maskS[64], blankS[8]
    blankS = "      "
    if cellW == 8
        blankS = "        "
    endif
    // Paint the full square including empty areas and move highlights.
    for rowI = 1 to cellH
        PutStrXY(xx, yy + rowI - 1, blankS, bg * 16)
    endfor
    if pc == 46
        return()
    endif
    if cellW == 8
        maskS = cbPixelMask8(pc)
    else
        maskS = cbPixelMask6(pc)
    endif
    if Length(maskS) <> cellW * cellH * 2
        return()
    endif
    // White: black outline and bright white interior.
    // Black: black outline and dark grey interior.
    outlineI = 0
    fillI = 15
    if cbOwner(pc) == -1
        outlineI = 0
        fillI = 8
    endif
    for rowI = 1 to cellH
        topOffset = (rowI - 1) * cellW * 2
        lowerOffset = topOffset + cellW
        for colI = 1 to cellW
            topI = cbPixelColor(SubStr(maskS, topOffset + colI, 1), bg, outlineI, fillI)
            bottomI = cbPixelColor(SubStr(maskS, lowerOffset + colI, 1), bg, outlineI, fillI)
            if topI == bottomI
                if topI <> bg
                    PutOemStrXY(xx + colI - 1, yy + rowI - 1, Chr(219), bg * 16 + topI)
                endif
            elseif bottomI <= 7
                // Upper half block: top=foreground, bottom=background.
                PutOemStrXY(xx + colI - 1, yy + rowI - 1, Chr(223), bottomI * 16 + topI)
            else
                // Lower half block allows a bright lower pixel without
                // requesting a bright background (which may blink).
                PutOemStrXY(xx + colI - 1, yy + rowI - 1, Chr(220), topI * 16 + bottomI)
            endif
        endfor
    endfor
end

// --- Unicode chess figurines (one UTF-16 word per BMP chess glyph) -----------
integer proc cbUnicodeCode(integer pc)
    integer kindI, codeI
    kindI = cbKind(pc)
    codeI = 0
    if kindI == 75
        codeI = 0x2654
    elseif kindI == 81
        codeI = 0x2655
    elseif kindI == 82
        codeI = 0x2656
    elseif kindI == 66
        codeI = 0x2657
    elseif kindI == 78
        codeI = 0x2658
    elseif kindI == 80
        codeI = 0x2659
    endif
    if codeI <> 0 and cbOwner(pc) == -1
        codeI = codeI + 6
    endif
    return(codeI)
end

// RECT = four 32-bit integers. Use allocated SAL string storage as a
// 16-byte binary buffer; never pass the SAL length prefix to Windows.
proc cbUnicodeRect(integer rectPtr, integer leftI, integer topI, integer rightI, integer bottomI)
    PokeLong(rectPtr, leftI)
    PokeLong(AdjPtr(rectPtr, 4), topI)
    PokeLong(AdjPtr(rectPtr, 8), rightI)
    PokeLong(AdjPtr(rectPtr, 12), bottomI)
end

integer proc cbUnicodeTryFont(integer dcI, string faceS, integer heightI)
    integer fontI, oldFontI, codeI, glyphI, rcI, okI
    fontI = cbGdiFont(-heightI, 0, 0, 0, 400, 0, 0, 0, 1, 0, 0, 4, 0, faceS)
    if fontI == 0
        return(0)
    endif
    oldFontI = cbGdiSelect(dcI, fontI)
    if oldFontI == 0 or oldFontI == -1
        cbGdiDelete(fontI)
        return(0)
    endif
    okI = TRUE
    // Do not display missing-character boxes. Verify all twelve glyphs.
    for codeI = 0x2654 to 0x265f
        glyphI = 0
        rcI = cbGdiGlyphs(dcI, Addr(codeI), 1, Addr(glyphI), 1)
        if rcI <> 1 or (glyphI & 0xFFFF) == 0xFFFF
            okI = FALSE
            break
        endif
    endfor
    cbGdiSelect(dcI, oldFontI)
    if not okI
        cbGdiDelete(fontI)
        return(0)
    endif
    return(fontI)
end

proc cbUnicodeClose()
    integer shownI
    if cbUniWindow <> 0
        // Detach the bitmap before deleting the child or GDI image.
        shownI = cbWinSend(cbUniWindow, 0x0172, 0, 0) // STM_SETIMAGE
        cbWinDestroy(cbUniWindow)
        cbUniWindow = 0
        if shownI <> 0 and shownI <> cbUniBitmap
            cbGdiDelete(shownI)
        endif
    endif
    if cbUniBitmap <> 0
        cbGdiDelete(cbUniBitmap)
        cbUniBitmap = 0
    endif
    if cbUniFont <> 0
        cbGdiDelete(cbUniFont)
        cbUniFont = 0
    endif
    cbUniParent = 0
end

integer proc cbUnicodeOpen(integer xI, integer yI, integer cellW, integer cellH)
    integer cwI, chI, fontH, dcI, rectPtr, clientW, clientH
    string rectS[16]
    cbUnicodeClose()
    if not isGUI()
        cbUniError = "GUI TSE required"
        return(FALSE)
    endif
    cwI = 0
    chI = 0
    GetCharWidthHeight(cwI, chI)
    if cwI <= 0 or chI <= 0
        cbUniError = "No font metrics"
        return(FALSE)
    endif
    cbUniParent = GetWinHandle()
    if cbUniParent == 0
        cbUniError = "No GUI window"
        return(FALSE)
    endif
    // PopWinOpen border occupies one cell. Board begins at interior (4,3).
    cbUniX = (xI + 3) * cwI
    cbUniY = (yI + 2) * chI
    cbUniCellW = cellW * cwI
    cbUniCellH = cellH * chI
    rectS = "                " // Define all 16 bytes before taking the address.
    rectPtr = AdjPtr(Addr(rectS), 2)
    if not cbWinRect(cbUniParent, rectPtr)
        cbUniError = "No client rectangle"
        cbUnicodeClose()
        return(FALSE)
    endif
    clientW = PeekLong(AdjPtr(rectPtr, 8))
    clientH = PeekLong(AdjPtr(rectPtr, 12))
    if cbUniX < 0 or cbUniY < 0 or cbUniX + cbUniCellW * 8 > clientW or cbUniY + cbUniCellH * 8 > clientH
        cbUniError = "Board outside client"
        cbUnicodeClose()
        return(FALSE)
    endif
    dcI = cbWinDC(cbUniParent)
    if dcI == 0
        cbUniError = "No window DC"
        cbUnicodeClose()
        return(FALSE)
    endif
    fontH = Max(10, Min(cbUniCellW, cbUniCellH) - 4)
    cbUniFont = cbUnicodeTryFont(dcI, cbUniFontName, fontH)
    if cbUniFont == 0 and not EquiStr(cbUniFontName, "Segoe UI Symbol")
        cbUniFont = cbUnicodeTryFont(dcI, "Segoe UI Symbol", fontH)
    endif
    if cbUniFont == 0
        cbUniFont = cbUnicodeTryFont(dcI, "DejaVu Sans", fontH)
    endif
    cbWinReleaseDC(cbUniParent, dcI)
    if cbUniFont == 0
        cbUniError = "Chess font missing"
        cbUnicodeClose()
        return(FALSE)
    endif
    // WS_CHILD | SS_BITMAP | SS_CENTERIMAGE. Hidden until a bitmap exists.
    // STATIC has no tab stop and does not take keyboard focus on creation.
    cbUniWindow = cbWinCreate(0, "STATIC", "", 0x4000020E, cbUniX, cbUniY, cbUniCellW * 8, cbUniCellH * 8, cbUniParent, 0, 0, 0)
    if cbUniWindow == 0
        cbUniError = "Cannot open overlay"
        cbUnicodeClose()
        return(FALSE)
    endif
    return(TRUE)
end

integer proc cbUnicodeRender(integer ply, integer reversed)
    integer windowDC, memDC, bmpI, oldBmpI, oldFontI, rectPtr, rr, ff, fileI, rankI, sq, pc, codeI
    integer xx, yy, brushI, rgbI, fromI, toI, okI, shownI, resultI
    string rectS[16], stateS[255]
    if cbUniWindow == 0 or cbUniFont == 0
        return(FALSE)
    endif
    stateS = cbSnapshot(ply)
    cbBoard = SubStr(stateS, 1, 64)
    fromI = cbReadSquare(SubStr(stateS, 65, 2))
    toI = cbReadSquare(SubStr(stateS, 67, 2))
    windowDC = cbWinDC(cbUniParent)
    if windowDC == 0
        return(FALSE)
    endif
    memDC = cbGdiDC(windowDC)
    bmpI = cbGdiBitmap(windowDC, cbUniCellW * 8, cbUniCellH * 8)
    cbWinReleaseDC(cbUniParent, windowDC)
    if memDC == 0 or bmpI == 0
        if memDC <> 0
            cbGdiDeleteDC(memDC)
        endif
        if bmpI <> 0
            cbGdiDelete(bmpI)
        endif
        return(FALSE)
    endif
    oldBmpI = cbGdiSelect(memDC, bmpI)
    if oldBmpI == 0 or oldBmpI == -1
        cbGdiDeleteDC(memDC)
        cbGdiDelete(bmpI)
        return(FALSE)
    endif
    oldFontI = cbGdiSelect(memDC, cbUniFont)
    if oldFontI == 0 or oldFontI == -1
        cbGdiSelect(memDC, oldBmpI)
        cbGdiDeleteDC(memDC)
        cbGdiDelete(bmpI)
        return(FALSE)
    endif
    cbGdiBkMode(memDC, 1) // TRANSPARENT
    cbGdiTextColor(memDC, 0x00202020)
    rectS = "                " // Define all 16 bytes before taking the address.
    rectPtr = AdjPtr(Addr(rectS), 2)
    okI = TRUE
    for rr = 1 to 8
        rankI = 9 - rr
        if reversed
            rankI = rr
        endif
        for ff = 1 to 8
            fileI = ff
            if reversed
                fileI = 9 - ff
            endif
            sq = cbSquare(fileI, rankI)
            pc = cbAt(sq)
            // Configured light/dark square colors.
            rgbI = cbLightSquare
            if (fileI + rankI) mod 2 == 0
                rgbI = cbDarkSquare
            endif
            if sq == fromI
                rgbI = 0x0080C880
            elseif sq == toI
                rgbI = 0x005ACEEB
            endif
            xx = (ff - 1) * cbUniCellW
            yy = (rr - 1) * cbUniCellH
            cbUnicodeRect(rectPtr, xx, yy, xx + cbUniCellW, yy + cbUniCellH)
            brushI = cbGdiBrush(rgbI)
            if brushI == 0
                okI = FALSE
                break
            endif
            resultI = cbWinFill(memDC, rectPtr, brushI)
            cbGdiDelete(brushI)
            if resultI == 0
                okI = FALSE
                break
            endif
            codeI = cbUnicodeCode(pc)
            if codeI <> 0
                // DrawTextW receives a pointer to a UTF-16 code unit, not an
                // ANSI string. Center the glyph vertically and horizontally.
                resultI = cbWinDrawText(memDC, Addr(codeI), 1, rectPtr, 2085)
                if resultI == 0
                    okI = FALSE
                    break
                endif
            endif
        endfor
        if not okI
            break
        endif
    endfor
    // A bitmap must not remain selected in another DC while STATIC paints it.
    cbGdiSelect(memDC, oldFontI)
    cbGdiSelect(memDC, oldBmpI)
    cbGdiDeleteDC(memDC)
    if not okI
        cbGdiDelete(bmpI)
        return(FALSE)
    endif
    shownI = cbWinSend(cbUniWindow, 0x0172, 0, bmpI)
    // An ordinary compatible bitmap retains its handle; also handle a copy.
    if shownI <> 0 and shownI <> cbUniBitmap
        cbGdiDelete(shownI)
    endif
    if cbUniBitmap <> 0
        cbGdiDelete(cbUniBitmap)
    endif
    cbUniBitmap = bmpI
    if cbWinSend(cbUniWindow, 0x0173, 0, 0) == 0 // STM_GETIMAGE
        return(FALSE)
    endif
    cbWinShow(cbUniWindow, 4) // SW_SHOWNOACTIVATE
    cbWinInvalidate(cbUniWindow, 0, FALSE)
    cbWinUpdate(cbUniWindow)
    return(TRUE)
end

proc cbDraw(integer ply, integer reversed, integer cellH, integer cellW)
    integer rr, ff, fileI, rankI, sq, xx, yy, pc, bg, fg, baseA, textA, markA, fromI, toI, yEnd, rowI, panelI, ii
    string clearS[92], stateS[255], nextS[255], labelS[80], sideS[20], moveS[80]
    baseA = Color(White ON Blue)
    textA = Color(BRIGHT White ON Blue)
    markA = Color(BRIGHT Yellow ON Blue)
    // Clear just the interior, not the pop-up border.
    yEnd = 8 * cellH + 6
    panelI = 8 * cellW + 8
    clearS = ""
    for ii = 1 to 8 * cellW + 28
        clearS = clearS + " "
    endfor
    for yy = 1 to yEnd
        PutStrXY(1, yy, clearS, baseA)
    endfor
    stateS = cbSnapshot(ply)
    cbBoard = SubStr(stateS, 1, 64)
    fromI = cbReadSquare(SubStr(stateS, 65, 2))
    toI = cbReadSquare(SubStr(stateS, 67, 2))
    PutStrXY(4, 1, "TSE CHESS REPLAY   /   1.0.0.0.17", textA)
    if cbArtwork == 3
        PutStrXY(42, 1, "UNICODE CHESS", markA)
    elseif cbUniError <> ""
        PutStrXY(42, 1, "UNICODE FALLBACK", markA)
    elseif cbArtwork == 2 and cellH >= 3
        PutStrXY(42, 1, "PIXEL ARTWORK", markA)
    elseif cbArtwork
        PutStrXY(42, 1, "ASCII OUTLINES", markA)
    else
        PutStrXY(42, 1, "CHARACTERS", markA)
    endif
    for rr = 1 to 8
        rankI = 9 - rr
        if reversed
            rankI = rr
        endif
        yy = 3 + (rr - 1) * cellH
        PutStrXY(2, yy + 1, Str(rankI), textA)
        PutStrXY(8 * cellW + 5, yy + 1, Str(rankI), textA)
        for ff = 1 to 8
            fileI = ff
            if reversed
                fileI = 9 - ff
            endif
            sq = cbSquare(fileI, rankI)
            pc = cbAt(sq)
            // Default TSE colour table: grey light squares, cyan dark squares.
            // White pieces use bright blue/white; Black pieces use black.
            if (fileI + rankI) mod 2 == 0
                bg = cbDarkTse
                fg = 15
            else
                bg = cbLightTse
                fg = 9
            endif
            if cbOwner(pc) == -1
                fg = 0
            endif
            if sq == fromI
                bg = 2
                fg = 15
            elseif sq == toI
                bg = 6
                fg = 15
            endif
            if cbOwner(pc) == -1
                fg = 0
            endif
            baseA = bg * 16 + fg
            xx = 4 + (ff - 1) * cellW
            if cbArtwork >= 2 and cellH >= 3
                cbPixelPiece(xx, yy, pc, bg, cellH, cellW)
            elseif cbArtwork
                for rowI = 1 to cellH
                    PutStrXY(xx, yy + rowI - 1, cbArt(pc, rowI, cellH, cellW), baseA)
                endfor
            else
                PutStrXY(xx, yy, cbCrest(pc), baseA)
                PutStrXY(xx, yy + 1, cbBody(pc), baseA)
                if cellH == 3
                    labelS = "      "
                    if pc <> 46
                        labelS = " /__  "
                    endif
                    PutStrXY(xx, yy + 2, labelS, baseA)
                endif
            endif
        endfor
    endfor
    for ff = 1 to 8
        fileI = ff
        if reversed
            fileI = 9 - ff
        endif
        PutStrXY(3 + cellW / 2 + (ff - 1) * cellW, 3 + 8 * cellH, Chr(96 + fileI), textA)
    endfor

    PutStrXY(panelI, 3, "WHITE", markA)
    PutStrXY(panelI, 4, SubStr(cbWhite, 1, 20), textA)
    PutStrXY(panelI, 6, "BLACK", markA)
    PutStrXY(panelI, 7, SubStr(cbBlack, 1, 20), textA)
    PutStrXY(panelI, 9, "Position", markA)
    PutStrXY(panelI, 10, Str(ply) + " / " + Str(cbCount) + " plies", textA)
    if ply > 0
        moveS = SubStr(stateS, 69, 40)
        sideS = ". "
        if ply mod 2 == 0
            sideS = "... "
        endif
        PutStrXY(panelI, 12, "Last move", markA)
        PutStrXY(panelI, 13, SubStr(Str((ply + 1) / 2) + sideS + moveS, 1, 20), textA)
        PutStrXY(panelI, 14, cbName(fromI) + " -> " + cbName(toI), textA)
    else
        PutStrXY(panelI, 12, "Starting position", textA)
    endif
    if ply < cbCount
        nextS = cbSnapshot(ply + 1)
        // cbSnapshot only reads, it does not change cbBoard.
        PutStrXY(panelI, 16, "Next: " + SubStr(nextS, 69, 14), textA)
        if ply mod 2 == 0
            sideS = "White to move"
        else
            sideS = "Black to move"
        endif
        PutStrXY(panelI, 17, sideS, markA)
    else
        if cbError <> ""
            PutStrXY(panelI, 16, "Parsing stopped", markA)
        else
            PutStrXY(panelI, 16, "End of game", markA)
            PutStrXY(panelI, 17, cbResult, textA)
        endif
    endif
    if cbUniError <> ""
        PutStrXY(panelI, 19, "Unicode unavailable", markA)
        PutStrXY(panelI, 20, SubStr(cbUniError, 1, 20), textA)
    endif
    PutStrXY(4, 8 * cellH + 5, "Left/Right: step  Home/End: first/last  PgUp/PgDn: +/-10", textA)
    if cbArtwork == 3
        PutStrXY(4, 8 * cellH + 6, "F: flip  Esc/Q: close   Unicode chess   Green>Gold: move", textA)
    elseif cbArtwork == 2 and cellH >= 3
        PutStrXY(4, 8 * cellH + 6, "F: flip  Esc/Q: close   White vs black   Green>Gold: move", textA)
    elseif cbArtwork
        PutStrXY(4, 8 * cellH + 6, "F: flip  Esc/Q: close   White/blue vs black   Green>Gold: move", textA)
    else
        PutStrXY(4, 8 * cellH + 6, "F: flip  Esc/Q: close   UPPER=White  lower=Black   Green>Gold: move", textA)
    endif
end

proc cbViewer()
    integer xI, yI, heightI, widthI, cellH, cellW, ply, reversed, keyI, cursorI, closeI
    if Query(ScreenCols) < 78 or Query(ScreenRows) < 24
        Warn("chessreplay: enlarge TSE to at least 78 columns by 24 rows.")
        return()
    endif
    cellH = 2
    cellW = 6
    if Query(ScreenRows) >= 32
        cellH = 3
    endif
    if cbArtwork and Query(ScreenRows) >= 40 and Query(ScreenCols) >= 94
        cellH = 4
        cellW = 8
    endif
    heightI = cellH * 8 + 8
    widthI = cellW * 8 + 30
    xI = (Query(ScreenCols) - widthI) / 2 + 1
    yI = (Query(ScreenRows) - heightI) / 2 + 1
    if not PopWinOpen(xI, yI, xI + widthI - 1, yI + heightI - 1, 1, " Chess game viewer ", Color(BRIGHT White ON Blue))
        Warn("chessreplay: could not open board window.")
        return()
    endif
    cursorI = SetCursorOff()
    if cbArtwork == 3
        if not cbUnicodeOpen(xI, yI, cellW, cellH)
            cbArtwork = 2
        endif
    endif
    ply = 0
    reversed = FALSE
    closeI = FALSE
    while not closeI
        cbDraw(ply, reversed, cellH, cellW)
        if cbArtwork == 3
            if not cbUnicodeRender(ply, reversed)
                cbUniError = "GDI drawing failed"
                cbUnicodeClose()
                cbArtwork = 2
                cbDraw(ply, reversed, cellH, cellW)
            endif
        endif
        keyI = GetKey(_EQUATEENHANCED_KBD_)
        case keyI
            when <CursorRight>, <CursorDown>, <Spacebar>, <Enter>
                ply = Min(cbCount, ply + 1)
            when <CursorLeft>, <CursorUp>, <BackSpace>
                ply = Max(0, ply - 1)
            when <Home>
                ply = 0
            when <End>
                ply = cbCount
            when <PgUp>
                ply = Max(0, ply - 10)
            when <PgDn>
                ply = Min(cbCount, ply + 10)
            when <f>, <Shift f>
                reversed = not reversed
            when <Escape>, <q>, <Shift q>
                closeI = TRUE
        endcase
    endwhile
    cbUnicodeClose()
    PopWinClose()
    if cursorI
        SetCursorOn()
    endif
end

integer proc P606AskChessFile(string promptS, var string valueS, integer historyI)
    if historyI < 1 or historyI > 127
        Warn("chessreplay: cannot allocate input history.")
        return(FALSE)
    endif
    return(Ask(promptS, valueS, historyI))
end

// Source selection is local to this standalone package.
integer cbSourceChoice = 0
proc cbChooseSource(integer choiceI)
    cbSourceChoice = choiceI
end
menu cbSourceMenu()
    title = "Chess Replay: choose game input"
    "&W: Play basic locally installed opponent: I am White...", cbChooseSource(5), CloseAllBefore
    "&B: Play basic locally installed opponent: I am Black...", cbChooseSource(6), CloseAllBefore
    "&S: Play Stockfish: I am White...", cbChooseSource(7), CloseAllBefore
    "&T: Play Stockfish: I am Black...", cbChooseSource(8), CloseAllBefore
    "&P: Collection: choose by player...", cbChooseSource(4), CloseAllBefore
    "&E: Small example games...", cbChooseSource(1), CloseAllBefore
    "&F: Open a PGN or SAN file...", cbChooseSource(2), CloseAllBefore
    "&C: Replay the current buffer...", cbChooseSource(3), CloseAllBefore
end

// Browse the large imported collection by either White or Black player.
string proc cbCollectionGame(string rootS, integer originalI)
    string filterS[100] = ""
    string playerS[100] = ""
    string rowS[255], filenameS[255]
    integer historyI, sourceI, pickerI, acceptedI, countI
    historyI = GetFreeHistory("chessreplay:playerfilter")
    if historyI < 1 or historyI > 127
        Warn("chessreplay: cannot allocate player filter history.")
        return("")
    endif
    if NumHistoryItems(historyI) > 0
        filterS = GetHistoryStr(historyI, 1)
    endif
    if not P606AskChessFile("Player name filter (Carlsen, Fischer, Kasparov; blank = all):", filterS, historyI)
        return("")
    endif
    filterS = Trim(filterS)
    if filterS <> ""
        AddHistoryStr(filterS, historyI)
    endif
    sourceI = CreateTempBuffer()
    if not sourceI
        return("")
    endif
    if not InsertFile(QuotePath(rootS + "EXAMPLES\players_catalog.txt"), _DONT_PROMPT_)
        AbandonFile(sourceI)
        GotoBufferId(originalI)
        Warn("chessreplay: players catalog missing from EXAMPLES.")
        return("")
    endif
    pickerI = CreateTempBuffer()
    if not pickerI
        AbandonFile(sourceI)
        GotoBufferId(originalI)
        return("")
    endif
    countI = 0
    if filterS == ""
        AddLine("All players | All games", pickerI)
        countI = 1
    endif
    GotoBufferId(sourceI)
    BegFile()
    repeat
        rowS = GetText(1, 255)
        if rowS <> "" and (filterS == "" or StrFind(filterS, rowS, "i") > 0)
            if AddLine(rowS, pickerI)
                countI = countI + 1
            endif
        endif
    until not Down()
    GotoBufferId(pickerI)
    BegFile()
    acceptedI = FALSE
    if countI > 0
        acceptedI = List("Choose player (alphabetical): Enter/select Esc/cancel", 78)
        playerS = Trim(GetToken(GetText(1, 255), "|", 1))
    endif
    AbandonFile(pickerI)
    AbandonFile(sourceI)
    GotoBufferId(originalI)
    if countI == 0
        Warn("chessreplay: no players matched; try a shorter name.")
    endif
    if not acceptedI
        return("")
    endif
    if playerS == "All players"
        playerS = ""
    endif
    sourceI = CreateTempBuffer()
    if not sourceI
        return("")
    endif
    if not InsertFile(QuotePath(rootS + "EXAMPLES\games_catalog.txt"), _DONT_PROMPT_)
        AbandonFile(sourceI)
        GotoBufferId(originalI)
        Warn("chessreplay: games catalog missing from EXAMPLES.")
        return("")
    endif
    pickerI = CreateTempBuffer()
    if not pickerI
        AbandonFile(sourceI)
        GotoBufferId(originalI)
        return("")
    endif
    countI = 0
    GotoBufferId(sourceI)
    BegFile()
    repeat
        rowS = GetText(1, 255)
        if rowS <> "" and (playerS == "" or Trim(GetToken(rowS, "|", 2)) == playerS or Trim(GetToken(rowS, "|", 3)) == playerS)
            if AddLine(rowS, pickerI)
                countI = countI + 1
            endif
        endif
    until not Down()
    GotoBufferId(pickerI)
    BegFile()
    acceptedI = FALSE
    filenameS = ""
    if countI > 0
        acceptedI = List("Choose game: White | Black | date | event (" + Str(countI) + ")", 100)
        filenameS = Trim(GetToken(GetText(1, 255), "|", 1))
    endif
    AbandonFile(pickerI)
    AbandonFile(sourceI)
    GotoBufferId(originalI)
    if not acceptedI or filenameS == ""
        return("")
    endif
    return(rootS + "EXAMPLES\" + filenameS)
end

integer proc cbPickInput(integer originalI)
    string rootS[255] = SplitPath(CurrMacroFilename(), _DRIVE_|_PATH_)
    string filenameS[255] = ""
    string extensionS[16], patternS[255]
    integer listI, acceptedI, handleI, passI, inputI, historyI
    cbSourceChoice = 0
    cbSourceMenu()
    if cbSourceChoice == 0
        return(0)
    endif
    if cbSourceChoice >= 5 and cbSourceChoice <= 8
        filenameS = rootS + "chessplay.exe"
        if not FileExists(filenameS)
            Warn("chessreplay: run build.bat to build the computer opponent.")
            return(0)
        endif
        patternS = "white"
        if cbSourceChoice == 6 or cbSourceChoice == 8
            patternS = "black"
        endif
        if cbSourceChoice >= 7
            patternS = patternS + " stockfish"
        endif
        Dos(QuotePath(filenameS) + " " + patternS, _DONT_PROMPT_)
        return(0)
    endif
    if cbSourceChoice == 3
        return(originalI)
    endif
    if cbSourceChoice == 1
        listI = CreateTempBuffer()
        if not listI
            Warn("chessreplay: cannot allocate example picker.")
            return(0)
        endif
        GotoBufferId(listI)
        for passI = 1 to 2
            patternS = rootS + "EXAMPLES\*.pgn"
            if passI == 2
                patternS = rootS + "EXAMPLES\*.san"
            endif
            handleI = FindFirstFile(patternS, -1)
            if handleI <> -1
                repeat
                    if not (FFAttribute() & _DIRECTORY_)
                        AddLine(FFName(), listI)
                    endif
                until not FindNextFile(handleI, -1)
                FindFileClose(handleI)
            endif
        endfor
        BegFile()
        if NumLines() == 0 or CurrLineLen() == 0
            AbandonFile(listI)
            GotoBufferId(originalI)
            Warn("chessreplay: no PGN/SAN samples found in EXAMPLES.")
            return(0)
        endif
        acceptedI = List("Chess examples: Enter/select, Esc/cancel", 65)
        filenameS = Trim(GetText(1, 255))
        AbandonFile(listI)
        GotoBufferId(originalI)
        if not acceptedI or filenameS == ""
            return(0)
        endif
        filenameS = rootS + "EXAMPLES\" + filenameS
    elseif cbSourceChoice == 4
        filenameS = cbCollectionGame(rootS, originalI)
        if filenameS == ""
            return(0)
        endif
    else
        historyI = GetFreeHistory("chessreplay:sourcefile")
        if historyI <= 0
            Warn("chessreplay: cannot allocate file history.")
            return(0)
        endif
        if NumHistoryItems(historyI) > 0
            filenameS = GetHistoryStr(historyI, 1)
        endif
        if not P606AskChessFile("PGN/SAN game filename:", filenameS, historyI)
            return(0)
        endif
        filenameS = Trim(filenameS)
        if filenameS <> ""
            if NumHistoryItems(historyI) == 0
                AddHistoryStr(filenameS, historyI)
            elseif GetHistoryStr(historyI, 1) <> filenameS
                AddHistoryStr(filenameS, historyI)
            endif
        endif
    endif
    extensionS = Lower(SplitPath(filenameS, _EXT_))
    if extensionS <> ".pgn" and extensionS <> ".san"
        Warn("chessreplay: select a .pgn or .san text file.")
        return(0)
    endif
    if not FileExists(filenameS)
        Warn("chessreplay: game file not found: ", filenameS)
        return(0)
    endif
    inputI = CreateTempBuffer()
    if not inputI
        Warn("chessreplay: cannot allocate game input buffer.")
        return(0)
    endif
    GotoBufferId(inputI)
    if not InsertFile(QuotePath(filenameS), _DONT_PROMPT_)
        AbandonFile(inputI)
        GotoBufferId(originalI)
        Warn("chessreplay: cannot read selected game file.")
        return(0)
    endif
    BegFile()
    return(inputI)
end

proc Main()
    integer sourceId, originalId
    originalId = GetBufferId()
    sourceId = cbPickInput(originalId)
    if sourceId == 0
        GotoBufferId(originalId)
        return()
    endif
    cbInit()
    cbReadSettings()
    cbHist = CreateTempBuffer()
    if cbHist == 0
        Warn("chessreplay: cannot allocate a temporary buffer.")
        if sourceId <> originalId
            AbandonFile(sourceId)
        endif
        GotoBufferId(originalId)
        return()
    endif
    cbSave("Start")
    cbFirst = CurrLine()
    GotoBufferId(sourceId)
    PushPosition()
    if not cbDone
        cbParse()
    endif
    PopPosition()
    if cbError <> ""
        Warn("chessreplay: ", cbError, "  Valid moves: ", cbCount)
    endif
    if cbCount > 0
        cbViewer()
    elseif cbError == ""
        Warn("chessreplay: no moves found; open a PGN or SAN file first.")
    endif
    GotoBufferId(sourceId)
    AbandonFile(cbHist)
    cbHist = 0
    if sourceId <> originalId
        AbandonFile(sourceId)
    endif
    GotoBufferId(originalId)
    UpdateDisplay()
end
