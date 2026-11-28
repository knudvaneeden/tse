// SEARCHHELPTSE 1.0.0.0.8 - GPT-6 (OpenAI)
// Search disk files and browse highlighted, clickable results.
string GSPattern[255] = ""
string GSOptions[40] = ""
integer GIResults = 0
integer GIMap = 0
integer GICount = 0
integer GIMissing = 0
integer GIHasResults = FALSE
integer GIViewerActive = FALSE
integer GIHighlightActive = FALSE
integer GISavedRow = 4
integer GIFirstRow = 4

string proc FNResolveFile(string suppliedS)
    string candidateS[255] = ""
    string macroDirectoryS[255] = ""
    // Resolve each entry independently. An explicit path is tried first.
    // For a bare name, prefer the macro directory to the current directory.
    if SplitPath(suppliedS, _DRIVE_ | _PATH_) <> ""
        if FileExists(suppliedS)
            return(ExpandPath(suppliedS))
        endif
        if SplitPath(suppliedS, _DRIVE_) <> "" or SubStr(suppliedS, 1, 1) == Chr(92) or SubStr(suppliedS, 1, 1) == "/"
            return("")
        endif
    endif
    macroDirectoryS = SplitPath(CurrMacroFilename(), _DRIVE_ | _PATH_)
    candidateS = macroDirectoryS + suppliedS
    if FileExists(candidateS)
        return(ExpandPath(candidateS))
    endif
    if FileExists(suppliedS)
        return(ExpandPath(suppliedS))
    endif
    return("")
end

proc PROCSearchFile(string filenameS)
    integer sourceI = 0
    integer lineI = 0
    integer columnI = 0
    integer previousI = GetBufferId()
    string previewS[255] = ""
    string foundS[255] = ""
    string prefixS[255] = ""
    string optionsS[40] = GSOptions + "g"
    if not FileExists(filenameS)
        GIMissing = GIMissing + 1
        GotoBufferId(previousI)
        return()
    endif
    sourceI = CreateTempBuffer()
    if sourceI == 0
        return()
    endif
    BufferType(_HIDDEN_)
    if LoadBuffer(filenameS)
        BegFile()
        while Find(GSPattern, optionsS)
            lineI = CurrLine()
            columnI = CurrPos()
            foundS = SubStr(GetFoundText(), 1, 80)
            prefixS = SplitPath(filenameS, _NAME_ | _EXT_) + " (" + Str(lineI) + "," + Str(columnI) + "): ["
            previewS = GetText(1, 255 - Length(prefixS) - Length(foundS) - 3)
            GotoBufferId(GIResults)
            EndFile()
            AddLine(prefixS + foundS + "] " + previewS)
            GotoBufferId(GIMap)
            EndFile()
            AddLine(filenameS + "|" + Str(lineI) + "|" + Str(columnI))
            GICount = GICount + 1
            GotoBufferId(sourceI)
            optionsS = GSOptions + "+"
        endwhile
    else
        GIMissing = GIMissing + 1
    endif
    GotoBufferId(sourceI)
    AbandonFile()
    GotoBufferId(previousI)
end

// Display-only coloring; stored result rows and navigation mapping stay intact.
proc PROCDrawResultLine(integer cursorI)
    string fullS[255] = ""
    string visibleS[255] = ""
    string runS[255] = ""
    integer offsetI = CurrXoffset() + 1
    integer openI = 0
    integer closeI = 0
    integer commaI = 0
    integer columnI = 0
    integer previewStartI = 0
    integer previewEndI = 0
    integer iI = 0
    integer posI = 0
    integer oldAttrI = Query(Attr)
    integer desiredI = Query(TextAttr)
    integer runAttrI = -1
    if GetBufferId() <> GIResults
        return()
    endif
    fullS = GetText(1, 255)
    visibleS = GetText(offsetI, Query(WindowCols))
    if CurrLine() >= GIFirstRow and CurrLine() < GIFirstRow + GICount
        for iI = 1 to Length(fullS) - 3
            if SubStr(fullS, iI, 4) == "): ["
                openI = iI + 3
            endif
        endfor
        if openI > 0
            for iI = openI + 1 to Length(fullS)
                if SubStr(fullS, iI, 1) == "]"
                    closeI = iI
                    break
                endif
            endfor
        endif
        // The displayed preview starts after "] ". Its original match
        // begins at the column recorded by Find() in the result prefix.
        if closeI > openI
            for iI = 1 to openI - 3
                if SubStr(fullS, iI, 1) == ","
                    commaI = iI
                endif
            endfor
            if commaI > 0
                columnI = Val(SubStr(fullS, commaI + 1,
                                    openI - commaI - 4))
                if columnI > 0
                    previewStartI = closeI + 1 + columnI
                    previewEndI = previewStartI + closeI - openI - 2
                endif
            endif
        endif
    endif
    for iI = 1 to Length(visibleS)
        posI = offsetI + iI - 1
        desiredI = Query(TextAttr)
        if (closeI > openI and posI > openI and posI < closeI) or
           (previewStartI > 0 and posI >= previewStartI and
            posI <= previewEndI)
            desiredI = Query(HiLiteAttr)
        elseif cursorI and (openI == 0 or posI <= openI)
            desiredI = Query(CursorAttr)
        endif
        if desiredI <> runAttrI
            if Length(runS) > 0
                Set(Attr, runAttrI)
                PutStr(runS)
            endif
            runS = ""
            runAttrI = desiredI
        endif
        runS = runS + SubStr(visibleS, iI, 1)
    endfor
    if Length(runS) > 0
        Set(Attr, runAttrI)
        PutStr(runS)
    endif
    Set(Attr, Query(TextAttr))
    ClrEol()
    Set(Attr, oldAttrI)
