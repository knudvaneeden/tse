// TSE Commander 1.0.0.0.17 - automatic native SAL sanity tests.
// Compile this file with SC32 and execute tsecommandersanity inside TSE.
#define TC_SANITY 1
#include ["tsecommander.s"]

integer tcTests = 0, tcErrors = 0

proc tcCheck(integer okI, integer lineI, integer columnI, string messageS)
    tcTests = tcTests+1
    if okI
        tcLog("tsecommandersanity.s",lineI,columnI,"INFO","PASS: "+messageS)
    else
        tcErrors = tcErrors+1
        tcLog("tsecommandersanity.s",lineI,columnI,"ERROR","FAIL: "+messageS)
    endif
end

integer proc tcWriteFixture(string fileS, string textS)
    integer previousI = GetBufferId(), fileI = CreateTempBuffer(), okI = FALSE
    if fileI
        if not FileExists(fileS) and AddLine(textS)
            okI = SaveAs(fileS,_DONT_PROMPT_)
        endif
        AbandonFile(fileI)
        GotoBufferId(previousI)
    endif
    return(okI)
end

integer proc tcReadFixture(string fileS, string expectedS)
    integer previousI = GetBufferId(), fileI = CreateTempBuffer(), okI = FALSE
    if fileI
        if LoadBuffer(fileS)
            BegFile()
            okI = GetText(1,255) == expectedS
        endif
        AbandonFile(fileI)
        GotoBufferId(previousI)
    endif
    return(okI)
end

integer proc tcFindRow(integer panelI, string nameS)
    integer iI
    GotoBufferId(panelI)
    for iI = 2 to NumLines()
        GotoLine(iI)
        if GetText(TC_NAMECOL,255) == nameS
            return(iI)
        endif
    endfor
    return(0)
end

// Exercise the real event handlers with injected popup-relative coordinates.
// No hardware, modal prompts, drag transfer, or external test runner needed.
proc tcTestMouseLogic()
    integer savedVisibleI = tcVisible
#ifdef LINUX
    integer savedHeightI = tcHeight
#endif
    tcWidth = 80
    tcVisible = 5
    tcActive = tcLeft
    SetBufferInt("top",1,tcLeft)
    SetBufferInt("row",1,tcLeft)
    SetBufferInt("anchor",1,tcLeft)
    SetBufferInt("top",1,tcRight)
    SetBufferInt("row",1,tcRight)
    SetBufferInt("anchor",1,tcRight)
    tcSelection(tcLeft,2)
    tcSelection(tcRight,2)
    tcCheck(tcPanelAt(2,2) == tcLeft and tcPanelAt(42,2) == tcRight,73,5,"Mouse: hit-test both panel headings")
    tcCheck(tcPanelAt(40,5) == 0 and tcPanelAt(0,5) == 0 and tcPanelAt(81,5) == 0,74,5,"Mouse: reject divider and outside columns")
    tcCheck(tcPanelAt(2,1) == 0 and tcPanelAt(2,10) == 0,75,5,"Mouse: reject outside rows")
    tcMouseClickAt(0,2,5,FALSE)
    tcCheck(tcActive == tcLeft and GetBufferInt("row",tcLeft) == 2,77,5,"Mouse: left click highlights file row")
    tcMouseClickAt(1,2,5,FALSE)
    tcCheck(tcSelected(tcLeft) == 1,79,5,"Mouse: right or Ctrl click toggles mark on")
    tcMouseClickAt(1,2,5,FALSE)
    tcCheck(tcSelected(tcLeft) == 0,81,5,"Mouse: right or Ctrl click toggles mark off")
    tcMouseClickAt(1,2,5,FALSE)
    tcMouseClickAt(1,2,6,FALSE)
    tcCheck(tcSelected(tcLeft) == 2,84,5,"Mouse: Ctrl clicks retain multiple marks")
    tcMouseClickAt(0,2,5,FALSE)
    tcMouseClickAt(2,2,7,FALSE)
    tcCheck(tcSelected(tcLeft) == 3,87,5,"Mouse: Shift click marks anchored range")
    tcMouseClickAt(2,2,6,FALSE)
    tcCheck(tcSelected(tcLeft) == 2,89,5,"Mouse: Shift click shrinks range")
    tcMouseClickAt(0,42,4,FALSE)
    tcCheck(tcActive == tcRight and GetBufferInt("row",tcRight) == 1,91,5,"Mouse: click switches to right panel")
    tcMouseClickAt(0,42,7,FALSE)
    tcCheck(GetBufferInt("row",tcRight) == 1,93,5,"Mouse: empty row does not select nonexistent item")
    tcMouseClickAt(0,40,5,FALSE)
    tcCheck(tcActive == tcRight,95,5,"Mouse: divider click leaves active panel unchanged")
    tcCheck(tcDropTarget(tcLeft,42,5) == tcRight and tcDropTarget(tcRight,2,5) == tcLeft,96,5,"Mouse: both cross-panel drop directions")
    tcCheck(tcDropTarget(tcLeft,2,5) == 0 and tcDropTarget(tcLeft,40,5) == 0 and tcDropTarget(tcLeft,0,5) == 0,97,5,"Mouse: cancel same-panel, divider and outside drop")
    tcVisible = 2
    SetBufferInt("row",1,tcLeft)
    SetBufferInt("top",1,tcLeft)
    tcMouseWheelAt(2,4,3)
    tcCheck(tcActive == tcLeft and GetBufferInt("row",tcLeft) == 4 and GetBufferInt("top",tcLeft) == 3,102,5,"Mouse: wheel down scrolls hovered panel")
    tcMouseWheelAt(2,4,-3)
    tcCheck(GetBufferInt("row",tcLeft) == 1 and GetBufferInt("top",tcLeft) == 1,104,5,"Mouse: wheel up scrolls back")
    tcMouseWheelAt(40,4,3)
    tcCheck(GetBufferInt("row",tcLeft) == 1,106,5,"Mouse: wheel over divider ignored")
    tcSelection(tcLeft,2)
    tcSelection(tcRight,2)
    SetBufferInt("anchor",1,tcLeft)
    SetBufferInt("anchor",1,tcRight)
