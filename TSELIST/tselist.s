// TSELIST 1.0.0.0.14 - original SAL implementation
// Source preview only: compile with SC32 before use.
integer commandI, foregroundI, backgroundI, exitAllI, footerI, selectForegroundI, selectBackgroundI
integer highlightI, highlightForegroundI, highlightBackgroundI
integer pathHistI, findHistI, hexDefaultI, rowsI
string iniS[255], maskS[255], searchS[255], selectedEntryS[255]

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

proc ChooseCommand(integer actionI)
    commandI = actionI
    PushKey(<Enter>)
end

keydef ViewerKeys
    <x> ChooseCommand(1)
    <t> ChooseCommand(2)
    <h> ChooseCommand(3)
    <b> ChooseCommand(4)
    <a> ChooseCommand(5)
    <f> ChooseCommand(6)
    <Shift f> ChooseCommand(7)
    <Ctrl l> ChooseCommand(8)
    <Alt h> ChooseCommand(17)
    <g> ChooseCommand(9)
    <e> ChooseCommand(10)
    <F5> ChooseCommand(11)
    <F1> ChooseCommand(12)
    <Alt x> ChooseCommand(13)
    <RightBtn> PushKey(<Escape>)
end

keydef DirectoryKeys
    <Alt p> ChooseCommand(14)
    <Alt CursorUp> ChooseCommand(15)
    <Alt B> ChooseCommand(15)
    <F1> ChooseCommand(12)
    <Alt x> ChooseCommand(13)
    <RightBtn> PushKey(<Escape>)
end

// Recolor only visible characters, never the temporary buffer or original file.
proc PaintSearchMatches()
    integer yI, widthI, lengthI, posI, startI, readI
    string screenS[255] = ''
    if not highlightI or searchS == ''
        return()
    endif
    widthI = Min(255, Query(PopWinCols) - 2)
    lengthI = Length(searchS)
    if widthI < lengthI or Query(PopWinRows) < 3
        return()
    endif
    for yI = 2 to Query(PopWinRows) - 1
        readI = GetStrXY(2, yI, screenS, widthI)
        startI = 1
        while startI <= readI - lengthI + 1
            posI = StrFind(searchS, screenS, 'i', startI)
            if not posI or posI + lengthI - 1 > readI
                break
            endif
            PutAttrXY(posI + 1, yI, highlightBackgroundI * 16 + highlightForegroundI, lengthI)
            startI = posI + lengthI
        endwhile
    endfor
end

proc ViewerStartup()
    Unhook(ViewerStartup)
    Enable(ViewerKeys)
    Hook(_BEFORE_GETKEY_, PaintSearchMatches)
    ListFooter('{F1} Help {X} Toggle {T} Text {H} Hex {B} Bin {A} ASCII {F} Find {Alt H} Hilite {Esc} Back')
end

proc DirectoryStartup()
    Unhook(DirectoryStartup)
    Enable(DirectoryKeys)
    ListFooter('{F1} Help {Enter} Open {Alt P} Path {Alt CursorUp} Parent {Esc} Exit')
end

integer proc ColorList(string titleS, integer kindI)
    integer oldTextI, oldSelectI, oldHelpI, resultI
    oldTextI = Query(MenuTextAttr)
    oldSelectI = Query(MenuSelectAttr)
    oldHelpI = Query(HelpTextAttr)
    Set(MenuTextAttr, backgroundI * 16 + foregroundI)
    Set(MenuSelectAttr, selectBackgroundI * 16 + selectForegroundI)
    Set(HelpTextAttr, backgroundI * 16 + footerI)
    commandI = 0
    if kindI == 1
        Hook(_LIST_STARTUP_, ViewerStartup)
    elseif kindI == 2
        Hook(_LIST_STARTUP_, DirectoryStartup)
    endif
    resultI = List(titleS, 78)
    if kindI == 1
        Unhook(PaintSearchMatches)
        Disable(ViewerKeys)
    elseif kindI == 2
        Disable(DirectoryKeys)
    endif
    Set(MenuTextAttr, oldTextI)
    Set(MenuSelectAttr, oldSelectI)
    Set(HelpTextAttr, oldHelpI)
    return(resultI)
end

