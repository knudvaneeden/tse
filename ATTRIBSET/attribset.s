// attribset.s
// Version 1.0.0.0.1 - 2026-12-21
// TSE Pro / SAL - Windows
// Set or clear an attribute on one file or on a wildcard selection.

PROC Main()
    STRING iniS[255], filenameS[255], attributeS[255]
    STRING prefixS[255], foundS[255], fullS[255]
    STRING commandS[255], lastS[255]
    INTEGER promptI, confirmI, showSuccessI
    INTEGER filenameHistoryI, attributeHistoryI
    INTEGER handleI, maskI, oldI, newI
    INTEGER matchedI = 0, changedI = 0
    INTEGER unchangedI = 0, failedI = 0

    // Always use the INI beside the compiled macro.
    iniS = SplitPath(CurrMacroFilename(), _DRIVE_ | _PATH_) + "attribset.ini"
    filenameS = GetProfileStr("attribset", "filename", "", iniS)
    attributeS = GetProfileStr("attribset", "attribute", "+r", iniS)
    promptI = GetProfileInt("attribset", "prompt", 1, iniS)
    confirmI = GetProfileInt("attribset", "confirm", 1, iniS)
    showSuccessI = GetProfileInt("attribset", "showSuccess", 1, iniS)

    // Optional command line: attribset +r full filename or pattern
    commandS = Trim(Query(MacroCmdLine))
    IF Length(commandS)
        IF Length(commandS) < 4
            Warn("attribset: expected attribute and filename")
            RETURN ()
        ENDIF
        IF NOT isWhite(SubStr(commandS, 3, 1))
            Warn("attribset: expected a space after the attribute")
            RETURN ()
        ENDIF
        attributeS = SubStr(commandS, 1, 2)
        filenameS = Trim(SubStr(commandS, 4, Length(commandS) - 3))
    ELSE
        IF promptI
            // Two independent persistent TSE histories.
            filenameHistoryI = GetFreeHistory("ATTRIBSET:filename")
            attributeHistoryI = GetFreeHistory("ATTRIBSET:attribute")
            IF filenameHistoryI == 0 OR attributeHistoryI == 0
                Warn("attribset: no dedicated history slots available")
                RETURN ()
            ENDIF
            IF NumHistoryItems(filenameHistoryI)
                lastS = GetHistoryStr(filenameHistoryI, 1)
                IF Length(lastS)
                    filenameS = lastS
                ENDIF
            ENDIF
            IF NOT Ask("Filename or wildcard:", filenameS, filenameHistoryI)
                RETURN ()
            ENDIF
            IF NumHistoryItems(attributeHistoryI)
                lastS = GetHistoryStr(attributeHistoryI, 1)
                IF Length(lastS)
                    attributeS = lastS
                ENDIF
            ENDIF
            IF NOT Ask("Attribute (+r/-r/+h/-h/+s/-s/+a/-a):", attributeS, attributeHistoryI)
                RETURN ()
            ENDIF
        ENDIF
    ENDIF

    attributeS = Lower(Trim(attributeS))
    filenameS = Trim(filenameS)
    IF Length(filenameS) >= 2
        IF SubStr(filenameS, 1, 1) == Chr(34) AND SubStr(filenameS, Length(filenameS), 1) == Chr(34)
            filenameS = SubStr(filenameS, 2, Length(filenameS) - 2)
        ENDIF
    ENDIF
    IF Length(filenameS) == 0 OR Length(filenameS) >= 255 OR Pos(Chr(34), filenameS)
        Warn("attribset: invalid, empty or too long filename")
        RETURN ()
    ENDIF

    IF Length(attributeS) <> 2
        Warn("attribset: use +r, -r, +h, -h, +s, -s, +a or -a")
        RETURN ()
    ENDIF
    IF SubStr(attributeS, 1, 1) <> "+" AND SubStr(attributeS, 1, 1) <> "-"
        Warn("attribset: the attribute must start with + or -")
        RETURN ()
    ENDIF

    maskI = 0
    CASE SubStr(attributeS, 2, 1)
        WHEN "r"
            maskI = _READONLY_
        WHEN "h"
            maskI = _HIDDEN_
        WHEN "s"
            maskI = _SYSTEM_
        WHEN "a"
            maskI = _ARCHIVE_
    ENDCASE
    IF maskI == 0
        Warn("attribset: unsupported attribute: ", attributeS)
        RETURN ()
    ENDIF

    prefixS = SplitPath(filenameS, _DRIVE_ | _PATH_)
    IF Pos("*", prefixS) OR Pos("?", prefixS)
        Warn("attribset: wildcards are permitted only in the filename")
        RETURN ()
    ENDIF
    IF Length(SplitPath(filenameS, _NAME_ | _EXT_)) == 0
        Warn("attribset: specify a filename or wildcard, not a directory")
        RETURN ()
    ENDIF
    IF confirmI
        IF YesNo("Apply " + attributeS + " to " + filenameS + "?") <> 1
            RETURN ()
        ENDIF
    ENDIF

    // Include hidden, system, and read-only files in the search.
    // Ignore directory and volume entries; do not recurse.
    handleI = FindFirstFile(filenameS, -1)
    IF handleI == -1
        Warn("attribset: no matching files or inaccessible path: ", filenameS)
        RETURN ()
    ENDIF

    REPEAT
        oldI = FFAttribute()
        foundS = FFName()
        IF (oldI & (_DIRECTORY_ | _VOLUME_)) == 0
            matchedI = matchedI + 1
            IF Length(prefixS) + Length(foundS) >= 255
                failedI = failedI + 1
                Warn("attribset: resolved filename too long: ", foundS)
            ELSE
                fullS = prefixS + foundS
                // Preserve attributes unrelated to the requested bit.
                IF SubStr(attributeS, 1, 1) == "+"
                    newI = oldI | maskI
                ELSE
                    newI = oldI & ~maskI
                ENDIF
                IF newI == oldI
                    unchangedI = unchangedI + 1
                ELSE
                    IF SetFileAttr(fullS, newI)
                        changedI = changedI + 1
                    ELSE
                        failedI = failedI + 1
                        Warn("attribset: could not change attributes: ", fullS)
                    ENDIF
                ENDIF
            ENDIF
        ENDIF
    UNTIL NOT FindNextFile(handleI, -1)
    FindFileClose(handleI)

    IF matchedI == 0
        Warn("attribset: no matching regular files: ", filenameS)
        RETURN ()
    ENDIF
    IF failedI
        Warn("attribset 1.0.0.0.1: matched: ", matchedI, ", changed: ", changedI, ", unchanged: ", unchangedI, ", failed: ", failedI)
    ELSE
        IF showSuccessI
            Message("attribset 1.0.0.0.1: ", attributeS, ": matched: ", matchedI, ", changed: ", changedI, ", unchanged: ", unchangedI, ", failed: 0")
        ENDIF
    ENDIF
END