#ifdef LINUX
    tcHeight = 16
    tcVisible = 5
    tcCheck(tcMouseMarkMode(<LeftBtn>,_CTRL_KEY_) == 1,114,5,"Linux Ctrl mouse flag fallback")
    tcCheck(tcMouseMarkMode(<LeftBtn>,_LEFT_SHIFT_KEY_) == 2,115,5,"Linux Shift mouse flag fallback")
    tcCheck(tcLinuxLeftHeld(1),116,5,"Linux MouseStatus raw held-left mask accepted")
    tcCheck(tcLinuxLeftHeld(<LeftBtn>),117,5,"Linux MouseStatus encoded left event accepted")
    tcCheck(not tcLinuxLeftHeld(0) and not tcLinuxLeftHeld(2) and not tcLinuxLeftHeld(3),118,5,"Linux released/right/mixed button masks not left-only")
    tcCheck(tcMouseMarkMode(<LeftBtn>,0) == 0,119,5,"Linux plain click stays plain")
    tcActive = tcLeft
    tcMouseClickAt(0,2,5,FALSE)
    tcMouseFallbackAt(2,tcHeight-1,TRUE)
    tcMouseFallbackAt(2,7,TRUE)
    tcCheck(tcSelected(tcLeft) == 3 and tcMouseMode == 0,124,5,"Linux mouse range button works without Shift")
    tcMouseFallbackAt(15,tcHeight-1,TRUE)
    tcMouseFallbackAt(42,5,TRUE)
    tcCheck(tcStatus == "Copy target accepted (test only)." and tcMouseMode == 0,127,5,"Linux click-to-copy opposite panel targets source")
    tcMouseFallbackAt(15,tcHeight-1,TRUE)
    tcMouseFallbackAt(2,5,TRUE)
    tcCheck(tcStatus == "Mouse action cancelled." and tcMouseMode == 0,130,5,"Linux click-to-copy cancels same-panel destination")
    tcSelection(tcLeft,2)
    SetBufferInt("anchor",1,tcLeft)
    tcHeight = savedHeightI
#endif
    tcVisible = savedVisibleI
    tcActive = tcLeft
end

