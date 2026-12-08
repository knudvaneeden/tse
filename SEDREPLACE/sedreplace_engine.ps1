param([string]$RequestFile)
# SEDREPLACE 1.0.0.0.3 - Windows PowerShell 5.1+
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$limit = 64MB
$defaults = @{SedExecutable='G:\CYGWIN\bin\sed.exe'; topdirectories='sample_archives'; searchstring='foobar'; replacestring='barfoo'; searchoptions='ix'; searcharchives='no'; searchhidden='no'}
$section = ''
$ini = Join-Path $PSScriptRoot 'sedreplace.ini'
# Shared logging settings; default on even if the INI is absent.
$script:logPath = $null
$logEnabled = $true
$logDirectory = ''
if (Test-Path -LiteralPath $ini -PathType Leaf) {
    $logSection = ''
    foreach ($raw in Get-Content -LiteralPath $ini) {
        $raw = $raw.Trim()
        if ($raw -match '^\[([^\]]+)\]$') { $logSection = $Matches[1]; continue }
        if ($logSection -ne 'Logging') { continue }
        if ($raw -match '^CreateLog\s*=\s*(.*)$') {
            $setting = $Matches[1].Trim()
            if ($setting -match '^(false|no|0|off)$') { $logEnabled = $false }
            elseif ($setting -match '^(true|yes|1|on)$') { $logEnabled = $true }
            else { Write-Warning "Invalid CreateLog value [$setting]; logging defaults to on"; $logEnabled = $true }
        }
        if ($raw -match '^LogDirectory\s*=\s*(.*)$') { $logDirectory = $Matches[1].Trim() }
    }
}
if ($logEnabled) {
    $dirs = @()
    if ($logDirectory) {
        if (![IO.Path]::IsPathRooted($logDirectory)) { $logDirectory = Join-Path $PSScriptRoot $logDirectory }
        $dirs += $logDirectory
    }
    $dirs += @($PSScriptRoot, (Get-Location).Path, [IO.Path]::GetTempPath())
    foreach ($dir in $dirs) {
        try {
            $target = Join-Path $dir ('sedreplace_replace_' + (Get-Date -Format 'yyyyMMddHHmmssfff') + '_' + $PID + '.log')
            [IO.File]::WriteAllText($target, '')
            $script:logPath = $target; break
        } catch { continue }
    }
    if (!$script:logPath) { Write-Warning 'Cannot create diagnostic log.' }
}
function Log-Event([string]$level, [string]$message) {
    if (!$script:logPath) { return }
    $where = $MyInvocation
    $source = if ($where.ScriptName) { [IO.Path]::GetFileName($where.ScriptName) } else { 'sedreplace_engine.ps1' }
    $message = $message.Replace("`r",'\r').Replace("`n",'\n')
    $record = '{0} {1}:{2}:{3} {4} {5}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $source, $where.ScriptLineNumber, $where.OffsetInLine, $level, $message
    try { [IO.File]::AppendAllText($script:logPath, $record + [Environment]::NewLine) }
    catch { Write-Warning "Diagnostic log write failed: $_"; $script:logPath = $null }
}
function Normalize-YesNo([string]$value, [string]$name) {
    $v = $value.Trim().ToLowerInvariant()
    if ($v -in @('yes','y','true','1','on')) { return 'yes' }
    if ($v -in @('no','n','false','0','off')) { return 'no' }
    throw "Invalid $name value [$value]; use yes/no, y/n, true/false, 1/0 or on/off"
}
function Ask-Default($label,$key) { $s = Read-Host "$label [$($defaults[$key])]"; if ($s -eq '') { return $defaults[$key] }; return $s }
function Tool($key,$exe,$relative) {
    $line = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'sedreplace.ini') | Where-Object { $_ -match "^$key\s*=" } | Select-Object -First 1
    if ($line) { $p = [Environment]::ExpandEnvironmentVariables(($line -split '=',2)[1].Trim()); if (Test-Path -LiteralPath $p -PathType Leaf) { return $p } }
    $c = Get-Command $exe -ErrorAction SilentlyContinue; if ($c) { return $c.Source }
    $p = Join-Path $env:ProgramFiles $relative; if (Test-Path -LiteralPath $p) { return $p }; return ''
}
function Kind($name) { if ($name -match '(?i)(\.tar\.gz|\.tgz|\.tar|\.zip|\.jar|\.7z|\.rar)$') { return $Matches[1].ToLowerInvariant() }; return '' }
function Hidden-Name($name) { return ($name -match '(^|[/\\])\.[^/\\]') }
function Excluded($item) { return (($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -or ((-not $includeHidden) -and (($item.Attributes -band [IO.FileAttributes]::Hidden) -or (Hidden-Name $item.Name)))) }
function Read-Limited($path) { if ((Get-Item -LiteralPath $path -Force).Length -gt $limit) { throw 'Size limit exceeded' }; return ,([IO.File]::ReadAllBytes($path)) }
function Safe-Name($name) {
    $n = $name.Replace('\','/').TrimEnd('/')
    foreach ($p in $n.Split('/')) { if (!$p -or $p -match '[\x00-\x1f:<>|?*"\\]|[. ]$|^(?i:CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(?:\.|$)' -or $p -eq '.' -or $p -eq '..') { throw "Unsafe archive member: $name" } }
    return $n
}
function Invoke-Tool($exe,[string[]]$arguments) {
    if (!$exe) { throw 'Required archive utility not installed' }
    Log-Event INFO "Archive utility: $exe $($arguments -join ' ')"
    $out = & $exe @arguments 2>&1 | Out-String
    if ($LASTEXITCODE -ne 0) { throw "Archive utility failed: $out" }; return $out
}
function Copy-Limited($inputStream,$outputStream) {
    $buf = New-Object byte[] 65536; $total = 0L
    while (($n = $inputStream.Read($buf,0,$buf.Length)) -gt 0) { $total += $n; if ($total -gt $limit) { throw 'Expanded size limit exceeded' }; $outputStream.Write($buf,0,$n) }
}
function Extract-Member($arc,$member,$target,$size) {
    $psi=New-Object Diagnostics.ProcessStartInfo; $psi.FileName=$seven; $psi.Arguments='x -so -spd -pGZR_NO_PASSWORD -- "'+$arc+'" "'+$member+'"'; $psi.UseShellExecute=$false; $psi.RedirectStandardOutput=$true; $psi.RedirectStandardError=$true; $psi.CreateNoWindow=$true
                $p=[Diagnostics.Process]::Start($psi); $errTask=$p.StandardError.ReadToEndAsync(); $f=[IO.File]::Create($target)
                try { Copy-Limited $p.StandardOutput.BaseStream $f } finally { $f.Dispose(); if (!$p.HasExited) { if (!$p.WaitForExit(30000)) { $p.Kill(); throw 'Archive extraction timeout' } } }
                if ($p.ExitCode -ne 0 -or (Get-Item -LiteralPath $target).Length -ne $size) { throw 'Member extraction failed' }; $p.Dispose()
}
function Invoke-SedStage($job, $scriptName, $inputName) {
    # CMD opens actual disk handles for all three standard streams.
    # Keep user operands in the script file, never in the shell command.
    if ($scriptName -notmatch '^(validate|replace)\.sed$' -or $inputName -notmatch '^(validate|input)\.txt$') { throw 'Unexpected staging filename' }
    $cmd=Join-Path ([Environment]::SystemDirectory) 'cmd.exe'
    $psi=New-Object Diagnostics.ProcessStartInfo
    $psi.FileName=$cmd; $psi.WorkingDirectory=$job
    $psi.UseShellExecute=$false; $psi.CreateNoWindow=$true
    $psi.EnvironmentVariables['LC_ALL']='C.UTF-8'
    $psi.EnvironmentVariables['SEDREPLACE_EXE']=$sedExe
    $psi.Arguments='/d /v:off /s /c ""%SEDREPLACE_EXE%" --sandbox -b -E -i -f '+$scriptName+' -- '+$inputName+' < sed.stdin > sed.stdout 2> sed.stderr"'
    [IO.File]::WriteAllBytes((Join-Path $job 'sed.stdin'),[byte[]]@())
    Log-Event INFO "SED launch: cmd=[$cmd]; cwd=[$job]; arguments=[$($psi.Arguments)]; all streams redirected to disk files"
    $proc=[Diagnostics.Process]::Start($psi)
    try {
        if (!$proc.WaitForExit(30000)) {
            # Terminate CMD and its child process before disposing staging files.
            $killer=Join-Path ([Environment]::SystemDirectory) 'taskkill.exe'
            & $killer /PID $proc.Id /T /F 2>&1 | Out-Null
            if (!$proc.WaitForExit(5000)) { $proc.Kill(); $proc.WaitForExit() }
            throw 'sed timeout'
        }
        $errPath=Join-Path $job 'sed.stderr'
        $err=if ([IO.File]::Exists($errPath)) { [IO.File]::ReadAllText($errPath) } else { 'Missing stderr file' }
        $outPath=Join-Path $job 'sed.stdout'
        $outSize=if ([IO.File]::Exists($outPath)) { (Get-Item -LiteralPath $outPath).Length } else { -1 }
        Log-Event INFO "SED exit=$($proc.ExitCode); stdout bytes=$outSize; stderr=[$err]"
        if ($proc.ExitCode -ne 0) { throw "sed exit $($proc.ExitCode): $err" }
        if ($outSize -ne 0 -or ![IO.File]::Exists($errPath)) { throw 'Unexpected sed output or missing redirection file' }
    } finally { $proc.Dispose() }
}
function Transform($path,$label,$mask,$depth) {
    if ($script:stop) { return 0 }
    if ($depth -gt 16) { throw 'Archive nesting limit exceeded' }
    Log-Event INFO "Inspect depth=$depth path=$label mask=$mask"
    $kind = Kind $label
    if ($kind) {
        if (!$includeArchives) { return 0 }
        if ($kind -eq '.zip' -or $kind -eq '.jar') {
            $z = [IO.Compression.ZipFile]::Open($path,[IO.Compression.ZipArchiveMode]::Update)
            $count=0; $budget=0L; $seen=@{}
            try {
                foreach ($entry in @($z.Entries)) {
                    $n = Safe-Name $entry.FullName
                    if ($seen.ContainsKey($n)) { throw 'Duplicate archive member' }; $seen[$n]=$true
                    if ($entry.FullName -match '(?i)^META-INF/[^/]+\.(SF|RSA|DSA|EC)$') { throw 'Signed archive' }
                    if ($entry.FullName.EndsWith('/')) { continue }
                    $attr = $entry.ExternalAttributes
                    if ((($attr -shr 16) -band 0xF000) -eq 0xA000) { throw 'Linked archive member' }
                    $budget += $entry.Length; if ($budget -gt $limit) { throw 'Expanded size limit exceeded' }
                    if (!$includeHidden -and ((Hidden-Name $n) -or ($attr -band 2))) { continue }
                    $tmp = Join-Path $work ([guid]::NewGuid().ToString('N'))
                    try {
                        $s=$entry.Open(); $f=[IO.File]::Create($tmp); try { Copy-Limited $s $f } finally { $f.Dispose(); $s.Dispose() }
                        $c=Transform $tmp "${label}::$n" $mask ($depth+1)
                        if ($c -gt 0) { $s=$entry.Open(); try { $s.SetLength(0); $s.Position=0; $b=Read-Limited $tmp; $s.Write($b,0,$b.Length) } finally { $s.Dispose() }; $count += $c }
                    } finally { Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue }
                }
            } finally { $z.Dispose() }
            return $count
        }
        if ($kind -eq '.tgz' -or $kind -eq '.tar.gz') {
            $tmp=Join-Path $work ([guid]::NewGuid().ToString('N')+'.tar')
            try {
                $f=[IO.File]::OpenRead($path); $g=New-Object IO.Compression.GZipStream($f,[IO.Compression.CompressionMode]::Decompress); $o=[IO.File]::Create($tmp)
                try { Copy-Limited $g $o } finally { $o.Dispose(); $g.Dispose(); $f.Dispose() }
                $c=Transform $tmp "${label}::payload.tar" $mask ($depth+1)
                if ($c -gt 0) { $f=[IO.File]::Create($path); $g=New-Object IO.Compression.GZipStream($f,[IO.Compression.CompressionMode]::Compress); $o=[IO.File]::OpenRead($tmp); try { Copy-Limited $o $g } finally { $o.Dispose(); $g.Dispose(); $f.Dispose() } }; return $c
            } finally { Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue }
        }
        # External archive updates: extract only after validating every member.
        $dir=Join-Path $work ([guid]::NewGuid().ToString('N')); [IO.Directory]::CreateDirectory($dir) | Out-Null
        $arc=Join-Path $work ([guid]::NewGuid().ToString('N')+$kind); [IO.File]::Copy($path,$arc)
        try {
            $listing=Invoke-Tool $seven @('l','-slt','-pGZR_NO_PASSWORD','--',$arc)
            $parts=$listing -split '(?m)^----------\s*$',2; if ($parts.Count -ne 2) { throw 'Unrecognized archive listing' }
            $seen=@{}; $records=@(); $budget=0L
            foreach ($block in ($parts[1] -split '\r?\n\s*\r?\n')) {
                $r=@{}; foreach ($line in ($block -split '\r?\n')) { if ($line -match '^(.+?) = (.*)$') { $r[$Matches[1]]=$Matches[2] } }
                if (!$r.Path) { continue }; $n=Safe-Name $r.Path
                if ($seen.ContainsKey($n)) { throw 'Duplicate archive member' }; $seen[$n]=$true
                if ($r.Encrypted -eq '+' -or $r['Symbolic Link'] -or $r['Hard Link'] -or $r.Attributes -match '(^|\s)l[rwx-]{9}|^.*\bReparse\b' -or $r.Mode -match '^[lh]') { throw 'Encrypted or linked archive member' }
                if ($r.Folder -eq '+' -or $r.Attributes -match '^D' -or $r.Mode -match '^d') { continue }
                $size=[long]$r.Size; $budget += $size; if ($size -lt 0 -or $budget -gt $limit) { throw 'Expanded archive size limit exceeded' }
                $records += [pscustomobject]@{Name=$n; Size=$size; Hidden=($r.Attributes -match '^\S*H')}
            }
            # Never extract untrusted paths directly: use a flat temporary file per member via binary stdout.
            $count=0; $changed=@{}
            foreach ($r in $records) {
                if (!$includeHidden -and ((Hidden-Name $r.Name) -or $r.Hidden)) { continue }
                $target=Join-Path $dir ($r.Name.Replace('/','\')); [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($target)) | Out-Null
                # PowerShell native redirection is not byte-safe in 5.1. Use Process.BaseStream.
                Extract-Member $arc $r.Name $target $r.Size
                $c=Transform $target "${label}::$($r.Name)" $mask ($depth+1)
                if ($c -gt 0) { $changed[$r.Name]=(Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash; Push-Location -LiteralPath $dir; try {
                    if ($kind -eq '.rar') { $null=Invoke-Tool $rar @('a','-idq','-o+','--',$arc,$r.Name) }
                    else { $type=$kind.TrimStart('.'); $null=Invoke-Tool $seven @('u',"-t$type",'-up0q0r2x2y2z2w2','-spd','--',$arc,$r.Name) }
                } finally { Pop-Location }; $count += $c }
            }
            if ($count -gt 0) {
                $null=Invoke-Tool $seven @('t','-pGZR_NO_PASSWORD','--',$arc)
                foreach ($member in $changed.Keys) {
                    $target=Join-Path $dir ($member.Replace('/','\')); $verify=Join-Path $work ([guid]::NewGuid().ToString('N'))
                    try { Extract-Member $arc $member $verify (Get-Item -LiteralPath $target).Length; if ((Get-FileHash -LiteralPath $verify).Hash -ne $changed[$member]) { throw 'Updated member verification failed' } } finally { Remove-Item -LiteralPath $verify -Force -ErrorAction SilentlyContinue }
                }
                [IO.File]::Copy($arc,$path,$true)
            }; return $count
        } finally { Remove-Item -LiteralPath $dir,$arc -Recurse -Force -ErrorAction SilentlyContinue }
    }
    $name=($label -split '::')[-1] -replace '^.*[/\\]',''; if ($name -notlike $mask) { return 0 }
    $b=Read-Limited $path; $offset=0; $enc=New-Object Text.UTF8Encoding($false,$true)
    if ($b.Length -ge 4 -and $b[0] -eq 255 -and $b[1] -eq 254 -and $b[2] -eq 0 -and $b[3] -eq 0) { $enc=New-Object Text.UTF32Encoding($false,$true,$true); $offset=4 }
    elseif ($b.Length -ge 4 -and $b[0] -eq 0 -and $b[1] -eq 0 -and $b[2] -eq 254 -and $b[3] -eq 255) { $enc=New-Object Text.UTF32Encoding($true,$true,$true); $offset=4 }
    elseif ($b.Length -ge 3 -and $b[0] -eq 239 -and $b[1] -eq 187 -and $b[2] -eq 191) { $enc=New-Object Text.UTF8Encoding($true,$true); $offset=3 }
    elseif ($b.Length -ge 2 -and $b[0] -eq 255 -and $b[1] -eq 254) { $enc=New-Object Text.UnicodeEncoding($false,$true,$true); $offset=2 }
    elseif ($b.Length -ge 2 -and $b[0] -eq 254 -and $b[1] -eq 255) { $enc=New-Object Text.UnicodeEncoding($true,$true,$true); $offset=2 }
    try { $s=$enc.GetString($b,$offset,$b.Length-$offset) } catch { Log-Event WARN "SKIP non-UTF text: $label"; Write-Host "SKIP non-UTF text: $label"; return 0 }
    if ($s -match '[\x00-\x08\x0B\x0E-\x1F]') { Log-Event WARN "SKIP binary: $label"; Write-Host "SKIP binary: $label"; return 0 }
    # Use sed on an isolated UTF-8 staging file; never invoke it on originals.
    $job=Join-Path $work ([guid]::NewGuid().ToString('N'))
    [IO.Directory]::CreateDirectory($job) | Out-Null
    try {
        $utf8=New-Object Text.UTF8Encoding($false,$true)
        $inputPath=Join-Path $job 'input.txt'
        [IO.File]::WriteAllText($inputPath,$s,$utf8)
        [IO.File]::WriteAllText((Join-Path $job 'replace.sed'),$sedScript+"`n",$utf8)
        Invoke-SedStage $job 'replace.sed' 'input.txt'
        $new=$utf8.GetString((Read-Limited $inputPath))
        if ($new -ceq $s) { return 0 }
        if (!$script:auto) {
            Write-Host "Changed file/member: $label"
            # Display a bounded preview, not a claim of individual match counts.
            $oldLines=$s -split "`n"; $newLines=$new -split "`n"
            $k=0; while ($k -lt $oldLines.Count -and $k -lt $newLines.Count -and $oldLines[$k] -ceq $newLines[$k]) { $k++ }
            Write-Host "First changed line: $($k+1)"
            if ($k -lt $oldLines.Count) { Write-Host ('Before: '+$oldLines[$k].Substring(0,[Math]::Min(240,$oldLines[$k].Length))) }
            if ($k -lt $newLines.Count) { Write-Host ('After:  '+$newLines[$k].Substring(0,[Math]::Min(240,$newLines[$k].Length))) }
            do { $choice=Read-Host 'Y Yes / N No / O Only this file / R Rest / Q Stop' } until ($choice -match '^[ynorq]$')
            switch ($choice.ToLowerInvariant()) {
                'n' { return 0 }
                'q' { $script:stop=$true; return 0 }
                'o' { $script:stop=$true }
                'r' { $script:auto=$true }
            }
        }
        # Preserve original BOM and encoding, including BOM-less UTF-8.
        $out=$enc.GetPreamble()+$enc.GetBytes($new)
        if ($out.Length -gt $limit) { throw 'Output size limit exceeded' }
        [IO.File]::WriteAllBytes($path,[byte[]]$out)
        Log-Event INFO "ACCEPTED sed change: $label"
        Write-Host "ACCEPTED sed change: $label"
        return 1
    } finally { Remove-Item -LiteralPath $job -Recurse -Force -ErrorAction SilentlyContinue }
}
function Walk($dir) { foreach ($i in Get-ChildItem -LiteralPath $dir -Force) { if (Excluded $i) { continue }; if ($i.PSIsContainer) { Walk $i.FullName } else { $i } } }
$work=Join-Path ([IO.Path]::GetTempPath()) ('sedreplace_'+[guid]::NewGuid().ToString('N')); [IO.Directory]::CreateDirectory($work) | Out-Null
try {
    Write-Host 'SEDREPLACE 1.0.0.0.3 - Cygwin sed replacement'
    if ($script:logPath) { Write-Host "Log: $script:logPath" }
    Log-Event INFO "BEGIN replacement; PowerShell=$($PSVersionTable.PSVersion); cwd=$((Get-Location).Path); INI=$ini"
if (Test-Path -LiteralPath $ini -PathType Leaf) {
    foreach ($line in Get-Content -LiteralPath $ini) {
        $line = $line.Trim()
        if ($line -match '^\[([^\]]+)\]$') { $section = $Matches[1]; continue }
        if ($section -eq 'ReplacementDefaults' -and $line -match '^([^;#\[=]+)=(.*)$') {
            $key = $Matches[1].Trim(); $value = $Matches[2]
            if (!$defaults.ContainsKey($key)) { Write-Warning "Unknown replacement setting: $key"; continue }
            $defaults[$key] = $value
        }
    }
}

    if ($defaults.topdirectories -eq 'sample_archives') { $defaults.topdirectories=Join-Path $PSScriptRoot 'sample_archives' }
    if ($RequestFile) {
        try { $v=[IO.File]::ReadAllLines($RequestFile,[Text.Encoding]::Default) } finally { Remove-Item -LiteralPath $RequestFile -Force }
        Log-Event INFO "Request field count=$($v.Count); request=$RequestFile"
        if ($v.Count -ne 6) { throw 'Incomplete replacement request' }
        $pattern,$replacement,$optionText,$spec,$archiveText,$hiddenText=$v
    } else {
        $pattern=Ask-Default 'Search string' 'searchstring'
        $replacement=Read-Host 'Replacement (empty deletes)'
        $optionText=Ask-Default 'Search options (i/x/n)' 'searchoptions'
        $spec=Ask-Default 'Directories/files/masks (; separated)' 'topdirectories'
        $archiveText=Ask-Default 'Include archives (yes/no)' 'searcharchives'
        $hiddenText=Ask-Default 'Include hidden files (yes/no)' 'searchhidden'
    }
    Log-Event INFO "Raw request: pattern=[$pattern]; replacement=[$replacement]; options=[$optionText]; spec=[$spec]; archives=[$archiveText]; hidden=[$hiddenText]"
    $optionText = $optionText.Trim().ToLowerInvariant()
    $archiveText = Normalize-YesNo $archiveText 'searcharchives'
    $hiddenText = Normalize-YesNo $hiddenText 'searchhidden'
    Log-Event INFO "Normalized request: options=$optionText; archives=$archiveText; hidden=$hiddenText"
    if (!$pattern) { throw 'Empty pattern' }
    if ($optionText -notmatch '^[ixn]*$') { throw 'Replacement supports only i, x and n options' }
    $script:auto=$optionText -match 'n'; $script:stop=$false; $regexMode=$optionText -match 'x'
    $sedExe=[Environment]::ExpandEnvironmentVariables($defaults.SedExecutable.Trim().Trim('"'))
    if (!(Test-Path -LiteralPath $sedExe -PathType Leaf)) { throw "Cygwin sed not found: $sedExe" }
    # Select a delimiter absent from both operands to prevent command injection.
    if ($pattern -match '[\r\n]' -or $replacement -match '[\r\n]') { throw 'Use single-line sed expressions' }
    if (!$regexMode) {
        $pattern=[regex]::Replace($pattern,'[\\.\[\]^$*+?(){}|]',{ param($m) '\'+$m.Value })
        $replacement=$replacement.Replace('\','\\').Replace('&','\&')
    }
    $delimiter=$null
    foreach ($d in @('/','|','~','@','%',':',';','!','#','=')) {
        if (!$pattern.Contains($d) -and !$replacement.Contains($d)) { $delimiter=$d; break }
    }
    if (!$delimiter) { throw 'No unused sed delimiter available' }
    foreach ($operand in @($pattern,$replacement)) {
        $tail=0; for ($j=$operand.Length-1;$j -ge 0 -and $operand[$j] -eq '\';$j--) { $tail++ }
        if ($tail % 2) { throw 'Unpaired trailing backslash in sed operand' }
    }
    $flags='g'; if ($optionText -match 'i') { $flags+='I' }
    $sedScript='s'+$delimiter+$pattern+$delimiter+$replacement+$delimiter+$flags
    Log-Event INFO "SED executable=[$sedExe]; script=[$sedScript]"
    # Validate expression before walking files (including empty directories).
    $check=Join-Path $work 'validate.sed'
    [IO.File]::WriteAllText($check,$sedScript+"`n",(New-Object Text.UTF8Encoding($false)))
    # Use the same relative-path invocation as Transform; avoid Windows path conversion.
    [IO.File]::WriteAllText((Join-Path $work 'validate.txt'),"SEDREPLACE validation`r`n",(New-Object Text.UTF8Encoding($false)))
    Invoke-SedStage $work 'validate.sed' 'validate.txt'
    $includeArchives=$archiveText -eq 'yes'; $includeHidden=$hiddenText -eq 'yes'
    if ($spec -eq 'sample_archives') { $spec=Join-Path $PSScriptRoot 'sample_archives' }
    $seven=Tool 'SevenZipExecutable' '7z.exe' '7-Zip\7z.exe'; $rar=Tool 'RarExecutable' 'rar.exe' 'WinRAR\rar.exe'
    $plan=@(); $seen=@{}; $scanFailed=0
    foreach ($specPart in $spec.Split(';')) {
        if ($script:stop) { break }
        $p=$specPart.Trim(); if (!$p) { continue }; $mask='*'
        if (Test-Path -LiteralPath $p) { $i=Get-Item -LiteralPath $p -Force; if (Excluded $i) { continue }; if ($i.PSIsContainer) { $items=Walk $i.FullName } else { $items=@($i) } }
        else { $mask=[IO.Path]::GetFileName($p); $root=[IO.Path]::GetDirectoryName($p); if (!$root) { $root='.' }; $items=Walk $root }
        foreach ($i in $items) {
            if ($script:stop) { break }
            if ($i.FullName -eq $script:logPath -or $i.Name -like 'sedreplace_*.log' -or $seen.ContainsKey($i.FullName) -or $i.Name -like '*.sedreplace.bak' -or $i.FullName.StartsWith($work,[StringComparison]::OrdinalIgnoreCase) -or ($i.DirectoryName -eq $PSScriptRoot -and ($i.Name -like 'sedreplace*' -or $i.Name -eq 'build.bat'))) { continue }; $seen[$i.FullName]=$true; $stage=Join-Path $work ([guid]::NewGuid().ToString('N'))
            try { $b=Read-Limited $i.FullName; [IO.File]::WriteAllBytes($stage,$b); $hash=(Get-FileHash -LiteralPath $stage).Hash; $n=Transform $stage $i.FullName $mask 0; if ($n -gt 0) { $seen[$i.FullName]=$true; $plan += [pscustomobject]@{Path=$i.FullName; Stage=$stage; Hash=$hash} } } catch { $scanFailed++; Log-Event ERROR "FAILED scan $($i.FullName): $_; $($_.ScriptStackTrace)"; Write-Warning "FAILED scan $($i.FullName): $_" }
        }
    }
    Log-Event INFO "Accepted physical files=$($plan.Count)"
    $updated = 0; $failed = $scanFailed
    Write-Host "Accepted changes: $($plan.Count) physical file(s)."
    if ($plan.Count -gt 0) {
        foreach ($item in $plan) {
            $temp=$item.Path+'.'+[guid]::NewGuid().ToString('N')+'.tmp'
            $backup=$item.Path+'.sedreplace.bak'
            try {
                if (Excluded (Get-Item -LiteralPath $item.Path -Force)) { throw 'Attributes changed' }
                if ((Get-FileHash -LiteralPath $item.Path).Hash -ne $item.Hash) { throw 'File changed since preview' }
                # Preserve backups left by previous runs, including failed version 5 commits.
                if (Test-Path -LiteralPath $backup) { $backup=$item.Path+'.'+[guid]::NewGuid().ToString('N')+'.sedreplace.bak' }
                [IO.File]::Copy($item.Stage,$temp,$false)
                $newHash=(Get-FileHash -LiteralPath $temp).Hash
                Log-Event INFO "COMMIT source=[$temp]; destination=[$($item.Path)]; backup=[$backup]"
                try {
                    [IO.File]::Replace($temp,$item.Path,$backup)
                    Log-Event INFO 'COMMIT File.Replace succeeded'
                } catch {
                    Log-Event WARN "File.Replace failed: $_; checking safe fallback"
                    # Only fall back when the failed operation demonstrably left both inputs intact.
                    if (!(Test-Path -LiteralPath $temp -PathType Leaf) -or !(Test-Path -LiteralPath $item.Path -PathType Leaf) -or (Test-Path -LiteralPath $backup)) { throw }
                    if ((Get-FileHash -LiteralPath $item.Path).Hash -ne $item.Hash -or (Get-FileHash -LiteralPath $temp).Hash -ne $newHash) { throw }
                    # Same-directory renames support filesystems without File.Replace.
                    [IO.File]::Move($item.Path,$backup)
                    try { [IO.File]::Move($temp,$item.Path) } catch {
                        if (!(Test-Path -LiteralPath $item.Path)) {
                            try { [IO.File]::Move($backup,$item.Path); Log-Event WARN 'Original restored after failed rename' } catch { Log-Event ERROR "ROLLBACK FAILED; original retained at [$backup]: $_" }
                        }
                        throw
                    }
                    Log-Event INFO 'COMMIT rename fallback succeeded'
                }
                if ((Get-FileHash -LiteralPath $item.Path).Hash -ne $newHash -or (Get-FileHash -LiteralPath $backup).Hash -ne $item.Hash) { throw "Commit verification failed; inspect backup [$backup]" }
                $updated++
                Log-Event INFO "UPDATED $($item.Path); backup=$backup"
                Write-Host "UPDATED $($item.Path)"
            } catch {
                $failed++
                Log-Event ERROR "FAILED $($item.Path): $_; backup=[$backup]; $($_.ScriptStackTrace)"
                Write-Warning "FAILED $($item.Path): $_"
            } finally { Remove-Item -LiteralPath $temp -Force -ErrorAction SilentlyContinue }
        }
    } else { Write-Host 'No originals changed.' }
    Write-Host "Replacement summary: accepted=$($plan.Count); updated=$updated; failed=$failed"
    Log-Event INFO "END replacement; accepted=$($plan.Count); updated=$updated; failed=$failed"
} catch { Log-Event ERROR "Stopped: $_; $($_.ScriptStackTrace)"; Write-Warning "Stopped: $_" } finally { Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue }
$null=Read-Host 'Press Enter to return to TSE'
