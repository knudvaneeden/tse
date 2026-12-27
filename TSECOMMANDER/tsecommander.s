// TSE Commander 1.0.0.0.6 - Windows, TSE Pro 4.50.33 (32-bit SAL).
// Native SAL interface. Windows APIs only; no shell, external DLL or executable.
// Copyright 2026 Knud van Eeden and OpenAI ChatGPT.
// See tsecommander.txt for safety limits and test instructions.

dll "<kernel32.dll>"
    integer proc tcAlloc(integer addressI, integer sizeI, integer typeI, integer protectI) : "VirtualAlloc"
    integer proc tcFree(integer addressI, integer sizeI, integer typeI) : "VirtualFree"
    integer proc tcError() : "GetLastError"
    integer proc tcAttrs(string pathS:cstrval) : "GetFileAttributesA"
    integer proc tcFull(string pathS:cstrval, integer capacityI, integer outputI, integer partI) : "GetFullPathNameA"
    integer proc tcLong(integer pathI, integer outputI, integer capacityI) : "GetLongPathNameW"
    integer proc tcOpen(string pathS:cstrval, integer accessI, integer shareI, integer saI, integer createI, integer flagsI, integer templateI) : "CreateFileA"
    integer proc tcFinal(integer handleI, integer outputI, integer capacityI, integer flagsI) : "GetFinalPathNameByHandleW"
    integer proc tcClose(integer handleI) : "CloseHandle"
    integer proc tcWinCopy(string srcS:cstrval, string dstS:cstrval, integer failI) : "CopyFileA"
    integer proc tcWinMove(string srcS:cstrval, string dstS:cstrval, integer flagsI) : "MoveFileExA"
    integer proc tcWinDelete(string pathS:cstrval) : "DeleteFileA"
    integer proc tcWinRmdir(string pathS:cstrval) : "RemoveDirectoryA"
    integer proc tcWinMkdir(string pathS:cstrval, integer saI) : "CreateDirectoryA"
    integer proc tcTime(integer fileTimeI, integer systemTimeI) : "FileTimeToSystemTime"
    integer proc tcDrives() : "GetLogicalDrives"
end

dll "<ntdll.dll>"
    integer proc tcNtDirectory(integer handleI, integer eventI, integer apcI, integer contextI, integer iosI, integer dataI, integer lengthI, integer classI, integer singleI, integer nameI, integer restartI) : "NtQueryDirectoryFile"
    integer proc tcNtDosError(integer statusI) : "RtlNtStatusToDosError"
end

dll "<user32.dll>"
    integer proc tcAsyncKey(integer vkI) : "GetAsyncKeyState"
    integer proc tcMetric(integer indexI) : "GetSystemMetrics"
    integer proc tcForeground() : "GetForegroundWindow"
    integer proc tcCursorPoint(integer pointI) : "GetCursorPos"
    integer proc tcWindowAt(integer xI, integer yI) : "WindowFromPoint"
    integer proc tcAncestor(integer hwndI, integer flagsI) : "GetAncestor"
end

#define TC_DIR 16
#define TC_LINK 1024
#define TC_HIDDEN 2
#define TC_SYSTEM 4
#define TC_MAXPATH 220
#define TC_MAXDEPTH 48
#define TC_NAMECOL 33
#define TC_LIMIT 30000
#define TC_NT_END 0x80000006
#define TC_NT_EMPTY 0xC000000F

integer tcLeft, tcRight, tcActive, tcOriginal, tcWidth, tcHeight
integer tcVisible, tcX, tcY, tcHist, tcRemember, tcShowHidden, tcShowSystem
integer tcMouse, tcDragEnabled, tcExit, tcBase, tcHead, tcFocus, tcMark, tcDim
string tcIni[255], tcStatus[255], tcEdit[255], tcFailure[255]
string tcSpeedText[255] = ""
integer tcSpeedEnabled, tcSpeedSeconds, tcSpeedTick, tcSpeedPanel

integer proc tcOther()
    if tcActive == tcLeft
        return(tcRight)
    endif
    return(tcLeft)
end

