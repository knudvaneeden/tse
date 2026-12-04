// sanityextra.s - version 1.0.0.0.12
// Native tests are opt-in; Windows shell tests explicitly invoke CMD.
string sc32[_MAX_PATH_]
string cmd_exe[255]


integer log_enabled
integer windows_host
integer linux_host
integer passed, failed, skipped
string log_path[255]
string ini_path[255]

string proc timestamp()
    integer mo, da, yr, dow, hh, mi, ss, hun
    GetDate(mo, da, yr, dow)
    GetTime(hh, mi, ss, hun)
    return (Format(yr:4:'0', '-', mo:2:'0', '-', da:2:'0', ' ', hh:2:'0', ':', mi:2:'0', ':', ss:2:'0'))
end

proc log_line(integer source_line, integer source_column, string level, string detail)
    integer h, n, ok
    string line[255], eol[2]
    if not log_enabled
        return()
    endif
    if windows_host
        eol = Chr(13) + Chr(10)
    else
        eol = Chr(10)
    endif
    line = Format(timestamp(), ' sanityextra.s(', source_line, ',', source_column, '): ', level, ' ', detail)
    line = LeftStr(line, 253) + eol
    if FileExists(log_path)
        h = fOpen(log_path, _OPEN_WRITEONLY_|_OPEN_DENYWRITE_)
    else
        h = fCreate(log_path)
    endif
    ok = FALSE
    if h <> -1
        if fSeek(h, 0, _SEEK_END_) <> -1
            n = fWrite(h, line)
            ok = n == Length(line)
        endif
        fClose(h)
    endif
    if not ok
        log_enabled = FALSE
        Warn('Cannot write log: ', log_path)
    endif
end

proc init_log()
    string setting[32]
    // Keep configuration and log beside the executing compiled macro.
    ini_path = SplitPath(CurrMacroFilename(), _DRIVE_|_PATH_) + 'sanityextra.ini'
    log_path = SplitPath(ini_path, _DRIVE_|_PATH_) + 'sanityextra.log'
    setting = Lower(Trim(GetProfileStr('sanityextra', 'log', 'true', ini_path)))
    log_enabled = setting <> 'false' and setting <> 'off' and setting <> '0' and setting <> 'no'
end

/*------------------------------------------------------------------------
  Do not pass the ".exe" - will be added if not on linux
 ------------------------------------------------------------------------*/
string proc find_editor_pgm(string fn0)
    string exe[4] = iif(linux_host, "", ".exe")
    string path[_MAX_PATH_]
    string fn[32]

    fn = fn0 + exe

    // look in the load directory (-i option can change this)
    path = LoadDir() + fn
    if FileExists(path)
        goto common_return
    endif

    // look in the same directory the editor resides in
    path = SplitPath(LoadDir(1), _DRIVE_|_PATH_) + fn
    if FileExists(path)
        goto common_return
    endif

    path = SearchPath(fn, Query(TSEPath), ".")
    if FileExists(path)
        goto common_return
    endif

    path = LoadDir() + "mac" + GetDirSeparator() + fn
    if FileExists(path)
        goto common_return
    endif

    return ("")

common_return:
    return (QuotePath(path))
end

// Create an isolated batch/script and verify its marker, not editor text.
string proc test_shell_spaces()
    string base[255], folder[255], script[255], marker[255], line[255], result[255]
    string command[255]
    integer h, n, expected
    base = MakeTempName(GetTempPath())
    if base == "" or FileExists(base)
        return("Cannot allocate temporary directory")
    endif
    if not MkDir(base)
        return("Cannot create temporary directory")
    endif
    folder = base + GetDirSeparator() + "space dir"
    if not MkDir(folder)
        RmDir(base)
        return("Cannot create space directory")
    endif
    marker = folder + GetDirSeparator() + "marker.txt"
    if windows_host
        script = folder + GetDirSeparator() + "test.bat"
        line = "@echo hello world>" + QuotePath(marker) + Chr(13) + Chr(10)
    else
        script = folder + GetDirSeparator() + "test.sh"
        line = "echo hello world > " + QuotePath(marker) + Chr(10)
    endif
    h = fCreate(script)
    result = "Cannot create test script"
    if h <> -1
        expected = Length(line)
        n = fWrite(h, line)
        fClose(h)
        if n == expected
            if windows_host
                command = cmd_exe + ' /d /s /c ""' + script + '""'
                log_line(135, 17, "INFO", "BEGIN Shell: " + command)
                Shell(command)
            else
                log_line(138, 17, "INFO", "BEGIN Shell Linux script")
                Shell("source " + QuotePath(script))
            endif
            if FileExists(marker)
                result = ""
            else
                result = "Shell script did not create marker"
            endif
        endif
    endif
    if FileExists(marker)
        EraseDiskFile(marker)
    endif
    if FileExists(script)
        EraseDiskFile(script)
    endif
    if not RmDir(folder)
        log_line(154, 9, "WARN", "Cannot remove temporary directory: " + folder)
    endif
    if not RmDir(base)
        log_line(157, 9, "WARN", "Cannot remove temporary directory: " + base)
    endif
    return(result)
