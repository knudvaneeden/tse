// GREPZIPREPLACE - recursive TSE search, including nested archives
// Version : 1.0.0.0.7
// Date    : 2026-12-07
// LLM     : OpenAI Codex

string searchSpecS[255] = ""
string expressionS[255] = ""
string searchOptionsS[20] = "ix"
string searchHiddenS[10] = "no"
string searchArchivesS[10] = "yes"
string findOptionsS[24] = ""
string helperS[255] = ""
string manifestS[255] = ""
string iniS[255] = ""
string commandS[255] = ""
integer resultBufferI = 0
integer resultMapBufferI = 0
integer manifestBufferI = 0
integer originalBufferI = 0
integer matchCountI = 0
integer fileCountI = 0
integer firstResultLineI = 0
integer helperEnumeratedCountI = 0
integer helperManifestCountI = 0
integer helperErrorCountI = 0
integer showFileNamesB = TRUE
integer iniWarningCountI = 0
string iniWarningsS[255] = ""
string helperFirstErrorS[255] = ""
integer createLogB = TRUE
integer logHandleI = -1
string logPathS[255] = ""
string logDirectoryS[255] = ""
integer resultHighlightActiveB = FALSE
integer resultViewActiveB = FALSE
integer savedResultRowI = 0
integer searchStartTicksI = 0
integer searchElapsedTicksI = 0

string proc FNElapsedText(integer ticksI)
    integer hoursI = ticksI / 360000
    integer minutesI = (ticksI / 6000) mod 60
    integer secondsI = (ticksI / 100) mod 60
    integer hundredthsI = ticksI mod 100
    return(Format(hoursI:2:'0', ":", minutesI:2:'0', ":",
                  secondsI:2:'0', ".", hundredthsI:2:'0'))
end

string proc FNLogStamp()
    integer monthI = 0
    integer dayI = 0
    integer yearI = 0
    integer dayOfWeekI = 0
    integer hourI = 0
    integer minuteI = 0
    integer secondI = 0
    integer hundredthI = 0

    GetDate(monthI, dayI, yearI, dayOfWeekI)
    GetTime(hourI, minuteI, secondI, hundredthI)
    return(Format(yearI:4:'0', monthI:2:'0', dayI:2:'0',
                  hourI:2:'0', minuteI:2:'0', secondI:2:'0'))
end

proc PROCLog(integer sourceLineI, string levelS, string messageS)
    string stampS[14] = ""
    string prefixS[100] = ""
    if (logHandleI <> -1)
        stampS = FNLogStamp()
        prefixS = Format(SubStr(stampS,1,4), "-", SubStr(stampS,5,2), "-",
                         SubStr(stampS,7,2), " ", SubStr(stampS,9,2), ":",
                         SubStr(stampS,11,2), ":", SubStr(stampS,13,2),
                         " grepzipreplace.s:", sourceLineI, ":1 ", levelS, " ")
        fWrite(logHandleI, prefixS)
        fWrite(logHandleI, messageS + Chr(13) + Chr(10))
    endif
end

string proc FNDirectoryWithSlash(string directoryS)
    integer lengthI = Length(directoryS)

    if (lengthI and (directoryS[lengthI] <> Chr(92)) and
        (directoryS[lengthI] <> "/"))
        return(directoryS + Chr(92))
    endif
    return(directoryS)
end

integer proc FNTryOpenLog(string directoryS, string fileNameS)
    logPathS = FNDirectoryWithSlash(directoryS) + fileNameS
    logHandleI = fCreate(logPathS)
    return(logHandleI <> -1)
end

proc PROCOpenLog()
    string macroDirectoryS[255] = ""
    string requestedDirectoryS[255] = ""
    string fileNameS[40] = ""

    logHandleI = -1
    logPathS = ""
    if (not createLogB)
        return()
    endif
    macroDirectoryS = SplitPath(CurrMacroFilename(), _DRIVE_|_PATH_)
    fileNameS = "grepzipreplace_" + FNLogStamp() + ".log"

    if (Length(logDirectoryS))
        requestedDirectoryS = logDirectoryS
        if (not (((Length(requestedDirectoryS) >= 2) and
                  (requestedDirectoryS[2] == ":")) or
                 ((Length(requestedDirectoryS) >= 2) and
                  (requestedDirectoryS[1] == Chr(92)) and
                  (requestedDirectoryS[2] == Chr(92)))))
            requestedDirectoryS = macroDirectoryS + requestedDirectoryS
        endif
        if (FNTryOpenLog(requestedDirectoryS, fileNameS))
            return()
        endif
    endif
    if (FNTryOpenLog(macroDirectoryS, fileNameS))
        return()
    endif
    if (FNTryOpenLog(CurrDir(), fileNameS))
        return()
    endif
    Warn(Format("GREPZIPREPLACE could not create its log in the configured, macro, ",
                "or current directory."))
    logPathS = ""
end

proc PROCCloseLog()
    if (logHandleI <> -1)
        fClose(logHandleI)
        logHandleI = -1
    endif
end

proc PROCAddIniWarning(integer lineI, string warningS)
    string entryS[255] = ""

    iniWarningCountI = iniWarningCountI + 1
    entryS = Format("Line ", lineI, ": ", warningS)
    if (Length(iniWarningsS) + Length(entryS) < 220)
        if (Length(iniWarningsS))
            iniWarningsS = iniWarningsS + " | "
        endif
        iniWarningsS = iniWarningsS + entryS
    endif
end