end

proc PROCDisplayBegin()
end
proc PROCDisplayEnd()
end
proc PROCFoundHighlight()
    HiLiteFoundText()
end
proc PROCStartHighlight()
    if not GIHighlightActive and GetBufferId() == GIResults
        HookDisplay(PROCDrawResultLine, PROCDisplayBegin,
                    PROCDisplayEnd, PROCFoundHighlight)
        GIHighlightActive = TRUE
    endif
end
proc PROCStopHighlight()
    if GIHighlightActive
        UnHookDisplay()
        GIHighlightActive = FALSE
    endif
end

forward proc PROCResultEnter()
forward proc PROCResultClick()
forward proc PROCResultExit()
forward proc PROCReturnResults()
keydef SearchResultKeys
    <Enter> PROCResultEnter()
    <LeftBtn> PROCResultClick()
    <RightBtn> PROCResultExit()
    <Escape> PROCResultExit()
end
keydef SearchSourceKeys
    <CtrlAltShift H> PROCReturnResults()
    <RightBtn> PROCReturnResults()
    <Escape> PROCResultExit()
end

proc PROCOpenSelected()
    string mapS[255] = ""
    string filenameS[255] = ""
    integer separatorI = 0
    integer lineI = 0
    integer columnI = 0
    if GetBufferId() <> GIResults or CurrLine() < GIFirstRow or
       CurrLine() >= GIFirstRow + GICount
        return()
    endif
    GISavedRow = CurrLine()
    GotoBufferId(GIMap)
    GotoLine(GISavedRow - GIFirstRow + 1)
    mapS = GetText(1, 255)
    separatorI = Pos("|", mapS)
    if separatorI <= 0
        GotoBufferId(GIResults)
        return()
    endif
    filenameS = SubStr(mapS, 1, separatorI - 1)
    mapS = SubStr(mapS, separatorI + 1, 255)
    separatorI = Pos("|", mapS)
    if separatorI <= 0
        GotoBufferId(GIResults)
        return()
    endif
    lineI = Val(SubStr(mapS, 1, separatorI - 1))
    columnI = Val(SubStr(mapS, separatorI + 1, 255))
    PROCStopHighlight()
    GotoBufferId(GIResults)
    if not EditFile(filenameS, _DONT_PROMPT_)
        PROCStartHighlight()
        Warn("SEARCHHELPTSE: Cannot open " + filenameS)
        return()
    endif
    GotoLine(lineI)
    GotoColumn(columnI)
    Disable(SearchResultKeys)
    Enable(SearchSourceKeys)
end
proc PROCResultEnter()
    if GetBufferId() == GIResults
        PROCOpenSelected()
    else
        ChainCmd()
    endif
end
proc PROCResultClick()
    if GetBufferId() == GIResults
        MouseMarking(_INCLUSIVE_)
        PROCOpenSelected()
    else
        ChainCmd()
    endif
end
proc PROCReturnResults()
    if GIViewerActive and GIHasResults
        PROCStopHighlight()
        if GotoBufferId(GIResults)
            GotoLine(GISavedRow)
            Disable(SearchSourceKeys)
            Enable(SearchResultKeys)
            UpdateDisplay(_DEFAULT_)
            PROCStartHighlight()
        endif
    endif
end
proc PROCResultExit()
    if GIViewerActive
        EndProcess()
    endif
