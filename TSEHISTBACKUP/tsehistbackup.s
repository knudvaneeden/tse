// tsehistbackup.s
// Version: 1.0.0.0.6
// Date: 2026-12-17
// TSE Pro for Windows - SemWare Application Language (SAL)
//
// Back up the disk file tsehist.dat without changing editor history.
// Configuration is read from tsehistbackup.ini beside this macro.

// SAL #DEFINE accepts numeric expressions, not string literals.

PROC Main()
    STRING sourceS[255], destinationS[255], directoryS[255]
    STRING iniS[255], macroDirectoryS[255], timestampS[32]
    INTEGER yearI, monthI, dayI, dowI
    INTEGER hourI, minuteI, secondI, hundredthI
    INTEGER suffixI, showSuccessI, attributesI

    macroDirectoryS = SplitPath(CurrMacroFilename(), _DRIVE_ | _PATH_)
    IF Length(macroDirectoryS) + Length("tsehistbackup.ini") > 255
        Warn("TSEHISTBACKUP: INI path is too long.")
        RETURN()
    ENDIF
    iniS = macroDirectoryS + "tsehistbackup.ini"

    directoryS = Query(LoadDir)
    IF Length(directoryS) + Length("tsehist.dat") + 1 > 255
        Warn("TSEHISTBACKUP: Source path is too long.")
        RETURN()
    ENDIF
    sourceS = AddTrailingSlash(directoryS) + "tsehist.dat"

    attributesI = FileExists(sourceS)
    IF attributesI == 0
        Warn("TSEHISTBACKUP: History file not found: ", sourceS)
        RETURN()
    ENDIF
    IF attributesI & _DIRECTORY_
        Warn("TSEHISTBACKUP: Source is a directory: ", sourceS)
        RETURN()
    ENDIF

    directoryS = GetProfileStr("TSEHISTBACKUP", "BackupDirectory", "D:\", iniS)
    showSuccessI = GetProfileInt("TSEHISTBACKUP", "ShowSuccess", 1, iniS)

    IF directoryS == ""
        directoryS = "D:\"
    ELSE
        // Explicit directory must be a fully qualified Windows path.
        IF NOT ((SubStr(directoryS, 2, 2) == ":\") OR
                (SubStr(directoryS, 1, 2) == "\\"))
            Warn("TSEHISTBACKUP: Specify an absolute BackupDirectory in ", iniS)
            RETURN()
        ENDIF
    ENDIF
    IF isWildPath(directoryS)
        Warn("TSEHISTBACKUP: Wildcards are not allowed in BackupDirectory.")
        RETURN()
    ENDIF
    // Reserve room for timestamp, collision suffix, extension and slash.
    IF Length(directoryS) + Length("tsehist_YYYYMMDDHHMMSS_999.dat") + 1 > 255
        Warn("TSEHISTBACKUP: Backup path is too long.")
        RETURN()
    ENDIF
    directoryS = AddTrailingSlash(directoryS)

    GetDate(monthI, dayI, yearI, dowI)
    GetTime(hourI, minuteI, secondI, hundredthI)
    timestampS = Format(yearI:4:'0', monthI:2:'0', dayI:2:'0',
                        hourI:2:'0', minuteI:2:'0', secondI:2:'0')

    destinationS = directoryS + "tsehist_" + timestampS + ".dat"
    suffixI = 0

    // Keep every previous backup, including repeated runs in one second.
    WHILE FileExists(destinationS)
        suffixI = suffixI + 1
        IF suffixI > 999
            Warn("TSEHISTBACKUP: All backup names for this second exist.")
            RETURN()
        ENDIF
        destinationS = Format(directoryS, "tsehist_", timestampS,
                              "_", suffixI:3:'0', ".dat")
    ENDWHILE

    // FALSE prevents replacing an existing backup, even if another
    // process creates the destination between FileExists and CopyFile.
    IF NOT CopyFile(sourceS, destinationS, FALSE)
        Warn("TSEHISTBACKUP: Backup failed: ", destinationS)
        RETURN()
    ENDIF

    IF showSuccessI
        Message("TSEHISTBACKUP 1.0.0.0.6: Backup created: ", destinationS)
    ENDIF
END