// Ask() does not update every custom named history reliably. Explicitly
// promote an accepted value while retaining all older history entries.
proc PROCPromoteHistory(string valueS, integer historyI)
    if ((historyI > 0) and Length(valueS))
        if (NumHistoryItems(historyI) == 0)
            AddHistoryStr(valueS, historyI)
        elseif (GetHistoryStr(historyI, 1) <> valueS)
            AddHistoryStr(valueS, historyI)
        endif
    endif
end

// Results-only syntax highlighting, aligned with GREPZIPREPLACETSE. The text
// between "[" and "]" is the actual text found by TSE, not the query.
proc PROCDrawResultLine(integer isCursorLineB)
    string fullTextS[255] = ""
    string visibleS[255] = ""
    string runS[255] = ""
    integer horizontalI = CurrXoffset() + 1
    integer openI = 0
    integer closeI = 0
    integer commaI = 0
    integer columnI = 0
    integer previewStartI = 0
    integer previewEndI = 0
    integer indexI = 0
    integer positionI = 0
    integer oldAttrI = Query(Attr)
    integer wantedAttrI = Query(TextAttr)
    integer runAttrI = -1

    if ((GetBufferId() <> resultBufferI) or (not resultBufferI))
        return()
    endif
    fullTextS = GetText(1, 255)
    visibleS = GetText(horizontalI, Query(WindowCols))
    if ((CurrLine() >= firstResultLineI) and
        (CurrLine() < firstResultLineI + matchCountI))
        for indexI = 1 to Length(fullTextS) - 3
            if (SubStr(fullTextS, indexI, 4) == "): [")
                openI = indexI + 3
            endif
        endfor
        if (openI)
            for indexI = openI + 1 to Length(fullTextS)
                if (SubStr(fullTextS, indexI, 1) == "]")
                    closeI = indexI
                    break
                endif
            endfor
        endif
        // The preview starts after "] ".  Use the result's recorded column
        // to color the corresponding occurrence in the source text.
        if (closeI > openI)
            for indexI = 1 to openI - 3
                if (SubStr(fullTextS, indexI, 1) == ",")
                    commaI = indexI
                endif
            endfor
            if (commaI > 0)
                columnI = Val(SubStr(fullTextS, commaI + 1,
                                    openI - commaI - 4))
                if (columnI > 0)
                    previewStartI = closeI + 1 + columnI
                    previewEndI = previewStartI + closeI - openI - 2
                endif
            endif
        endif
    endif
    for indexI = 1 to Length(visibleS)
        positionI = horizontalI + indexI - 1
        wantedAttrI = Query(TextAttr)
        if (((closeI > openI) and (positionI > openI) and
             (positionI < closeI)) or
            ((previewStartI > 0) and (positionI >= previewStartI) and
             (positionI <= previewEndI)))
            wantedAttrI = Query(HiLiteAttr)
        elseif (isCursorLineB and
                ((not openI) or (positionI <= openI)))
            wantedAttrI = Query(CursorAttr)
        endif
        if (runAttrI <> wantedAttrI)
            if (Length(runS))
                Set(Attr, runAttrI)
                PutStr(runS)
            endif
            runS = ""
            runAttrI = wantedAttrI
        endif
        runS = runS + SubStr(visibleS, indexI, 1)
    endfor
    if (Length(runS))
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
proc PROCHighlightNativeFound()
    HiLiteFoundText()
end

proc PROCStartResultHighlight()
    if ((not resultHighlightActiveB) and
        (GetBufferId() == resultBufferI))
        HookDisplay(PROCDrawResultLine, PROCDisplayBegin,
                    PROCDisplayEnd, PROCHighlightNativeFound)
        resultHighlightActiveB = TRUE
    endif
end

proc PROCStopResultHighlight()
    if (resultHighlightActiveB)
        UnHookDisplay()
        resultHighlightActiveB = FALSE
    endif
end

proc PROCAddResult(string diskNameS, string displayNameS, integer lineI,
                   integer columnI, string textS, string foundTextS)
    string outputS[255] = ""
    outputS = Format(displayNameS, "(", lineI, ",", columnI, "): [",
                     foundTextS, "] ", textS)
    AddLine(outputS, resultBufferI)
    AddLine(Format(diskNameS, Chr(9), lineI, Chr(9), columnI),
            resultMapBufferI)
    matchCountI = matchCountI + 1
end

proc PROCSearchOneFile(string diskNameS, string displayNameS)
    integer sourceBufferI = 0
    integer foundI = FALSE
    string lineS[255] = ""
    string foundTextS[255] = ""

    sourceBufferI = EditBuffer(diskNameS, _SYSTEM_)
    if (sourceBufferI)
        BegFile()
        foundI = lFind(expressionS, findOptionsS)
        while (foundI)
            lineS = GetText(1, CurrLineLen())
            foundTextS = GetFoundText()
            PROCAddResult(diskNameS, displayNameS, CurrLine(), CurrCol(),
                          lineS, foundTextS)
            PROCLog(302, "INFO", Format(displayNameS, "(", CurrLine(), ",", CurrCol(),
                           "): ", lineS))
            foundI = lRepeatFind()
        endwhile
        AbandonFile(sourceBufferI)
    endif
end

forward proc PROCResultEnter()
forward proc PROCResultLeftClick()
forward proc PROCGoToResults()
forward proc PROCExitResults()

keydef GREPZIPREPLACEResultKeys
    <Enter> PROCResultEnter()
    <LeftBtn> PROCResultLeftClick()
    <RightBtn> PROCGoToResults()
    <Escape> PROCExitResults()
end

