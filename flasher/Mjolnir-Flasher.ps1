# ============================================================================
#  Mjolnir Flasher - GUI front-end for flashing LineageOS 23.2 (Mjolnir)
#  on the Kindle Fire HDX 7" (thor).
#
#  It automates the POST-RECOVERY steps only (reboot to TWRP, sideload the
#  ROM / GApps / Magisk, reboot). Unlocking the bootloader is a separate
#  manual community step - see docs/UNLOCK_AND_ROOT.md. This tool never
#  touches the bootloader.
#
#  Drop these next to this script (or use Browse):
#    - Mjolnir-1.0-thor.zip                 (the ROM)
#    - MindTheGapps-16.0.0-arm-*.zip        (Google apps, separate)
#    - Magisk.zip  (optional, for root)
#    - platform-tools\  (optional; else adb/fastboot must be on PATH)
# ============================================================================

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path

# ---- locate adb / fastboot ----
function Find-Tool($name) {
    $local = Join-Path $root "platform-tools\$name.exe"
    if (Test-Path $local) { return $local }
    $cmd = Get-Command "$name.exe" -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    return $null
}
$adb      = Find-Tool 'adb'
$fastboot = Find-Tool 'fastboot'

# ---- auto-detect the flashable files ----
function First-Match($pattern) {
    $f = Get-ChildItem -Path $root -Filter $pattern -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($f) { return $f.FullName } else { return $null }
}
$romPath    = First-Match 'Mjolnir-*thor*.zip'
$gappsPath  = First-Match 'MindTheGapps*arm*.zip'
$magiskPath = First-Match 'Magisk*.zip'

# ---- window ----
$form = New-Object System.Windows.Forms.Form
$form.Text = "Mjolnir Flasher - Kindle Fire HDX 7 (thor)"
$form.Size = New-Object System.Drawing.Size(720, 640)
$form.StartPosition = "Manual"
$form.Location = New-Object System.Drawing.Point(760, 60)   # right half of screen
$form.BackColor = [System.Drawing.Color]::FromArgb(18,20,28)
$form.ForeColor = [System.Drawing.Color]::Gainsboro
$form.Font = New-Object System.Drawing.Font("Segoe UI", 9)

$title = New-Object System.Windows.Forms.Label
$title.Text = "MJOLNIR  -  LineageOS 23.2 / Android 16  -  thor"
$title.ForeColor = [System.Drawing.Color]::FromArgb(120,170,255)
$title.Font = New-Object System.Drawing.Font("Segoe UI", 12, [System.Drawing.FontStyle]::Bold)
$title.Location = New-Object System.Drawing.Point(16, 12)
$title.Size = New-Object System.Drawing.Size(680, 28)
$form.Controls.Add($title)

# ---- log box ----
$log = New-Object System.Windows.Forms.TextBox
$log.Multiline = $true
$log.ScrollBars = "Vertical"
$log.ReadOnly = $true
$log.BackColor = [System.Drawing.Color]::FromArgb(10,12,18)
$log.ForeColor = [System.Drawing.Color]::FromArgb(120,230,150)
$log.Font = New-Object System.Drawing.Font("Consolas", 9)
$log.Location = New-Object System.Drawing.Point(16, 300)
$log.Size = New-Object System.Drawing.Size(676, 290)
$log.Anchor = "Top,Bottom,Left,Right"
$form.Controls.Add($log)

function Log($msg) {
    $log.AppendText("$(Get-Date -Format 'HH:mm:ss')  $msg`r`n")
    $log.SelectionStart = $log.Text.Length
    $log.ScrollToCaret()
}

# ---- run a tool, stream output to the log ----
function Run([string]$exe, [string]$args) {
    if (-not $exe) { Log "ERROR: adb/fastboot not found. Put platform-tools next to this script or add it to PATH."; return }
    Log ">> $(Split-Path -Leaf $exe) $args"
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $exe
    $psi.Arguments = $args
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $p = [System.Diagnostics.Process]::Start($psi)
    while (-not $p.HasExited) {
        $line = $p.StandardOutput.ReadLine()
        if ($line) { Log "   $line" }
        [System.Windows.Forms.Application]::DoEvents()
    }
    $p.StandardOutput.ReadToEnd().Split("`n") | ForEach-Object { if ($_.Trim()) { Log "   $($_.Trim())" } }
    $err = $p.StandardError.ReadToEnd()
    if ($err.Trim()) { Log "   $($err.Trim())" }
    Log "<< done (exit $($p.ExitCode))"
}

