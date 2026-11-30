// UNIFILETSE 1.0.0.0.8 - Windows GUI, 32-bit SAL
// API declaration patterns: Carlo Hogeveen, Unibrowse / Uniview / UniExplorer.
dll "<kernel32.dll>"
 integer proc VirtualAlloc(integer addressI, integer sizeI, integer typeI, integer protectI)
 integer proc VirtualFree(integer addressI, integer sizeI, integer typeI)
 integer proc GetCurrentDirectoryW(integer sizeI, integer pathI)
 integer proc GetFullPathNameW(integer pathI, integer sizeI, integer outputI, integer partI)
 integer proc FindFirstFileW(integer pathI, integer dataI)
 integer proc FindNextFileW(integer handleI, integer dataI)
 integer proc FindClose(integer handleI)
 integer proc CopyFileW(integer sourceI, integer destI, integer failB)
 integer proc SetFileAttributesW(integer pathI, integer attrI)
 integer proc CreateFileW(integer pathI, integer accessI, integer shareI, integer securityI, integer creationI, integer attrI, integer templateI)
 integer proc ReadFile(integer handleI, integer dataI, integer sizeI, integer readI, integer overlapI)
 integer proc ReplaceFileW(integer originalI, integer stageI, integer backupI, integer flagsI, integer excludeI, integer reservedI)
 integer proc GetCurrentProcessId()
 integer proc GetTickCount()
 integer proc DeleteFileW(integer pathI)
 integer proc WriteFile(integer handleI, integer dataI, integer sizeI, integer writtenI, integer overlapI)
 integer proc CloseHandle(integer handleI)
 integer proc GetLastError()
 integer proc GetFileAttributesW(integer pathI)
 integer proc CompareStringOrdinal(integer firstI, integer length1I, integer secondI, integer length2I, integer ignoreB)
 integer proc MultiByteToWideChar(integer codepageI, integer flagsI, integer inputI, integer lengthI, integer outputI, integer capacityI)
 integer proc GetPrivateProfileStringA(string sectionS:cstrval, string keyS:cstrval, string defaultS:cstrval, integer outputI, integer capacityI, string pathS:cstrval)
end
dll "<user32.dll>"
 integer proc GetAsyncKeyState(integer keyI)
 integer proc GetCursorPos(integer pointI)
 integer proc ScreenToClient(integer windowI, integer pointI)
 integer proc GetForegroundWindow()
 integer proc GetDC(integer windowI)
 integer proc ReleaseDC(integer windowI, integer dcI)
 integer proc GetClientRect(integer windowI, integer rectI)
 integer proc FillRect(integer dcI, integer rectI, integer brushI)
end
dll "<gdi32.dll>"
 integer proc CreateFontA(integer heightI, integer widthI, integer escapeI, integer orientI, integer weightI, integer italicI, integer underlineI, integer strikeI, integer charsetI, integer outI, integer clipI, integer qualityI, integer pitchI, string faceS:cstrval)
 integer proc SelectObject(integer dcI, integer objectI)
 integer proc DeleteObject(integer objectI)
 integer proc CreateSolidBrush(integer colorI)
 integer proc SetTextColor(integer dcI, integer colorI)
 integer proc SetBkMode(integer dcI, integer modeI)
 integer proc ExtTextOutW(integer dcI, integer xI, integer yI, integer optionsI, integer rectI, integer textI, integer countI, integer spacingI)
 integer proc GdiFlush()
end

dll "<shlwapi.dll>"
 integer proc PathMatchSpecW(integer nameI, integer maskI)
end