// Exercise post-release directory clicks against the private fixture tree.
proc tcTestMouseNavigation(string leftS, string rightS, string nestedS)
    integer visibleI = tcVisible, openI = tcOpenDirClick, rowI
    tcVisible = 8
    tcOpenDirClick = TRUE
    tcActive = tcLeft
    tcGo(tcLeft,leftS)
    rowI = tcFindRow(tcLeft,"nested folder")
    if rowI > 0
        tcMouseClickAt(1,2,rowI+3,2)
        tcCheck(GetBufferStr("dir",tcLeft) == leftS and tcSelected(tcLeft) == 1,149,9,"Mouse Ctrl/right click marks directory without opening")
        tcSelection(tcLeft,2)
        SetBufferInt("anchor",rowI,tcLeft)
        tcMouseClickAt(2,2,rowI+3,2)
        tcCheck(GetBufferStr("dir",tcLeft) == leftS and tcSelected(tcLeft) == 1,153,9,"Mouse Shift click selects directory without opening")
        tcOpenDirClick = FALSE
        tcMouseClickAt(0,2,rowI+3,2)
        tcCheck(GetBufferStr("dir",tcLeft) == leftS and tcName(tcLeft) == "nested folder",156,9,"Mouse single-click opening can be disabled")
        tcOpenDirClick = TRUE
        tcMouseClickAt(0,2,rowI+3,2)
        tcCheck(GetBufferStr("dir",tcLeft) == nestedS and GetBufferInt("valid",tcLeft),159,9,"Mouse normal left click opens directory")
        tcMouseClickAt(0,2,4,2)
        tcCheck(GetBufferStr("dir",tcLeft) == leftS,161,9,"Mouse left click opens parent directory")
    else
        tcCheck(FALSE,163,9,"Locate directory for mouse navigation test")
    endif
    tcGo(tcLeft,leftS)
    rowI = tcFindRow(tcLeft,"alpha.txt")
    if rowI > 0
        tcMouseClickAt(0,2,rowI+3,2)
        tcCheck(GetBufferStr("dir",tcLeft) == leftS and tcName(tcLeft) == "alpha.txt" and not tcExit,169,9,"Mouse normal left click highlights file, does not edit")
    endif
    tcMouseClickAt(0,42,4,2)
    tcCheck(tcActive == tcRight and GetBufferStr("dir",tcRight) == tcParent(rightS),172,5,"Mouse opens parent in right panel")
    rowI = tcFindRow(tcRight,"right")
    if rowI > 0
        tcMouseClickAt(0,42,rowI+3,2)
        tcCheck(GetBufferStr("dir",tcRight) == rightS and GetBufferStr("dir",tcLeft) == leftS,176,9,"Mouse opens directory in right panel only")
    else
        tcCheck(FALSE,178,9,"Locate right-panel directory for mouse navigation")
    endif
    tcGo(tcLeft,leftS)
    tcGo(tcRight,rightS)
    tcActive = tcLeft
    tcVisible = visibleI
    tcOpenDirClick = openI
end

// Opt-in hardware/terminal test. Works in a disposable panel view only.
// The test will NOT copy files, even when a native drag is detected.
proc tcTestPhysicalMouse()
    integer iI, keyI, wantI, xI, yI, cursorI, oldVisibleI = tcVisible, originalI = GetBufferId()
    integer stepsI = 5, flagsI, observedI
    string promptS[120]
#ifdef LINUX
    integer targetI, mouseCursorI
    stepsI = 6
#endif
    if Query(ScreenCols) < 84 or Query(ScreenRows) < 22
        tcCheck(FALSE,198,9,"Physical mouse test requires at least 84 x 22 screen")
        return()
    endif
    if not PopWinOpen(1,1,Query(ScreenCols),Query(ScreenRows),1," TSE Commander mouse sanity ",112)
        tcCheck(FALSE,202,9,"Open physical mouse test window")
        return()
    endif
    tcWidth = Query(PopWinCols)
    tcHeight = Query(PopWinRows)
    tcX = Query(PopWinX1)-1
    tcY = Query(PopWinY1)-1
    tcVisible = tcHeight-8
    tcBase = 31
    tcHead = 112
    tcFocus = 47
    tcMark = 30
    tcDim = 23
    tcActive = tcLeft
    cursorI = SetCursorOff()
#ifdef LINUX
    mouseCursorI = SetMouseCursor(_MC_ARROW_)
    tcLog("tsecommandersanity.s",219,5,"INFO",Format("Linux SetMouseCursor(_MC_ARROW_) returned ",mouseCursorI))