# ---- status strip (detected files) ----
$status = New-Object System.Windows.Forms.Label
$status.Location = New-Object System.Drawing.Point(16, 46)
$status.Size = New-Object System.Drawing.Size(680, 70)
$romName    = if ($romPath)    { Split-Path -Leaf $romPath }    else { "NOT FOUND - use Browse" }
$gappsName  = if ($gappsPath)  { Split-Path -Leaf $gappsPath }  else { "NOT FOUND - use Browse" }
$magiskName = if ($magiskPath) { Split-Path -Leaf $magiskPath } else { "(none - optional)" }
$adbName    = if ($adb)        { $adb } else { "NOT FOUND" }
$status.Text = "ROM:    $romName`r`nGApps:  $gappsName`r`nMagisk: $magiskName`r`nadb:    $adbName"
$status.ForeColor = [System.Drawing.Color]::Silver
$form.Controls.Add($status)

# ---- button factory ----
$btns = @()
function Add-Button($text, $x, $y, $w, $onClick, $color) {
    $b = New-Object System.Windows.Forms.Button
    $b.Text = $text
    $b.Location = New-Object System.Drawing.Point($x, $y)
    $b.Size = New-Object System.Drawing.Size($w, 38)
    $b.FlatStyle = "Flat"
    $b.BackColor = $color
    $b.ForeColor = [System.Drawing.Color]::White
    $b.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
    $b.Add_Click($onClick)
    $form.Controls.Add($b)
    $script:btns += $b
    return $b
}

$blue   = [System.Drawing.Color]::FromArgb(40,70,130)
$green  = [System.Drawing.Color]::FromArgb(40,110,70)
$purple = [System.Drawing.Color]::FromArgb(80,55,120)
$grey   = [System.Drawing.Color]::FromArgb(60,64,74)

$y1 = 130; $y2 = 176; $y3 = 222
Add-Button "1. Detect device"        16  $y1 215 { Run $adb "devices" }                                   $grey  | Out-Null
Add-Button "2. Reboot to TWRP"       247 $y1 215 { Run $adb "reboot recovery"; Log "In TWRP: Advanced > ADB Sideload > swipe, then use the buttons below." } $blue | Out-Null
Add-Button "Reboot to System"        478 $y1 214 { Run $adb "reboot" }                                    $grey  | Out-Null

Add-Button "3. Sideload ROM"         16  $y2 215 {
    if (-not $romPath) { Log "No ROM zip found."; return }
    Log "Make sure TWRP is in ADB Sideload mode first."
    Run $adb "sideload `"$romPath`""
} $green | Out-Null
Add-Button "4. Sideload GApps"       247 $y2 215 {
    if (-not $gappsPath) { Log "No GApps zip found."; return }
    Log "Re-enter ADB Sideload in TWRP before each sideload."
    Run $adb "sideload `"$gappsPath`""
} $green | Out-Null
Add-Button "5. Sideload Magisk"      478 $y2 214 {
    if (-not $magiskPath) { Log "No Magisk zip found (optional)."; return }
    Run $adb "sideload `"$magiskPath`""
} $purple | Out-Null

Add-Button "Open logcat"             16  $y3 215 { Run $adb "logcat -b all -d -t 400" } $grey | Out-Null
Add-Button "Unlock guide (web)"      247 $y3 215 { Start-Process "https://forum.xda-developers.com/t/thor-apollo-unlocking-bootloader-with-any-firmware.3463982/" } $grey | Out-Null
Add-Button "Browse for files"        478 $y3 214 {
    $dlg = New-Object System.Windows.Forms.OpenFileDialog
    $dlg.Filter = "Zip/img (*.zip;*.img)|*.zip;*.img"
    $dlg.Multiselect = $true
    if ($dlg.ShowDialog() -eq "OK") {
        foreach ($f in $dlg.FileNames) {
            if ($f -match 'Mjolnir')      { $script:romPath = $f }
            elseif ($f -match 'MindTheGapps') { $script:gappsPath = $f }
            elseif ($f -match 'Magisk')   { $script:magiskPath = $f }
            Log "Selected: $(Split-Path -Leaf $f)"
        }
    }
} $grey | Out-Null

Log "Ready. Order: Detect -> Reboot to TWRP -> (Factory Reset in TWRP) -> ADB Sideload mode -> ROM -> GApps -> (Magisk) -> Reboot to System."
if (-not $adb) { Log "WARNING: adb not found. Put an android platform-tools folder next to this script." }

[void]$form.ShowDialog()