end

string proc native_test(string test_id)
    integer rc, ok
    string cmd[255]
    if Query(CaptureId) == 0
        return("CaptureId is zero")
    endif
    EmptyBuffer(Query(CaptureId))
    if test_id == "echo"
        cmd = "echo hello world"
        if windows_host
            cmd = cmd_exe + " /d /c " + cmd
        endif
        log_line(175, 14, "INFO", "BEGIN Capture: " + cmd)
        ok = Capture(cmd)
    elseif test_id == "echo_flags"
        cmd = "echo hello world"
        if windows_host
            cmd = cmd_exe + " /d /c " + cmd
        endif
        log_line(182, 14, "INFO", "BEGIN Capture with flags: " + cmd)
        ok = Capture(cmd, _STDOUT_|_STDERR_)
    elseif test_id == "compiler" or test_id == "compiler_flags"
        cmd = sc32 + " -?"
        if test_id == "compiler"
            log_line(187, 18, "INFO", "BEGIN Capture compiler")
            ok = Capture(cmd)
        else
            log_line(190, 18, "INFO", "BEGIN Capture compiler with flags")
            ok = Capture(cmd, _STDOUT_|_STDERR_)
        endif
    elseif test_id == "missing_file"
        log_line(194, 9, "INFO", "BEGIN Capture missing file")
        Capture(sc32 + " should_not_be_found.s")
        rc = DosIOResult()
        if rc == 0
            return("Expected nonzero DosIOResult")
        endif
        return("")
    elseif test_id == "compiler_errno"
        log_line(202, 9, "INFO", "BEGIN Capture compiler errno")
        Capture(sc32 + " -?")
        rc = DosIOResult()
        if rc == 0
            return("Expected nonzero DosIOResult")
        endif
        return("")
    elseif test_id == "missing_command"
        log_line(210, 9, "INFO", "BEGIN Capture missing command")
        Capture("sanityextra_no_such_command_7f39")
        rc = DosIOResult()
        if rc == 0
            return("Expected nonzero DosIOResult")
        endif
        return("")
    elseif test_id == "shell_spaces"
        return(test_shell_spaces())
    else
        return("Unknown native test")
    endif
    if not ok
        return("Capture returned false")
    endif
    if GetBufferId() <> Query(CaptureId)
        return("Wrong capture buffer")
    endif
    if test_id == "echo" or test_id == "echo_flags"
        if not lFind("hello world", "g")
            return("Echo output missing")
        endif
    else
        if not lFind("SAL Compiler", "g")
            return("Compiler output missing")
        endif
    endif
    return("")
end


proc run_case(string test_id, integer enabled)
    string msg[255]
    if not enabled
        skipped = skipped + 1
        log_line(244, 9, "WARN", "SKIPPED " + test_id + ": explicit CMD unavailable")
        return()
    endif
    Message("SANITYEXTRA: ", test_id)
    PushLocation()
    msg = native_test(test_id)
    PopLocation()
    if msg == ""
        passed = passed + 1
        log_line(253, 9, "INFO", "PASSED " + test_id)
    else
        failed = failed + 1
        log_line(256, 9, "ERROR", "FAILED " + test_id + ": " + msg)
    endif
end