end
public proc PROCShowResults()
    integer previousI = GetBufferId()
    if not GIHasResults
        Warn("SEARCHHELPTSE: No previous search results are available.")
        return()
    endif
    if GIViewerActive
        PROCReturnResults()
        return()
    endif
    GotoBufferId(GIResults)
    GotoLine(GISavedRow)
    GIViewerActive = TRUE
    Enable(SearchResultKeys)
    UpdateDisplay(_DEFAULT_)
    PROCStartHighlight()
    Process()
    PROCStopHighlight()
    Disable(SearchResultKeys)
    Disable(SearchSourceKeys)
    GIViewerActive = FALSE
    GotoBufferId(previousI)
end

<CtrlAltShift H> PROCShowResults()

proc Main()
    string locationsS[255] = ""
    string filenameS[255] = ""
    string resolvedS[255] = ""
    integer separatorI = 0
    integer originalI = GetBufferId()
    integer silentI = FALSE
    if GIHasResults and Lower(Trim(Query(MacroCmdLine))) <> "new"
        PROCShowResults()
        return()
    endif
    silentI = Lower(GetProfileStr("searchhelptse", "silent", "false", "searchhelptse.ini")) == "true"
    GSPattern = GetProfileStr("searchhelptse", "searchstring", "", "searchhelptse.ini")
    GSOptions = GetProfileStr("searchhelptse", "searchoptions", "ix", "searchhelptse.ini")
    locationsS = GetProfileStr("searchhelptse", "searchlocations", "tsehelp.si", "searchhelptse.ini")
    if not silentI
        Warn("SEARCHHELPTSE 1.0.0.0.8 (GPT-6): search help files; Enter opens a selected hit.")
    endif
    if not Ask("Search string:", GSPattern, _EDIT_HISTORY_)
        return()
    endif
    if not Ask("Search options (e.g. ix):", GSOptions, _EDIT_HISTORY_)
        return()
    endif
    if not Ask("Files to search (semicolon separated):", locationsS, _EDIT_HISTORY_)
        return()
    endif
    if GSPattern == "" or locationsS == ""
        Warn("Enter a search string and at least one file.")
        return()
    endif
    GSOptions = Lower(GSOptions)
    if Pos("a", GSOptions) or Pos("b", GSOptions) or Pos("g", GSOptions) or Pos("l", GSOptions) or Pos("v", GSOptions) or Pos("c", GSOptions) or Pos("+", GSOptions)
        Warn("Use only forward single-file search options such as i, x or w.")
        return()
    endif
    if GIHasResults
        GotoBufferId(GIMap)
        AbandonFile()
        GotoBufferId(GIResults)
        AbandonFile()
        GotoBufferId(originalI)
        GIHasResults = FALSE
    endif
    GIResults = CreateBuffer("[SEARCHHELPTSE results]", _NORMAL_)
    if GIResults == 0
        Warn("Could not create a results buffer.")
        return()
    endif
    GIMap = CreateTempBuffer()
    if GIMap == 0
        GotoBufferId(GIResults)
        AbandonFile()
        GotoBufferId(originalI)
        Warn("Could not create a selection buffer.")
        return()
    endif
    GotoBufferId(GIResults)
    AddLine("SEARCHHELPTSE 1.0.0.0.8 | " + GSPattern + " | " + GSOptions)
    AddLine("Enter/Left click: open | Right click/Escape: exit")
    AddLine("From a source: Ctrl+Alt+Shift+H or right click returns")
    GIFirstRow = NumLines() + 1
    GISavedRow = GIFirstRow
    GICount = 0
    GIMissing = 0
    while locationsS <> ""
        separatorI = Pos(";", locationsS)
        if separatorI == 0
            filenameS = Trim(locationsS)
            locationsS = ""
        else
            filenameS = Trim(SubStr(locationsS, 1, separatorI - 1))
            locationsS = SubStr(locationsS, separatorI + 1, 255)
        endif
        if filenameS <> ""
            resolvedS = FNResolveFile(filenameS)
            if resolvedS == ""
                GotoBufferId(GIMap)
                AbandonFile()
                GotoBufferId(GIResults)
                AbandonFile()
                GotoBufferId(originalI)
                Warn("SEARCHHELPTSE: File not found: " + filenameS)
                return()
            endif
            PROCSearchFile(resolvedS)
        endif
    endwhile
    if GICount == 0
        GotoBufferId(GIResults)
        EndFile()
        AddLine("No matches found.")
    endif
    GIHasResults = TRUE
    GotoBufferId(originalI)
    PROCShowResults()
end
