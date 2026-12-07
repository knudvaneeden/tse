# UNICODEEDITTSE 1.0.0.0.83 - explicit current-user input profile installer
param([Parameter(Mandatory=$true)][string]$Tag,
      [Parameter(Mandatory=$true)][string]$Result)
$ErrorActionPreference = 'Stop'
$status = 'error'
$detail = 'Unknown failure'
$hindiMutex = $null
$hindiLocked = $false
function Write-Log([string]$Level, [string]$Text) {
    $now = Get-Date
    $log = Join-Path $PSScriptRoot ('unicodeedittse-' + $now.ToString('yyyyMMdd') + '.log')
    foreach ($line in ($Text -split '\r?\n')) {
        $message = $now.ToString('yyyy-MM-dd HH:mm:ss') + ' ' + $Level + ' [PID=' + $PID + '] OSK ' + $line
        $bytes = [Text.Encoding]::ASCII.GetBytes($message + "`r`n")
        for ($attempt = 0; $attempt -lt 10; $attempt++) {
            try {
                $stream = [IO.File]::Open($log, [IO.FileMode]::Append, [IO.FileAccess]::Write, [IO.FileShare]::ReadWrite)
                try { $stream.Write($bytes, 0, $bytes.Length) } finally { $stream.Dispose() }
                break
            } catch { Start-Sleep -Milliseconds 30 }
        }
    }
}
function Write-Languages([string]$Label, $List) {
    foreach ($entry in $List) {
        Write-Log INFO ($Label + ' ' + $entry.LanguageTag + ' tips=' + ($entry.InputMethodTips -join ','))
    }
}
# Microsoft default input profiles; IMEs require their Windows components.
$profiles = @{
    'ar-SA'='0401:00000401'; 'zh-CN'='0804:{81D4E9C9-1D3B-41BC-9E6C-4B40BF79E35E}{FA550B04-5AD7-411F-A5AC-CA038EC515D7}'
    'da-DK'='0406:00000406'; 'nl-NL'='0413:00020409'; 'en-US'='0409:00000409'
    'fi-FI'='040B:0000040B'; 'fr-FR'='040C:0000040C'; 'de-DE'='0407:00000407'
    'el-GR'='0408:00000408'; 'he-IL'='040D:0002040D'; 'hu-HU'='040E:0000040E'
    'it-IT'='0410:00000410'; 'ja-JP'='0411:{03B5835F-F03C-411B-9CE2-AA23E1171E36}{A76C93D9-5523-4E90-AAFA-4DB112F9AC76}'
    'hi-IN'='0439:{81EA0A17-AA39-455B-BA20-EA79A8F98966}{26FA8EBD-97DB-4F65-BF35-5E219EBD0079}'
    'ko-KR'='0412:{A028AE76-01B1-46C2-99C4-ACD9858AE02F}{B5FE1F02-D5F2-4445-9C03-C568F23C99A1}'
    'nb-NO'='0414:00000414'; 'pt-PT'='0816:00000816'; 'ro-RO'='0418:00010418'
    'ru-RU'='0419:00000419'; 'sl-SI'='0424:00000424'; 'es-ES'='0C0A:0000040A'
    'sv-SE'='041D:0000041D'; 'uk-UA'='0422:00000422'
    'pl-PL'='0415:00000415'
    'cs-CZ'='0405:00000405'
    'sk-SK'='041B:0000041B'
    'sr-Cyrl-RS'='281A:00000C1A'
    'sr-Latn-RS'='241A:0000081A'
    'hr-HR'='041A:0000041A'
    'lt-LT'='0427:00010427'
    'lv-LV'='0426:00020426'
    'et-EE'='0425:00000425'
    'be-BY'='0423:00000423'
    'sq-AL'='041C:0000041C'
    'bg-BG'='0402:00030402'
    'tr-TR'='041F:0000041F'
    'th-TH'='041E:0000041E'
    'vi-VN'='042A:0000042A'
    'ur-PK'='0420:00000420'
}
try {
    Write-Log INFO ('Installer 1.0.0.0.83 tag=' + $Tag)
    Import-Module International -ErrorAction Stop
    if (-not $profiles.ContainsKey($Tag)) { throw 'Unsupported language tag' }
    # Serialize Hindi setup across version 72 helpers for this user/session.
    # Hold the lock through servicing and result publication, not just registration.
    if ($Tag -eq 'hi-IN') {
        $sid = [Security.Principal.WindowsIdentity]::GetCurrent().User.Value
        $hindiMutex = [Threading.Mutex]::new($false, ('Local\UNICODEEDITTSE-HindiInstall-' + $sid))
        try { $hindiLocked = $hindiMutex.WaitOne(0) }
        catch [Threading.AbandonedMutexException] { $hindiLocked = $true }
        if (-not $hindiLocked) {
            throw 'Hindi setup already running in another UNICODEEDITTSE helper. Check its progress; do not start a second installation.'
        }
        Write-Log INFO 'Hindi installer lock acquired.'
    }
    $tip = $profiles[$Tag]
    Write-Log INFO ('Requested input method=' + $tip)
    $languages = Get-WinUserLanguageList
    if ($languages.Count -lt 1) { throw 'Existing language list is empty; refusing replacement' }
    Write-Languages 'Before' $languages
    $entry = $languages | Where-Object { $_.InputMethodTips -contains $tip -or $_.LanguageTag -eq $Tag } | Select-Object -First 1
    $changed = $false
    if ($null -eq $entry) {
        $languages.Add($Tag)
        $entry = $languages[$languages.Count - 1]
        if ($null -eq $entry) { throw 'Unable to add language to list' }
        $changed = $true
    }
    if ($entry.InputMethodTips -notcontains $tip) {
        $entry.InputMethodTips.Add($tip)
        $changed = $true
    }
    if ($changed) {
        Write-Languages 'Requested' $languages
        Set-WinUserLanguageList -LanguageList $languages -Force -ErrorAction Stop
    }
    $verified = $false
    for ($attempt = 1; $attempt -le 15; $attempt++) {
        $current = Get-WinUserLanguageList
        $entry = $current | Where-Object { $_.InputMethodTips -contains $tip } | Select-Object -First 1
        Write-Languages ('Verify ' + $attempt) $current
        if ($null -ne $entry -and $entry.InputMethodTips -contains $tip) {
            $verified = $true
            break
        }
        if ($attempt -lt 15) { Start-Sleep -Seconds 2 }
    }
    if (-not $verified) { throw ('Windows did not register requested input method ' + $tip) }
    $detail = $entry.LanguageTag + ' ' + $tip
    Write-Log INFO ('Registration verified: ' + $detail)
    if ($Tag -eq 'hi-IN') {
        # Publish profile registration separately from the final servicing result.
        # This marker is written by the non-elevated parent, not the admin process.
        $phasePath = $Result + '.registered'
        $phaseTmp = $phasePath + '.tmp'
        [IO.File]::WriteAllText($phaseTmp, 'Hindi Phonetic registered; Basic typing verification/install pending.', [Text.Encoding]::ASCII)
        [IO.File]::Move($phaseTmp, $phasePath)
        Write-Log INFO 'Hindi Phonetic registered. Basic typing/dictionary readiness is a separate stage.'
    }
    if ($Tag -in @('zh-CN','ja-JP','ko-KR','hi-IN')) {
        $capability = 'Language.Basic~~~' + $Tag + '~0.0.1.0'
        Write-Log INFO ('Basic typing check requested: ' + $capability)
        # Only the fixed, allowlisted capability name enters the elevated command.
        # The elevated process never changes the current user's language list.
        $command = @'
$ErrorActionPreference = 'Stop'
try {
    $name = '__CAPABILITY__'
    $cap = Get-WindowsCapability -Online -Name $name
    if ($null -eq $cap) { exit 12 }
    if ($cap.State -ne 'Installed') {
        $result = Add-WindowsCapability -Online -Name $name
        if ($result.RestartNeeded) { exit 11 }
    }
    $cap = Get-WindowsCapability -Online -Name $name
    if ($cap.State -eq 'Installed') { exit 0 }
    exit 12
} catch { exit ([int]$_.Exception.HResult) }
'@
        $command = $command.Replace('__CAPABILITY__', $capability)
        if ($Tag -eq 'hi-IN') {
            # Visible diagnostics for the previously silent/stalled servicing stage.
            # The elevated code contains only a fixed capability name and does not
            # write to user-controlled paths or change the current-user language list.
            $command = @'
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'Continue'
try {
    $name = 'Language.Basic~~~hi-IN~0.0.1.0'
    Write-Host ('Checking ' + $name)
    $cap = Get-WindowsCapability -Online -Name $name
    if ($null -eq $cap) { Write-Host 'Capability not found.'; exit 12 }
    Write-Host ('Initial state: ' + $cap.State)
    if ($cap.State -ne 'Installed') {
        Write-Host 'Installing Hindi Basic typing. Windows servicing may take a long time.'
        Write-Host 'Do not close this window or start another installation while servicing is running.'
        $result = Add-WindowsCapability -Online -Name $name
        Write-Host ('Install returned; restart needed: ' + $result.RestartNeeded)
        if ($result.RestartNeeded) { exit 11 }
    }
    Write-Host 'Verifying capability state...'
    $cap = Get-WindowsCapability -Online -Name $name
    Write-Host ('Final state: ' + $cap.State)
    if ($cap.State -eq 'Installed') { exit 0 }
    exit 12
} catch {
    Write-Host ('Hindi Basic typing error: ' + $_.Exception.Message)
    exit ([int]$_.Exception.HResult)
}
'@
        }
        $encoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($command))
        $exe = Join-Path $PSHOME 'powershell.exe'
        $principal = [Security.Principal.WindowsPrincipal]::new([Security.Principal.WindowsIdentity]::GetCurrent())
        $arguments = @('-NoProfile','-NonInteractive','-EncodedCommand',$encoded)
        if ($Tag -eq 'hi-IN') {
            $launch = @{FilePath=$exe; ArgumentList=$arguments; WindowStyle='Normal'; PassThru=$true}
            if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
                $launch['Verb'] = 'RunAs'
            }
            Write-Log INFO 'Hindi Basic typing: requesting visible servicing console (approve UAC if shown).'
            $process = Start-Process @launch
            Write-Log INFO ('Hindi Basic typing child PID=' + $process.Id)
            $timer = [Diagnostics.Stopwatch]::StartNew()
            while (-not $process.WaitForExit(30000)) {
                Write-Log INFO ('Hindi Basic typing still pending; elapsed seconds=' + [int]$timer.Elapsed.TotalSeconds + '; child PID=' + $process.Id)
            }
            Write-Log INFO ('Hindi Basic typing process finished; elapsed seconds=' + [int]$timer.Elapsed.TotalSeconds)
        } elseif ($principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            $process = Start-Process -FilePath $exe -ArgumentList $arguments -WindowStyle Hidden -PassThru -Wait
        } else {
            $process = Start-Process -FilePath $exe -ArgumentList $arguments -Verb RunAs -WindowStyle Hidden -PassThru -Wait
        }
        Write-Log INFO ('Basic typing capability exit=' + $process.ExitCode + ' name=' + $capability)
        switch ($process.ExitCode) {
            0 { Write-Log INFO ('Basic typing Installed verified: ' + $capability) }
            11 { throw 'Basic typing requires Windows restart; restart and retry Ctrl F12.' }
            12 { throw 'Basic typing is not Installed. Check Windows Language options.' }
            default {
                $code = '0x{0:X8}' -f ([int]$process.ExitCode)
                throw ('Basic typing check/install failed (' + $code + '). See daily UNICODEEDITTSE log and Windows CBS/DISM logs.')
            }
        }
        Write-Log INFO 'Capability installed; dictionary initialization and actual IME composition are not guaranteed.'
    }
    $status = 'ok' 
} catch {
    $detail = $_.Exception.Message
    Write-Log ERROR ($_ | Out-String)
}
$detail = ($detail -replace '[^ -~]', ' ') -replace '[\r\n]', ' '
if ($detail.Length -gt 200) { $detail = $detail.Substring(0,200) }
$tmp = $Result + '.tmp'
[IO.File]::WriteAllLines($tmp, @('[Settings]', "status=$status", "detail=$detail"), [Text.Encoding]::ASCII)
try {
    [IO.File]::Move($tmp, $Result)
} finally {
    if ($null -ne $hindiMutex) {
        if ($hindiLocked) { $hindiMutex.ReleaseMutex() }
        $hindiMutex.Dispose()
    }
}
if ($status -ne 'ok') { exit 1 }