keydef GREPZIPREPLACESourceKeys
    <CtrlAlt G> PROCGoToResults()
    <RightBtn> PROCGoToResults()
    <Escape> PROCExitResults()
end

proc PROCOpenResult()
    integer mapLineI = 0
    integer firstTabI = 0
    integer secondTabI = 0
    integer targetLineI = 0
    integer targetColumnI = 0
    string mapS[255] = ""
    string remainderS[255] = ""
    string diskNameS[255] = ""

    if ((GetBufferId() <> resultBufferI) or
        (CurrLine() < firstResultLineI) or
        (CurrLine() >= firstResultLineI + matchCountI))
        return()
    endif
    savedResultRowI = CurrLine()
    mapLineI = CurrLine() - firstResultLineI + 1
    GotoBufferId(resultMapBufferI)
    GotoLine(mapLineI)
    mapS = GetText(1, CurrLineLen())
    firstTabI = Pos(Chr(9), mapS)
    if (firstTabI <= 1)
        GotoBufferId(resultBufferI)
        return()
    endif
    diskNameS = SubStr(mapS, 1, firstTabI - 1)
    remainderS = SubStr(mapS, firstTabI + 1,
                         Length(mapS) - firstTabI)
    secondTabI = Pos(Chr(9), remainderS)
    if (secondTabI <= 1)
        GotoBufferId(resultBufferI)
        return()
    endif
    targetLineI = Val(SubStr(remainderS, 1, secondTabI - 1))
    targetColumnI = Val(SubStr(remainderS, secondTabI + 1,
                                Length(remainderS) - secondTabI))
    PROCStopResultHighlight()
    if (EditFile(diskNameS, _DONT_PROMPT_))
        GotoLine(targetLineI)
        GotoColumn(targetColumnI)
        Disable(GREPZIPREPLACEResultKeys)
        Enable(GREPZIPREPLACESourceKeys)
        UpdateDisplay(_DEFAULT_)
    else
        GotoBufferId(resultBufferI)
        PROCStartResultHighlight()
        Warn("The selected result file is no longer available.")
    endif
end

proc PROCResultEnter()
    if (GetBufferId() == resultBufferI)
        PROCOpenResult()
    else
        ChainCmd()
    endif
end

proc PROCResultLeftClick()
    if (GetBufferId() == resultBufferI)
        MouseMarking(_INCLUSIVE_)
        PROCOpenResult()
    else
        ChainCmd()
    endif
end

proc PROCGoToResults()
    if (resultViewActiveB and resultBufferI)
        PROCStopResultHighlight()
        if (GotoBufferId(resultBufferI))
            if (savedResultRowI >= 1)
                GotoLine(savedResultRowI)
            endif
            Disable(GREPZIPREPLACESourceKeys)
            Enable(GREPZIPREPLACEResultKeys)
            UpdateDisplay(_DEFAULT_)
            PROCStartResultHighlight()
        endif
    else
        Warn("No GREPZIPREPLACE results are available.")
    endif
end

proc PROCExitResults()
    if (resultViewActiveB)
        EndProcess()
    endif
end

proc PROCViewResults()
    resultViewActiveB = TRUE
    savedResultRowI = firstResultLineI
    Enable(GREPZIPREPLACEResultKeys)
    Process()
    PROCStopResultHighlight()
    Disable(GREPZIPREPLACEResultKeys)
    Disable(GREPZIPREPLACESourceKeys)
    resultViewActiveB = FALSE
end

proc PROCParseHelperStats(string statsLineS)
    string remainderS[255] = ""
    integer separatorI = 0

    remainderS = SubStr(statsLineS, 8, Length(statsLineS) - 7)
    separatorI = Pos("|", remainderS)
    if (separatorI)
        helperEnumeratedCountI = Val(SubStr(remainderS, 1, separatorI - 1))
        remainderS = SubStr(remainderS, separatorI + 1,
                            Length(remainderS) - separatorI)
        separatorI = Pos("|", remainderS)
        if (separatorI)
            helperManifestCountI = Val(SubStr(remainderS, 1, separatorI - 1))
            remainderS = SubStr(remainderS, separatorI + 1,
                                Length(remainderS) - separatorI)
            separatorI = Pos("|", remainderS)
            if (separatorI)
                helperErrorCountI = Val(SubStr(remainderS, 1, separatorI - 1))
                helperFirstErrorS = SubStr(remainderS, separatorI + 1,
                                            Length(remainderS) - separatorI)
            endif
        endif
    endif
end

proc PROCSearchManifest()
    string manifestLineS[255] = ""
    string diskNameS[255] = ""
    string displayNameS[255] = ""
    integer separatorI = 0
    integer manifestLineI = 1
    integer manifestLinesI = 0

    manifestBufferI = EditBuffer(manifestS, _SYSTEM_)
    if (manifestBufferI)
        manifestLinesI = NumLines()
        while (manifestLineI <= manifestLinesI)
            GotoBufferId(manifestBufferI)
            GotoLine(manifestLineI)
            manifestLineS = GetText(1, CurrLineLen())
            separatorI = Pos(Chr(9), manifestLineS)
            if (SubStr(manifestLineS, 1, 7) == "#STATS=")
                PROCParseHelperStats(manifestLineS)
            elseif ((separatorI > 1) and
                    (SubStr(manifestLineS, 1, 6) <> "#WORK="))
                diskNameS = SubStr(manifestLineS, 1, separatorI - 1)
                displayNameS = SubStr(manifestLineS, separatorI + 1,
                                      Length(manifestLineS) - separatorI)
                if (showFileNamesB)
                    GotoBufferId(originalBufferI)
                    Message(displayNameS)
                    UpdateDisplay(_DEFAULT_)
                endif
                fileCountI = fileCountI + 1
                PROCSearchOneFile(diskNameS, displayNameS)
            endif
            manifestLineI = manifestLineI + 1
        endwhile
        GotoBufferId(manifestBufferI)
        AbandonFile(manifestBufferI)
    endif
