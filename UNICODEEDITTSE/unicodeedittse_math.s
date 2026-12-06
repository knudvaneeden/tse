// UNICODEEDITTSE 1.0.0.0.82 - independent Unicode keyboard palette.
dll "<kernel32.dll>"
 integer proc LoadLibraryExA(string nameS:cstrval, integer fileI, integer flagsI)
 integer proc GetProcAddress(integer moduleI, string nameS:cstrval)
 integer proc FreeLibrary(integer moduleI)
 integer proc VirtualAlloc(integer addressI, integer sizeI, integer typeI, integer protectI)
 integer proc VirtualFree(integer addressI, integer sizeI, integer typeI)
 integer proc GetLastError()
end
dll "<user32.dll>"
 integer proc CallWindowProcA(integer procI, integer windowI, integer msgI, integer wparamI, integer lparamI)
 integer proc GetForegroundWindow()
end
integer paletteModuleGI = 0
integer paletteProcGI = 0
integer paletteOwnerGI = 0
integer paletteBufferGI = 0
integer paletteBusyGB = FALSE
integer paletteFailedGB = FALSE
integer proc paletteCall(integer opI, integer firstI, integer secondI)
 if not paletteProcGI or not paletteOwnerGI
  return(0)
 endif
 return(CallWindowProcA(paletteProcGI, paletteOwnerGI, 0x8000 + opI, firstI, secondI))
end
forward proc paletteIdle()
proc paletteClose()
 UnHook(paletteIdle)
 if paletteProcGI and paletteOwnerGI
  if not paletteCall(2, 0, 0)
   paletteFailedGB = TRUE
   Warn('UNICODEEDITTSE: Palette detach failed; DLL retained until TSE exits.')
  endif
 endif
 if paletteModuleGI and not paletteFailedGB
  FreeLibrary(paletteModuleGI)
 endif
 paletteModuleGI = 0
 paletteProcGI = 0
 paletteOwnerGI = 0
 paletteBufferGI = 0
 SetGlobalInt('UNICODEEDITTSE:PaletteActive', FALSE)
end
proc paletteIdle()
 integer memI = 0
 integer unitsI = 0
 integer resultI = 0
 if paletteBusyGB
  return()
 endif
 if not GetGlobalInt('UNICODEEDITTSE:SessionActive') or not isMacroLoaded('unicode') or not paletteCall(5, 0, 0)
  paletteClose()
  return()
 endif
 if QueryEditState() or GetGlobalInt('UNICODEEDITTSE:BrowserActive') or GetForegroundWindow() <> paletteOwnerGI
  return()
 endif
 if GetBufferId() <> paletteBufferGI or GetBufferStr('UNICODEEDITTSE:Identity') == '' or BrowseMode()
  paletteClose()
  return()
 endif
 if isBlockInCurrFile()
  return()
 endif
 memI = VirtualAlloc(0, 8, 0x3000, 4)
 if not memI
  return()
 endif
 unitsI = paletteCall(3, 4, memI)
 if unitsI == 1 or unitsI == 2
  paletteBusyGB = TRUE
  SetGlobalInt('UNICODEEDITTSE:ChineseIME', TRUE)
  SetGlobalInt('UNICODEEDITTSE:IMEPastePtr', memI)
  SetGlobalInt('UNICODEEDITTSE:IMEPasteBytes', (unitsI + 1) * 2)
  SetGlobalInt('UNICODEEDITTSE:IMEPasteResult', FALSE)
  ExecMacro('unicode ueimepaste')
  resultI = GetGlobalInt('UNICODEEDITTSE:IMEPasteResult')
  SetGlobalInt('UNICODEEDITTSE:IMEPastePtr', 0)
  SetGlobalInt('UNICODEEDITTSE:IMEPasteBytes', 0)
  SetGlobalInt('UNICODEEDITTSE:ChineseIME', FALSE)
  paletteCall(4, 0, 0)
  paletteBusyGB = FALSE
  if not resultI
   Message('UNICODEEDITTSE: Palette insertion failed; click character again.')
  endif
 endif
 VirtualFree(memI, 0, 0x8000)
end
proc Main()
 integer modeI = Val(Query(MacroCmdLine))
 string pathS[255] = SplitPath(CurrMacroFilename(), _DRIVE_|_PATH_) + 'unicodeedittse_math.dll'
 paletteClose()
 if modeI < 1 or modeI > 5 or paletteFailedGB
  return()
 endif
 paletteModuleGI = LoadLibraryExA(pathS, 0, 0x900)
 if paletteModuleGI
  paletteProcGI = GetProcAddress(paletteModuleGI, 'PaletteControl')
 endif
 paletteOwnerGI = GetWinHandle()
 if not paletteCall(1, modeI, 0)
  Warn('UNICODEEDITTSE: Cannot open Unicode palette. Error ', GetLastError())
  paletteClose()
  return()
 endif
 paletteBufferGI = GetBufferId()
 SetGlobalInt('UNICODEEDITTSE:PaletteActive', TRUE)
 Hook(_IDLE_, paletteIdle)
end
proc WhenPurged()
 paletteClose()
end