#endif
    for iI = 1 to stepsI
        case iI
            when 1
                promptS = "1: LEFT click a left-panel file row. Esc skips remaining."
                wantI = <LeftBtn>
            when 2
                promptS = "2: RIGHT click a left-panel file row."
                wantI = <RightBtn>
            when 3
                promptS = "3: CTRL+LEFT click a left-panel file row."
                wantI = <Ctrl LeftBtn>
            when 4
                promptS = "4: SHIFT+LEFT click a left-panel file row."
                wantI = <Shift LeftBtn>
            when 5
                promptS = "5: Wheel DOWN over the left panel."
                wantI = <WheelDown>
            when 6
                promptS = "6: Drag a left-panel file to right panel; no copy."
                wantI = <LeftBtn>
        endcase
        tcStatus = promptS
        HideMouse()
        tcDraw()
        ShowMouse()
#ifdef LINUX
        SetMouseCursor(_MC_ARROW_)
#endif
        repeat
            keyI = GetKey(_EQUATEENHANCED_KBD_)
            flagsI = GetKeyFlags()
            if iI == 5 and keyI <> <WheelDown> and keyI <> <WheelUp> and keyI <> <Escape>
                tcLog("tsecommandersanity.s",253,17,"INFO",Format("Ignored unrelated key before wheel test: ",keyI))
            elseif iI == 6 and keyI <> <LeftBtn> and keyI <> <Escape>
                tcLog("tsecommandersanity.s",255,17,"INFO",Format("Ignored unrelated key before drag test: ",keyI))
            endif
        until keyI == <Escape> or (iI <> 5 and iI <> 6) or (iI == 5 and (keyI == <WheelDown> or keyI == <WheelUp>)) or (iI == 6 and keyI == <LeftBtn>)
        observedI = keyI
#ifdef LINUX
        if keyI == <LeftBtn> and (iI == 3 or iI == 4)
            case tcMouseMarkMode(keyI,flagsI)
                when 1 observedI = <Ctrl LeftBtn>
                when 2 observedI = <Shift LeftBtn>
            endcase
        endif
#endif
        xI = Query(MouseX)-tcX
        yI = Query(MouseY)-tcY
        if keyI == <Escape>
            tcLog("tsecommandersanity.s",270,13,"WARN","Remaining physical mouse steps skipped by user.")
            break
        endif
        tcLog("tsecommandersanity.s",273,9,"INFO",Format("Mouse event step ",iI,": key=",keyI," effective=",observedI," expected=",wantI," flags=",flagsI," x=",xI," y=",yI))
        tcCheck(observedI == wantI and tcPanelAt(xI,yI) == tcLeft and yI >= 4 and yI <= 3+tcVisible,274,9,Format("Physical Linux/Windows mouse event step ",iI))
        if observedI == wantI and tcPanelAt(xI,yI) == tcLeft and yI >= 4 and yI <= 3+tcVisible
            case iI
                when 1 tcMouseClickAt(0,xI,yI,FALSE)
                when 2,3 tcMouseClickAt(1,xI,yI,FALSE)
                when 4 tcMouseClickAt(2,xI,yI,FALSE)
                when 5 tcMouseWheelAt(xI,yI,3)
#ifdef LINUX
                when 6
                    targetI = tcLinuxDragTarget(tcLeft,xI,yI)
                    tcCheck(targetI == tcRight,284,21,"Physical Linux native drag/release reaches right panel")
#endif
            endcase
        endif
    endfor
    HideMouse()
#ifdef LINUX
    if mouseCursorI
        SetMouseCursor(mouseCursorI)
    endif
#endif
    PopWinClose()
    ShowMouse()
    if cursorI
        SetCursorOn()
    endif
    tcVisible = oldVisibleI
    tcActive = tcLeft
    tcSelection(tcLeft,2)
    tcSelection(tcRight,2)
    tcMoveRow(tcLeft,-TC_LIMIT-1)
    tcMoveRow(tcRight,-TC_LIMIT-1)
    GotoBufferId(originalI)
    UpdateDisplay(_ALL_WINDOWS_REFRESH_|_HELPLINE_REFRESH_)
end

#ifdef LINUX
proc tcTestListCompletion()
    integer previousI = GetBufferId(), listI = CreateTempBuffer()
    if listI
        AddLine("directory|4096|2026-12-30 20:00:00 +0000|.|#")
        AddLine("TC_LIST_COMPLETE")
        tcCheck(tcLinuxListEnd(listI) == 1,316,9,"Linux completion marker accepts complete listing")
        EmptyBuffer()
        AddLine("directory|4096|2026-12-30 20:00:00 +0000|.|#")
        tcCheck(tcLinuxListEnd(listI) == 0,319,9,"Linux completion marker rejects incomplete listing")
        EmptyBuffer()
        AddLine("TC_LIST_COMPLETE")
        tcCheck(tcLinuxListEnd(listI) == 0,322,9,"Linux completion marker rejects missing root record")
        AbandonFile(listI)
        GotoBufferId(previousI)
    else
        tcCheck(FALSE,326,9,"Allocate Linux completion marker test buffer")
    endif