end

proc PROCBuildNames()
    string macroNameS[255] = ""

    macroNameS = CurrMacroFilename()
    helperS = SplitPath(macroNameS, _DRIVE_|_PATH_) + "grepzipreplace_helper.ps1"
    iniS = SplitPath(macroNameS, _DRIVE_|_PATH_) + "grepzipreplace.ini"
    manifestS = GetEnvStr("TEMP") + "\\grepzipreplace_manifest.txt"
end

integer proc FNManifestHasCurrentStats()
    integer checkBufferI = 0
    integer checkLineI = 0
    integer firstLineI = 0
    integer foundB = FALSE
    string checkLineS[255] = ""

    checkBufferI = EditBuffer(manifestS, _SYSTEM_)
    if (checkBufferI)
        checkLineI = NumLines()
        firstLineI = checkLineI - 4
        if (firstLineI < 1)
            firstLineI = 1
        endif
        while ((checkLineI >= firstLineI) and (not foundB))
            GotoLine(checkLineI)
            checkLineS = GetText(1, CurrLineLen())
            if (SubStr(checkLineS, 1, 7) == "#STATS=")
                foundB = TRUE
            endif
            checkLineI = checkLineI - 1
        endwhile
        GotoBufferId(checkBufferI)
        AbandonFile(checkBufferI)
        GotoBufferId(originalBufferI)
    endif
    return(foundB)
end