integer proc KeyboardMenu(integer viewerI)
    integer oldI, helpI, resultI
    oldI = GetBufferId()
    helpI = CreateBuffer('TSELIST keyboard assignments')
    if not helpI
        return(0)
    endif
    resultI = 0
    if viewerI
        AddLine('01  X        Toggle text / hexadecimal')
        AddLine('02  T        Text display')
        AddLine('03  H        Hexadecimal display')
        AddLine('04  B        Binary display')
        AddLine('05  A        ASCII decimal display')
        AddLine('06  F        Find forward')
        AddLine('07  SHIFT F  Find backward')
        AddLine('08  CTRL L   Repeat search')
        AddLine('17  ALT H    Toggle search highlighting')
        AddLine('09  G        Go to displayed line')
        AddLine('10  E        Edit original file')
        AddLine('11  F5       Refresh view')
        AddLine('13  ALT X    Exit TSELIST')
    else
        AddLine('00  Enter     Open selected entry')
        AddLine('14  Alt P     Change path or wildcard')
        AddLine('15  Alt CursorUp / Alt B  Parent directory')
        AddLine('13  Alt X     Exit TSELIST')
    endif
    AddLine('00  Up/Down   Move one line')
    AddLine('00  PgUp/PgDn Move one page')
    AddLine('00  Esc       Return')
    BegFile()
    if ColorList('TSELIST - Keyboard assignments (Enter executes)', 0)
        resultI = Val(GetText(1, 2))
    endif
    AbandonFile(helpI)
    GotoBufferId(oldI)
    return(resultI)
end

string proc Bits(integer valueI)
    string resultS[8] = ''
    integer jI
    for jI = 1 to 8
        resultS = Chr(48 + (valueI & 1)) + resultS
        valueI = valueI / 2
    endfor
    return(resultS)
end

