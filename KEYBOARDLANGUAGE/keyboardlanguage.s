proc Main()
    string args[255] = ''
    string cmd[255] = ''
    string helper[255] = ''
    string listfile[255] = ''
    integer i = 0
    integer oldid = 0
    integer listid = 0
    integer selected = 0
    args = Query(MacroCmdLine)
    for i = 1 to Length(args)
        if not (Pos(SubStr(args,i,1), 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 -'))
            Warn('keyboardlanguage: invalid parameter')
            return()
        endif
    endfor
    helper = AddTrailingSlash(SplitPath(CurrMacroFilename(), _DRIVE_|_PATH_)) + 'keyboardlanguage.ps1'
    cmd = 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File ' + QuotePath(helper) + ' '
    if args == ''
        listfile = AddTrailingSlash(SplitPath(CurrMacroFilename(), _DRIVE_|_PATH_)) + 'keyboardlanguage.list'
        EraseDiskFile(listfile)
        Dos(cmd + 'list', _DONT_PROMPT_|_DONT_CLEAR_|_START_HIDDEN_)
        oldid = GetBufferId()
        listid = CreateTempBuffer()
        if InsertFile(listfile)
            BegFile()
            repeat
                if GetText(1, 1) == '*'
                    break
                endif
                if not Down()
                    BegFile()
                    break
                endif
            until FALSE
            selected = List('Select keyboard language', 45)
            if selected
                args = Trim(SubStr(GetText(1, CurrLineLen()), 3, 253))
            endif
        else
            Warn('keyboardlanguage: cannot load keyboard list')
        endif
        GotoBufferId(oldid)
        AbandonFile(listid)
        EraseDiskFile(listfile)
        if not selected or args == '' or Pos('-', args)
            return()
        endif
    endif
    Dos(cmd + args, _DONT_PROMPT_|_DONT_CLEAR_|_START_HIDDEN_)
end