proc PROCLoadIniDefaults()
    integer iniBufferI = 0
    integer lineI = 1
    integer linesI = 0
    integer separatorI = 0
    string lineS[255] = ""
    string keyS[40] = ""
    string valueS[255] = ""
    string sectionS[40] = ""
    integer seenSevenZipB = FALSE
    integer seenRarB = FALSE
    integer seenSearchStringB = FALSE
    integer seenSearchOptionsB = FALSE
    integer seenTopDirectoriesB = FALSE
    integer seenShowFileNamesB = FALSE
    integer seenSearchArchivesB = FALSE
    integer seenSearchHiddenB = FALSE
    integer seenCreateLogB = FALSE
    integer seenLogDirectoryB = FALSE

    iniWarningCountI = 0
    iniWarningsS = ""

    if (not FileExists(iniS))
        return()
    endif

    iniBufferI = EditBuffer(iniS, _SYSTEM_)
    if (not iniBufferI)
        return()
    endif

    linesI = NumLines()
    while (lineI <= linesI)
        GotoBufferId(iniBufferI)
        GotoLine(lineI)
        lineS = GetText(1, CurrLineLen())
        if ((Length(lineS) > 1) and (lineS[1] == "[") and
            (lineS[Length(lineS)] == "]"))
            sectionS = Lower(SubStr(lineS, 2, Length(lineS) - 2))
            if ((sectionS <> "archivetools") and
                (sectionS <> "searchdefaults") and
                (sectionS <> "logging") and
                (sectionS <> "replacementdefaults"))
                PROCAddIniWarning(lineI, Format("unknown section [",
                                                sectionS, "]"))
            endif
        elseif (Length(lineS) and (lineS[1] <> ";") and
                (sectionS <> "replacementdefaults"))
            separatorI = Pos("=", lineS)
            if (not separatorI)
                PROCAddIniWarning(lineI, "missing '='")
            elseif (separatorI == 1)
                PROCAddIniWarning(lineI, "empty parameter name")
            else
                keyS = Lower(SubStr(lineS, 1, separatorI - 1))
                valueS = ""
                if (separatorI < Length(lineS))
                    valueS = SubStr(lineS, separatorI + 1,
                                     Length(lineS) - separatorI)
                endif
                if (keyS == "sevenzipexecutable")
                    if (sectionS <> "archivetools")
                        PROCAddIniWarning(lineI,
                            "SevenZipExecutable is outside [ArchiveTools]")
                    elseif (seenSevenZipB)
                        PROCAddIniWarning(lineI,
                                          "duplicate SevenZipExecutable")
                    else
                        seenSevenZipB = TRUE
                    endif
                elseif (keyS == "rarexecutable")
                    if (sectionS <> "archivetools")
                        PROCAddIniWarning(lineI,
                            "RarExecutable is outside [ArchiveTools]")
                    elseif (seenRarB)
                        PROCAddIniWarning(lineI, "duplicate RarExecutable")
                    else
                        seenRarB = TRUE
                    endif
                elseif (keyS == "searchstring")
                    if (sectionS <> "searchdefaults")
                        PROCAddIniWarning(lineI,
                            "searchstring is outside [SearchDefaults]")
                    elseif (seenSearchStringB)
                        PROCAddIniWarning(lineI, "duplicate searchstring")
                    elseif (Length(valueS))
                        expressionS = valueS
                    endif
                    if (sectionS == "searchdefaults")
                        seenSearchStringB = TRUE
                    endif
                elseif (keyS == "searchoptions")
                    if (sectionS <> "searchdefaults")
                        PROCAddIniWarning(lineI,
                            "searchoptions is outside [SearchDefaults]")
                    elseif (seenSearchOptionsB)
                        PROCAddIniWarning(lineI, "duplicate searchoptions")
                    elseif (Length(valueS))
                        searchOptionsS = valueS
                    endif
                    if (sectionS == "searchdefaults")
                        seenSearchOptionsB = TRUE
                    endif
                elseif (keyS == "topdirectories")
                    if (sectionS <> "searchdefaults")
                        PROCAddIniWarning(lineI,
                            "topdirectories is outside [SearchDefaults]")
                    elseif (seenTopDirectoriesB)
                        PROCAddIniWarning(lineI, "duplicate topdirectories")
                    elseif (Length(valueS))
                        searchSpecS = valueS
                    endif
                    if (sectionS == "searchdefaults")
                        seenTopDirectoriesB = TRUE
                    endif
                elseif (keyS == "showfilenames")
                    if (sectionS <> "searchdefaults")
                        PROCAddIniWarning(lineI,
                            "showfilenames is outside [SearchDefaults]")
                    elseif (seenShowFileNamesB)
                        PROCAddIniWarning(lineI, "duplicate showfilenames")
                    else
                        valueS = Lower(valueS)
                        if ((valueS == "true") or (valueS == "yes") or
                            (valueS == "1") or (valueS == "on"))
                            showFileNamesB = TRUE
                        elseif ((valueS == "false") or (valueS == "no") or
                                (valueS == "0") or (valueS == "off") or
                                (not Length(valueS)))
                            showFileNamesB = FALSE
                        else
                            PROCAddIniWarning(lineI,
                                              "invalid showfilenames value")
                        endif
                    endif
                    if (sectionS == "searchdefaults")
                        seenShowFileNamesB = TRUE
                    endif
                elseif (keyS == "searcharchives")
                    if (sectionS <> "searchdefaults")
                        PROCAddIniWarning(lineI,
                            "searcharchives is outside [SearchDefaults]")
                    elseif (seenSearchArchivesB)
                        PROCAddIniWarning(lineI, "duplicate searcharchives")
                    else
                        valueS = Lower(valueS)
                        if ((valueS == "yes") or (valueS == "y") or
                            (valueS == "true") or (valueS == "1") or
                            (valueS == "on"))
                            searchArchivesS = "yes"
                        elseif ((valueS == "no") or (valueS == "n") or
                                (valueS == "false") or (valueS == "0") or
                                (valueS == "off"))
                            searchArchivesS = "no"
                        else
                            PROCAddIniWarning(lineI,
                                              "invalid searcharchives value")
                        endif
                    endif
                    if (sectionS == "searchdefaults")
                        seenSearchArchivesB = TRUE
                    endif
                elseif (keyS == "searchhidden")
                    if (sectionS <> "searchdefaults")
                        PROCAddIniWarning(lineI,
                            "searchhidden is outside [SearchDefaults]")
                    elseif (seenSearchHiddenB)
                        PROCAddIniWarning(lineI, "duplicate searchhidden")
                    else
                        valueS = Lower(valueS)
                        if ((valueS == "yes") or (valueS == "no"))
                            searchHiddenS = valueS
                        else
                            PROCAddIniWarning(lineI, "invalid searchhidden value")
                        endif
                    endif
                    if (sectionS == "searchdefaults")
                        seenSearchHiddenB = TRUE
                    endif
                elseif (keyS == "createlog")
                    if (sectionS <> "logging")
                        PROCAddIniWarning(lineI,
                            "CreateLog is outside [Logging]")
                    elseif (seenCreateLogB)
                        PROCAddIniWarning(lineI, "duplicate CreateLog")
                    else
                        valueS = Lower(valueS)
                        if ((valueS == "true") or (valueS == "yes") or
                            (valueS == "1") or (valueS == "on"))
                            createLogB = TRUE
                        elseif ((valueS == "false") or (valueS == "no") or
                                (valueS == "0") or (valueS == "off") or
                                (not Length(valueS)))
                            createLogB = FALSE
                        else
                            PROCAddIniWarning(lineI,
                                              "invalid CreateLog value")
                        endif
                    endif
                    if (sectionS == "logging")
                        seenCreateLogB = TRUE
                    endif
                elseif (keyS == "logdirectory")
                    if (sectionS <> "logging")
                        PROCAddIniWarning(lineI,
                            "LogDirectory is outside [Logging]")
                    elseif (seenLogDirectoryB)
                        PROCAddIniWarning(lineI, "duplicate LogDirectory")
                    else
                        logDirectoryS = valueS
                    endif
                    if (sectionS == "logging")
                        seenLogDirectoryB = TRUE
                    endif
                elseif (keyS == "opdirectory")
                    PROCAddIniWarning(lineI,
                        "unknown 'opdirectory'; use 'topdirectories'")
                elseif (keyS == "topdirectory")
                    PROCAddIniWarning(lineI,
                        "unknown 'topdirectory'; use 'topdirectories'")
                else
                    PROCAddIniWarning(lineI, Format("unknown parameter '",
                                                    keyS, "'"))
                endif
            endif
        endif
        lineI = lineI + 1
    endwhile
    GotoBufferId(iniBufferI)
    AbandonFile(iniBufferI)
end

proc PROCNormalizeSpecification()
    string normalizedS[255] = ""
    integer indexI = 1
    integer lengthI = Length(searchSpecS)

    while (indexI <= lengthI)
        if (Asc(searchSpecS[indexI]) <> 34)
            if (Asc(searchSpecS[indexI]) == 47)
                normalizedS = normalizedS + Chr(92)
            else
                normalizedS = normalizedS + searchSpecS[indexI]
            endif
        endif
        indexI = indexI + 1
    endwhile
    searchSpecS = normalizedS
    lengthI = Length(searchSpecS)
    if ((lengthI > 3) and ((Asc(searchSpecS[lengthI]) == 92) or
        (Asc(searchSpecS[lengthI]) == 47)))
        searchSpecS = SubStr(searchSpecS, 1, lengthI - 1)
    endif