proc main()
    string msg[255], comspec[255], root[255], setting[32], os_name[255]
    integer os_id
    string cmdpath[255], shellname[255]
    integer allow_shell
    os_id = WhichOS()
    comspec = GetEnvStr("COMSPEC")
    root = GetEnvStr("SystemRoot")
    os_name = GetEnvStr("OS")
    windows_host = os_id == _WINDOWS_ or os_id == _WINDOWSNT_
    if not windows_host and os_id <> _LINUX_
        windows_host = Lower(os_name) == "windows_nt"
    endif
    if not windows_host and os_id <> _LINUX_ and root <> ""
        windows_host = FileExists(root + "\System32\cmd.exe")
    endif
    linux_host = not windows_host and os_id == _LINUX_
    init_log()
    log_line(278, 5, "INFO", "SANITYEXTRA 1.0.0.0.12 started")
    log_line(279, 5, "INFO", "TSE version: " + VersionStr())
    log_line(280, 5, "INFO", "INI: " + ini_path)
    log_line(281, 5, "INFO", "LOG: " + log_path)
    log_line(282, 5, "INFO", "MAC: " + CurrMacroFilename())
    log_line(283, 5, "INFO", Format("WhichOS()=", os_id, " _WINDOWS_=", _WINDOWS_, " _WINDOWSNT_=", _WINDOWSNT_, " _LINUX_=", _LINUX_))
    log_line(284, 5, "INFO", "OS=" + os_name)
    log_line(285, 5, "INFO", "COMSPEC=" + comspec)
    log_line(286, 5, "INFO", "SystemRoot=" + root)
    log_line(287, 5, "INFO", "SHELL=" + GetEnvStr("SHELL"))
    if windows_host
        log_line(289, 9, "INFO", "Operating system: Windows")
        if os_id == _WINDOWSNT_
            log_line(291, 13, "INFO", "Windows NT family detected")
        elseif os_id == _WINDOWS_
            log_line(293, 13, "INFO", "Legacy Windows family detected")
        else
            log_line(295, 13, "WARN", "Windows detected by environment fallback")
        endif
    elseif linux_host
        log_line(298, 9, "INFO", "Operating system: Linux")
    else
        log_line(300, 9, "WARN", "SKIPPED: Unsupported operating system")
        log_line(301, 9, "INFO", "SANITYEXTRA finished: SKIPPED")
        Warn("SKIPPED: Unsupported operating system. Log: ", log_path)
        return()
    endif
    sc32 = find_editor_pgm("sc32")
    log_line(306, 5, "INFO", "Compiler: " + sc32)
    setting = Lower(Trim(GetProfileStr("sanityextra", "runtests", "false", ini_path)))
    if setting <> "true"
        log_line(309, 9, "INFO", "SANITYEXTRA finished: SKIPPED (runtests=false)")
        Warn("Diagnostics complete; tests disabled. Log: ", log_path)
        return()
    endif
    if sc32 == ""
        log_line(314, 9, "WARN", "SANITYEXTRA finished: SKIPPED (compiler not found)")
        Warn("Compiler not found. Log: ", log_path)
        return()
    endif
    allow_shell = linux_host
    if windows_host
        cmdpath = root + "\System32\cmd.exe"
        shellname = Lower(SplitPath(comspec, _NAME_|_EXT_))
        allow_shell = root <> "" and FileExists(cmdpath)
        if allow_shell
            cmd_exe = QuotePath(cmdpath)
            log_line(325, 13, "INFO", "Explicit test shell: " + cmd_exe)
        endif
        if shellname <> "cmd.exe" and shellname <> "tcc.exe"
            log_line(328, 13, "WARN", "SANITYEXTRA finished: SKIPPED (unverified COMSPEC)")
            Warn("Unverified COMSPEC; tests skipped. Log: ", log_path)
            return()
        endif
    endif
    log_line(333, 5, "WARN", "Native synchronous tests enabled; no independent timeout")
    if windows_host
        log_line(335, 9, "INFO", "COMSPEC unchanged; shell tests use explicit CMD")
    endif
    passed = 0
    failed = 0
    skipped = 0
    run_case("echo", allow_shell)
    run_case("echo_flags", allow_shell)
    run_case("shell_spaces", allow_shell)
    run_case("compiler", TRUE)
    run_case("compiler_flags", TRUE)
    run_case("missing_file", TRUE)
    run_case("compiler_errno", TRUE)
    run_case("missing_command", TRUE)
    msg = Format("Passed=", passed, " Failed=", failed, " Skipped=", skipped)
    if failed > 0
        log_line(350, 9, "ERROR", "SANITYEXTRA finished: FAILED " + msg)
    elseif skipped > 0
        log_line(352, 9, "WARN", "SANITYEXTRA finished: PARTIAL " + msg)
    else
        log_line(354, 9, "INFO", "SANITYEXTRA finished: PASSED " + msg)
    endif
    MsgBox(msg + ". Log: " + log_path)
end
