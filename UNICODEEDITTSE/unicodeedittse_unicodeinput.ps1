# UNICODEEDITTSE 1.0.0.0.77 - optional Unicode-aware text entry dialog.
# User explicitly copies; never automatically pastes or logs document text.
param([string]$Tag = 'en-US', [string]$Result = '', [string]$LogEnabled = '1')
$ErrorActionPreference = 'Stop'
$script:copied = $false
$form = $null
$exitCode = 0
function Write-InputLog([string]$Level, [string]$Text) {
    if ($LogEnabled -eq '0') { return }
    $now = Get-Date
    $log = Join-Path $PSScriptRoot ('unicodeedittse-' + $now.ToString('yyyyMMdd') + '.log')
    foreach ($line in ($Text -split '\r?\n')) {
        $message = $now.ToString('yyyy-MM-dd HH:mm:ss') + ' ' + $Level + ' [PID=' + $PID + '] INPUT ' + $line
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
function Write-InputStatus([string]$State, [string]$Detail) {
    if (-not $Result) { return }
    try {
        $safe = $Detail -replace '[\r\n]+', ' '
        if ($safe.Length -gt 160) { $safe = $safe.Substring(0,160) }
        [IO.File]::WriteAllLines($Result, @('[Settings]', "status=$State", "detail=$safe"), [Text.Encoding]::ASCII)
    } catch { Write-InputLog WARN ('Cannot write status: ' + $_.Exception.Message) }
}
try {
    Write-InputLog INFO ('Helper 1.0.0.0.64 started tag=' + $Tag + ' PS=' + $PSVersionTable.PSVersion + ' apartment=' + [Threading.Thread]::CurrentThread.GetApartmentState())
    Write-InputStatus 'starting' ('PID=' + $PID)
    if ([Threading.Thread]::CurrentThread.GetApartmentState() -ne 'STA') { throw 'Windows Forms input helper requires STA.' }
    Add-Type -AssemblyName System.Windows.Forms
    Add-Type -AssemblyName System.Drawing
    [System.Windows.Forms.Application]::EnableVisualStyles()
    $form = New-Object System.Windows.Forms.Form
    $form.Text = 'UNICODEEDITTSE 1.0.0.0.64 - Unicode input (' + $Tag + ')'
    $form.StartPosition = 'CenterScreen'
    $form.ShowInTaskbar = $true
    $form.TopMost = $true
    $form.Size = [System.Drawing.Size]::new(700,360)
    $form.MinimumSize = [System.Drawing.Size]::new(490,260)
    $layout = New-Object System.Windows.Forms.TableLayoutPanel
    $layout.Dock = 'Fill'
    $layout.Padding = [System.Windows.Forms.Padding]::new(12)
    $layout.ColumnCount = 1
    $layout.RowCount = 4
    [void]$layout.RowStyles.Add(([System.Windows.Forms.RowStyle]::new([System.Windows.Forms.SizeType]::AutoSize)))
    [void]$layout.RowStyles.Add(([System.Windows.Forms.RowStyle]::new([System.Windows.Forms.SizeType]::AutoSize)))
    [void]$layout.RowStyles.Add(([System.Windows.Forms.RowStyle]::new([System.Windows.Forms.SizeType]::Percent,100)))
    [void]$layout.RowStyles.Add(([System.Windows.Forms.RowStyle]::new([System.Windows.Forms.SizeType]::AutoSize)))
    $form.Controls.Add($layout)
    $instruction = New-Object System.Windows.Forms.Label
    $instruction.AutoSize = $true
    $instruction.Text = 'Enter text with the physical or on-screen keyboard. Use Win+Space to select the input method if needed.'
    $instruction.MaximumSize = [System.Drawing.Size]::new(620,0)
    $layout.Controls.Add($instruction,0,0)
    $status = New-Object System.Windows.Forms.Label
    $status.AutoSize = $true
    $status.Text = 'Commit any IME composition before copying. Return to TSE and press Ctrl+V.'
    $status.MaximumSize = [System.Drawing.Size]::new(620,0)
    $layout.Controls.Add($status,0,1)
    $entry = New-Object System.Windows.Forms.TextBox
    $entry.Multiline = $true
    $entry.AcceptsReturn = $true
    $entry.AcceptsTab = $true
    $entry.ScrollBars = 'Vertical'
    $entry.Dock = 'Fill'
    $entry.Font = [System.Drawing.Font]::new('Segoe UI',15)
    $entry.HideSelection = $false
    $entry.Add_KeyDown({
        param($sender, $eventArgs)
        if ($eventArgs.Control -and -not $eventArgs.Alt -and $eventArgs.KeyCode -eq [System.Windows.Forms.Keys]::A) {
            $sender.SelectAll()
            $eventArgs.SuppressKeyPress = $true
        }
    })
    $layout.Controls.Add($entry,0,2)
    $buttons = New-Object System.Windows.Forms.FlowLayoutPanel
    $buttons.Dock = 'Fill'
    $buttons.AutoSize = $true
    $buttons.FlowDirection = 'RightToLeft'
    $layout.Controls.Add($buttons,0,3)
    $cancel = New-Object System.Windows.Forms.Button
    $cancel.Text = 'Cancel'
    $cancel.AutoSize = $true
    $cancel.DialogResult = [System.Windows.Forms.DialogResult]::Cancel
    $form.CancelButton = $cancel
    $buttons.Controls.Add($cancel)
    $copy = New-Object System.Windows.Forms.Button
    $copy.Text = 'Copy and close'
    $copy.AutoSize = $true
    $buttons.Controls.Add($copy)
    $copy.Add_Click({
        if ($entry.Text.Length -eq 0) {
            $status.Text = 'Nothing to copy. Enter text or cancel.'
            return
        }
        try {
            [System.Windows.Forms.Clipboard]::SetText($entry.Text, [System.Windows.Forms.TextDataFormat]::UnicodeText)
            $script:copied = $true
            Write-InputLog INFO ('Clipboard copy succeeded; UTF-16 units=' + $entry.Text.Length)
            $form.DialogResult = [System.Windows.Forms.DialogResult]::OK
            $form.Close()
        } catch {
            Write-InputLog WARN ('Clipboard failed: ' + $_.Exception.Message)
            $status.Text = 'Clipboard unavailable. Retry Copy and close.'
        }
    })

    $form.Add_Shown({
        try {
            $form.BringToFront()
            $form.Activate()
            [void]$entry.Focus()
            $form.TopMost = $false
            Write-InputLog INFO ('Dialog shown HWND=' + $form.Handle.ToInt64() + ' visible=' + $form.Visible)
            Write-InputStatus 'shown' ('PID=' + $PID + ' HWND=' + $form.Handle.ToInt64())
            $culture = [Globalization.CultureInfo]::GetCultureInfo($Tag)
            $id = $culture.LCID -band 0xFFFF
            # Windows may normalize zh-CN to zh-Hans-CN. Compare LANGID as well as tag.
            $match = [System.Windows.Forms.InputLanguage]::InstalledInputLanguages | Where-Object {
                (($_.Handle.ToInt64() -band 0xFFFF) -eq $id) -or (($_.Culture.LCID -band 0xFFFF) -eq $id)
            } | Select-Object -First 1
            if ($null -ne $match) {
                [System.Windows.Forms.InputLanguage]::CurrentInputLanguage = $match
                Write-InputLog INFO ('Requested input language=' + $match.Culture.Name + ' HKL=' + $match.Handle.ToInt64())
            } else {
                $status.Text = 'Requested keyboard not available. Select it with Win+Space or install Basic typing in Windows Settings.'
                Write-InputLog WARN ('No matching input language for ' + $Tag)
            }
            if ($Tag -eq 'ko-KR') {
                $entry.ImeMode = [System.Windows.Forms.ImeMode]::Hangul
            } elseif ($Tag -in @('zh-CN','ja-JP','hi-IN')) {
                $entry.ImeMode = [System.Windows.Forms.ImeMode]::On
            }
            Write-InputLog INFO ('Active input language=' + [System.Windows.Forms.InputLanguage]::CurrentInputLanguage.Culture.Name + ' IME mode=' + $entry.ImeMode)
        } catch {
            $status.Text = 'Automatic input selection unavailable. Use Win+Space and the taskbar IME mode indicator.'
            Write-InputLog WARN ('Dialog focus/input setup: ' + $_.Exception.Message)
        }
    })
    Write-InputLog INFO 'Form constructed; entering ShowDialog.'
    [void]$form.ShowDialog()
    if ($script:copied) {
        Write-InputStatus 'copied' 'Unicode clipboard ready'
        Write-InputLog INFO 'Dialog closed after explicit copy.'
    } else {
        Write-InputStatus 'cancelled' 'No clipboard transfer'
        Write-InputLog INFO 'Dialog cancelled.'
    }
} catch {
    $exitCode = 1
    $detail = $_.Exception.Message
    Write-InputLog ERROR ('Helper failed: ' + $detail)
    Write-InputLog ERROR ('Location: ' + $_.InvocationInfo.PositionMessage)
    Write-InputStatus 'error' $detail
    # Also show a failure even if the TSE parent is no longer active.
    try {
        Add-Type -AssemblyName System.Windows.Forms
        [void][System.Windows.Forms.MessageBox]::Show($detail, 'UNICODEEDITTSE - Unicode input failed')
    } catch { }
} finally {
    if ($null -ne $form) { $form.Dispose() }
}
exit $exitCode
