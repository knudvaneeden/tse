// TSELIST 1.0.0.0.4 - original SAL implementation
// Source preview only: compile with SC32 before use.
integer pathHistI, findHistI, hexDefaultI, rowsI
string iniS[255], maskS[255], searchS[255]

string proc HexN(integer nI, integer widthI)
    string resultS[16], digitsS[16] = '0123456789ABCDEF'
    resultS = ''
    repeat
        resultS = SubStr(digitsS, (nI & 15) + 1, 1) + resultS
        nI = nI / 16
        widthI = widthI - 1
    until widthI <= 0
    return(resultS)
end

proc ViewFile(string nameS, integer hexI)
    integer hI, bI, nI, iI, offsetI, doneI, keyI, foundI
    string bytesS[16] = ''
    string lineS[255], asciiS[16], optsS[8], titleS[255]
    hI = fOpen(nameS, _OPEN_READONLY_)
    if hI == -1
        Warn('Cannot open: ', nameS)
        return()
    endif
    bI = CreateBuffer('TSELIST viewer')
    if not bI
        fClose(hI)
        return()
    endif
    doneI = FALSE
    repeat
        EmptyBuffer()
        fSeek(hI, 0, _SEEK_BEGIN_)
        if hexI
            offsetI = 0
            repeat
                nI = fRead(hI, bytesS, 16)
                if nI > 0
                    lineS = HexN(offsetI, 8) + '  '
                    asciiS = ''
                    for iI = 1 to 16
                        if iI <= nI
                            keyI = Asc(SubStr(bytesS, iI, 1))
                            lineS = lineS + HexN(keyI, 2) + ' '
                            if keyI >= 32 and keyI <= 126
                                asciiS = asciiS + Chr(keyI)
                            else
                                asciiS = asciiS + '.'
                            endif
                        else
                            lineS = lineS + '   '
                        endif
                    endfor
                    AddLine(lineS + ' ' + asciiS)
                    offsetI = offsetI + nI
                endif
            until nI <= 0 or offsetI >= rowsI * 16
            titleS = 'HEX: ' + nameS
        else
            if not fReadFile(hI)
                Warn('Text read failed; try hex mode')
            endif
            titleS = 'TEXT: ' + nameS
        endif
        BegFile()
        repeat
            // Native List supplies scrolling and mouse selection.
            if not List(titleS, 78)
                doneI = TRUE
                break
            endif
            // Enter opens a command prompt without modifying the source.
            optsS = ''
            if not Ask('X toggle | F find | B back find | E edit | Q return', optsS)
                doneI = TRUE
                break
            endif
            case Lower(optsS)
                when 'x'
                    hexI = not hexI
                    break
                when 'f', 'b'
                    if Ask('Find:', searchS, findHistI)
                        if Lower(optsS) == 'b'
                            foundI = lFind(searchS, 'bi')
                        else
                            foundI = lFind(searchS, 'i')
                        endif
                        if not foundI
                            Warn('Not found')
                        endif
                    endif
                when 'e'
                    doneI = 2
                    break
                when 'q'
                    doneI = TRUE
                    break
            endcase
        until doneI
    until doneI
    fClose(hI)
    AbandonFile(bI)
    if doneI == 2
        EditFile(nameS)
    endif
end

proc Main()
    integer originalI, listI, handleI, doneI, hexI
    string pathS[255], entryS[255], nameS[255], argS[255]
    originalI = GetBufferId()
    iniS = Query(LoadDir) + 'mac\tselist.ini'
    rowsI = GetProfileInt('Display', 'maxhexrows', 65536, iniS)
    if rowsI < 1 or rowsI > 1000000
        rowsI = 65536
    endif
    hexDefaultI = GetProfileInt('Display', 'hexdefault', 0, iniS)
    if not pathHistI
        pathHistI = GetFreeHistory('tselist.path')
        findHistI = GetFreeHistory('tselist.find')
    endif
    searchS = ''
    argS = Query(MacroCmdLine)
    hexI = hexDefaultI
    if Lower(SubStr(argS, 1, 5)) == '/hex '
        hexI = TRUE
        argS = SubStr(argS, 6, 250)
    endif
    if Length(argS) > 0 and not StrFind('*', argS) and not StrFind('?', argS) and FileExists(argS)
        ViewFile(ExpandPath(argS), hexI)
        return()
    endif
    maskS = argS
    if maskS == ''
        maskS = '*.*'
    endif
    doneI = FALSE
    repeat
        if not StrFind('*', maskS) and not StrFind('?', maskS) and FileExists(maskS)
            ViewFile(ExpandPath(maskS), hexI)
            maskS = SplitPath(ExpandPath(maskS), _DRIVE_ | _PATH_) + '*.*'
        else
            if SubStr(maskS, Length(maskS), 1) == '\'
                maskS = maskS + '*.*'
            endif
            pathS = SplitPath(ExpandPath(maskS), _DRIVE_ | _PATH_)
            listI = CreateBuffer('TSELIST directory')
            if not listI
                break
            endif
            handleI = FindFirstFile(pathS + '*.*', _DIRECTORY_)
            if handleI <> -1
                repeat
                    if FFisDir() and FFName() <> '.'
                        AddLine('[D] ' + FFName())
                    endif
                until not FindNextFile(handleI, _DIRECTORY_)
                FindFileClose(handleI)
            endif
            handleI = FindFirstFile(maskS, _NORMAL_ | _READONLY_ | _ARCHIVE_)
            if handleI <> -1
                repeat
                    if not FFisDir()
                        AddLine('[F] ' + FFName())
                    endif
                until not FindNextFile(handleI, _NORMAL_ | _READONLY_ | _ARCHIVE_)
                FindFileClose(handleI)
            endif
            BegFile()
            entryS = ''
            AddLine('[P] Change path or wildcard')
            BegFile()
            if List('TSELIST: ' + maskS, 78)
                entryS = GetText(1, 255)
            endif
            AbandonFile(listI)
            GotoBufferId(originalI)
            if SubStr(entryS, 1, 4) == '[P] '
                nameS = maskS
                if Ask('TSELIST - path or wildcard:', nameS, pathHistI)
                    maskS = nameS
                endif
            elseif SubStr(entryS, 1, 4) == '[D] '
                nameS = SubStr(entryS, 5, 251)
                maskS = ExpandPath(pathS + nameS + '\') + '*.*'
            elseif SubStr(entryS, 1, 4) == '[F] '
                nameS = pathS + SubStr(entryS, 5, 251)
                ViewFile(nameS, hexI)
            else
                doneI = TRUE
            endif
        endif
    until doneI
end