proc ViewFile(string nameS, integer hexI)
    integer hI, bI, nI, iI, offsetI, doneI, keyI, foundI, modeI, oldModeI, savedLineI, countI, directionI, refreshI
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
    modeI = hexI
    savedLineI = 1
    directionI = 0
    repeat
        EmptyBuffer()
        fSeek(hI, 0, _SEEK_BEGIN_)
        if modeI
            countI = 16
            if modeI == 2
                countI = 6
            endif
            offsetI = 0
            repeat
                nI = fRead(hI, bytesS, countI)
                if nI > 0
                    lineS = HexN(offsetI, 8) + '  '
                    asciiS = ''
                    for iI = 1 to countI
                        if iI <= nI
                            keyI = Asc(SubStr(bytesS, iI, 1))
                            if modeI == 2
                                lineS = lineS + Bits(keyI) + ' '
                            elseif modeI == 3
                                lineS = lineS + Str(keyI) + ' '
                            else
                                lineS = lineS + HexN(keyI, 2) + ' '
                            endif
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
            if modeI == 2
                titleS = 'BINARY: ' + nameS
            elseif modeI == 3
                titleS = 'ASCII DECIMAL: ' + nameS
            endif
        else
            if not fReadFile(hI)
                Warn('Text read failed; try hex mode')
            endif
            titleS = 'TEXT: ' + nameS
        endif
        BegFile()
        GotoLine(savedLineI)
        repeat
            refreshI = FALSE
            if not ColorList(titleS, 1)
                doneI = TRUE
                break
            endif
            if commandI == 0 or commandI == 12
                commandI = KeyboardMenu(TRUE)
            endif
            oldModeI = modeI
            savedLineI = CurrLine()
            case commandI
                when 1
                    modeI = not modeI
                when 2
                    modeI = 0
                when 3
                    modeI = 1
                when 4
                    modeI = 2
                when 5
                    modeI = 3
                when 6, 7, 8
                    if commandI <> 8
                        directionI = commandI == 7
                        if not Ask('Find:', searchS, findHistI)
                            searchS = ''
                        endif
                    endif
                    if searchS <> ''
                        if directionI
                            foundI = lFind(searchS, 'bi')
                        else
                            foundI = lFind(searchS, 'i')
                        endif
                        if not foundI
                            Warn('Not found')
                        endif
                    endif
                when 17
                    highlightI = not highlightI
                when 9
                    optsS = Str(CurrLine())
                    if Ask('Displayed line number:', optsS)
                        GotoLine(Val(optsS))
                    endif
                when 10
                    doneI = 2
                when 11
                    refreshI = TRUE
                when 13
                    exitAllI = TRUE
                    doneI = TRUE
            endcase
            if oldModeI <> modeI or refreshI
                if oldModeI and modeI and oldModeI <> modeI
                    if oldModeI == 2
                        savedLineI = (savedLineI - 1) * 6 / 16 + 1
                    elseif modeI == 2
                        savedLineI = (savedLineI - 1) * 16 / 6 + 1
                    endif
                endif
                break
            endif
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
    exitAllI = FALSE
    originalI = GetBufferId()
    iniS = Query(LoadDir) + 'mac\tselist.ini'
    foregroundI = GetProfileInt('Colors', 'foreground', 0, iniS)
    backgroundI = GetProfileInt('Colors', 'background', 15, iniS)
    footerI = GetProfileInt('Colors', 'footerforeground', 0, iniS)
    if footerI < 0 or footerI > 15
        footerI = 0
    endif
    if foregroundI < 0 or foregroundI > 15
        foregroundI = 0
    endif
    if backgroundI < 0 or backgroundI > 15
        backgroundI = 15
    endif
    selectForegroundI = GetProfileInt('Colors', 'selectedforeground', 0, iniS)
    selectBackgroundI = GetProfileInt('Colors', 'selectedbackground', 11, iniS)
    if selectForegroundI < 0 or selectForegroundI > 15
        selectForegroundI = 0
    endif
    if selectBackgroundI < 0 or selectBackgroundI > 15
        selectBackgroundI = 11
    endif
    highlightI = GetProfileInt('Search', 'highlight', 1, iniS)
    highlightForegroundI = GetProfileInt('Search', 'highlightforeground', 12, iniS)
    highlightBackgroundI = GetProfileInt('Search', 'highlightbackground', 14, iniS)
    if highlightForegroundI < 0 or highlightForegroundI > 15
        highlightForegroundI = 12
    endif
    if highlightBackgroundI < 0 or highlightBackgroundI > 15
        highlightBackgroundI = 14
    endif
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
                        AddLine(FFName() + ' [D]')
                    endif
                until not FindNextFile(handleI, _DIRECTORY_)
                FindFileClose(handleI)
            endif
            handleI = FindFirstFile(maskS, _NORMAL_ | _READONLY_ | _ARCHIVE_)
            if handleI <> -1
                repeat
                    if not FFisDir()
                        AddLine(FFName() + ' [F]')
                    endif
                until not FindNextFile(handleI, _NORMAL_ | _READONLY_ | _ARCHIVE_)
                FindFileClose(handleI)
            endif
            BegFile()
            entryS = ''
            repeat
                selectedEntryS = ''
                if ColorList('TSELIST: ' + maskS, 2)
                    if commandI == 13
                        exitAllI = TRUE
                        break
                    endif
                    if commandI == 16
                        entryS = selectedEntryS
                    elseif commandI == 0
                        entryS = GetText(1, 255)
                    else
                        entryS = ''
                    endif
                    if commandI == 12
                        commandI = KeyboardMenu(FALSE)
                        if commandI == 13
                            exitAllI = TRUE
                            break
                        endif
                        entryS = ''
                        if commandI == 14 or commandI == 15
                            break
                        endif
                    else
                        break
                    endif
                else
                    break
                endif
            until exitAllI
            AbandonFile(listI)
            GotoBufferId(originalI)
            if commandI == 15
                maskS = ExpandPath(pathS + '..\') + '*.*'
            elseif commandI == 14
                nameS = maskS
                if Ask('TSELIST - path or wildcard:', nameS, pathHistI)
                    maskS = nameS
                endif
            elseif Length(entryS) >= 4 and SubStr(entryS, Length(entryS) - 3, 4) == ' [D]'
                nameS = SubStr(entryS, 1, Length(entryS) - 4)
                maskS = ExpandPath(pathS + nameS + '\') + '*.*'
            elseif Length(entryS) >= 4 and SubStr(entryS, Length(entryS) - 3, 4) == ' [F]'
                nameS = pathS + SubStr(entryS, 1, Length(entryS) - 4)
                ViewFile(nameS, hexI)
            else
                doneI = TRUE
            endif
        endif
    until doneI or exitAllI
end