string proc tcJoin(string pathS, string nameS)
    if Length(pathS) == 0
        return("")
    endif
    if SubStr(pathS, Length(pathS), 1) <> '\'
        if Length(pathS) + Length(nameS) + 1 > TC_MAXPATH
            return("")
        endif
        return(pathS + '\' + nameS)
    endif
    if Length(pathS) + Length(nameS) > TC_MAXPATH
        return("")
    endif
    return(pathS + nameS)
end

// The bytes are intentionally checked against ASCII before using Win32 A APIs.
// Non-ASCII names from the W enumerator are never silently converted.
integer proc tcASCII(string valueS)
    integer iI, cI
    if valueS == ""
        return(FALSE)
    endif
    for iI = 1 to Length(valueS)
        cI = Asc(SubStr(valueS, iI, 1))
        if cI < 32 or cI > 126
            return(FALSE)
        endif
    endfor
    return(TRUE)
end

integer proc tcLeaf(string nameS)
    integer iI
    string stemS[255], cS[1]
    if not tcASCII(nameS) or nameS == "." or nameS == ".."
        return(FALSE)
    endif
    if Length(nameS) > TC_MAXPATH or SubStr(nameS, Length(nameS), 1) == "." or SubStr(nameS, Length(nameS), 1) == " "
        return(FALSE)
    endif
    for iI = 1 to Length(nameS)
        cS = SubStr(nameS, iI, 1)
        if Pos(cS, '\/:*?"<>|') > 0
            return(FALSE)
        endif
    endfor
    stemS = Upper(Trim(GetToken(nameS, ".", 1)))
    if stemS == "CON" or stemS == "PRN" or stemS == "AUX" or stemS == "NUL" or stemS == "CONIN$" or stemS == "CONOUT$"
        return(FALSE)
    endif
    if Length(stemS) == 4 and (SubStr(stemS,1,3) == "COM" or SubStr(stemS,1,3) == "LPT") and Pos(SubStr(stemS,4,1),"0123456789") > 0
        return(FALSE)
    endif
    return(TRUE)
end

string proc tcReadA(integer ptrI, integer countI)
    integer iI, cI
    string resultS[255] = ""
    if countI > 255
        return("")
    endif
    for iI = 0 to countI - 1
        cI = PeekByte(AdjPtr(ptrI,iI))
        if cI == 0
            break
        endif
        if cI < 32 or cI > 126
            return("")
        endif
        resultS = resultS + Chr(cI)
    endfor
    return(resultS)
end

string proc tcReadW(integer ptrI)
    integer iI, cI
    string resultS[255] = ""
    for iI = 0 to 254
        cI = PeekWord(AdjPtr(ptrI,iI*2))
        if cI == 0
            return(resultS)
        endif
        if cI < 32 or cI > 126
            return("")
        endif
        resultS = resultS + Chr(cI)
    endfor
    return("")
end

proc tcWriteW(integer ptrI, string valueS)
    integer iI
    for iI = 1 to Length(valueS)
        PokeWord(AdjPtr(ptrI,(iI-1)*2),Asc(SubStr(valueS,iI,1)))
    endfor
    PokeWord(AdjPtr(ptrI,Length(valueS)*2),0)
end

// Only absolute drive-letter paths; reject reparse points in every component.
integer proc tcSafePath(string pathS)
    integer iI, aI, startI
    string partS[255], prefixS[255]
    if not tcASCII(pathS) or Length(pathS) < 3 or Length(pathS) > TC_MAXPATH
        return(FALSE)
    endif
    if Pos(Upper(SubStr(pathS,1,1)),"ABCDEFGHIJKLMNOPQRSTUVWXYZ") == 0 or SubStr(pathS,2,2) <> ':\'
        return(FALSE)
    endif
    prefixS = SubStr(pathS,1,3)
    aI = tcAttrs(prefixS)
    if aI == -1 or (aI & TC_LINK) or not (aI & TC_DIR)
        return(FALSE)
    endif
    if Length(pathS) == 3
        return(TRUE)
    endif
    startI = 4
    for iI = 4 to Length(pathS) + 1
        if iI > Length(pathS) or SubStr(pathS,iI,1) == '\'
            partS = SubStr(pathS,startI,iI-startI)
            if not tcLeaf(partS)
                return(FALSE)
            endif
            prefixS = tcJoin(prefixS,partS)
            if prefixS == ""
                return(FALSE)
            endif
            aI = tcAttrs(prefixS)
            if aI == -1 or (aI & TC_LINK)
                return(FALSE)
            endif
            if iI <= Length(pathS) and not (aI & TC_DIR)
                return(FALSE)
            endif
            startI = iI + 1
        endif
    endfor
    return(TRUE)
end

// Canonical long name for a real, accessible directory.
string proc tcDirectory(string inputS)
    integer memI, nI, aI
    string resultS[255] = ""
    if not tcASCII(inputS) or Length(inputS) > TC_MAXPATH or Length(inputS) < 3
        return("")
    endif
    if SubStr(inputS,2,2) <> ':\' or Pos("*",inputS) or Pos("?",inputS)
        return("")
    endif
    memI = tcAlloc(0,2048,0x3000,4)
    if not memI
        return("")
    endif
    nI = tcFull(inputS,512,memI,0)
    if nI > 0 and nI <= TC_MAXPATH
        resultS = tcReadA(memI,nI)
        if Length(resultS) > 3 and SubStr(resultS,Length(resultS),1) == '\'
            resultS = SubStr(resultS,1,Length(resultS)-1)
        endif
        if tcSafePath(resultS)
            tcWriteW(AdjPtr(memI,1024),resultS)
            nI = tcLong(AdjPtr(memI,1024),memI,512)
            if nI > 0 and nI <= TC_MAXPATH
                resultS = tcReadW(memI)
                if Length(resultS) > 3 and SubStr(resultS,Length(resultS),1) == '\'
                    resultS = SubStr(resultS,1,Length(resultS)-1)
                endif
            else
                resultS = ""
            endif
        else
            resultS = ""
        endif
    endif
    tcFree(memI,0,0x8000)
    if not tcSafePath(resultS)
        return("")
    endif
    aI = tcAttrs(resultS)
    if aI == -1 or not (aI & TC_DIR)
        return("")
    endif
    return(resultS)
end

// Volume-GUID final pathname: detects aliases, including SUBST drive letters.
string proc tcReal(string pathS)
    integer hI, mI, nI
    string resultS[255] = ""
    if not tcSafePath(pathS)
        return("")
    endif
    hI = tcOpen(pathS,0,7,0,3,0x02000000,0)
    if hI == -1
        return("")
    endif
    mI = tcAlloc(0,1024,0x3000,4)
    if mI
        nI = tcFinal(hI,mI,512,1)
        if nI > 0 and nI <= 250
            resultS = Lower(tcReadW(mI))
            if Length(resultS) and SubStr(resultS,Length(resultS),1) == '\'
                resultS = SubStr(resultS,1,Length(resultS)-1)
            endif
        endif
        tcFree(mI,0,0x8000)
    endif
    tcClose(hI)
    return(resultS)
end

integer proc tcUnder(string parentS, string childS)
    if parentS == "" or childS == ""
        return(TRUE)
    endif
    if EquiStr(parentS,childS)
        return(TRUE)
    endif
    return(EquiStr(SubStr(childS,1,Length(parentS)+1),parentS+'\'))
end

string proc tcParent(string pathS)
    integer iI
    if Length(pathS) <= 3
        return(pathS)
    endif
    for iI = Length(pathS) downto 4
        if SubStr(pathS,iI,1) == '\'
            return(SubStr(pathS,1,iI-1))
        endif
    endfor
    return(SubStr(pathS,1,3))
end

// Unsigned 64-bit size converted to decimal without overflowing SAL integers.
string proc tcSize(integer hiI, integer loI)
    integer iI, jI, digitI, carryI, valI, wordI
    string decS[20] = "0", nextS[20]
    for iI = 15 downto 0
        if iI >= 8
            wordI = hiI
            digitI = (wordI shr ((iI-8)*4)) & 15
        else
            wordI = loI
            digitI = (wordI shr (iI*4)) & 15
        endif
        carryI = digitI
        nextS = ""
        for jI = Length(decS) downto 1
            valI = Val(SubStr(decS,jI,1))*16 + carryI
            nextS = Chr(48 + (valI mod 10)) + nextS
            carryI = valI / 10
        endfor
        while carryI > 0
            nextS = Chr(48 + (carryI mod 10)) + nextS
            carryI = carryI / 10
        endwhile
        decS = nextS
    endfor
    return(decS)
end

string proc tcDate(integer mI)
    if tcTime(AdjPtr(mI,24),AdjPtr(mI,1100))
        return(Format(PeekWord(AdjPtr(mI,1100)):4:'0','-',PeekWord(AdjPtr(mI,1102)):2:'0','-',PeekWord(AdjPtr(mI,1106)):2:'0'))
    endif
    return("----------")
end

// Fixed columns: type(1), tag(2), size(3..22), UTC date(23..32), name(33..).
proc tcSort(integer pI)
    integer modeI
    GotoBufferId(pI)
    if NumLines() < 3
        return()
    endif
    modeI = GetBufferInt("sort",pI)
    PushBlock()
    UnMarkBlock()
    MarkColumn(2,TC_NAMECOL,NumLines(),TC_NAMECOL+79)
    if not Sort(_IGNORE_CASE_)
        tcStatus = "Name sort failed."
    endif
    UnMarkBlock()
    if modeI == 2
        MarkColumn(2,3,NumLines(),22)
        Sort()
        UnMarkBlock()
    elseif modeI == 3
        MarkColumn(2,23,NumLines(),32)
        Sort()
        UnMarkBlock()
    endif
    MarkColumn(2,1,NumLines(),1)
    Sort()
    UnMarkBlock()
    PopBlock()
end

// Directory handle opened synchronously with FILE_LIST_DIRECTORY.
// NtQueryDirectoryFile returns NTSTATUS directly; the normal end of
// the list cannot be mistaken for an error by a separate DLL call.
// FILE_DIRECTORY_INFORMATION, one entry per call. IO_STATUS_BLOCK
// occupies bytes 1024..1031 in this 32-bit process.
integer proc tcDirOpen(string pathS)
    return(tcOpen(pathS,1,7,0,3,0x02200000,0))
end

integer proc tcDirNext(integer handleI, integer memI, integer restartI)
    integer statusI, bytesI, nameBytesI
    PokeLong(AdjPtr(memI,1024),0)
    PokeLong(AdjPtr(memI,1028),0)
    statusI = tcNtDirectory(handleI,0,0,0,AdjPtr(memI,1024),memI,1024,1,1,0,restartI)
    if statusI == 0
        bytesI = PeekLong(AdjPtr(memI,1028))
        nameBytesI = PeekLong(AdjPtr(memI,60))
        if bytesI < 64 or bytesI > 1024 or nameBytesI < 2 or nameBytesI > bytesI-64 or (nameBytesI mod 2)
            return(0xC000000D) // invalid record, fail closed
        endif
    endif
    return(statusI)
end

string proc tcDirName(integer memI)
    integer nI, iI, unitI
    string resultS[255] = ""
    nI = PeekLong(AdjPtr(memI,60))/2
    if nI < 1 or nI > 255
        return("")
    endif
    for iI = 0 to nI-1
        unitI = PeekWord(AdjPtr(memI,64+iI*2))
        if unitI < 32 or unitI > 126
            return("")
        endif
        resultS = resultS + Chr(unitI)
    endfor
    return(resultS)
end

integer proc tcDirComplete(integer statusI, integer firstI)
    return(statusI == TC_NT_END or (firstI and statusI == TC_NT_EMPTY))
end

proc tcScan(integer pI)
    integer mI, hI, statusI, firstI, aI, countI, skippedI
    string dirS[255], nameS[255], kindS[1], sizeS[20], recS[255], reasonS[255]
    GotoBufferId(pI)
    EmptyBuffer()
    AddLine("0 " + Format("":20,"":10) + "..")
    SetBufferInt("row",1,pI)
    SetBufferInt("anchor",1,pI)
    SetBufferInt("top",1,pI)
    SetBufferInt("valid",FALSE,pI)
    SetBufferInt("skips",0,pI)
    SetBufferInt("marked",0,pI)
    SetBufferStr("scanError","",pI)
    dirS = GetBufferStr("dir",pI)
    if not tcSafePath(dirS)
        reasonS = "Invalid or inaccessible directory"
        SetBufferStr("scanError",reasonS,pI)
        tcStatus = reasonS
        return()
    endif
    hI = tcDirOpen(dirS)
    if hI == -1
        reasonS = Format("Cannot open directory (Win32 ",tcError(),")")
        SetBufferStr("scanError",reasonS,pI)
        tcStatus = reasonS
        return()
    endif
    mI = tcAlloc(0,2048,0x3000,4)
    if not mI
        tcClose(hI)
        reasonS = "Out of memory"
        SetBufferStr("scanError",reasonS,pI)
        tcStatus = reasonS
        return()
    endif
    countI = 0
    skippedI = 0
    firstI = TRUE
    reasonS = ""
    statusI = tcDirNext(hI,mI,TRUE)
    while statusI == 0
        firstI = FALSE
        nameS = tcDirName(mI)
        aI = PeekLong(AdjPtr(mI,56))
        if nameS <> "." and nameS <> ".."
            if not tcLeaf(nameS) or tcJoin(dirS,nameS) == ""
                skippedI = skippedI + 1
            elseif (tcShowHidden or not (aI & TC_HIDDEN)) and (tcShowSystem or not (aI & TC_SYSTEM))
                kindS = "2"
                if aI & TC_LINK
                    kindS = "3"
                elseif aI & TC_DIR
                    kindS = "1"
                endif
                sizeS = tcSize(PeekLong(AdjPtr(mI,44)),PeekLong(AdjPtr(mI,40)))
                recS = kindS + " " + Format(sizeS:20:'0') + tcDate(mI) + nameS
                if countI >= TC_LIMIT
                    reasonS = Format("Listing limit (",TC_LIMIT,") reached")
                    break
                endif
                if not AddLine(recS)
                    reasonS = "Cannot allocate listing row"
                    break
                endif
                countI = countI + 1
            endif
        endif
        statusI = tcDirNext(hI,mI,FALSE)
    endwhile
    tcClose(hI)
    tcFree(mI,0,0x8000)
    SetBufferInt("skips",skippedI,pI)
    if reasonS == "" and tcDirComplete(statusI,firstI)
        SetBufferInt("valid",TRUE,pI)
    else
        if reasonS == ""
            reasonS = Format("Win32 ",tcNtDosError(statusI)," (NT ",statusI,")")
        endif
        SetBufferStr("scanError",reasonS,pI)
        tcStatus = "Incomplete listing: " + reasonS
    endif
    tcSort(pI)
end

proc tcRefresh()
    tcScan(tcLeft)
    tcScan(tcRight)
end

string proc tcName(integer pI)
    GotoBufferId(pI)
    GotoLine(GetBufferInt("row",pI))
    return(GetText(TC_NAMECOL,Max(0,CurrLineLen()-TC_NAMECOL+1)))
end

proc tcMoveRow(integer pI, integer deltaI)
    integer rowI, topI
    GotoBufferId(pI)
    rowI = Max(1,Min(NumLines(),GetBufferInt("row",pI)+deltaI))
    topI = GetBufferInt("top",pI)
    if rowI < topI
        topI = rowI
    elseif rowI >= topI + tcVisible
        topI = rowI - tcVisible + 1
    endif
    SetBufferInt("row",rowI,pI)
    SetBufferInt("top",Max(1,topI),pI)
end

proc tcSpeedClear()
    if tcSpeedText <> ""
        tcSpeedText = ""
        tcSpeedPanel = 0
        tcStatus = ""
    endif
end

// Match filename prefixes case-insensitively, including every offscreen row.
// Preserve all marks. Search starts at highlight and wraps around to row 2.
proc tcSpeedFind(integer nextI)
    integer nI, currentI, startI, offsetI, rowI
    string nameS[255]
    if tcSpeedText == ""
        return()
    endif
    GotoBufferId(tcActive)
    nI = NumLines()-1
    currentI = GetBufferInt("row",tcActive)
    startI = Max(2,currentI)
    if nextI
        startI = currentI+1
        if startI > NumLines()
            startI = 2
        endif
    endif
    if nI > 0
        for offsetI = 0 to nI-1
            rowI = 2+((startI-2+offsetI) mod nI)
            GotoLine(rowI)
            nameS = GetText(TC_NAMECOL,Max(0,CurrLineLen()-TC_NAMECOL+1))
            if Length(nameS) >= Length(tcSpeedText) and EquiStr(SubStr(nameS,1,Length(tcSpeedText)),tcSpeedText)
                tcMoveRow(tcActive,rowI-currentI)
                SetBufferInt("anchor",rowI,tcActive)
                tcStatus = "Speed: "+tcSpeedText+"  (Ctrl+L next)"
                return()
            endif
        endfor
    endif
    tcStatus = "Speed: "+tcSpeedText+"  (no match)"
end

proc tcSpeedChar(integer keyI)
    integer tI
    if not tcSpeedEnabled
        return()
    endif
    tI = GetClockTicks()
    if tcSpeedPanel <> tcActive or tI < tcSpeedTick or tI-tcSpeedTick > tcSpeedSeconds*18
        tcSpeedText = ""
    endif
    tcSpeedPanel = tcActive
    tcSpeedTick = tI
    if Length(tcSpeedText) < TC_MAXPATH
        tcSpeedText = tcSpeedText + Chr(keyI)
    endif
    tcSpeedFind(FALSE)
end

proc tcSpeedBack()
    if Length(tcSpeedText) <= 1
        tcSpeedClear()
    else
        tcSpeedText = SubStr(tcSpeedText,1,Length(tcSpeedText)-1)
        tcSpeedTick = GetClockTicks()
        tcSpeedFind(FALSE)
    endif
end

proc tcSelection(integer pI, integer modeI)
    integer iI, firstI, lastI, markedI, lowI, highI
    string markS[1], kindS[1], oldS[1]
    GotoBufferId(pI)
    markedI = GetBufferInt("marked",pI)
    firstI = 2
    lastI = NumLines()
    if modeI == 0
        firstI = GetBufferInt("row",pI)
        lastI = firstI
    endif
    lowI = 0
    highI = 0
    if modeI == 3
        lowI = Max(2,Min(GetBufferInt("anchor",pI),GetBufferInt("row",pI)))
        highI = Min(NumLines(),Max(GetBufferInt("anchor",pI),GetBufferInt("row",pI)))
    endif
    if firstI < 2 or lastI < firstI
        return()
    endif
    for iI = firstI to lastI
        GotoLine(iI)
        kindS = GetText(1,1)
        if kindS == "1" or kindS == "2"
            markS = GetText(2,1)
            oldS = markS
            if modeI == 1 or (modeI == 3 and iI >= lowI and iI <= highI) or (modeI == 0 and markS <> "*")
                markS = "*"
            else
                markS = " "
            endif
            if oldS <> markS
                // Force overwrite of just the tag byte. Otherwise TSE's
                // Insert-mode setting could corrupt the next metadata column.
                GotoColumn(2)
                if InsertText(markS,_OVERWRITE_)
                    if markS == "*"
                        markedI = markedI + 1
                    else
                        markedI = markedI - 1
                    endif
                else
                    tcStatus = "Could not update selection mark."
                endif
            endif
        endif
    endfor
    SetBufferInt("marked",Max(0,markedI),pI)
end

// Windows-style range selection. The anchor stays fixed across repeated Shift.
proc tcRange(integer pI)
    tcSelection(pI,3)
end

proc tcArrow(integer deltaI, integer extendI)
    if extendI
        tcMoveRow(tcActive,deltaI)
        tcRange(tcActive)
    else
        tcMoveRow(tcActive,deltaI)
        SetBufferInt("anchor",GetBufferInt("row",tcActive),tcActive)
    endif
end

integer proc tcSelected(integer pI)
    return(GetBufferInt("marked",pI))
end

string proc tcFit(string valueS, integer widthI)
    if widthI < 1
        return("")
    endif
    if Length(valueS) > widthI
        return(SubStr(valueS,1,widthI-1)+"~")
    endif
    return(Format(valueS:-widthI))
end

// Paint a complete field, even when its width exceeds SAL's string limit.
proc tcField(integer xI, integer yI, string valueS, integer widthI, integer attrI)
    if widthI > 0
        if Length(valueS) > widthI
            PutLineXY(xI,yI,tcFit(valueS,widthI),widthI,attrI)
        else
            PutLineXY(xI,yI,valueS,widthI,attrI)
        endif
    endif
end

proc tcPanel(integer pI, integer xI, integer widthI)
    integer rI, lineI, topI, aI, colI, rowI
    string nameS[255], sizeS[20], dateS[10], kindS[1], tagS[1]
    string titleS[255], summaryS[255]
    GotoBufferId(pI)
    rowI = GetBufferInt("row",pI)
    topI = GetBufferInt("top",pI)
    colI = widthI-24 // name followed by 13-character size and 11-character date
    titleS = GetBufferStr("dir",pI)
    if pI == tcActive
        titleS = "> " + titleS
        aI = tcFocus
    else
        titleS = "  " + titleS
        aI = tcHead
    endif
    tcField(xI,2,titleS,widthI,aI)
    tcField(xI,3,"  Name",colI,tcHead)
    tcField(xI+colI,3,"        Bytes",13,tcHead)
    tcField(xI+colI+13,3," Modified",11,tcHead)
    for rI = 0 to tcVisible-1
        lineI = topI+rI
        nameS = ""
        sizeS = ""
        dateS = ""
        tagS = " "
        aI = tcBase
        if lineI <= NumLines()
            GotoLine(lineI)
            kindS = GetText(1,1)
            tagS = GetText(2,1)
            nameS = GetText(TC_NAMECOL,Max(0,CurrLineLen()-TC_NAMECOL+1))
            dateS = GetText(23,10)
            sizeS = GetText(3,20)
            while Length(sizeS) > 1 and SubStr(sizeS,1,1) == "0"
                sizeS = SubStr(sizeS,2,Length(sizeS)-1)
            endwhile
            if kindS == "0" or kindS == "1"
                nameS = "[" + nameS + "]"
                sizeS = "<DIR>"
            elseif kindS == "3"
                nameS = "!" + nameS
                sizeS = "<LINK>"
                aI = tcDim
            endif
            if kindS == "0"
                dateS = ""
            endif
            if Length(sizeS) > 12
                sizeS = ">999 GB"
            endif
            if tagS == "*"
                aI = tcMark
            endif
            if lineI == rowI and pI == tcActive
                aI = tcFocus
            endif
        endif
        tcField(xI,4+rI,tagS+" "+nameS,colI,aI)
        tcField(xI+colI,4+rI,Format(sizeS:12)+" ",13,aI)
        tcField(xI+colI+13,4+rI,dateS,11,aI)
    endfor
    summaryS = Format(Max(0,NumLines()-1)," items, ",tcSelected(pI)," marked")
    if GetBufferInt("skips",pI)
        summaryS = Format(summaryS,"; ",GetBufferInt("skips",pI)," unsupported")
    endif
    if not GetBufferInt("valid",pI)
        summaryS = "INCOMPLETE: "+GetBufferStr("scanError",pI)
    endif
    tcField(xI,4+tcVisible,summaryS,widthI,tcHead)
end

proc tcDraw()
    integer splitI = tcWidth/2
    integer rI, oldAttrI
    string highlightedS[255]
    highlightedS = tcName(tcActive)
    // PopWinOpen saves the underlying screen but does not clear all cells.
    // Clear the entire actual interior on each paint, in a buffered update.
    BufferVideo()
    oldAttrI = Set(Attr,tcBase)
    VGotoXY(1,1)
    ClrScr()
    Set(Attr,oldAttrI)
    tcField(1,1," TSE Commander  |  Tab: switch  |  Alt+F1/F2: drives  |  F1: help",tcWidth,tcHead)
    tcPanel(tcLeft,1,splitI-1)
    tcPanel(tcRight,splitI+1,tcWidth-splitI)
    for rI = 2 to 4+tcVisible
        PutStrXY(splitI,rI,"|",tcHead)
    endfor
    tcField(1,tcHeight-3,tcStatus,tcWidth,tcBase)
    tcField(1,tcHeight-2,"Highlighted: "+highlightedS,tcWidth,tcBase)
    tcField(1,tcHeight-1,"Type: Speed search  Space: Mark  Ctrl/Shift+Click: Select  Drag: Copy",tcWidth,tcHead)
    tcField(1,tcHeight,"F1 Help F2 Path F3 View F4 Edit F5 Copy F6 Move F7 MkDir F8 Del F9 Sort F10 Exit",tcWidth,tcHead)
    UnBufferVideo()
end

proc tcGo(integer pI, string pathS)
    string dirS[255] = tcDirectory(pathS)
    if dirS == ""
        tcStatus = "Invalid, unsupported or inaccessible directory."
        return()
    endif
    SetBufferStr("dir",dirS,pI)
    tcStatus = ""
    tcScan(pI)
end

proc tcEnter(integer pI, integer viewI)
    string nameS[255], pathS[255], kindS[1], sizeS[20]
    integer previewI
    nameS = tcName(pI)
    kindS = GetText(1,1)
    if kindS == "0"
        tcGo(pI,tcParent(GetBufferStr("dir",pI)))
    elseif kindS == "1"
        tcGo(pI,tcJoin(GetBufferStr("dir",pI),nameS))
    elseif kindS == "2"
        pathS = tcJoin(GetBufferStr("dir",pI),nameS)
        if tcSafePath(pathS)
            if viewI
                // Read-only disk preview, bounded to 1 MiB (displayed size).
                sizeS = GetText(3,20)
                if sizeS > "00000000000001048576"
                    tcStatus = "Preview limited to 1 MiB; F4 opens in TSE."
                    return()
                endif
                previewI = CreateTempBuffer()
                if not previewI
                    tcStatus = "Cannot allocate preview buffer."
                    return()
                endif
                if LoadBuffer(pathS)
                    BegFile()
                    lList("Preview: "+SubStr(nameS,1,55),Min(100,tcWidth-4),Min(28,tcHeight-4),_ENABLE_HSCROLL_)
                    tcStatus = "Read-only disk preview closed."
                else
                    tcStatus = "Could not load preview."
                endif
                AbandonFile(previewI)
                GotoBufferId(pI)
            else
                tcEdit = pathS
                tcExit = 1
            endif
        else
            tcStatus = "File changed or is no longer accessible."
        endif
    else
        tcStatus = "Links and unsupported entries cannot be opened."
    endif
end

proc tcPath(integer pI)
    string inputS[255] = GetBufferStr("dir",pI)
    integer acceptedI
    if tcHist
        acceptedI = Ask("Directory (absolute drive path):",inputS,tcHist)
    else
        acceptedI = Ask("Directory (absolute drive path):",inputS)
    endif
    if acceptedI
        tcGo(pI,inputS)
    endif
end

proc tcDrive(integer pI)
    integer maskI, iI
    string listS[80] = "", inputS[255] = ""
    maskI = tcDrives()
    for iI = 0 to 25
        if (maskI shr iI) & 1
            listS = listS + Chr(65+iI) + " "
        endif
    endfor
    if Ask("Drive ("+Trim(listS)+"):",inputS)
        inputS = Upper(Trim(inputS))
        if Length(inputS) == 1 and Pos(inputS,"ABCDEFGHIJKLMNOPQRSTUVWXYZ")
            tcGo(pI,inputS+':\')
        else
            tcStatus = "Enter a single available drive letter."
        endif
    endif
end

proc tcMkdir()
    string inputS[255] = "", targetS[255], dirS[255]
    dirS = GetBufferStr("dir",tcActive)
    if not GetBufferInt("valid",tcActive) or not tcSafePath(dirS)
        tcStatus = "Current directory is not available."
        return()
    endif
    if Ask("New directory name:",inputS)
        if not tcLeaf(inputS)
            tcStatus = "Invalid directory name."
            return()
        endif
        targetS = tcJoin(dirS,inputS)
        if targetS == ""
            tcStatus = "Path too long."
        elseif tcAttrs(targetS) <> -1
            tcStatus = "Name already exists."
        elseif tcWinMkdir(targetS,0)
            tcStatus = "Directory created."
            tcRefresh()
        else
            tcStatus = Format("Create directory failed (Windows error ",tcError(),").")
        endif
    endif
end

// Recursive tree operation: mode 0 preflight, 1 copy, 2 permanent delete.
// A preflight always precedes mutations; no links or unsupported names.
integer proc tcTree(string srcS, string dstS, integer modeI, integer protectI, integer depthI)
    integer aI, mI, hI, statusI, firstI, resultI, errorI
    string nameS[255], childS[255], targetS[255]
    if depthI > TC_MAXDEPTH or not tcSafePath(srcS)
        tcFailure = "Unsafe, changed, or too-deep path: " + srcS
        return(FALSE)
    endif
    aI = tcAttrs(srcS)
    if protectI and GetBufferId(srcS)
        tcFailure = "File open in TSE: " + srcS
        return(FALSE)
    endif
    if dstS <> "" and Length(dstS) > TC_MAXPATH
        tcFailure = "Destination path too long."
        return(FALSE)
    endif
    if not (aI & TC_DIR)
        if modeI == 0
            return(TRUE)
        elseif modeI == 1
            if dstS <> "" and tcWinCopy(srcS,dstS,TRUE)
                return(TRUE)
            endif
        elseif tcWinDelete(srcS)
            return(TRUE)
        endif
        errorI = tcError()
        tcFailure = Format("Windows error ",errorI,": ",srcS)
        return(FALSE)
    endif
    hI = tcDirOpen(srcS)
    if hI == -1
        tcFailure = Format("Cannot open directory (Win32 ",tcError(),"): ",srcS)
        return(FALSE)
    endif
    mI = tcAlloc(0,2048,0x3000,4)
    if not mI
        tcClose(hI)
        tcFailure = "Out of memory."
        return(FALSE)
    endif
    firstI = TRUE
    statusI = tcDirNext(hI,mI,TRUE)
    if statusI <> 0 and not tcDirComplete(statusI,firstI)
        errorI = tcNtDosError(statusI)
        tcClose(hI)
        tcFree(mI,0,0x8000)
        tcFailure = Format("Cannot enumerate: ",srcS," (",errorI,")")
        return(FALSE)
    endif
    if modeI == 1
        if dstS == "" or not tcWinMkdir(dstS,0)
            errorI = tcError()
            tcClose(hI)
            tcFree(mI,0,0x8000)
            tcFailure = Format("Cannot create destination: ",dstS," (",errorI,")")
            return(FALSE)
        endif
    endif
    resultI = TRUE
    while statusI == 0
        firstI = FALSE
        nameS = tcDirName(mI)
        if nameS <> "." and nameS <> ".."
            if not tcLeaf(nameS)
                tcFailure = "Unsupported filename in " + srcS
                resultI = FALSE
                break
            endif
            childS = tcJoin(srcS,nameS)
            targetS = ""
            if dstS <> ""
                targetS = tcJoin(dstS,nameS)
                if targetS == ""
                    tcFailure = "Destination path too long."
                    resultI = FALSE
                    break
                endif
            endif
            if childS == "" or not tcTree(childS,targetS,modeI,protectI,depthI+1)
                if childS == ""
                    tcFailure = "Source path too long."
                endif
                resultI = FALSE
                break
            endif
        endif
        statusI = tcDirNext(hI,mI,FALSE)
    endwhile
    if resultI and not tcDirComplete(statusI,firstI)
        tcFailure = Format("Enumeration error ",tcNtDosError(statusI),": ",srcS)
        resultI = FALSE
    endif
    tcClose(hI)
    tcFree(mI,0,0x8000)
    if resultI and modeI == 2
        if not tcWinRmdir(srcS)
            tcFailure = Format("Cannot remove directory (",tcError(),"): ",srcS)
            resultI = FALSE
        endif
    endif
    return(resultI)
end

// Protect both current directory locations from moves, deletes and renames.
integer proc tcGuard(string srcS, string destinationDirS, integer destructiveI)
    string realS[255], destRealS[255], leftRealS[255], rightRealS[255]
    realS = tcReal(srcS)
    if realS == ""
        tcFailure = "Cannot resolve source volume/path: " + srcS
        return(FALSE)
    endif
    if destinationDirS <> ""
        destRealS = tcReal(destinationDirS)
        if tcUnder(realS,destRealS)
            tcFailure = "Destination is the source or inside it (or unresolved)."
            return(FALSE)
        endif
    endif
    if destructiveI
        leftRealS = tcReal(GetBufferStr("dir",tcLeft))
        rightRealS = tcReal(GetBufferStr("dir",tcRight))
        if tcUnder(realS,leftRealS) or tcUnder(realS,rightRealS)
            tcFailure = "Source contains an open panel folder (or path is unresolved)."
            return(FALSE)
        endif
    endif
    return(TRUE)
end

integer proc tcApply(string srcS, string dstS, string dstDirS, integer modeI)
    integer aI, flagsI, errorI
    tcFailure = ""
    if not tcSafePath(srcS) or not tcGuard(srcS,dstDirS,modeI <> 1)
        if tcFailure == ""
            tcFailure = "Source is unsafe or no longer exists."
        endif
        return(FALSE)
    endif
    if modeI <> 3
        if dstS == "" or not tcSafePath(dstDirS)
            tcFailure = "Unsafe or too-long destination."
            return(FALSE)
        endif
        if tcAttrs(dstS) <> -1
            tcFailure = "Destination exists (not overwritten): " + dstS
            return(FALSE)
        endif
    endif
    if not tcTree(srcS,dstS,0,modeI <> 1,0)
        return(FALSE)
    endif
    if modeI == 1
        return(tcTree(srcS,dstS,1,FALSE,0))
    elseif modeI == 3
        return(tcTree(srcS,"",2,TRUE,0))
    endif
    aI = tcAttrs(srcS)
    flagsI = 2 // MOVEFILE_COPY_ALLOWED: files may cross volumes.
    if aI & TC_DIR
        flagsI = 0 // Never copy/delete a directory implicitly across volumes.
    endif
    if tcWinMove(srcS,dstS,flagsI)
        if tcAttrs(srcS) == -1
            return(TRUE)
        endif
        tcFailure = "Destination created but source remains. Inspect both panels."
        return(FALSE)
    endif
    errorI = tcError()
    tcFailure = Format("Move/rename failed (Windows error ",errorI,").")
    if (aI & TC_DIR) and errorI == 17
        tcFailure = "Cross-volume directory move is disabled; copy, verify, then delete."
    endif
    return(FALSE)
end

// Perform a batch using a stable snapshot of the displayed marks. No overwrite.
proc tcBatch(integer modeI, integer useMarksI)
    integer pI, qI, nI, iI, rowI, markedI, successI, failedI
    string srcDirS[255], dstDirS[255], nameS[255], srcS[255], dstS[255], msgS[255], kindS[1], answerS[20]
    pI = tcActive
    qI = tcOther()
    srcDirS = GetBufferStr("dir",pI)
    dstDirS = GetBufferStr("dir",qI)
    if not GetBufferInt("valid",pI) or (modeI <> 3 and not GetBufferInt("valid",qI))
        tcStatus = "Incomplete listing: refresh before operations."
        return()
    endif
    markedI = 0
    if useMarksI
        markedI = tcSelected(pI)
    endif
    GotoBufferId(pI)
    rowI = GetBufferInt("row",pI)
    if not markedI
        GotoLine(rowI)
        kindS = GetText(1,1)
        if kindS <> "1" and kindS <> "2"
            tcStatus = "Choose a file or directory first."
            return()
        endif
    endif
    nI = Max(1,markedI)
    if modeI == 3
        msgS = Format("PERMANENTLY delete ",nI," item(s) from active panel?")
        if YesNo(msgS) <> 1
            tcStatus = "Delete cancelled."
            return()
        endif
        answerS = ""
        if not Ask("Type DELETE to confirm (no Recycle Bin):",answerS) or answerS <> "DELETE"
            tcStatus = "Delete cancelled."
            return()
        endif
    else
        if modeI == 1
            msgS = "Copy "
        else
            msgS = "Move "
        endif
        if pI == tcLeft
            msgS = Format(msgS,nI," item(s) LEFT -> RIGHT? No overwrite.")
        else
            msgS = Format(msgS,nI," item(s) RIGHT -> LEFT? No overwrite.")
        endif
        if YesNo(msgS) <> 1
            tcStatus = "Operation cancelled."
            return()
        endif
    endif
    successI = 0
    failedI = 0
    GotoBufferId(pI)
    for iI = 2 to NumLines()
        GotoLine(iI)
        if (markedI and GetText(2,1) == "*") or (not markedI and iI == rowI)
            nameS = GetText(TC_NAMECOL,CurrLineLen()-TC_NAMECOL+1)
            srcS = tcJoin(srcDirS,nameS)
            dstS = ""
            if modeI <> 3
                dstS = tcJoin(dstDirS,nameS)
            endif
            if modeI == 3
                if tcApply(srcS,"","",modeI)
                    successI = successI + 1
                else
                    failedI = 1
                    break
                endif
            elseif tcApply(srcS,dstS,dstDirS,modeI)
                successI = successI + 1
            else
                failedI = 1
                break
            endif
        endif
    endfor
    tcRefresh()
    if failedI
        tcStatus = Format(successI," completed; stopped: ",tcFailure)
        Warn(Format(successI," completed; stopped. ",tcFailure,". Partial changes may remain."))
    else
        tcStatus = Format(successI," item(s) completed.")
    endif
end

proc tcRename()
    string nameS[255], newS[255], dirS[255], srcS[255], dstS[255], kindS[1]
    if not GetBufferInt("valid",tcActive)
        tcStatus = "Incomplete listing."
        return()
    endif
    nameS = tcName(tcActive)
    kindS = GetText(1,1)
    if kindS <> "1" and kindS <> "2"
        return()
    endif
    newS = nameS
    dirS = GetBufferStr("dir",tcActive)
    if not Ask("Rename highlighted item to:",newS)
        return()
    endif
    if not tcLeaf(newS)
        tcStatus = "Invalid new name."
        return()
    endif
    srcS = tcJoin(dirS,nameS)
    dstS = tcJoin(dirS,newS)
    if tcApply(srcS,dstS,dirS,2)
        tcStatus = "Renamed."
        tcRefresh()
    else
        tcStatus = tcFailure
        Warn(tcFailure)
    endif
end

proc tcChangeSort(integer modeI)
    SetBufferInt("sort",modeI,tcActive)
    tcSort(tcActive)
    SetBufferInt("row",1,tcActive)
    SetBufferInt("anchor",1,tcActive)
    SetBufferInt("top",1,tcActive)
    case modeI
        when 1 tcStatus = "Sorted by name."
        when 2 tcStatus = "Sorted by file size."
        when 3 tcStatus = "Sorted by modification date (UTC)."
    endcase
end

// x/y are relative to the interior of the commander popup.
// Drop is onto the opposite panel's displayed directory (not a child row).
integer proc tcPanelAt(integer xI, integer yI)
    if xI < 1 or xI > tcWidth or yI < 2 or yI > 4+tcVisible or xI == tcWidth/2
        return(0)
    endif
    if xI < tcWidth/2
        return(tcLeft)
    endif
    return(tcRight)
end

// The actual held state comes from user32. MouseStatus refreshes the
// TSE screen-cell coordinates. Guard against dropping outside the window
// or after loss of focus; never trigger a copy merely on a click.
integer proc tcPrimaryDown()
    integer vkI = 1
    if tcMetric(23) // SM_SWAPBUTTON
        vkI = 2
    endif
    return((tcAsyncKey(vkI) & 0x8000) <> 0)
end

integer proc tcPointerOver(integer rootI)
    integer hwndI
    string pointS[8] = ""
    if not tcCursorPoint(AdjPtr(Addr(pointS),2))
        return(FALSE)
    endif
    hwndI = tcWindowAt(PeekLong(AdjPtr(Addr(pointS),2)),PeekLong(AdjPtr(Addr(pointS),6)))
    if not hwndI
        return(FALSE)
    endif
    return(tcAncestor(hwndI,2) == rootI)
end

integer proc tcDrag(integer pI, integer xStartI, integer yStartI, integer useMarksI)
    integer rootI, xI, yI, targetI, previousI = -1
    integer movedI = FALSE
    string savedS[255], dragS[255]
    if not tcDragEnabled or not tcPrimaryDown()
        return(FALSE)
    endif
    rootI = tcForeground()
    if not rootI
        return(FALSE)
    endif
    rootI = tcAncestor(rootI,2)
    if not rootI
        return(FALSE)
    endif
    savedS = tcStatus
    // Draw once, so the pressed row is visibly highlighted during the drag.
    HideMouse()
    tcDraw()
    ShowMouse()
    while tcPrimaryDown()
        if tcForeground() <> rootI or (tcAsyncKey(27) & 0x8000)
            tcStatus = "Drag cancelled."
            return(TRUE)
        endif
        MouseStatus()
        xI = Query(MouseX)-tcX
        yI = Query(MouseY)-tcY
        if xI <> xStartI or yI <> yStartI
            movedI = TRUE
        endif
        targetI = 0
        if tcPointerOver(rootI)
            targetI = tcPanelAt(xI,yI)
        endif
        if movedI and targetI <> previousI
            if targetI and targetI <> pI
                if useMarksI
                    dragS = Format("Release to copy ",tcSelected(pI)," marked item(s) to the other panel.")
                else
                    dragS = "Release to copy highlighted item to the other panel."
                endif
            else
                dragS = "Drag to the opposite panel to copy; release elsewhere to cancel."
            endif
            HideMouse()
            tcField(1,tcHeight-3,dragS,tcWidth,tcFocus)
            ShowMouse()
            previousI = targetI
        endif
        Delay(1)
    endwhile
    // Use the RELEASE location, not the last location observed while held.
    MouseStatus()
    xI = Query(MouseX)-tcX
    yI = Query(MouseY)-tcY
    targetI = tcPanelAt(xI,yI)
    if tcForeground() <> rootI or not tcPointerOver(rootI)
        tcStatus = "Drag cancelled."
        return(TRUE)
    endif
    if targetI and targetI <> pI and (movedI or xI <> xStartI or yI <> yStartI)
        tcActive = pI
        tcStatus = "Drop: confirm copy to the other panel."
        HideMouse()
        tcField(1,tcHeight-3,tcStatus,tcWidth,tcFocus)
        ShowMouse()
        tcBatch(1,useMarksI)
        return(TRUE)
    endif
    if movedI
        tcStatus = "Drag cancelled (not dropped on the opposite panel)."
        return(TRUE)
    endif
    tcStatus = savedS
    return(FALSE)
end

// markI: 0 ordinary press (possibly drag), 1 Ctrl/right toggle,
// 2 Shift contiguous range from the most recent selection anchor.
proc tcMouseClick(integer markI)
    integer xI, yI, pI, lineI, useMarksI
    string kindS[1]
    xI = Query(MouseX)-tcX
    yI = Query(MouseY)-tcY
    pI = tcPanelAt(xI,yI)
    if not pI or yI > 3+tcVisible
        return()
    endif
    tcActive = pI
    if yI == 2
        if not markI
            tcPath(pI)
        endif
    elseif yI >= 4
        lineI = GetBufferInt("top",pI)+yI-4
        GotoBufferId(pI)
        if lineI <= NumLines()
            SetBufferInt("row",lineI,pI)
            GotoLine(lineI)
            kindS = GetText(1,1)
            if markI == 1
                tcSelection(pI,0)
                SetBufferInt("anchor",lineI,pI)
            elseif markI == 2
                tcRange(pI)
            else
                useMarksI = GetText(2,1) == "*"
                if kindS == "1" or kindS == "2"
                    if tcDrag(pI,xI,yI,useMarksI)
                        return()
                    endif
                endif
                // A plain click selects only the pointed item implicitly.
                // Do this AFTER drag detection so a marked group can be dragged.
                tcSelection(pI,2)
                SetBufferInt("anchor",lineI,pI)
            endif
        endif
    endif
end

proc tcHelp()
    integer previousI = GetBufferId()
    integer helpI = CreateTempBuffer()
    if not helpI
        return()
    endif
    AddLine("Startup: tsecommander [left-directory] [right-directory]")
    AddLine("Quote paths containing spaces; omitted paths use INI defaults.")
    AddLine("Tab / Left / Right     Switch active panel")
    AddLine("Up / Down / PgUp / PgDn / Home / End: navigate")
    AddLine("Enter                  Open directory or edit file and exit")
    AddLine("Backspace              Parent directory")
    AddLine("F2                     Enter full directory path")
    AddLine("Alt+F1 / Alt+F2        Select left / right drive")
    AddLine("F3                     Read-only disk preview (up to 1 MiB)")
    AddLine("F4                     Edit highlighted file and exit")
    AddLine("Space / Ctrl+Space     Toggle highlighted mark")
    AddLine("Insert                 Toggle mark and advance")
    AddLine("Type filename          Speed search entire panel")
    AddLine("Ctrl+L                 Next matching filename")
    AddLine("Backspace / Esc        Edit / clear speed prefix")
    AddLine("Shift+Space            Space in active speed prefix")
    AddLine("Ctrl+click / Right     Toggle mark; repeat for multiple")
    AddLine("Shift+click            Select continuous filename range")
    AddLine("Shift+Up/Down          Extend or shrink anchored range")
    AddLine("Ctrl+Up/Down           Move highlight without changing marks")
    AddLine("Drag item across       Copy; confirm before writing")
    AddLine("Ctrl+A / Ctrl+D        Mark all / clear all")
    AddLine("F5 / F6                Copy / move to other panel")
    AddLine("Shift+F6               Rename highlighted item")
    AddLine("F7                     New directory")
    AddLine("F8                     Permanent delete; twice confirmed")
    AddLine("F9                     Cycle name, size, date sort")
    AddLine("Ctrl+F3 / F5 / F6      Name / date / size sort")
    AddLine("Ctrl+U / Ctrl+R        Swap panels / refresh both")
    AddLine("F10 / Esc              Exit")
    AddLine("")
    AddLine("No overwrites, no links, no unsupported paths.")
    AddLine("Cross-volume directory move: copy, verify, then delete.")
    AddLine("Refresh clears marks. Errors stop the batch.")
    BegFile()
    lList(" TSE Commander Help ",Min(tcWidth-4,78),Min(tcHeight-4,25),_ENABLE_HSCROLL_)
    AbandonFile(helpI)
    GotoBufferId(previousI)
end

// MacroCmdLine contains only the arguments, not the macro filename.
// Accept exactly zero, one or two tokens. Double quotes protect spaces;
// an empty quoted token leaves the corresponding INI default unchanged.
// Backslashes are literal, including the final backslash inside quotes.
integer proc tcArgSpace(string cS)
    return(cS == " " or cS == Chr(9))
end

integer proc tcParseArgs(string commandS, var string leftS, var string rightS)
    integer iI = 1, nI, countI = 0
    string tokenS[255] = ""
    string cS[1] = ""
    leftS = ""
    rightS = ""
    nI = Length(commandS)
    // TSE 4.50's documented MacroCmdLine capacity is 128 characters.
    // Reject a boundary-length string rather than risk a truncated path.
    if nI >= 128
        return(FALSE)
    endif
    while iI <= nI
        while iI <= nI and tcArgSpace(SubStr(commandS,iI,1))
            iI = iI + 1
        endwhile
        if iI > nI
            break
        endif
        countI = countI + 1
        if countI > 2
            return(FALSE)
        endif
        tokenS = ""
        if SubStr(commandS,iI,1) == '"'
            iI = iI + 1
            while iI <= nI and SubStr(commandS,iI,1) <> '"'
                tokenS = tokenS + SubStr(commandS,iI,1)
                iI = iI + 1
            endwhile
            if iI > nI
                return(FALSE)
            endif
            iI = iI + 1
            if iI <= nI and not tcArgSpace(SubStr(commandS,iI,1))
                return(FALSE)
            endif
        else
            while iI <= nI and not tcArgSpace(SubStr(commandS,iI,1))
                cS = SubStr(commandS,iI,1)
                if cS == '"'
                    return(FALSE)
                endif
                tokenS = tokenS + cS
                iI = iI + 1
            endwhile
        endif
        if countI == 1
            leftS = tokenS
        else
            rightS = tokenS
        endif
    endwhile
    return(TRUE)
end

proc tcSettings(string leftS, string rightS)
    string macroS[255], defaultS[255], dirS[255]
    macroS = CurrMacroFilename()
    tcIni = SplitPath(macroS,_DRIVE_|_PATH_)+"tsecommander.ini"
    if not FileExists(tcIni)
        dirS = SearchPath("tsecommander.ini",Query(TSEPath),"mac")
        if dirS <> ""
            tcIni = dirS
        endif
    endif
    tcRemember = GetProfileInt("General","rememberDirectories",1,tcIni)
    tcShowHidden = GetProfileInt("General","showHidden",1,tcIni)
    tcShowSystem = GetProfileInt("General","showSystem",0,tcIni)
    tcMouse = GetProfileInt("General","mouse",1,tcIni)
    tcDragEnabled = GetProfileInt("General","dragDrop",1,tcIni)
    tcSpeedEnabled = GetProfileInt("General","speedKey",1,tcIni)
    tcSpeedSeconds = Max(1,Min(60,GetProfileInt("General","speedKeyTimeout",3,tcIni)))
    tcBase = GetProfileInt("Display","normal",31,tcIni)
    tcHead = GetProfileInt("Display","header",112,tcIni)
    tcFocus = GetProfileInt("Display","cursor",47,tcIni)
    tcMark = GetProfileInt("Display","marked",30,tcIni)
    tcDim = GetProfileInt("Display","link",23,tcIni)
    defaultS = tcDirectory(CurrDir())
    if defaultS == ""
        defaultS = tcDirectory("C:\")
    endif
    dirS = tcDirectory(GetProfileStr("LeftPanel","directory",defaultS,tcIni))
    if dirS == ""
        dirS = defaultS
    endif
    SetBufferStr("dir",dirS,tcLeft)
    dirS = tcDirectory(GetProfileStr("RightPanel","directory",defaultS,tcIni))
    if dirS == ""
        dirS = defaultS
    endif
    SetBufferStr("dir",dirS,tcRight)
    // Nonempty startup parameters were already validated by Main.
    if leftS <> ""
        SetBufferStr("dir",leftS,tcLeft)
    endif
    if rightS <> ""
        SetBufferStr("dir",rightS,tcRight)
    endif
    SetBufferInt("sort",Max(1,Min(3,GetProfileInt("LeftPanel","sort",1,tcIni))),tcLeft)
    SetBufferInt("sort",Max(1,Min(3,GetProfileInt("RightPanel","sort",1,tcIni))),tcRight)
end

proc tcSave()
    if tcRemember
        WriteProfileStr("LeftPanel","directory",GetBufferStr("dir",tcLeft),tcIni)
        WriteProfileStr("RightPanel","directory",GetBufferStr("dir",tcRight),tcIni)
        WriteProfileStr("LeftPanel","sort",Str(GetBufferInt("sort",tcLeft)),tcIni)
        WriteProfileStr("RightPanel","sort",Str(GetBufferInt("sort",tcRight)),tcIni)
    endif
end

integer proc tcSelfTest()
    string leftS[255] = ""
    string rightS[255] = ""
    if not tcParseArgs("",leftS,rightS) or leftS <> "" or rightS <> ""
        return(FALSE)
    endif
    if not tcParseArgs('C:\left "D:\right folder"',leftS,rightS) or leftS <> 'C:\left' or rightS <> 'D:\right folder'
        return(FALSE)
    endif
    if not tcParseArgs('"" "D:\"',leftS,rightS) or leftS <> "" or rightS <> 'D:\'
        return(FALSE)
    endif
    if not tcParseArgs('C:\left',leftS,rightS) or leftS <> 'C:\left' or rightS <> ""
        return(FALSE)
    endif
    if tcParseArgs('"C:\left',leftS,rightS) or tcParseArgs('C:\a D:\b E:\c',leftS,rightS)
        return(FALSE)
    endif
    if not tcDirComplete(TC_NT_END,FALSE) or not tcDirComplete(TC_NT_EMPTY,TRUE) or tcDirComplete(TC_NT_EMPTY,FALSE) or tcDirComplete(0xC0000022,FALSE)
        return(FALSE)
    endif
    if tcFit("abcdef",4) <> "abc~" or tcFit("a",3) <> "a  "
        return(FALSE)
    endif
    if tcSize(0,0) <> "0" or tcSize(0,-1) <> "4294967295" or tcSize(1,0) <> "4294967296" or tcSize(-1,-1) <> "18446744073709551615"
        return(FALSE)
    endif
    if not tcLeaf("folder name.txt") or tcLeaf("..") or tcLeaf("CON.txt") or tcLeaf("a/b") or tcLeaf("bad.")
        return(FALSE)
    endif
    if tcJoin('C:\',"test") <> 'C:\test' or tcParent('C:\test') <> 'C:\' or tcParent('C:\') <> 'C:\'
        return(FALSE)
    endif
    if not tcUnder("volume\folder","volume\folder\child") or tcUnder("volume\folder","volume\folder2")
        return(FALSE)
    endif
    return(TRUE)
end

proc Main()
    integer keyI, cursorI, tempI
    string commandS[255] = Query(MacroCmdLine)
    string leftS[255] = ""
    string rightS[255] = ""
    string canonicalS[255] = ""
    if not tcSelfTest()
        Warn("TSE Commander: internal size/path self-test failed.")
        return()
    endif
    if Query(ScreenCols) < 84 or Query(ScreenRows) < 22
        Warn("TSE Commander requires at least 84 columns and 22 rows.")
        return()
    endif
    if not tcParseArgs(commandS,leftS,rightS)
        Warn('Usage: tsecommander [left-directory] [right-directory]. Quote spaces; arguments must total less than 128 characters.')
        return()
    endif
    // Do not silently use the wrong directory when an explicit argument
    // is invalid; validate both before creating any panel or doing I/O.
    if leftS <> ""
        canonicalS = tcDirectory(leftS)
        if canonicalS == ""
            Warn("Invalid left directory: "+leftS)
            return()
        endif
        leftS = canonicalS
    endif
    if rightS <> ""
        canonicalS = tcDirectory(rightS)
        if canonicalS == ""
            Warn("Invalid right directory: "+rightS)
            return()
        endif
        rightS = canonicalS
    endif
    tcOriginal = GetBufferId()
    tcLeft = CreateTempBuffer()
    tcRight = CreateTempBuffer()
    if not tcLeft or not tcRight
        if tcLeft
            AbandonFile(tcLeft)
        endif
        if tcRight
            AbandonFile(tcRight)
        endif
        GotoBufferId(tcOriginal)
        Warn("Cannot allocate panel buffers.")
        return()
    endif
    if not tcHist
        tcHist = GetFreeHistory("tsecommander:directory")
    endif
    tcActive = tcLeft
    tcExit = 0
    tcEdit = ""
    tcSpeedText = ""
    tcSpeedPanel = 0
    tcStatus = "Ready. Operations use marked items or the highlighted item."
    tcSettings(leftS,rightS)
    tcRefresh()
    // Save the editor display, not a temporary panel buffer's display.
    GotoBufferId(tcOriginal)
    if not PopWinOpen(1,1,Query(ScreenCols),Query(ScreenRows),1," TSE Commander 1.0.0.0.6 ",tcHead)
        AbandonFile(tcLeft)
        AbandonFile(tcRight)
        GotoBufferId(tcOriginal)
        Warn("Cannot open commander window.")
        return()
    endif
    // PopWinX1/Y1 are the actual interior origins; the mouse uses
    // absolute coordinates, so store origin minus one for existing hit tests.
    tcWidth = Query(PopWinCols)
    tcHeight = Query(PopWinRows)
    tcX = Query(PopWinX1)-1
    tcY = Query(PopWinY1)-1
    tcVisible = tcHeight-8
    if tcWidth < 82 or tcVisible < 1
        PopWinClose()
        AbandonFile(tcLeft)
        AbandonFile(tcRight)
        GotoBufferId(tcOriginal)
        UpdateDisplay(_ALL_WINDOWS_REFRESH_|_HELPLINE_REFRESH_)
        Warn("Commander display is too small.")
        return()
    endif
    cursorI = SetCursorOff()
    while not tcExit
        if tcMouse
            HideMouse()
        endif
        tcDraw()
        if tcMouse
            ShowMouse()
        endif
        keyI = GetKey(_EQUATEENHANCED_KBD_)
        // Plain ASCII letters/digits/punctuation feed the speed prefix.
        // Space is always the mark-toggle key; Shift+Space can type a space.
        if keyI >= 33 and keyI <= 126
            tcSpeedChar(keyI)
        else
            if keyI <> <BackSpace> and keyI <> <Escape> and keyI <> <Ctrl l> and keyI <> <Shift Spacebar>
                tcSpeedClear()
            endif
            case keyI
            when <Escape>
                if tcSpeedText <> ""
                    tcSpeedClear()
                else
                    tcExit = 1
                endif
            when <F10> tcExit = 1
            when <Ctrl l>
                if tcSpeedText <> ""
                    tcSpeedTick = GetClockTicks()
                    tcSpeedFind(TRUE)
                endif
            when <Shift Spacebar>
                if tcSpeedText <> ""
                    tcSpeedTick = GetClockTicks()
                    tcSpeedChar(32)
                endif
            when <F1> tcHelp()
            when <F2> tcPath(tcActive)
            when <F3> tcEnter(tcActive,TRUE)
            when <F4>, <Enter> tcEnter(tcActive,FALSE)
            when <F5> tcBatch(1,TRUE)
            when <F6> tcBatch(2,TRUE)
            when <Shift F6> tcRename()
            when <F7> tcMkdir()
            when <F8> tcBatch(3,TRUE)
            when <F9> tcChangeSort((GetBufferInt("sort",tcActive) mod 3)+1)
            when <Tab>, <Shift Tab> tcActive = tcOther()
            when <CursorLeft> tcActive = tcLeft
            when <CursorRight> tcActive = tcRight
            when <CursorUp>, <Ctrl CursorUp> tcArrow(-1,FALSE)
            when <CursorDown>, <Ctrl CursorDown> tcArrow(1,FALSE)
            when <Shift CursorUp> tcArrow(-1,TRUE)
            when <Shift CursorDown> tcArrow(1,TRUE)
            when <PgUp> tcArrow(-tcVisible,FALSE)
            when <PgDn> tcArrow(tcVisible,FALSE)
            when <Shift PgUp> tcArrow(-tcVisible,TRUE)
            when <Shift PgDn> tcArrow(tcVisible,TRUE)
            when <Home> tcArrow(-TC_LIMIT-1,FALSE)
            when <End> tcArrow(TC_LIMIT+1,FALSE)
            when <Shift Home> tcArrow(-TC_LIMIT-1,TRUE)
            when <Shift End> tcArrow(TC_LIMIT+1,TRUE)
            when <BackSpace>
                if tcSpeedText <> ""
                    tcSpeedBack()
                else
                    tcGo(tcActive,tcParent(GetBufferStr("dir",tcActive)))
                endif
            when <Ins>
                tcSelection(tcActive,0)
                tcArrow(1,FALSE)
            when <Spacebar>, <Ctrl Spacebar>
                tcSelection(tcActive,0)
                SetBufferInt("anchor",GetBufferInt("row",tcActive),tcActive)
            when <Ctrl a> tcSelection(tcActive,1)
            when <Ctrl d> tcSelection(tcActive,2)
            when <Ctrl r> tcRefresh()
            when <Ctrl u>
                tempI = tcLeft
                tcLeft = tcRight
                tcRight = tempI
            when <Ctrl F3> tcChangeSort(1)
            when <Ctrl F5> tcChangeSort(3)
            when <Ctrl F6> tcChangeSort(2)
            when <Alt F1> tcDrive(tcLeft)
            when <Alt F2> tcDrive(tcRight)
            when <LeftBtn>
                if tcMouse
                    tcMouseClick(0)
                endif
            when <Shift LeftBtn>
                if tcMouse
                    tcMouseClick(2)
                endif
            when <RightBtn>, <Ctrl LeftBtn>
                if tcMouse
                    tcMouseClick(1)
                endif
            when <WheelUp>
                if tcMouse
                    tcMoveRow(tcActive,-3)
                endif
            when <WheelDown>
                if tcMouse
                    tcMoveRow(tcActive,3)
                endif
            endcase
        endif
    endwhile
    tcSave()
    PopWinClose()
    if cursorI
        SetCursorOn()
    endif
    AbandonFile(tcLeft)
    AbandonFile(tcRight)
    GotoBufferId(tcOriginal)
    // Only refresh after closing the popup and restoring the original buffer.
    UpdateDisplay(_ALL_WINDOWS_REFRESH_|_HELPLINE_REFRESH_)
    if tcEdit <> ""
        if not EditFile('"'+tcEdit+'"')
            Warn("Could not open file in TSE.")
        endif
    endif
end
