# keyboardlanguage 1.0.0.0.11
param([Parameter(ValueFromRemainingArguments=$true)][string[]]$Arguments)
$ErrorActionPreference='Stop'
$version='1.0.0.0.11'
# The helper may also be checked independently from a command prompt.
if($Arguments.Count -eq 1 -and $Arguments[0] -eq 'version'){
 Write-Output ("keyboardlanguage "+$version+" - "+$PSCommandPath)
 return
}
$cfg=@{defaultlanguage='EnglishUS';showsuccess='false';showerror='true';onscreenkeyboard='false'}
function Msg($s){[void][Windows.Forms.MessageBox]::Show($s,'keyboardlanguage')}
$isList = $Arguments -contains 'list'
$logPath = Join-Path $PSScriptRoot 'keyboardlanguage_list.log'
try {
 if($isList){
  [IO.File]::WriteAllText($logPath, "keyboardlanguage $version`r`nHelper: $PSCommandPath`r`n")
 }
Add-Type -AssemblyName System.Windows.Forms
Add-Type @'
using System;
using System.Runtime.InteropServices;
public static class KB {
 [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
 [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint p);
 [DllImport("user32.dll")] public static extern IntPtr GetKeyboardLayout(uint t);
 [DllImport("user32.dll")] public static extern int GetKeyboardLayoutList(int n, [Out] IntPtr[] a);
 [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern IntPtr LoadKeyboardLayout(string s,uint f);
 [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h,uint m,IntPtr w,IntPtr l);
}
'@
Get-Content (Join-Path $PSScriptRoot 'keyboardlanguage.ini') | ForEach-Object { if ($_ -match '^\s*(\w+)\s*=\s*(.*?)\s*$') {$cfg[$matches[1]]=$matches[2]} }
 $target=[KB]::GetForegroundWindow(); $pidTarget=[uint32]0; $thread=[KB]::GetWindowThreadProcessId($target,[ref]$pidTarget)
 # If a console window has focus, identify the nearest TSE ancestor.
 $p=$PID
 for($i=0;$i -lt 12 -and $p;$i++){
  $proc=Get-Process -Id $p -ErrorAction SilentlyContinue
  if($proc -and $proc.ProcessName -match '^(g32|tse|e32)$' -and $proc.MainWindowHandle){$target=$proc.MainWindowHandle;break}
  $p=(Get-CimInstance Win32_Process -Filter "ProcessId=$p" -ErrorAction SilentlyContinue).ParentProcessId
 }
 $thread=[KB]::GetWindowThreadProcessId($target,[ref]$pidTarget)
 if((Get-Process -Id $pidTarget -ErrorAction SilentlyContinue).ProcessName -notmatch '^(g32|tse|e32)$'){throw 'Cannot identify TSE window.'}
 $map=@{}
 $rows=@(Import-Csv (Join-Path $PSScriptRoot 'keyboardlanguage.csv'))
 if($rows.Count -eq 0 -or @($rows | Where-Object {$_.Version -ne $version}).Count -gt 0){
  throw "keyboardlanguage ${version}: CSV version mismatch. Replace keyboardlanguage.csv with the file from this release."
 }
 $rows | ForEach-Object {$map[$_.Name]=$_}
 if(!$map.ContainsKey('Dutch') -or $map['Dutch'].Layout -ne '00000413'){
  throw "keyboardlanguage ${version}: Dutch mapping missing or incorrect in keyboardlanguage.csv."
 }
 $installed=@(Get-WinUserLanguageList | ForEach-Object {$_.InputMethodTips} | ForEach-Object {($_ -split ':')[-1]})
 $choices=@($map.Values | Sort-Object Name)
 $name='';$osk=''
 foreach($arg in $Arguments){if($arg -match '^osk(show|hide|toggle)$'){$osk=$arg}else{if($name){throw 'Only one language parameter is allowed.'};$name=$arg}}
 if($name -eq 'list'){
  $current=[KB]::GetKeyboardLayout($thread)
  $lines=@(foreach($c in $choices){
   # Keep every requested language visible; never load unconfigured layouts while listing.
   if(!$c.Layout){'? '+$c.Name}
   elseif($installed -notcontains $c.Layout){'! '+$c.Name}
   else {
    $h=[KB]::LoadKeyboardLayout($c.Layout,0)
    if($h -ne [IntPtr]::Zero -and $h -eq $current){'* '+$c.Name}else{'  '+$c.Name}
   }
  })
  # The compiled SAL macro checks the first line before displaying the list.
  if($lines.Count -ne $choices.Count -or 'Dutch' -notin @($lines | ForEach-Object {$_.Substring(2)})){
   throw "keyboardlanguage ${version}: incomplete language list."
  }
  $lines=@("keyboardlanguage $version")+$lines+@('----------------','  oskshow','  oskhide','  osktoggle')
  [IO.File]::WriteAllLines((Join-Path $PSScriptRoot 'keyboardlanguage.list'),[string[]]$lines,[Text.Encoding]::ASCII)
  [IO.File]::AppendAllText($logPath, "Success: $($choices.Count) language entries; Dutch included.`r`n")
  return
 }
 if($name -eq 'default'){$name=$cfg.defaultlanguage}
 if($name){
  if(!$map.ContainsKey($name)){throw "Unknown language: $name"};$row=$map[$name]
  if(!$row.Layout){throw "No dedicated layout is mapped for $name yet. A custom keyboard layout or IME may be needed. No keyboard setting was changed."}
  if($installed -notcontains $row.Layout){
   $message="The $name keyboard (layout $($row.Layout)) is not configured in Windows. Add the exact keyboard in Settings > Time & language > Language & region > Language options > Keyboards > Add a keyboard. Then retry."
   if($name -eq 'Dutch'){$message+=" Select Dutch, not United States-International. Installing the Dutch display/input language alone may not add the Dutch keyboard."}
   throw $message
  }
  $h=[KB]::LoadKeyboardLayout($row.Layout,0);if($h -eq [IntPtr]::Zero){throw 'Windows could not load layout.'}
  if(![KB]::PostMessage($target,0x50,[IntPtr]::Zero,$h)){throw 'Could not request layout change.'}
  if($cfg.showsuccess -eq 'true'){Msg "Requested keyboard: $name"}
  if(!$osk -and $cfg.onscreenkeyboard -eq 'true'){$osk='oskshow'}
 }
 if($osk){$running=@(Get-Process osk -ErrorAction SilentlyContinue);if($osk -eq 'osktoggle') {if($running){$osk='oskhide'}else{$osk='oskshow'}};if($osk -eq 'oskhide'){foreach($o in $running){[void]$o.CloseMainWindow()}}elseif(!$running){$exe=Join-Path $env:windir 'System32\osk.exe';if(Test-Path (Join-Path $env:windir 'Sysnative\osk.exe')){$exe=Join-Path $env:windir 'Sysnative\osk.exe'};Start-Process $exe}}
}catch{
 $failure=$_.Exception.Message
 if($isList){
  try {[IO.File]::AppendAllText($logPath, "ERROR: $failure`r`n")}catch{}
 }
 if($cfg.showerror -eq 'true'){
  try {Msg $failure}catch{Write-Host $failure}
 }
 exit 1
}