end

proc PROCRegexHelp()
    Help("Regular Expression Operators")
end

// Replacement prompts are native SAL; the engine receives a data file, not shell arguments.
proc PROCReplace()
    string patternS[255] = "foobar"
    string replacementS[255] = "barfoo"
    string optionsS[20] = "ix"
    string specS[255] = "sample_archives"
    string archivesS[10] = "no"
    string hiddenS[10] = "no"
    string lineS[255] = ""
    string keyS[40] = ""
    string valueS[255] = ""
    string requestS[255] = ""
    string engineS[255] = ""
    integer inSectionB = FALSE
    integer bufI = 0
    integer rowI = 1
    integer eqI = 0
    integer handleI = -1
    integer histI = 0

    engineS = SplitPath(CurrMacroFilename(), _DRIVE_|_PATH_) + "grepzipreplace_engine.ps1"
    if (not FileExists(engineS))
        Warn("Replacement engine not found.")
        return()
    endif
    if (FileExists(iniS))
        bufI = EditBuffer(iniS, _SYSTEM_)
        if (bufI)
            while (rowI <= NumLines())
                GotoLine(rowI)
                lineS = GetText(1, CurrLineLen())
                if (Length(lineS) and (lineS[1] == "["))
                    inSectionB = (Lower(lineS) == "[replacementdefaults]")
                elseif (inSectionB and Length(lineS) and (lineS[1] <> ";"))
                    eqI = Pos("=", lineS)
                    if (eqI > 1)
                        keyS = Lower(SubStr(lineS, 1, eqI - 1))
                        valueS = SubStr(lineS, eqI + 1, Length(lineS) - eqI)
                        case keyS
                            when "searchstring"
                                patternS = valueS
                            when "replacestring"
                                replacementS = valueS
                            when "searchoptions"
                                optionsS = valueS
                            when "topdirectories"
                                specS = valueS
                            when "searcharchives"
                                archivesS = valueS
                            when "searchhidden"
                                hiddenS = valueS
                        endcase
                    endif
                endif
                rowI = rowI + 1
            endwhile
            AbandonFile(bufI)
        endif
    endif
    histI = GetFreeHistory("GREPZIPREPLACE:replacepattern")
    if (histI <= 0)
        histI = _EDIT_HISTORY_
    endif
    if (not Ask("Search string:", patternS, histI))
        return()
    endif
    if (not Length(patternS))
        return()
    endif
    PROCPromoteHistory(patternS, histI)
    histI = GetFreeHistory("GREPZIPREPLACE:replacestring")
    if (histI <= 0)
        histI = _EDIT_HISTORY_
    endif
    // Ask may return false for empty input in some TSE builds; explicit token also deletes.
    if (not Ask("Replace string (<DELETE> = empty):", replacementS, histI))
        return()
    endif
    PROCPromoteHistory(replacementS, histI)
    if (replacementS == "<DELETE>")
        replacementS = ""
    endif
    if (not Ask("Search options (i=ignore case, x=regex, n=no ask):", optionsS))
        return()
    endif
    if (not Ask("Directories or file specifications (; separated):", specS))
        return()
    endif
    if (not Length(specS))
        return()
    endif
    if (not Ask("Search/replace archived files (yes/no):", archivesS))
        return()
    endif
    if (not Ask("Search/replace hidden files (yes/no):", hiddenS))
        return()
    endif
    requestS = FNDirectoryWithSlash(GetEnvStr("TEMP")) + "grepzipreplace_" + FNLogStamp() + ".request"
    if (FileExists(requestS))
        Warn("Request file already exists; retry.")
        return()
    endif
    handleI = fCreate(requestS)
    if (handleI == -1)
        Warn("Cannot create replacement request.")
        return()
    endif
    fWrite(handleI, patternS + Chr(13) + Chr(10))
    fWrite(handleI, replacementS + Chr(13) + Chr(10))
    fWrite(handleI, optionsS + Chr(13) + Chr(10))
    fWrite(handleI, specS + Chr(13) + Chr(10))
    fWrite(handleI, archivesS + Chr(13) + Chr(10))
    fWrite(handleI, hiddenS + Chr(13) + Chr(10))
    fClose(handleI)
    commandS = Format('powershell.exe -NoProfile -ExecutionPolicy Bypass -File "', engineS, '" -RequestFile "', requestS, '"')
    if (Length(commandS) >= 255)
        Warn("Command too long; use a shorter installation path.")
        return()
    endif
    Dos(commandS, _DONT_PROMPT_)
end

