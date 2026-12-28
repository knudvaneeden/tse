param([Parameter(ValueFromRemainingArguments=$true)][string[]]$Arguments)
$ErrorActionPreference='Stop'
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
$cfg=@{defaultlanguage='EnglishUS';showsuccess='false';showerror='true';onscreenkeyboard='false'}
Get-Content (Join-Path $PSScriptRoot 'keyboardlanguage.ini') | ForEach-Object { if ($_ -match '^\s*(\w+)\s*=\s*(.*?)\s*$') {$cfg[$matches[1]]=$matches[2]} }
function Msg($s){[void][Windows.Forms.MessageBox]::Show($s,'keyboardlanguage')}
try {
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
 Import-Csv (Join-Path $PSScriptRoot 'keyboardlanguage.csv') | ForEach-Object {$map[$_.Name]=$_}
 $installed=@(Get-WinUserLanguageList | ForEach-Object {$_.InputMethodTips} | ForEach-Object {($_ -split ':')[-1]})
 $choices=@($map.Values | Where-Object {$_.Layout -and $installed -contains $_.Layout} | Sort-Object Name)
 $name='';$osk=''
 foreach($arg in $Arguments){if($arg -match '^osk(show|hide|toggle)$'){$osk=$arg}else{if($name){throw 'Only one language parameter is allowed.'};$name=$arg}}
 if($name -eq 'list'){
  $current=[KB]::GetKeyboardLayout($thread)
  $lines=@(foreach($c in $choices){
   $h=[KB]::LoadKeyboardLayout($c.Layout,0)
   if($h -ne [IntPtr]::Zero -and $h -eq $current){'* '+$c.Name}else{'  '+$c.Name}
  })
  $lines+=@('----------------','  oskshow','  oskhide','  osktoggle')
  [IO.File]::WriteAllLines((Join-Path $PSScriptRoot 'keyboardlanguage.list'),[string[]]$lines,[Text.Encoding]::ASCII)
  return
 }
 if($name -eq 'default'){$name=$cfg.defaultlanguage}
 if($name){
  if(!$map.ContainsKey($name)){throw "Unknown language: $name"};$row=$map[$name]
  if(!$row.Layout -or $installed -notcontains $row.Layout){throw "Layout not installed or not mapped: $name"}
  $h=[KB]::LoadKeyboardLayout($row.Layout,0);if($h -eq [IntPtr]::Zero){throw 'Windows could not load layout.'}
  if(![KB]::PostMessage($target,0x50,[IntPtr]::Zero,$h)){throw 'Could not request layout change.'}
  if($cfg.showsuccess -eq 'true'){Msg "Requested keyboard: $name"}
  if(!$osk -and $cfg.onscreenkeyboard -eq 'true'){$osk='oskshow'}
 }
 if($osk){$running=@(Get-Process osk -ErrorAction SilentlyContinue);if($osk -eq 'osktoggle') {if($running){$osk='oskhide'}else{$osk='oskshow'}};if($osk -eq 'oskhide'){foreach($o in $running){[void]$o.CloseMainWindow()}}elseif(!$running){$exe=Join-Path $env:windir 'System32\osk.exe';if(Test-Path (Join-Path $env:windir 'Sysnative\osk.exe')){$exe=Join-Path $env:windir 'Sysnative\osk.exe'};Start-Process $exe}}
}catch{if($cfg.showerror -eq 'true'){Msg $_.Exception.Message};exit 1}