end
#endif

proc tcTestLargeSpeed()
    integer previousI = GetBufferId(), savedActiveI = tcActive, savedVisibleI = tcVisible
    integer listI = CreateTempBuffer(), okI = TRUE, iI
    integer enabledI = tcSpeedEnabled, secondsI = tcSpeedSeconds
    string prefixS[20] = "TSECOMMANDER"
    if not listI
        tcCheck(FALSE,337,9,"Allocate large speed-search test panel")
        return()
    endif
    tcActive = listI
    tcVisible = 5
    tcSpeedEnabled = TRUE
    tcSpeedSeconds = 60
    AddLine("0 "+Format("":20,"":10)+"..")
    for iI = 1 to 30001
        if not AddLine("2 "+Format("0":20:'0')+"2026-12-30"+Format("sample",iI))
            okI = FALSE
            break
        endif
    endfor
    if okI
        okI = AddLine("2 "+Format("0":20:'0')+"2026-12-30"+"tsecommander.s")
    endif
    tcCheck(okI and NumLines() == 30003 and TC_LIMIT == 50000,354,5,"Panel supports more than 30000 entries; limit is 50000")
    if okI
        SetBufferInt("row",1,listI)
        SetBufferInt("top",1,listI)
        tcSpeedClear()
        for iI = 1 to Length(prefixS)
            tcSpeedChar(Asc(SubStr(prefixS,iI,1)))
        endfor
        tcCheck(tcName(listI) == "tsecommander.s" and GetBufferInt("row",listI) == 30003,362,9,"Uppercase speedkey typing finds TSECOMMANDER beyond entry 30000")
    endif
    tcSpeedClear()
    tcSpeedEnabled = enabledI
    tcSpeedSeconds = secondsI
    tcActive = savedActiveI
    tcVisible = savedVisibleI
    AbandonFile(listI)
    GotoBufferId(previousI)
end

proc tcTestFiles()
    integer originalI = GetBufferId(), rowI, okI, iI, openedI
#ifdef LINUX
    integer linkResultI
    string linkS[255] = ""
#endif
    string rootS[255] = "", leftS[255] = "", rightS[255] = "", nestedS[255] = "", childS[255] = ""
    string srcS[255] = "", dstS[255] = "", renameS[255] = "", emptyS[255] = "", hiddenS[255] = ""
    string temporaryS[255] = tcDirectory(GetTempPath())
    if temporaryS == ""
        temporaryS = tcDirectory(CurrDir())
    endif
    if temporaryS == ""
        tcCheck(FALSE,386,9,"Locate a safe temporary directory")
        return()
    endif
    rootS = MakeTempName(temporaryS,"tmp")
    if rootS == "" or FileExists(rootS) or not MkDir(rootS)
        tcCheck(FALSE,391,9,"Create unique test root")
        return()
    endif
    tcLog("tsecommandersanity.s",394,5,"INFO","Temporary test root: "+rootS)
    leftS = tcJoin(rootS,"left")
    rightS = tcJoin(rootS,"right")
    nestedS = tcJoin(leftS,"nested folder")
    childS = tcJoin(nestedS,"child")
    emptyS = tcJoin(nestedS,"empty")
    okI = MkDir(leftS) and MkDir(rightS) and MkDir(nestedS) and MkDir(childS) and MkDir(emptyS)
    tcCheck(okI,401,5,"Create directories, nested folders and empty directory")
    if not okI
        return()
    endif
    srcS = tcJoin(leftS,"alpha.txt")
    dstS = tcJoin(rightS,"alpha.txt")
    hiddenS = tcJoin(nestedS,".hidden")
    tcCheck(tcWriteFixture(srcS,"alpha data"),408,5,"Create source text file")
    tcCheck(tcWriteFixture(tcJoin(leftS,"beta.txt"),"beta data"),409,5,"Create second source file")
    tcCheck(tcWriteFixture(tcJoin(leftS,"gamma.txt"),"gamma data"),410,5,"Create third source file")
    tcCheck(tcWriteFixture(tcJoin(childS,"with spaces.txt"),"nested data"),411,5,"Create nested file with spaces")
    tcCheck(tcWriteFixture(hiddenS,"hidden data"),412,5,"Create dot-prefixed file")
    tcLeft = CreateTempBuffer()
    tcRight = CreateTempBuffer()
    if not tcLeft or not tcRight
        tcCheck(FALSE,416,9,"Allocate left and right panel buffers")
        if tcLeft
            AbandonFile(tcLeft)
        endif
        if tcRight
            AbandonFile(tcRight)
        endif
        GotoBufferId(originalI)
        return()
    endif
    tcActive = tcLeft
    tcVisible = 2
    tcShowHidden = TRUE
