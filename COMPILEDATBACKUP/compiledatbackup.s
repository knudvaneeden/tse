// compiledatbackup.s
// Version: 1.0.0.0.1
// Date: 2026-12-19
// TSE Pro for Windows - SemWare Application Language (SAL)
//
// Back up the disk file compile.dat without changing compiler settings.
// Configuration is read from compiledatbackup.ini beside this macro.

// SAL #DEFINE accepts numeric expressions, not string literals.

PROC Main()
    STRING sourceS[255], destinationS[255], directoryS[255]
    STRING iniS[255], macroDirectoryS[255], timestampS[32]
    INTEGER yearI, monthI, dayI, dowI
    INTEGER hourI, minuteI, secondI, hundredthI
    INTEGER suffixI, showSuccessI, attributesI

    macroDirectoryS = SplitPath(CurrMacroFilename(), _DRIVE_ | _PATH_)
    IF Length(macroDirectoryS) + Length("compiledatbackup.ini") > 255
        Warn("COMPILEDATBACKUP: INI path is too long.")
        RETURN()
    ENDIF
    iniS = macroDirectoryS + "compiledatbackup.ini"

    directoryS = Query(LoadDir)
    IF Length(directoryS) + Length("compile.dat") + 1 > 255
        Warn("COMPILEDATBACKUP: Source path is too long.")
        RETURN()
    ENDIF
    sourceS = AddTrailingSlash(directoryS) + "compile.dat"

    attributesI = FileExists(sourceS)
    IF attributesI == 0
        Warn("COMPILEDATBACKUP: Compiler settings file not found: ", sourceS)
        RETURN()
    ENDIF
    IF attributesI & _DIRECTORY_
        Warn("COMPILEDATBACKUP: Source is a directory: ", sourceS)
        RETURN()
    ENDIF

    directoryS = GetProfileStr("COMPILEDATBACKUP", "BackupDirectory", "D:\", iniS)
    showSuccessI = GetProfileInt("COMPILEDATBACKUP", "ShowSuccess", 1, iniS)

    IF directoryS == ""
        directoryS = "D:\"
    ELSE
        // Explicit directory must be a fully qualified Windows path.
        IF NOT ((SubStr(directoryS, 2, 2) == ":\") OR
                (SubStr(directoryS, 1, 2) == "\\"))
            Warn("COMPILEDATBACKUP: Specify an absolute BackupDirectory in ", iniS)
            RETURN()
        ENDIF
    ENDIF
    IF isWildPath(directoryS)
        Warn("COMPILEDATBACKUP: Wildcards are not allowed in BackupDirectory.")
        RETURN()
    ENDIF
    // Reserve room for timestamp, collision suffix, extension and slash.
    IF Length(directoryS) + Length("compiledatbackup_YYYYMMDDHHMMSS_999.dat") + 1 > 255
        Warn("COMPILEDATBACKUP: Backup path is too long.")
        RETURN()
    ENDIF
    directoryS = AddTrailingSlash(directoryS)

    GetDate(monthI, dayI, yearI, dowI)
    GetTime(hourI, minuteI, secondI, hundredthI)
    timestampS = Format(yearI:4:'0', monthI:2:'0', dayI:2:'0',
                        hourI:2:'0', minuteI:2:'0', secondI:2:'0')

    destinationS = directoryS + "compiledatbackup_" + timestampS + ".dat"
    suffixI = 0

    // Keep every previous backup, including repeated runs in one second.
    WHILE FileExists(destinationS)
        suffixI = suffixI + 1
        IF suffixI > 999
            Warn("COMPILEDATBACKUP: All backup names for this second exist.")
            RETURN()
        ENDIF
        destinationS = Format(directoryS, "compiledatbackup_", timestampS,
                              "_", suffixI:3:'0', ".dat")
    ENDWHILE

    // FALSE prevents replacing an existing backup, even if another
    // process creates the destination between FileExists and CopyFile.
    IF NOT CopyFile(sourceS, destinationS, FALSE)
        Warn("COMPILEDATBACKUP: Backup failed: ", destinationS)
        RETURN()
    ENDIF

    IF showSuccessI
        Message("COMPILEDATBACKUP 1.0.0.0.1: Backup created: ", destinationS)
    ENDIF
END