proc Main()
    string operationS[20] = "replace"
    string engineS[255] = ""
    integer askResultI = FALSE
    integer searchStringHistoryI = 0
    integer searchOptionsHistoryI = 0
    integer searchSpecificationsHistoryI = 0
    integer searchArchivesHistoryI = 0

    originalBufferI = GetBufferId()
    PROCBuildNames()
    if (not Ask("Operation (search/replace):", operationS))
        return()
    endif
    operationS = Lower(operationS)
    if (operationS == "replace")
        PROCReplace()
        return()
    elseif (operationS <> "search")
        Warn("Operation must be search or replace.")
        return()
    endif

    // Built-in GREPZIPREPLACE defaults. Blank INI values do not replace them.
    expressionS = ""
    searchOptionsS = "ix"
    searchArchivesS = "yes"
    searchHiddenS = "no"
    searchSpecS = ""
    createLogB = TRUE
    logDirectoryS = ""
    PROCLoadIniDefaults()
    if (iniWarningCountI)
        Warn(Format("GREPZIPREPLACE.INI has ", iniWarningCountI,
                    " warning(s): ", iniWarningsS))
    endif

    searchStringHistoryI = GetFreeHistory("GREPZIPREPLACE:searchstring")
    searchOptionsHistoryI = GetFreeHistory("GREPZIPREPLACE:searchoptions")
    searchSpecificationsHistoryI = GetFreeHistory("GREPZIPREPLACE:searchspecifications")
    searchArchivesHistoryI = GetFreeHistory("GREPZIPREPLACE:searcharchives")
    // Custom history numbers are finite and shared by all loaded macros.
    // A zero history number makes Ask() use no custom history; the initialized
    // INI/default value still appears and the search remains fully usable.
    if ((searchStringHistoryI > 0) and
        (NumHistoryItems(searchStringHistoryI) == 0))
        PROCPromoteHistory(expressionS, searchStringHistoryI)
    elseif (searchStringHistoryI > 0)
        expressionS = GetHistoryStr(searchStringHistoryI, 1)
    endif
    if ((searchOptionsHistoryI > 0) and
        (NumHistoryItems(searchOptionsHistoryI) == 0))
        PROCPromoteHistory(searchOptionsS, searchOptionsHistoryI)
    elseif (searchOptionsHistoryI > 0)
        searchOptionsS = GetHistoryStr(searchOptionsHistoryI, 1)
    endif
    if ((searchSpecificationsHistoryI > 0) and
        (NumHistoryItems(searchSpecificationsHistoryI) == 0))
        PROCPromoteHistory(searchSpecS, searchSpecificationsHistoryI)
    elseif (searchSpecificationsHistoryI > 0)
        searchSpecS = GetHistoryStr(searchSpecificationsHistoryI, 1)
    endif
    if ((searchArchivesHistoryI > 0) and
        (NumHistoryItems(searchArchivesHistoryI) == 0))
        PROCPromoteHistory(searchArchivesS, searchArchivesHistoryI)
    endif

    if (searchStringHistoryI > 0)
        askResultI = Ask(Format("Search string (TSE regex: . ^ $ | ? [] [~] * + @ # {} ",
                               Chr(92), "):"), expressionS,
                         searchStringHistoryI)
    else
        askResultI = Ask(Format("Search string (TSE regex: . ^ $ | ? [] [~] * + @ # {} ",
                               Chr(92), "):"), expressionS)
    endif
    if (not askResultI)
        return()
    endif
    if (not Length(expressionS))
        return()
    endif
    PROCPromoteHistory(expressionS, searchStringHistoryI)
    if (searchOptionsHistoryI > 0)
        askResultI = Ask("Search options (for example i or ix):",
                         searchOptionsS, searchOptionsHistoryI)
    else
        askResultI = Ask("Search options (for example i or ix):",
                         searchOptionsS)
    endif
    if (not askResultI)
        return()
    endif
    PROCPromoteHistory(searchOptionsS, searchOptionsHistoryI)
    if (searchSpecificationsHistoryI > 0)
        askResultI = Ask("Directories or file specifications (; separated):",
                         searchSpecS, searchSpecificationsHistoryI)
    else
        askResultI = Ask("Directories or file specifications (; separated):",
                         searchSpecS)
    endif
    if (not askResultI)
        return()
    endif
    if (not Length(searchSpecS))
        return()
    endif
    PROCPromoteHistory(searchSpecS, searchSpecificationsHistoryI)
    if (searchArchivesHistoryI > 0)
        askResultI = Ask("Search archived files (yes/no):", searchArchivesS,
                         searchArchivesHistoryI)
    else
        askResultI = Ask("Search archived files (yes/no):", searchArchivesS)
    endif
    if (not askResultI)
        return()
    endif
    PROCPromoteHistory(searchArchivesS, searchArchivesHistoryI)
    searchArchivesS = Lower(searchArchivesS)
    if ((searchArchivesS == "yes") or (searchArchivesS == "y") or
        (searchArchivesS == "true") or (searchArchivesS == "1") or
        (searchArchivesS == "on"))
        searchArchivesS = "yes"
    elseif ((searchArchivesS == "no") or (searchArchivesS == "n") or
            (searchArchivesS == "false") or (searchArchivesS == "0") or
            (searchArchivesS == "off"))
        searchArchivesS = "no"
    else
        Warn("Search archived files must be yes or no.")
        return()
    endif

    if (not Ask("Search hidden files and directories (yes/no):", searchHiddenS))
        return()
    endif
    searchHiddenS = Lower(searchHiddenS)
    if ((searchHiddenS <> "yes") and (searchHiddenS <> "no"))
        Warn("Search hidden files must be yes or no.")
        return()
    endif
    PROCNormalizeSpecification()
    findOptionsS = Lower(searchOptionsS)
    if (not FileExists(helperS))
        Warn(Format("GREPZIPREPLACE_HELPER.PS1 was not found beside the running ",
                    "GREPZIPREPLACE macro.", Chr(13), helperS, Chr(13),
                    "Keep GREPZIPREPLACE.MAC and GREPZIPREPLACE_HELPER.PS1 together."))
        return()
    endif

    PROCOpenLog()
    PROCLog(1061, "INFO", "GREPZIPREPLACE version 1.0.0.0.7 started")
    PROCLog(1062, "INFO", Format("Search expression=", expressionS,
                   "; options=", searchOptionsS,
                   "; specifications=", searchSpecS,
                   "; search archives=", searchArchivesS,
                   "; search hidden=", searchHiddenS))

    // Never permit a failed helper launch to reuse an earlier search manifest.
    commandS = Format('cmd.exe /c del /q "', manifestS, '" 2>nul')
    Dos(commandS, _DONT_PROMPT_ | _START_HIDDEN_)
    if (FileExists(manifestS))
        PROCLog(1072, "ERROR", "ERROR Could not remove the previous manifest.")
        PROCCloseLog()
        Warn(Format("GREPZIPREPLACE could not remove its previous manifest:",
                    Chr(13), manifestS, Chr(13),
                    "The search was stopped to prevent stale results."))
        return()
    endif

    searchStartTicksI = GetTime()
    searchElapsedTicksI = 0
    Message("GREPZIPREPLACE: Enumerating files and expanding archives...")
    UpdateDisplay(_DEFAULT_)
    commandS = Format('powershell.exe -NoP -NonI -W Hidden -ExecutionPolicy Bypass -File "',
                      helperS, '" -SearchArchives "', searchArchivesS,
                      '" -SearchHidden "', searchHiddenS, '" -Specification "', searchSpecS, '"')
    Dos(commandS, _DONT_PROMPT_ | _START_HIDDEN_)

    if (not FileExists(manifestS))
        PROCLog(1090, "ERROR", "ERROR PowerShell did not create a new manifest.")
        PROCCloseLog()
        Warn(Format("PowerShell did not create a new GREPZIPREPLACE manifest.",
                    Chr(13), "Check that GREPZIPREPLACE_HELPER.PS1 can run and ",
                    "that PowerShell reports no error."))
        return()
    endif
    if (not FNManifestHasCurrentStats())
        PROCLog(1098, "ERROR", "ERROR Manifest has no current #STATS marker.")
        PROCCloseLog()
        Warn(Format("The new GREPZIPREPLACE manifest has no current #STATS marker.",
                    Chr(13), "The helper may be an older or mismatched version.",
                    Chr(13), "Reinstall all files from the same GREPZIPREPLACE ZIP."))
        return()
    endif

    resultBufferI = CreateTempBuffer()
    resultMapBufferI = CreateTempBuffer()
    GotoBufferId(resultMapBufferI)
    EmptyBuffer()
    GotoBufferId(resultBufferI)
    EmptyBuffer()
    AddLine("GREPZIPREPLACE version 1.0.0.0.7 - found results")
    AddLine(Format("Search string: ", expressionS))
    AddLine("Elapsed search time: 00:00:00.00")
    AddLine(Format("Search options: ", searchOptionsS))
    AddLine(Format("Search archived files: ", searchArchivesS))
    AddLine(Format("Source: ", searchSpecS))
    AddLine("Enter/Left click: open; Right click/Ctrl+Alt+G: results; Escape: exit")
    AddLine("")
    firstResultLineI = NumLines() + 1
    matchCountI = 0
    fileCountI = 0
    helperEnumeratedCountI = 0
    helperManifestCountI = 0
    helperErrorCountI = 0
    helperFirstErrorS = ""
    PROCSearchManifest()
    searchElapsedTicksI = GetTime() - searchStartTicksI
    if (searchElapsedTicksI < 0)
        searchElapsedTicksI = searchElapsedTicksI + 8640000
    endif
    GotoBufferId(resultBufferI)
    GotoLine(3)
    BegLine()
    KillToEol()
    InsertText(Format("Elapsed search time: ",
                      FNElapsedText(searchElapsedTicksI)), _INSERT_)
    EndFile()
    AddLine(Format("PowerShell source files enumerated: ",
                   helperEnumeratedCountI))
    AddLine(Format("PowerShell manifest entries written: ",
                   helperManifestCountI))
    AddLine(Format("Files examined: ", fileCountI))
    if (helperErrorCountI)
        AddLine(Format("PowerShell helper errors: ", helperErrorCountI))
        if (Length(helperFirstErrorS))
            AddLine(Format("First helper error: ", helperFirstErrorS))
        endif
    endif
    if (not matchCountI)
        AddLine("No matching text was found.")
    endif
    PROCLog(1153, "INFO", Format("SUMMARY elapsed=", FNElapsedText(searchElapsedTicksI),
                   "; matches=", matchCountI,
                   "; files examined=", fileCountI,
                   "; source files enumerated=", helperEnumeratedCountI,
                   "; manifest entries=", helperManifestCountI,
                   "; helper errors=", helperErrorCountI))
    if (helperErrorCountI and Length(helperFirstErrorS))
        PROCLog(1160, "WARN", Format("FIRST HELPER ERROR ", helperFirstErrorS))
    endif
    PROCCloseLog()
    BegFile()
    UpdateDisplay(_DEFAULT_)
    PROCStartResultHighlight()
    Warn(Format(matchCountI, " matching line(s) found in ",
                fileCountI, " file(s) examined; elapsed ",
                FNElapsedText(searchElapsedTicksI), ".", Chr(13),
                Chr(13),
                "Click a found line or press Enter to open its file ",
                "at that line and column.", Chr(13),
                "Right-click or press Ctrl+Alt+G to return to the search results.",
                Chr(13), "Press Escape to exit the results viewer."))
    PROCViewResults()
end

<CtrlAltShift F> Main()
<CtrlAltShift R> PROCRegexHelp()