#ifndef LINUX
    tcShowSystem = TRUE
#endif
    SetBufferStr("dir",leftS,tcLeft)
    SetBufferStr("dir",rightS,tcRight)
    SetBufferInt("sort",1,tcLeft)
    SetBufferInt("sort",1,tcRight)
#ifdef LINUX
    // A non-existent pathname and a non-mountpoint can leave a stale errno.
    FileExists(tcJoin(rightS,"nonexistent.txt"))
    tcCheck(tcLinuxOne('env LC_ALL=C mountpoint -- "'+rightS+'"') == rightS+" is not a mountpoint",439,5,"Linux non-mountpoint probe")
    tcCheck(tcLinuxDestFree(tcJoin(rightS,"nonexistent.txt")) and not tcLinuxDestFree(srcS),440,5,"Linux listing distinguishes absent and existing destinations")
#endif
    tcRefresh()
    tcCheck(GetBufferInt("valid",tcLeft) and GetBufferInt("valid",tcRight),443,5,"Complete left and empty right panel scans")
    tcCheck(tcFindRow(tcLeft,"alpha.txt") > 0 and tcFindRow(tcLeft,"nested folder") > 0,444,5,"List files and directory in left panel")
    tcCheck(tcOther() == tcRight,445,5,"Other panel resolution")
    tcGo(tcLeft,nestedS)
    tcCheck(tcFindRow(tcLeft,".hidden") > 0,447,5,"Dot-prefixed files visible when hidden display is on")
#ifdef LINUX
    tcShowHidden = FALSE
    tcScan(tcLeft)
    tcCheck(tcFindRow(tcLeft,".hidden") == 0,451,5,"Linux hidden file filter")
    tcShowHidden = TRUE
#endif
    tcGo(tcLeft,leftS)
    tcCheck(GetBufferStr("dir",tcLeft) == leftS,455,5,"Navigate to another directory and back")
    tcCheck(tcDirectory(tcParent(nestedS)) == leftS,456,5,"Parent directory navigation")
    tcTestMouseLogic()
    tcTestMouseNavigation(leftS,rightS,nestedS)
    if EquiStr(Trim(Query(MacroCmdLine)),"mouse")
        tcTestPhysicalMouse()
    endif
    rowI = tcFindRow(tcLeft,"alpha.txt")
    if rowI > 0
        SetBufferInt("row",rowI,tcLeft)
        tcSelection(tcLeft,0)
        tcCheck(tcSelected(tcLeft) == 1,466,9,"Spacebar mark toggle selects file")
        tcSelection(tcLeft,0)
        tcCheck(tcSelected(tcLeft) == 0,468,9,"Spacebar second toggle clears file")
        tcSelection(tcLeft,1)
        tcCheck(tcSelected(tcLeft) == 4,470,9,"Mark all files and folders except parent")
        tcSelection(tcLeft,2)
        tcCheck(tcSelected(tcLeft) == 0,472,9,"Clear all marks")
        SetBufferInt("anchor",rowI,tcLeft)
        tcArrow(1,TRUE)
        tcCheck(tcSelected(tcLeft) == 2,475,9,"Extend contiguous range with arrow")
        tcArrow(-1,TRUE)
        tcCheck(tcSelected(tcLeft) == 1,477,9,"Shrink contiguous range")
        tcSelection(tcLeft,2)
        tcSpeedText = "gamma"
        tcSpeedFind(FALSE)
        tcCheck(tcName(tcLeft) == "gamma.txt",481,9,"Speed search matches off-screen filename")
        tcSpeedClear()
    else
        tcCheck(FALSE,484,9,"Select alpha.txt for keyboard tests")
    endif
    for iI = 1 to 3
        tcChangeSort(iI)
        tcCheck(tcFindRow(tcLeft,"alpha.txt") > 0 and tcFindRow(tcLeft,"nested folder") > 0,488,9,Format("Sort mode ",iI," retains all entries"))
    endfor
    // Open a disposable file in TSE; the destructive guard must refuse it.
    if EditFile('"'+srcS+'"')
        openedI = GetBufferId()
        tcCheck(not tcApply(srcS,"","",3),493,9,"Refuse deleting file open in TSE")
        AbandonFile(openedI)
        GotoBufferId(tcLeft)
    else
        tcCheck(FALSE,497,9,"Open test file in TSE")
    endif
    tcCheck(tcApply(srcS,dstS,rightS,1),499,5,"Copy single file left to right")
    tcCheck(tcReadFixture(dstS,"alpha data") and tcReadFixture(srcS,"alpha data"),500,5,"Verify copy contents and unchanged source")
    tcCheck(not tcApply(srcS,dstS,rightS,1),501,5,"Refuse overwrite of existing file")
    tcCheck(tcReadFixture(dstS,"alpha data"),502,5,"Existing destination remains unchanged")
    dstS = tcJoin(rightS,"nested folder")
    tcCheck(tcApply(nestedS,dstS,rightS,1),504,5,"Recursive directory copy")
    tcCheck(tcReadFixture(tcJoin(tcJoin(dstS,"child"),"with spaces.txt"),"nested data"),505,5,"Copied nested file content")
    tcCheck(tcDirectory(tcJoin(dstS,"empty")) <> "",506,5,"Copied empty directory")
    tcCheck(tcReadFixture(tcJoin(dstS,".hidden"),"hidden data"),507,5,"Copied hidden file")
    tcCheck(not tcApply(nestedS,dstS,rightS,1),508,5,"Refuse merging existing directory")
    tcCheck(not tcApply(nestedS,tcJoin(childS,"nested folder"),childS,1),509,5,"Refuse recursive copy into source descendant")
