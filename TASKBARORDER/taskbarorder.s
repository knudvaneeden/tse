// taskbarorder 1.0.0.0.4
// Windows 11 / TSE Pro 4.50
// Run macro: taskbarorder [restore|list|preview|report|config|selftest]
// The Windows helper is built from taskbarorder.cs with build.bat.

PROC Main()
    STRING dirS[255] = ""
    STRING exeS[255] = ""
    STRING actionS[255] = ""
    STRING fileS[255] = ""

    dirS = SplitPath(CurrMacroFilename(), _DRIVE_ | _PATH_)
    IF Length(dirS) == 0 OR Length(dirS) > 225
        Warn("taskbarorder 1.0.0.0.4: invalid or too long macro path")
        RETURN()
    ENDIF

    actionS = Lower(Trim(Query(MacroCmdLine)))
    IF actionS == ""
        actionS = "restore"
    ENDIF

    IF actionS == "report" OR actionS == "config"
        IF actionS == "report"
            fileS = dirS + "taskbarorder.log"
        ELSE
            fileS = dirS + "taskbarorder.ini"
        ENDIF
        IF FileExists(fileS)
            EditFile(fileS)
        ELSE
            Warn("taskbarorder 1.0.0.0.4: file not found: ", fileS)
        ENDIF
        RETURN()
    ENDIF

    IF actionS <> "restore" AND actionS <> "list" AND actionS <> "preview" AND actionS <> "selftest"
        Warn("taskbarorder: use restore, list, preview, report, config, or selftest")
        RETURN()
    ENDIF

    exeS = dirS + "taskbarorder.exe"
    IF NOT FileExists(exeS)
        Warn("taskbarorder 1.0.0.0.4: run build.bat first: ", exeS)
        RETURN()
    ENDIF
    IF NOT FileExists(dirS + "taskbarorder.ini") AND actionS <> "selftest"
        Warn("taskbarorder 1.0.0.0.4: taskbarorder.ini not found")
        RETURN()
    ENDIF

    // Launch a windowless GUI helper, avoiding DOS/COMSPEC and
    // avoiding a console icon on the taskbar. No directory changes.
    IF NOT StartPgm(exeS, actionS, dirS)
        Warn("taskbarorder 1.0.0.0.4: could not start helper")
    ENDIF
END