#ifdef LINUX
    // Create only a test-local symbolic link. Never operate on its target via the link.
    linkS = tcJoin(nestedS,"testlink")
    if Length(childS)+Length(linkS) < 225
        linkResultI = tcLinuxCapture('ln -s -- "'+childS+'" "'+linkS+'"')
        if linkResultI
            AbandonFile(linkResultI)
        endif
        tcCheck(tcLinuxType(linkS) == "symbolic link",518,9,"Create test symbolic link")
        tcCheck(not tcSafePath(linkS),519,9,"Refuse symbolic link navigation")
        tcCheck(not tcTree(nestedS,"",0,FALSE,0),520,9,"Refuse recursive tree containing symbolic link")
        linkResultI = tcLinuxCapture('rm -- "'+linkS+'"')
        if linkResultI
            AbandonFile(linkResultI)
        endif
        tcCheck(tcLinuxDestFree(linkS),525,9,"Remove only test symbolic link")
        tcCheck(tcDirectory(childS) <> "",526,9,"Symbolic link target remains intact")
    else
        tcLog("tsecommandersanity.s",528,9,"WARN","Skip symlink fixture: command length limit.")
    endif
#endif
    tcCheck(not tcApply(leftS,"","",3),531,5,"Refuse deleting open panel directory")
    srcS = tcJoin(leftS,"beta.txt")
    dstS = tcJoin(rightS,"beta.txt")
    tcCheck(tcApply(srcS,dstS,rightS,2),534,5,"Move single file left to right")
    tcCheck(not FileExists(srcS) and tcReadFixture(dstS,"beta data"),535,5,"Move removes source and preserves content")
    renameS = tcJoin(rightS,"renamed.txt")
    tcCheck(tcApply(dstS,renameS,rightS,2),537,5,"Rename a file")
    tcCheck(not FileExists(dstS) and tcReadFixture(renameS,"beta data"),538,5,"Verify rename")
    tcCheck(tcApply(renameS,tcJoin(leftS,"renamed.txt"),leftS,1),539,5,"Copy right to left")
    tcCheck(tcApply(renameS,"","",3),540,5,"Delete a single file")
    tcCheck(not FileExists(renameS),541,5,"Verify single file deleted")
    dstS = tcJoin(rightS,"nested folder")
    renameS = tcJoin(rightS,"renamed folder")
    tcCheck(tcApply(dstS,renameS,rightS,2),544,5,"Rename directory recursively preflighted")
    tcCheck(tcDirectory(renameS) <> "" and not FileExists(dstS),545,5,"Verify directory rename")
    dstS = tcJoin(leftS,"moved folder")
    tcCheck(tcApply(renameS,dstS,leftS,2),547,5,"Move entire directory from right to left")
    tcCheck(not FileExists(renameS) and tcReadFixture(tcJoin(tcJoin(dstS,"child"),"with spaces.txt"),"nested data"),548,5,"Verify moved directory content and source removal")
    renameS = tcJoin(rightS,"renamed folder")
    tcCheck(tcApply(dstS,renameS,rightS,2),550,5,"Move directory back to right panel")
    tcCheck(tcApply(renameS,"","",3),551,5,"Recursive directory delete")
    tcCheck(not FileExists(renameS),552,5,"Verify tree removed")
    tcRefresh()
    tcCheck(GetBufferInt("valid",tcLeft) and GetBufferInt("valid",tcRight),554,5,"Refresh after mutations")
    tcCheck(tcFindRow(tcRight,"alpha.txt") > 0,555,5,"Destination panel shows copied file")
    AbandonFile(tcLeft)
    AbandonFile(tcRight)
    GotoBufferId(originalI)
    // Never recursively touch an arbitrary directory: root was uniquely created above.
    if tcErrors == 0
        okI = tcTree(rootS,"",0,FALSE,0)
        if okI
            okI = tcTree(rootS,"",2,FALSE,0)
        endif
        tcCheck(okI and not FileExists(rootS),565,9,"Clean up isolated test tree")
    else
        tcLog("tsecommandersanity.s",567,9,"WARN","Failures: test folder retained for inspection: "+rootS)
    endif
end

proc Main()
    tcTests = 0
    tcErrors = 0
    tcFindIni()
    tcLogStart("tsecommandersanity")
    tcLog("tsecommandersanity.s",576,5,"INFO","TSE Commander 1.0.0.0.17 sanity tests started.")
    tcLog("tsecommandersanity.s",577,5,"INFO","CurrMacroFilename(): "+CurrMacroFilename())
    tcLog("tsecommandersanity.s",578,5,"INFO","Log destination: "+tcLogPath)
    if tcLogEnabled
        tcCheck(tcLogId <> 0 and SplitPath(tcLogPath,_DRIVE_|_PATH_) == SplitPath(CurrMacroFilename(),_DRIVE_|_PATH_),580,9,"Log path is in CurrMacroFilename() directory")
    endif
#ifdef LINUX
    tcCheck(tcLinuxOne('sh -c "echo TC_SHELL_OK"') == "TC_SHELL_OK",583,5,"Linux Capture passes double-quoted shell script argument")
    tcTestListCompletion()
    tcCheck(tcLinuxRecord(tcLinuxDecodeRecord("directory|4096|2026-12-30 20:00:00 +0000|.|#")),585,5,"Linux record above root decodes")
    tcCheck(SubStr(tcLinuxDecodeRecord("regular empty file|0|2026-12-30 20:00:00 +0000|./a b.txt|#"),35,255) == "a b.txt",586,5,"Linux record preserves spaces")
    tcCheck(SubStr(tcLinuxDecodeRecord("regular file|4|2026-12-30 20:00:00 +0000|./a|b |#"),35,255) == "a|b ",587,5,"Linux record preserves unsupported filename exactly")
    tcCheck(tcLinuxDecodeRecord("regular file|4|2026-12-30|./truncated") == "" and tcLinuxDecodeRecord("U") == "U",588,5,"Linux record rejects truncation and handles unsafe marker")
#endif
    tcCheck(tcSelfTest(),590,5,"Internal parser, path, formatting and 64-bit size tests")
    tcTestLargeSpeed()
    tcTestFiles()
    tcLog("tsecommandersanity.s",593,5,"INFO",Format(tcTests," checks, ",tcErrors," failures."))
    tcLogFinish()
    if tcLogPath <> ""
        Warn(Format("TSE Commander 1.0.0.0.17 sanity: ",tcTests," checks, ",tcErrors," failures. Log: ",tcLogPath))
    else
        if tcLogEnabled
            Warn(Format("TSE Commander 1.0.0.0.17 sanity: ",tcTests," checks, ",tcErrors," failures. Log NOT saved."))
        else
            Warn(Format("TSE Commander 1.0.0.0.17 sanity: ",tcTests," checks, ",tcErrors," failures. Logging off."))
        endif
    endif
end
